package com.benevolat.plateformebenevolat.dto;

import jakarta.validation.Valid;
import jakarta.validation.constraints.Max;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotNull;

import java.time.LocalDate;

/**
 * Mission récurrente : la mission donne la première date, les suivantes s'en déduisent
 * (même jour de la semaine ou même jour du mois, même horaire).
 * La série s'arrête après nbOccurrences ou à la date jusquAu (incluse) : un seul des deux est fourni.
 */
public record MissionRecurrenteRequest(
        @NotNull @Valid MissionRequest mission,
        @NotNull(message = "La fréquence est obligatoire") Frequence frequence,
        @Min(value = 2, message = "Au moins 2 dates pour une mission récurrente")
        @Max(value = 52, message = "52 dates au maximum") Integer nbOccurrences,
        LocalDate jusquAu
) {
    public enum Frequence { HEBDOMADAIRE, BIMENSUELLE, MENSUELLE }
}
