package com.benevolat.plateformebenevolat.service;

import com.benevolat.plateformebenevolat.dto.AvisDtos.*;
import com.benevolat.plateformebenevolat.entity.*;
import com.benevolat.plateformebenevolat.repository.AvisRepository;
import com.benevolat.plateformebenevolat.repository.InscriptionRepository;
import com.benevolat.plateformebenevolat.repository.MissionRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.web.server.ResponseStatusException;

import java.time.LocalDateTime;
import java.util.List;
import java.util.Map;
import java.util.stream.Collectors;

/**
 * Avis après une mission terminée : le bénévole note la mission, l'association fait un retour sur le bénévole.
 * Un retour sur un bénévole n'est visible que par lui et par l'association qui l'a écrit.
 */
@Service
@RequiredArgsConstructor
public class AvisService {

    private final AvisRepository avisRepository;
    private final InscriptionRepository inscriptionRepository;
    private final MissionRepository missionRepository;
    private final NotificationService notificationService;

    /* ─── Bénévole ─────────────────────────────────────────────────────────── */

    @Transactional(readOnly = true)
    public List<AvisInscription> avisDuBenevole(String email) {
        return grouper(avisRepository.findByInscription_Benevole_Email(email));
    }

    @Transactional
    public AvisDto noterMission(String email, Long inscriptionId, AvisRequest req) {
        Inscription i = inscriptionRepository.findById(inscriptionId)
                .filter(x -> x.getBenevole().getEmail().equalsIgnoreCase(email))
                .orElseThrow(AvisService::introuvable);
        Enregistrement e = enregistrer(i, AuteurAvis.BENEVOLE, req);
        if (e.nouveau()) {
            notificationService.notifier(i.getMission().getAssociation(), CategorieNotif.SYSTEME,
                    "Nouvel avis : " + req.note() + "/5",
                    NotificationService.nomAffiche(i.getBenevole()) + " a noté la mission « "
                            + i.getMission().getTitre() + " ».",
                    "/association/inscrits", false);
        }
        return AvisDto.de(e.avis());
    }

    /* ─── Association ──────────────────────────────────────────────────────── */

    @Transactional(readOnly = true)
    public List<AvisInscription> avisDeLaMission(String emailAssociation, Long missionId) {
        missionRepository.findById(missionId)
                .filter(m -> m.getAssociation().getEmail().equalsIgnoreCase(emailAssociation))
                .orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Mission introuvable."));
        return grouper(avisRepository.findByInscription_Mission_IdMission(missionId));
    }

    @Transactional
    public AvisDto noterBenevole(String emailAssociation, Long inscriptionId, AvisRequest req) {
        Inscription i = inscriptionRepository.findById(inscriptionId)
                .filter(x -> x.getMission().getAssociation().getEmail().equalsIgnoreCase(emailAssociation))
                .orElseThrow(AvisService::introuvable);
        Enregistrement e = enregistrer(i, AuteurAvis.ASSOCIATION, req);
        if (e.nouveau()) {
            notificationService.notifier(i.getBenevole(), CategorieNotif.SYSTEME,
                    "L'association vous a fait un retour",
                    "« " + i.getMission().getAssociation().getNom() + " » a donné son avis sur votre participation à « "
                            + i.getMission().getTitre() + " ».",
                    "/benevole/parcours", null,
                    List.of(EmailTemplates.Bouton.positif("Voir le retour", "/benevole/parcours")));
        }
        return AvisDto.de(e.avis());
    }

    /** Note moyenne des missions d'une association (profil public). */
    @Transactional(readOnly = true)
    public Resume resumeAssociation(Long associationId) {
        List<Integer> notes = avisRepository.notesDesMissions(associationId);
        if (notes.isEmpty()) return new Resume(null, 0);
        double moyenne = notes.stream().mapToInt(Integer::intValue).average().orElse(0);
        return new Resume(Math.round(moyenne * 10) / 10.0, notes.size());
    }

    /** Mission terminée : chaque participant est invité à la noter. */
    @Transactional
    public void inviterParticipants(Mission m) {
        inscriptionRepository.findByMission_IdMissionAndStatutOrderByRangAsc(m.getIdMission(), StatutInscription.CONFIRMEE)
                .forEach(i -> notificationService.notifier(i.getBenevole(), CategorieNotif.SYSTEME,
                        "Comment s'est passée votre mission ?",
                        "La mission « " + m.getTitre() + " » est terminée. Merci ! Prenez une minute pour la noter :"
                                + " votre avis aide l'association à s'améliorer.",
                        "/benevole/parcours", NotificationService.detailsMission(m),
                        List.of(EmailTemplates.Bouton.positif("Donner mon avis", "/benevole/parcours"))));
    }

    /* ─── Helpers ──────────────────────────────────────────────────────────── */

    private record Enregistrement(Avis avis, boolean nouveau) {}

    private Enregistrement enregistrer(Inscription i, AuteurAvis auteur, AvisRequest req) {
        StatutMission s = i.getMission().getStatut();
        if (s != StatutMission.TERMINEE && s != StatutMission.CLOTUREE) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "L'avis pourra être donné une fois la mission terminée.");
        }
        if (i.getStatut() != StatutInscription.CONFIRMEE) {
            throw new ResponseStatusException(HttpStatus.CONFLICT,
                    "Seule une participation confirmée peut recevoir un avis.");
        }
        var existant = avisRepository.findByInscription_IdInscriptionAndAuteur(i.getIdInscription(), auteur);
        Avis avis = existant.orElseGet(() -> new Avis(i, auteur));
        avis.setNote(req.note());
        avis.setCommentaire(req.commentaire() == null || req.commentaire().isBlank() ? null : req.commentaire().trim());
        avis.setDateAvis(LocalDateTime.now());
        return new Enregistrement(avisRepository.save(avis), existant.isEmpty());
    }

    private static List<AvisInscription> grouper(List<Avis> avis) {
        Map<Long, List<Avis>> parInscription = avis.stream()
                .collect(Collectors.groupingBy(a -> a.getInscription().getIdInscription()));
        return parInscription.entrySet().stream()
                .map(e -> new AvisInscription(e.getKey(),
                        deAuteur(e.getValue(), AuteurAvis.BENEVOLE), deAuteur(e.getValue(), AuteurAvis.ASSOCIATION)))
                .toList();
    }

    private static AvisDto deAuteur(List<Avis> avis, AuteurAvis auteur) {
        return avis.stream().filter(a -> a.getAuteur() == auteur).findFirst().map(AvisDto::de).orElse(null);
    }

    private static ResponseStatusException introuvable() {
        return new ResponseStatusException(HttpStatus.NOT_FOUND, "Inscription introuvable.");
    }
}
