package com.benevolat.plateformebenevolat.dto;

/** Bénévole du classement mensuel (identité réduite, comme le profil public). */
public record MembreActifDto(
        int rang,
        Long benevoleId,
        String prenom,
        String nomInitiale,
        String ville,
        String photoUrl,
        int nbMissions,
        long heures,
        GamificationDto.Resume gamification
) {}
