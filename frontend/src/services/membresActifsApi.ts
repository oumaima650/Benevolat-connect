import { apiRequest } from "./http";
import type { GamificationResume } from "./benevoleApi";

export type MembreActif = {
  rang: number;
  benevoleId: number;
  prenom: string | null;
  nomInitiale: string | null;
  ville: string | null;
  photoUrl: string | null;
  nbMissions: number;
  heures: number;
  gamification: GamificationResume;
};

/** @param mois format AAAA-MM */
export const getMembresActifs = (mois: string) =>
  apiRequest<MembreActif[]>(`/api/membres-actifs?mois=${mois}`);
