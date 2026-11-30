package com.benevolat.plateformebenevolat.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.security.SecureRandom;
import java.time.LocalDateTime;
import java.util.HexFormat;

/**
 * Inscription d'un bénévole à une mission (association « s'inscrit »).
 * RM02 : un seul enregistrement par couple (bénévole, mission). Une réinscription
 * après annulation réutilise la ligne existante (nouveau statut, nouvelle dateInscription).
 */
@Entity
@Table(
    name = "Inscription",
    uniqueConstraints = @UniqueConstraint(name = "uq_inscription_benevole_mission", columnNames = {"idBenevole", "idMission"})
)
@Getter
@Setter
@NoArgsConstructor
public class Inscription {

    private static final SecureRandom ALEA = new SecureRandom();

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "idInscription")
    private Long idInscription;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "idBenevole", nullable = false)
    private Benevole benevole;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "idMission", nullable = false)
    private Mission mission;

    @Enumerated(EnumType.STRING)
    @Column(name = "statut", nullable = false, length = 20)
    private StatutInscription statut;

    /** Rang en liste d'attente (null si confirmée ou annulée). */
    @Column(name = "rang")
    private Integer rang;

    @Column(name = "dateInscription", nullable = false)
    private LocalDateTime dateInscription = LocalDateTime.now();

    /** F29 : un seul rappel par inscription. */
    @Column(name = "rappelEnvoye", nullable = false)
    private Boolean rappelEnvoye = false;

    /** Venue en réponse à un renfort urgent (badge « Renfort de choc »). */
    @Column(name = "estRenfort", nullable = false)
    private Boolean estRenfort = false;

    /** Réponse à la demande de présence (null = aucune demande envoyée). */
    @Enumerated(EnumType.STRING)
    @Column(name = "statutPresence", length = 20)
    private StatutPresence statutPresence;

    /** Jeton secret des boutons de l'e-mail (« Je serai là » / « Je ne peux plus venir »). */
    @Column(name = "jetonPresence", unique = true, length = 64)
    private String jetonPresence;

    /** En liste d'attente : une place est réservée et proposée à ce bénévole jusqu'à cette date. */
    @Column(name = "propositionExpireLe")
    private LocalDateTime propositionExpireLe;

    public Inscription(Benevole benevole, Mission mission, StatutInscription statut, Integer rang) {
        this.benevole = benevole;
        this.mission = mission;
        this.statut = statut;
        this.rang = rang;
    }

    /** Une place lui est réservée en attendant sa réponse. */
    public boolean aPropositionEnCours() {
        return propositionExpireLe != null;
    }

    /** Page de réponse (chemin frontend) ; le jeton est créé au premier appel. */
    public String lienPresence() {
        if (jetonPresence == null) {
            byte[] octets = new byte[32];
            ALEA.nextBytes(octets);
            jetonPresence = HexFormat.of().formatHex(octets);
        }
        return "/presence?jeton=" + jetonPresence;
    }

    /** Efface toute demande de présence ; les anciens liens ne fonctionnent plus. */
    public void reinitialiserPresence() {
        statutPresence = null;
        jetonPresence = null;
        propositionExpireLe = null;
    }
}
