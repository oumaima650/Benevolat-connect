package com.benevolat.plateformebenevolat.repository;

import com.benevolat.plateformebenevolat.entity.AuteurAvis;
import com.benevolat.plateformebenevolat.entity.Avis;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface AvisRepository extends JpaRepository<Avis, Long> {

    Optional<Avis> findByInscription_IdInscriptionAndAuteur(Long inscriptionId, AuteurAvis auteur);

    /** Tous les avis (des deux auteurs) des inscriptions d'un bénévole. */
    List<Avis> findByInscription_Benevole_Email(String email);

    /** Tous les avis (des deux auteurs) d'une mission. */
    List<Avis> findByInscription_Mission_IdMission(Long missionId);

    /** Notes données par les bénévoles aux missions d'une association. */
    @Query("""
            SELECT a.note FROM Avis a
            WHERE a.inscription.mission.association.idUtilisateur = :associationId
              AND a.auteur = com.benevolat.plateformebenevolat.entity.AuteurAvis.BENEVOLE
            """)
    List<Integer> notesDesMissions(@Param("associationId") Long associationId);
}
