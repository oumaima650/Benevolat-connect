package com.benevolat.plateformebenevolat.entity;

/**
 * Réponse à une demande de présence (rappel 24 h ou place proposée à la liste d'attente).
 * null sur l'inscription = aucune demande envoyée.
 */
public enum StatutPresence {
    EN_ATTENTE,     // demande envoyée, pas encore de réponse
    CONFIRMEE,      // « Je serai là »
    DECLINEE,       // « Je ne peux plus venir »
    SANS_REPONSE    // place proposée, délai dépassé : plus sollicité automatiquement
}
