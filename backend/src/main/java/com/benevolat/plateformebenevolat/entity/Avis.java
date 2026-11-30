package com.benevolat.plateformebenevolat.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

import java.time.LocalDateTime;

/**
 * Avis laissé après une mission, rattaché à l'inscription (qui porte le bénévole et la mission).
 * Un seul avis par auteur et par inscription ; il reste modifiable par son auteur.
 */
@Entity
@Table(
    name = "Avis",
    uniqueConstraints = @UniqueConstraint(name = "uq_avis_inscription_auteur", columnNames = {"idInscription", "auteur"})
)
@Getter
@Setter
@NoArgsConstructor
public class Avis {

    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    @Column(name = "idAvis")
    private Long idAvis;

    @ManyToOne(fetch = FetchType.LAZY, optional = false)
    @JoinColumn(name = "idInscription", nullable = false)
    private Inscription inscription;

    @Enumerated(EnumType.STRING)
    @Column(name = "auteur", nullable = false, length = 20)
    private AuteurAvis auteur;

    /** De 1 à 5. */
    @Column(name = "note", nullable = false)
    private Integer note;

    @Column(name = "commentaire", length = 1000)
    private String commentaire;

    @Column(name = "dateAvis", nullable = false)
    private LocalDateTime dateAvis = LocalDateTime.now();

    public Avis(Inscription inscription, AuteurAvis auteur) {
        this.inscription = inscription;
        this.auteur = auteur;
    }
}
