package com.benevolat.plateformebenevolat.dto;

import jakarta.validation.constraints.NotNull;

import java.time.LocalDateTime;

/** Page publique de confirmation de présence, ouverte depuis les boutons de l'e-mail. */
public final class PresenceDtos {

    private PresenceDtos() {}

    public enum Etat {
        A_REPONDRE,   // une réponse est attendue
        CONFIRMEE,    // présence confirmée (peut encore décliner)
        DECLINEE,     // a décliné
        EXPIREE,      // la place proposée n'est plus disponible
        FERMEE        // mission commencée, terminée ou annulée
    }

    /**
     * @param proposition true : place proposée à un bénévole de la liste d'attente ; false : rappel d'un inscrit confirmé
     * @param expireLe    date limite de réponse à la proposition (null sinon)
     */
    public record PresenceInfo(
            Etat etat,
            boolean proposition,
            String prenom,
            Long missionId,
            String missionTitre,
            String association,
            LocalDateTime dateDebut,
            LocalDateTime dateFin,
            String adresse,
            LocalDateTime expireLe
    ) {}

    public record ReponseRequest(@NotNull(message = "La réponse est obligatoire.") Boolean present) {}
}
