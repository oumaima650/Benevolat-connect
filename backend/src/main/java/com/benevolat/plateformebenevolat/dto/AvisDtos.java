package com.benevolat.plateformebenevolat.dto;

import com.benevolat.plateformebenevolat.entity.Avis;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;

import java.time.LocalDateTime;

/** Avis après mission : note de 1 à 5 et commentaire facultatif. */
public final class AvisDtos {

    private AvisDtos() {}

    public record AvisRequest(
            @NotNull(message = "La note est obligatoire.")
            @Min(value = 1, message = "La note va de 1 à 5.")
            @Max(value = 5, message = "La note va de 1 à 5.") Integer note,
            @Size(max = 1000, message = "Le commentaire est limité à 1000 caractères.") String commentaire
    ) {}

    public record AvisDto(int note, String commentaire, LocalDateTime date) {
        public static AvisDto de(Avis a) {
            return a == null ? null : new AvisDto(a.getNote(), a.getCommentaire(), a.getDateAvis());
        }
    }

    /** Les deux avis d'une même inscription (null si pas encore donné). */
    public record AvisInscription(Long inscriptionId, AvisDto avisBenevole, AvisDto avisAssociation) {}

    /** Note moyenne des missions d'une association (null sans avis). */
    public record Resume(Double moyenne, int nombre) {}
}
