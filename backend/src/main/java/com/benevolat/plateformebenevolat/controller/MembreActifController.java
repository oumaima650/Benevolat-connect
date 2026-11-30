package com.benevolat.plateformebenevolat.controller;

import com.benevolat.plateformebenevolat.dto.MembreActifDto;
import com.benevolat.plateformebenevolat.service.MembreActifService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.HttpStatus;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.server.ResponseStatusException;

import java.time.DateTimeException;
import java.time.YearMonth;
import java.util.List;

/** Membres actifs du mois (utilisateur connecté). */
@RestController
@RequestMapping("/api/membres-actifs")
@RequiredArgsConstructor
public class MembreActifController {

    private final MembreActifService membreActifService;

    /** @param mois format AAAA-MM ; mois en cours par défaut */
    @GetMapping
    public List<MembreActifDto> classement(@RequestParam(required = false) String mois) {
        try {
            return membreActifService.classement(mois == null ? YearMonth.now() : YearMonth.parse(mois));
        } catch (DateTimeException e) {
            throw new ResponseStatusException(HttpStatus.BAD_REQUEST, "Mois invalide (format attendu : AAAA-MM).");
        }
    }
}
