package com.benevolat.plateformebenevolat.controller;

import com.benevolat.plateformebenevolat.dto.PresenceDtos.PresenceInfo;
import com.benevolat.plateformebenevolat.dto.PresenceDtos.ReponseRequest;
import com.benevolat.plateformebenevolat.service.PresenceService;
import jakarta.validation.Valid;
import lombok.RequiredArgsConstructor;
import org.springframework.web.bind.annotation.*;

/**
 * Confirmation de présence depuis l'e-mail : public, protégé par le jeton secret de l'inscription.
 * La réponse est un POST : l'ouverture automatique du lien par une messagerie ne répond pas à la place du bénévole.
 */
@RestController
@RequestMapping("/api/presence")
@RequiredArgsConstructor
public class PresenceController {

    private final PresenceService presenceService;

    @GetMapping("/{jeton}")
    public PresenceInfo info(@PathVariable String jeton) {
        return presenceService.info(jeton);
    }

    @PostMapping("/{jeton}")
    public PresenceInfo repondre(@PathVariable String jeton, @Valid @RequestBody ReponseRequest request) {
        return presenceService.repondre(jeton, request.present());
    }
}
