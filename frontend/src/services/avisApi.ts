import { apiRequest } from "./http";

export type Avis = { note: number; commentaire: string | null; date: string };

/** Les deux avis d'une inscription (null si pas encore donné). */
export type AvisInscription = {
  inscriptionId: number;
  avisBenevole: Avis | null;
  avisAssociation: Avis | null;
};

const corps = (note: number, commentaire: string) => ({
  method: "PUT",
  body: JSON.stringify({ note, commentaire }),
});

export const avisApi = {
  /** Bénévole : mes avis et les retours reçus. */
  mesAvis: () => apiRequest<AvisInscription[]>("/api/benevoles/avis"),
  noterMission: (inscriptionId: number | string, note: number, commentaire: string) =>
    apiRequest<Avis>(`/api/benevoles/inscriptions/${inscriptionId}/avis`, corps(note, commentaire)),

  /** Association : avis reçus et donnés pour une mission. */
  avisMission: (missionId: number | string) =>
    apiRequest<AvisInscription[]>(`/api/associations/me/missions/${missionId}/avis`),
  noterBenevole: (inscriptionId: number, note: number, commentaire: string) =>
    apiRequest<Avis>(`/api/associations/me/inscriptions/${inscriptionId}/avis`, corps(note, commentaire)),
};
