import { apiRequest } from "./http";

/** État de la demande (miroir du backend PresenceDtos.Etat). */
export type EtatPresence = "A_REPONDRE" | "CONFIRMEE" | "DECLINEE" | "EXPIREE" | "FERMEE";

export type PresenceInfo = {
  etat: EtatPresence;
  /** true : place proposée à un bénévole en liste d'attente ; false : rappel d'un inscrit confirmé. */
  proposition: boolean;
  prenom: string;
  missionId: number;
  missionTitre: string;
  association: string;
  dateDebut: string;
  dateFin: string;
  adresse: string | null;
  /** Date limite de réponse à la proposition. */
  expireLe: string | null;
};

const url = (jeton: string) => `/api/presence/${encodeURIComponent(jeton)}`;

/** Réponse par jeton secret (lien de l'e-mail), sans connexion. */
export const presenceApi = {
  info: (jeton: string) => apiRequest<PresenceInfo>(url(jeton)),
  repondre: (jeton: string, present: boolean) =>
    apiRequest<PresenceInfo>(url(jeton), { method: "POST", body: JSON.stringify({ present }) }),
};
