package com.benevolat.plateformebenevolat.dto;

import com.benevolat.plateformebenevolat.entity.Inscription;
import com.benevolat.plateformebenevolat.entity.Mission;
import com.benevolat.plateformebenevolat.entity.StatutInscription;
import com.benevolat.plateformebenevolat.entity.StatutMission;
import com.benevolat.plateformebenevolat.entity.StatutPresence;
import lombok.AllArgsConstructor;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.time.LocalDateTime;

/**
 * Inscription d'un bénévole, vue côté bénévole (pour la page "Mes inscriptions").
 */
@Data
@AllArgsConstructor
@NoArgsConstructor
public class BenevoleInscriptionDto {

    private Long idInscription;
    private Long missionId;
    private String missionTitre;
    private String association;
    private String domaine;
    private String ville;
    private LocalDateTime dateDebut;
    private LocalDateTime dateFin;
    private StatutInscription statut;
    /** Rang en liste d'attente (null si confirmée ou annulée). */
    private Integer rang;
    private LocalDateTime dateInscription;
    private Long associationId;
    private StatutMission statutMission;
    /** Réponse à la demande de présence (null = aucune demande). */
    private StatutPresence statutPresence;
    /** Jeton de la page de réponse (null = aucune demande). */
    private String jetonPresence;
    /** Place proposée : date limite de réponse (null = aucune proposition). */
    private LocalDateTime propositionExpireLe;

    public static BenevoleInscriptionDto de(Inscription i) {
        Mission m = i.getMission();
        var a = m.getAssociation();
        return new BenevoleInscriptionDto(
                i.getIdInscription(), m.getIdMission(), m.getTitre(),
                a != null ? a.getNom() : null,
                m.getDomaine() != null ? m.getDomaine().getNom() : null,
                a != null ? a.getVille() : null,
                m.getDateDebut(), m.getDateFin(),
                i.getStatut(), i.getRang(), i.getDateInscription(),
                a != null ? a.getIdUtilisateur() : null,
                m.getStatut(), i.getStatutPresence(), i.getJetonPresence(), i.getPropositionExpireLe());
    }
}
