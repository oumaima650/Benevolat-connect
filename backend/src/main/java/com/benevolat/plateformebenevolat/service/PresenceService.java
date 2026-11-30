package com.benevolat.plateformebenevolat.service;

import com.benevolat.plateformebenevolat.dto.PresenceDtos.Etat;
import com.benevolat.plateformebenevolat.dto.PresenceDtos.PresenceInfo;
import com.benevolat.plateformebenevolat.entity.*;
import com.benevolat.plateformebenevolat.repository.InscriptionRepository;
import com.benevolat.plateformebenevolat.repository.MissionRepository;
import lombok.extern.slf4j.Slf4j;
import org.springframework.http.HttpStatus;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Service;
import org.springframework.transaction.PlatformTransactionManager;
import org.springframework.transaction.TransactionDefinition;
import org.springframework.transaction.annotation.Isolation;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.transaction.support.TransactionTemplate;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.Set;

/**
 * Réponses aux demandes de présence (boutons « Je serai là » / « Je ne peux plus venir »).
 *
 * - Inscrit confirmé (rappel 24 h) : oui → présence confirmée ; non → retiré, place proposée au suivant.
 * - Liste d'attente (place proposée) : oui → inscrit confirmé ; non ou sans réponse → proposée au suivant.
 *
 * La réponse se fait par jeton secret, sans connexion. La mission est verrouillée avant de lire
 * l'inscription ; READ_COMMITTED garantit alors une lecture à jour (réponses simultanées).
 */
@Service
@Slf4j
public class PresenceService {

    private static final Set<StatutMission> OUVERTES =
            Set.of(StatutMission.PUBLIEE, StatutMission.SATUREE, StatutMission.RENFORT_URGENT);

    private final InscriptionRepository inscriptionRepository;
    private final MissionRepository missionRepository;
    private final MissionPlacesService missionPlacesService;
    private final NotificationService notificationService;
    private final TransactionTemplate transaction;

    public PresenceService(InscriptionRepository inscriptionRepository, MissionRepository missionRepository,
                           MissionPlacesService missionPlacesService, NotificationService notificationService,
                           PlatformTransactionManager transactionManager) {
        this.inscriptionRepository = inscriptionRepository;
        this.missionRepository = missionRepository;
        this.missionPlacesService = missionPlacesService;
        this.notificationService = notificationService;
        this.transaction = new TransactionTemplate(transactionManager);
        this.transaction.setIsolationLevel(TransactionDefinition.ISOLATION_READ_COMMITTED);
    }

    @Transactional(readOnly = true)
    public PresenceInfo info(String jeton) {
        return toInfo(inscriptionRepository.findByJetonPresence(jeton).orElseThrow(PresenceService::lienInvalide));
    }

    @Transactional(isolation = Isolation.READ_COMMITTED)
    public PresenceInfo repondre(String jeton, boolean present) {
        Long missionId = inscriptionRepository.findMissionIdByJetonPresence(jeton)
                .orElseThrow(PresenceService::lienInvalide);
        Mission mission = missionRepository.findByIdForUpdate(missionId).orElseThrow(PresenceService::lienInvalide);
        Inscription i = inscriptionRepository.findByJetonPresence(jeton).orElseThrow(PresenceService::lienInvalide);

        if (etat(i, mission) == Etat.FERMEE) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "La mission a commencé ou n'est plus ouverte : il n'est plus possible de répondre.");
        }
        if (present) {
            accepter(i, mission);
        } else {
            decliner(i, mission);
        }
        return toInfo(i);
    }

    /** Toutes les 2 minutes : les propositions sans réponse passent au bénévole suivant. */
    @Scheduled(fixedDelay = 2 * 60_000, initialDelay = 60_000)
    public void expirerPropositions() {
        for (Object[] ligne : inscriptionRepository.findPropositionsExpirees(LocalDateTime.now())) {
            Long inscriptionId = (Long) ligne[0];
            Long missionId = (Long) ligne[1];
            try {
                transaction.executeWithoutResult(tx -> expirer(inscriptionId, missionId));
            } catch (Exception e) {
                log.warn("Proposition {} non expirée : {}", inscriptionId, e.getMessage());
            }
        }
    }

    /* ─── Réponses ─────────────────────────────────────────────────────────── */

    private void accepter(Inscription i, Mission m) {
        if (i.getStatut() == StatutInscription.ANNULEE) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Vous n'êtes plus inscrit à cette mission. Vous pouvez vous réinscrire depuis sa page s'il reste des places.");
        }
        if (i.getStatut() == StatutInscription.CONFIRMEE) {
            if (i.getStatutPresence() == StatutPresence.CONFIRMEE) return;
            i.setStatutPresence(StatutPresence.CONFIRMEE);
            notificationService.notifier(m.getAssociation(), CategorieNotif.INSCRIPTION,
                    "Présence confirmée",
                    nomComplet(i) + " a confirmé sa présence à « " + m.getTitre() + " ».",
                    "/association/inscrits", false);
            return;
        }

        // Liste d'attente : place réservée, sinon place encore libre
        boolean reservee = i.aPropositionEnCours();
        int restantes = missionPlacesService.placesRestantes(m);
        if (!reservee && (i.getStatutPresence() != StatutPresence.SANS_REPONSE || restantes == 0)) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette place n'est plus disponible. Vous restez sur la liste d'attente.");
        }
        if (inscriptionRepository.existsChevauchement(i.getBenevole().getIdUtilisateur(), m.getIdMission(),
                m.getDateDebut(), m.getDateFin())) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Cette mission chevauche une mission où vous êtes déjà confirmé.");
        }
        int capaciteAttente = missionPlacesService.capaciteAttente(m);
        if (!reservee) m.setNbPlaces(restantes - 1);
        i.setStatut(StatutInscription.CONFIRMEE);
        i.setRang(null);
        i.setPropositionExpireLe(null);
        i.setStatutPresence(StatutPresence.CONFIRMEE);
        i.setRappelEnvoye(true);   // il vient de confirmer, pas de rappel en plus
        i.setEstRenfort(m.getStatut() == StatutMission.RENFORT_URGENT);
        inscriptionRepository.save(i);
        missionPlacesService.recalculer(m, capaciteAttente);

        notificationService.notifier(i.getBenevole(), CategorieNotif.PROMOTION,
                "Votre place est confirmée",
                "Merci ! Votre inscription à la mission « " + m.getTitre() + " » est confirmée.",
                "/missions/" + m.getIdMission(), NotificationService.detailsMission(m));
        notificationService.notifier(m.getAssociation(), CategorieNotif.INSCRIPTION,
                "Remplaçant trouvé",
                nomComplet(i) + ", en liste d'attente, a accepté la place libérée sur « " + m.getTitre() + " ».",
                "/association/inscrits");
    }

    private void decliner(Inscription i, Mission m) {
        if (i.getStatut() == StatutInscription.ANNULEE) return;
        boolean etaitConfirme = i.getStatut() == StatutInscription.CONFIRMEE;
        i.setStatutPresence(StatutPresence.DECLINEE);
        missionPlacesService.liberer(i, m);

        String suite = missionPlacesService.countReservees(m.getIdMission()) > 0
                ? " Un bénévole de la liste d'attente est sollicité pour le remplacement."
                : missionPlacesService.placesRestantes(m) > 0
                    ? " Personne n'est disponible en liste d'attente : la place est ouverte aux inscriptions."
                    : "";
        notificationService.notifier(m.getAssociation(), CategorieNotif.ANNULATION,
                etaitConfirme ? "Un bénévole ne pourra pas venir" : "Place déclinée par la liste d'attente",
                nomComplet(i) + (etaitConfirme ? " ne pourra pas venir à « " : " a décliné la place proposée sur « ")
                        + m.getTitre() + " »." + suite,
                "/association/inscrits", etaitConfirme);
    }

    private void expirer(Long inscriptionId, Long missionId) {
        Mission m = missionRepository.findByIdForUpdate(missionId).orElseThrow();
        Inscription i = inscriptionRepository.findById(inscriptionId).orElseThrow();
        // Réponse arrivée entre-temps
        if (!i.aPropositionEnCours() || i.getPropositionExpireLe().isAfter(LocalDateTime.now())) return;

        int capaciteAttente = missionPlacesService.capaciteAttente(m);
        i.setPropositionExpireLe(null);
        i.setStatutPresence(StatutPresence.SANS_REPONSE);
        i.setRang(Integer.MAX_VALUE);   // fin de liste ; renuméroté par recalculer()
        inscriptionRepository.saveAndFlush(i);
        m.setNbPlaces(missionPlacesService.placesRestantes(m) + 1);
        if (!OUVERTES.contains(m.getStatut())) return;
        missionPlacesService.recalculer(m, capaciteAttente);

        notificationService.notifier(i.getBenevole(), CategorieNotif.LISTE_ATTENTE,
                "Le délai de réponse est dépassé",
                "Sans réponse de votre part, la place libérée sur « " + m.getTitre()
                        + " » est proposée à la personne suivante. Vous restez en liste d'attente.",
                "/missions/" + missionId, false);
    }

    /* ─── Helpers ──────────────────────────────────────────────────────────── */

    private Etat etat(Inscription i, Mission m) {
        if (!OUVERTES.contains(m.getStatut()) || !m.getDateDebut().isAfter(LocalDateTime.now())) return Etat.FERMEE;
        return switch (i.getStatut()) {
            case ANNULEE -> Etat.DECLINEE;
            case CONFIRMEE -> i.getStatutPresence() == StatutPresence.CONFIRMEE ? Etat.CONFIRMEE : Etat.A_REPONDRE;
            case EN_LISTE_ATTENTE -> i.aPropositionEnCours()
                    || (i.getStatutPresence() == StatutPresence.SANS_REPONSE && missionPlacesService.placesRestantes(m) > 0)
                    ? Etat.A_REPONDRE : Etat.EXPIREE;
        };
    }

    private PresenceInfo toInfo(Inscription i) {
        Mission m = i.getMission();
        return new PresenceInfo(etat(i, m), i.getStatut() == StatutInscription.EN_LISTE_ATTENTE,
                NotificationService.nomAffiche(i.getBenevole()), m.getIdMission(), m.getTitre(),
                m.getAssociation().getNom(), m.getDateDebut(), m.getDateFin(), m.getAdresse(),
                i.getPropositionExpireLe());
    }

    private static String nomComplet(Inscription i) {
        String nom = i.getBenevole().getNom();
        return NotificationService.nomAffiche(i.getBenevole()) + (nom != null ? " " + nom : "");
    }

    private static ResponseStatusException lienInvalide() {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, "Ce lien n'est plus valide.");
    }
}
