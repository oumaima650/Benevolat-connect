package com.benevolat.plateformebenevolat.service;

import com.benevolat.plateformebenevolat.dto.MembreActifDto;
import com.benevolat.plateformebenevolat.entity.Benevole;
import com.benevolat.plateformebenevolat.entity.Certificat;
import com.benevolat.plateformebenevolat.entity.Mission;
import com.benevolat.plateformebenevolat.repository.CertificatRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Duration;
import java.time.YearMonth;
import java.util.*;

/**
 * Membres actifs du mois : bénévoles classés par nombre de missions certifiées terminées dans le mois,
 * puis par heures de bénévolat. Le certificat prouve la participation (l'inscription seule ne suffit pas).
 */
@Service
@RequiredArgsConstructor
public class MembreActifService {

    private static final int MAX_MEMBRES = 3;

    private final CertificatRepository certificatRepository;
    private final GamificationService gamificationService;

    private static final class Cumul {
        private final Benevole benevole;
        private int missions;
        private Duration duree = Duration.ZERO;

        private Cumul(Benevole benevole) { this.benevole = benevole; }

        private int missions() { return missions; }
        private Duration duree() { return duree; }
        private Long id() { return benevole.getIdUtilisateur(); }
    }

    @Transactional(readOnly = true)
    public List<MembreActifDto> classement(YearMonth mois) {
        Map<Long, Cumul> cumuls = new HashMap<>();
        for (Certificat c : certificatRepository.findDuMois(
                mois.atDay(1).atStartOfDay(), mois.plusMonths(1).atDay(1).atStartOfDay())) {
            Benevole b = c.getInscription().getBenevole();
            Mission m = c.getInscription().getMission();
            Cumul cumul = cumuls.computeIfAbsent(b.getIdUtilisateur(), id -> new Cumul(b));
            cumul.missions++;
            cumul.duree = cumul.duree.plus(Duration.between(m.getDateDebut(), m.getDateFin()));
        }

        List<Cumul> meilleurs = cumuls.values().stream()
                .sorted(Comparator.comparingInt(Cumul::missions).reversed()
                        .thenComparing(Cumul::duree, Comparator.reverseOrder())
                        .thenComparing(Cumul::id))
                .limit(MAX_MEMBRES)
                .toList();
        var niveaux = gamificationService.resumes(meilleurs.stream().map(Cumul::id).toList());

        List<MembreActifDto> resultat = new ArrayList<>();
        for (Cumul c : meilleurs) {
            Benevole b = c.benevole;
            String nom = b.getNom();
            resultat.add(new MembreActifDto(resultat.size() + 1, c.id(), b.getPrenom(),
                    nom != null && !nom.isBlank() ? nom.substring(0, 1).toUpperCase() + "." : null,
                    b.getVille(), b.getPhotoUrl(), c.missions, c.duree.toHours(), niveaux.get(c.id())));
        }
        return resultat;
    }
}
