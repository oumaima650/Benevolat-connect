package com.benevolat.plateformebenevolat.service;

import com.benevolat.plateformebenevolat.entity.CategorieNotif;
import com.benevolat.plateformebenevolat.entity.Inscription;
import com.benevolat.plateformebenevolat.entity.Mission;
import com.benevolat.plateformebenevolat.entity.StatutInscription;
import com.benevolat.plateformebenevolat.entity.StatutMission;
import com.benevolat.plateformebenevolat.entity.StatutPresence;
import com.benevolat.plateformebenevolat.repository.InscriptionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.LocalDateTime;
import java.util.List;

/**
 * Logique centralisée des places d'une mission.
 *
 * Convention BDD :
 * - Mission.nbPlaces              = places principales RESTANTES (pas le total).
 * - Mission.nbPlacesListeAttente  = places restantes en liste d'attente.
 * - Places réservées              = proposées à la liste d'attente, réponse attendue (hors nbPlaces).
 * - Capacité totale               = inscrits confirmés + places réservées + nbPlaces.
 * - Capacité de la liste d'attente = en attente + nbPlacesListeAttente (choisie par l'association,
 *   0 = pas de liste d'attente). Une promotion libère une place d'attente.
 *
 * Remplacement : jusqu'à 24 h avant la mission, la liste d'attente est promue automatiquement (F17).
 * Dans les dernières 24 h, la place libérée est proposée au suivant, qui accepte ou décline
 * ({@link PresenceService}) ; sans réponse dans le délai, elle est proposée au suivant.
 */
@Service
@RequiredArgsConstructor
public class MissionPlacesService {

    /** Fenêtre du rappel : une place libérée y est proposée, plus attribuée d'office. */
    public static final Duration FENETRE_PRESENCE = Duration.ofHours(24);
    /** Trop tard pour solliciter un remplaçant. */
    private static final Duration DELAI_MINIMUM = Duration.ofMinutes(10);

    @Value("${presence.delai-reponse-minutes:120}")
    private long delaiReponseMinutes = 120;

    private final InscriptionRepository inscriptionRepository;
    private final NotificationService notificationService;

    public int countConfirmes(Long missionId) {
        return (int) inscriptionRepository.countByMission_IdMissionAndStatut(missionId, StatutInscription.CONFIRMEE);
    }

    public int countAttente(Long missionId) {
        return (int) inscriptionRepository.countByMission_IdMissionAndStatut(missionId, StatutInscription.EN_LISTE_ATTENTE);
    }

    /** Places proposées à la liste d'attente, en attente de réponse. */
    public int countReservees(Long missionId) {
        return (int) inscriptionRepository.countByMission_IdMissionAndStatutAndPropositionExpireLeIsNotNull(
                missionId, StatutInscription.EN_LISTE_ATTENTE);
    }

    public int placesRestantes(Mission m) {
        return m.getNbPlaces() != null ? Math.max(0, m.getNbPlaces()) : 0;
    }

    /** Capacité totale de la liste d'attente (à lire AVANT de modifier une inscription). */
    public int capaciteAttente(Mission m) {
        int restantesAttente = m.getNbPlacesListeAttente() != null ? Math.max(0, m.getNbPlacesListeAttente()) : 0;
        return restantesAttente + countAttente(m.getIdMission());
    }

    public int capaciteTotale(Mission m) {
        return countConfirmes(m.getIdMission()) + countReservees(m.getIdMission()) + placesRestantes(m);
    }

    /**
     * Recalcule l'état d'une mission après un changement de places ou d'inscriptions :
     * 1. promeut la liste d'attente (ordre des rangs) tant qu'il reste des places,
     *    ou propose ces places si la mission commence dans moins de 24 h ;
     * 2. renumérote les rangs restants ;
     * 3. met à jour les places restantes en liste d'attente ;
     * 4. ajuste le statut (PUBLIEE ↔ SATUREE, fin du RENFORT_URGENT quand il est comblé).
     *
     * @return les inscriptions promues de la liste d'attente vers CONFIRMEE
     */
    @Transactional
    public List<Inscription> recalculer(Mission m) {
        return recalculer(m, capaciteAttente(m));
    }

    /**
     * @param capaciteAttente capacité de la liste d'attente, lue avant le changement d'inscription
     *                        en cours (sinon l'inscription ajoutée/retirée fausserait le calcul)
     */
    @Transactional
    public List<Inscription> recalculer(Mission m, int capaciteAttente) {
        int restantes = placesRestantes(m);

        List<Inscription> attente = inscriptionRepository
                .findByMission_IdMissionAndStatutOrderByRangAsc(m.getIdMission(), StatutInscription.EN_LISTE_ATTENTE);

        // Ceux qui ont déjà une proposition, ou n'ont pas répondu à la leur, ne sont pas sollicités
        List<Inscription> sollicitables = attente.stream()
                .filter(i -> !i.aPropositionEnCours() && i.getStatutPresence() != StatutPresence.SANS_REPONSE)
                .limit(restantes)
                .toList();

        List<Inscription> promus = List.of();
        if (remplacementSurProposition(m)) {
            if (resteAvantDebut(m).compareTo(DELAI_MINIMUM) > 0) {
                sollicitables.forEach(i -> proposerPlace(i, m));
                restantes -= sollicitables.size();   // places réservées jusqu'à la réponse
            }
        } else {
            promus = sollicitables;
            for (Inscription i : promus) {
                i.setStatut(StatutInscription.CONFIRMEE);
                i.setRang(null);
            }
            restantes -= promus.size();
        }

        // F17 : chaque bénévole promu est prévenu
        for (Inscription i : promus) {
            notificationService.notifier(i.getBenevole(), CategorieNotif.PROMOTION,
                    "Une place s'est libérée : vous êtes confirmé(e) !",
                    "Bonne nouvelle : vous passez de la liste d'attente à une place confirmée pour la mission « "
                            + m.getTitre() + " ».",
                    "/missions/" + m.getIdMission(), NotificationService.detailsMission(m));
        }

        List<Inscription> resteAttente = attente.stream()
                .filter(i -> i.getStatut() == StatutInscription.EN_LISTE_ATTENTE).toList();
        for (int r = 0; r < resteAttente.size(); r++) {
            resteAttente.get(r).setRang(r + 1);
        }
        inscriptionRepository.saveAll(attente);

        m.setNbPlaces(restantes);
        m.setNbPlacesListeAttente(Math.max(0, capaciteAttente - resteAttente.size()));

        StatutMission s = m.getStatut();
        if (s == StatutMission.PUBLIEE && restantes == 0) {
            m.setStatut(StatutMission.SATUREE);
        } else if (s == StatutMission.SATUREE && restantes > 0) {
            m.setStatut(StatutMission.PUBLIEE);
        } else if (s == StatutMission.RENFORT_URGENT && restantes == 0) {
            // Renfort comblé : demanderRenfort ajoute les places demandées à nbPlaces,
            // donc plus aucune place libre = besoin couvert ; la mission reprend son cours normal
            m.setNbRenfortDemande(0);
            notificationService.notifier(m.getAssociation(), CategorieNotif.RENFORT,
                    "Renfort comblé",
                    "Le besoin de renfort de la mission « " + m.getTitre() + " » est entièrement comblé.",
                    "/association/renforts");
            boolean demarree = m.getDateDebut() != null && !m.getDateDebut().isAfter(LocalDateTime.now());
            m.setStatut(demarree ? StatutMission.EN_COURS : StatutMission.SATUREE);
        }
        return promus;
    }

    /** Désistement : annule l'inscription, libère sa place (confirmée ou réservée) et cherche un remplaçant. */
    @Transactional
    public void liberer(Inscription i, Mission m) {
        int capaciteAttente = capaciteAttente(m);
        if (i.getStatut() == StatutInscription.CONFIRMEE || i.aPropositionEnCours()) {
            m.setNbPlaces(placesRestantes(m) + 1);
        }
        i.setStatut(StatutInscription.ANNULEE);
        i.setRang(null);
        i.setPropositionExpireLe(null);
        inscriptionRepository.save(i);
        recalculer(m, capaciteAttente);
    }

    /** Date de la mission changée : présences, propositions et rappels sont à refaire. */
    @Transactional
    public void reinitialiserPresences(Mission m) {
        for (StatutInscription s : List.of(StatutInscription.CONFIRMEE, StatutInscription.EN_LISTE_ATTENTE)) {
            for (Inscription i : inscriptionRepository.findByMission_IdMissionAndStatutOrderByRangAsc(m.getIdMission(), s)) {
                if (i.aPropositionEnCours()) m.setNbPlaces(placesRestantes(m) + 1);
                i.reinitialiserPresence();
                i.setRappelEnvoye(false);
            }
        }
    }

    private static Duration resteAvantDebut(Mission m) {
        return Duration.between(LocalDateTime.now(), m.getDateDebut());
    }

    /** Dans les dernières 24 h (hors renfort urgent) : on demande avant d'attribuer la place. */
    private static boolean remplacementSurProposition(Mission m) {
        if (m.getDateDebut() == null
                || (m.getStatut() != StatutMission.PUBLIEE && m.getStatut() != StatutMission.SATUREE)) return false;
        return resteAvantDebut(m).compareTo(FENETRE_PRESENCE) <= 0;
    }

    private void proposerPlace(Inscription i, Mission m) {
        // Délai habituel, sans dépasser la moitié du temps restant (il faut pouvoir solliciter le suivant)
        Duration delai = Duration.ofMinutes(delaiReponseMinutes);
        Duration moitie = resteAvantDebut(m).dividedBy(2);
        LocalDateTime limite = LocalDateTime.now().plus(delai.compareTo(moitie) < 0 ? delai : moitie);
        i.setPropositionExpireLe(limite);
        i.setStatutPresence(StatutPresence.EN_ATTENTE);

        var details = NotificationService.detailsMission(m);
        details.put("Répondre avant", NotificationService.formaterDate(limite));
        notificationService.notifier(i.getBenevole(), CategorieNotif.LISTE_ATTENTE,
                "Une place s'est libérée : pouvez-vous venir ?",
                "Une place vient de se libérer pour la mission « " + m.getTitre() + " » et vous êtes le prochain sur"
                        + " la liste d'attente. Elle vous est réservée jusqu'à la date limite ci-dessous ; sans réponse,"
                        + " elle sera proposée à la personne suivante.",
                i.lienPresence(), details, NotificationService.boutonsPresence(i));
    }
}
