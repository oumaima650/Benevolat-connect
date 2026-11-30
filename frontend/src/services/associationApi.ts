import type { GamificationResume } from './benevoleApi';
import type { StatutPresence } from './missionApi';
const API_BASE =
  (import.meta.env["VITE_API_URL"] as string | undefined) ?? "http://localhost:8080";

function getToken(): string | null {
  return localStorage.getItem("countmein_token");
}

function authHeaders(): HeadersInit {
  const token = getToken();
  return {
    "Content-Type": "application/json",
    ...(token ? { Authorization: `Bearer ${token}` } : {}),
  };
}

async function request<T>(path: string, options: RequestInit = {}): Promise<T> {
  let res: Response;
  try {
    res = await fetch(`${API_BASE}${path}`, {
      ...options,
      headers: { ...authHeaders(), ...(options.headers ?? {}) },
      credentials: "include",
    });
  } catch {
    throw new Error("Impossible de joindre le serveur backend.");
  }
  if (!res.ok) {
    const data = await res.json().catch(() => ({}));
    throw new Error((data as any).message ?? `Erreur ${res.status}`);
  }
  return res.json();
}

/* ── Types ── */

export type AssociationProfile = {
  id: number;
  email: string;
  nomAssociation: string;
  description: string;
  ville: string;
  adresse?: string;
  contact: string;
  logoUrl?: string;
  statutValidation: "EN_ATTENTE" | "VALIDE" | "REFUSE";
  motifRefus?: string | null;
  statutCompte?: "ACTIF" | "DESACTIVE" | "SUSPENDUE";
  latitude?: number;
  longitude?: number;
  domaineIds: number[];
  domaineNoms: string[];
};

export type MissionDashboard = {
  id: number;
  titre: string;
  description?: string;
  adresse?: string;
  ville?: string;
  latitude?: number;
  longitude?: number;
  dateDebut: string;
  dateFin: string;
  nbPlaces: number;            // capacité totale (confirmés + restantes)
  nbPlacesTotal?: number;
  nbInscritsConfirmes: number;
  nbListeAttente: number;      // nombre de bénévoles en liste d'attente
  nbPlacesListeAttente?: number; // capacité totale de la liste d'attente
  nbPlacesRestantes: number;   // places principales encore libres
  nbRenfortDemande?: number;
  statut: string;
  domaineId?: number;
  domaineNom?: string;
  competenceIds: number[];
  competenceNoms: string[];
  associationId?: number;
  associationNom?: string;
  associationLogoUrl?: string;
};

export type MissionFormData = {
  titre: string;
  description?: string | null;
  domaineId: number;
  adresse?: string | null;
  ville?: string | null;
  latitude?: number | null;
  longitude?: number | null;
  dateDebut: string;
  dateFin?: string | null;
  nbPlaces: number;
  nbPlacesListeAttente?: number | null; // capacité de la liste d'attente (0 = aucune)
  competenceIds?: number[] | null;
  statut?: string | null;
};

/* ── API calls ── */

export const getMyProfile = () =>
  request<AssociationProfile>("/api/associations/me");

export const updateMyProfile = (data: Partial<AssociationProfile> & { domaineIds?: number[] }) =>
  request<AssociationProfile>("/api/associations/me", {
    method: "PUT",
    body: JSON.stringify(data),
  });

export const changePassword = (currentPassword: string, newPassword: string) =>
  request<{ success: boolean; message: string }>("/api/associations/me/password", {
    method: "PATCH",
    body: JSON.stringify({ currentPassword, newPassword }),
  });

export const toggleAccountStatut = () =>
  request<{ success: boolean; statut: string; message: string }>("/api/associations/me/statut", {
    method: "PATCH",
  });

export const getMyMissions = () =>
  request<MissionDashboard[]>("/api/associations/me/missions");

export const createMission = (data: MissionFormData) =>
  request<MissionDashboard>("/api/associations/me/missions", {
    method: "POST",
    body: JSON.stringify(data),
  });

export type FrequenceMission = "HEBDOMADAIRE" | "BIMENSUELLE" | "MENSUELLE";

/** Crée toutes les dates d'une mission récurrente (soit nbOccurrences, soit jusquAu au format AAAA-MM-JJ). */
export const createMissionsRecurrentes = (data: {
  mission: MissionFormData;
  frequence: FrequenceMission;
  nbOccurrences?: number;
  jusquAu?: string;
}) =>
  request<MissionDashboard[]>("/api/associations/me/missions/recurrentes", {
    method: "POST",
    body: JSON.stringify(data),
  });

export const updateMission = (id: number, data: MissionFormData) =>
  request<MissionDashboard>(`/api/associations/me/missions/${id}`, {
    method: "PUT",
    body: JSON.stringify(data),
  });

export const changeMissionStatut = (id: number, statut: string) =>
  request<MissionDashboard>(`/api/associations/me/missions/${id}/statut`, {
    method: "PATCH",
    body: JSON.stringify({ statut }),
  });

/* ── Inscrits ── */

export type InscritDashboard = {
  inscriptionId: number;
  benevoleId: number;
  nom: string;
  prenom: string;
  email: string;
  ville?: string;
  telephone?: string;
  photoUrl?: string;
  competences: string[];
  statut: "CONFIRMEE" | "EN_LISTE_ATTENTE" | "ANNULEE";
  rang?: number;
  dateInscription: string;
  certificatDelivre: boolean;
  /** Réponse à la demande de présence (null = aucune demande). */
  statutPresence?: StatutPresence | null;
  /** Place proposée à ce bénévole en liste d'attente : date limite de réponse. */
  propositionExpireLe?: string | null;
  /** Niveau et bannière du bénévole (gamification). */
  gamification?: GamificationResume | null;
};

export const getInscrits = (missionId: number) =>
  request<InscritDashboard[]>(`/api/associations/me/missions/${missionId}/inscrits`);

/* ── Renfort ── */

export const demanderRenfort = (missionId: number, nbBenevoles: number) =>
  request<MissionDashboard>(`/api/associations/me/missions/${missionId}/renfort`, {
    method: "POST",
    body: JSON.stringify({ nbBenevoles }),
  });

/* ── Photos d'événement ── */

export type ImageEvenementDashboard = {
  id: number;
  url: string;
  titre?: string;
  description?: string;
  datePublication: string;
};

export const getMissionImages = (missionId: number) =>
  request<ImageEvenementDashboard[]>(`/api/associations/me/missions/${missionId}/images`);

export const addMissionImage = (missionId: number, data: { url: string; titre?: string; description?: string }) =>
  request<ImageEvenementDashboard>(`/api/associations/me/missions/${missionId}/images`, {
    method: "POST",
    body: JSON.stringify(data),
  });

/* ── Certificats ── */

export type CertificatResult = {
  certificatId: number;
  inscriptionId: number;
  benevoleId: number;
  benevoleNom: string;
  benevolePrenom: string;
  codeVerification: string;
  urlPdf?: string;
  dateDelivrance: string;
};

export const delivrerCertificats = (missionId: number, inscriptionIds: number[]) =>
  request<CertificatResult[]>(`/api/associations/me/missions/${missionId}/certificats`, {
    method: "POST",
    body: JSON.stringify({ inscriptionIds }),
  });

export const getCertificats = (missionId: number) =>
  request<CertificatResult[]>(`/api/associations/me/missions/${missionId}/certificats`);

export const getPdfUrl = (certificatId: number) =>
  `${API_BASE}/api/associations/me/certificats/${certificatId}/pdf`;

/** PDF généré à la volée par le backend (indépendant de Cloudinary) → URL blob locale pour aperçu. */
export async function getCertificatApercuUrl(certificatId: number): Promise<string> {
  const token = getToken();
  const res = await fetch(`${API_BASE}/api/associations/me/certificats/${certificatId}/apercu`, {
    headers: token ? { Authorization: `Bearer ${token}` } : {},
  }).catch(() => { throw new Error("Impossible de joindre le serveur backend."); });
  if (!res.ok) throw new Error(`Aperçu indisponible (erreur ${res.status})`);
  return URL.createObjectURL(await res.blob());
}

/* ── Envoi d'emails aux bénévoles inscrits ── */

export type DestinataireEmail = { id: number; nom: string | null; email: string };
export type EnvoiResultatEmail = { envoyes: number; echecs: number; erreurs: string[] };
export type RedactionEmail = { sujet: string | null; contenu: string | null; fallback: boolean };

export const getDestinatairesEmail = () =>
  request<DestinataireEmail[]>("/api/associations/me/emails/destinataires");

export const redigerEmail = (consigne: string) =>
  request<RedactionEmail>("/api/associations/me/emails/rediger", {
    method: "POST",
    body: JSON.stringify({ consigne }),
  });

export const envoyerEmails = (destinataireIds: number[], sujet: string, message: string) =>
  request<EnvoiResultatEmail>("/api/associations/me/emails/envoyer", {
    method: "POST",
    body: JSON.stringify({ destinataireIds, sujet, message }),
  });

/* ── Compatibilité avec l'ancien associationApi ── */

export type AssociationBackend = {
  id: number;
  nom: string;
  description?: string;
  domaine?: string;
  ville?: string;
  email?: string;
  contact?: string;
  photoProfil?: string;
  latitude?: number;
  longitude?: number;
};

async function getFeaturedAssociations(): Promise<AssociationBackend[]> {
  try {
    const res = await fetch(`${API_BASE}/api/associations`);
    if (!res.ok) return [];
    return res.json();
  } catch {
    return [];
  }
}

export type PhotoEvenement = {
  id: number;
  url: string;
  titre: string | null;
  description: string | null;
  datePublication: string;
};

export type MissionPublique = {
  id: number;
  titre: string;
  description: string | null;
  domaine: string | null;
  statut: string;
  dateDebut: string;
  dateFin: string;
  adresse: string | null;
  placesRestantes: number;
  photos: PhotoEvenement[];
};

/** Profil public d'une association validée (GET /api/associations/{id}/profil). */
export type AssociationPublique = {
  id: number;
  nom: string;
  description: string | null;
  ville: string | null;
  contact: string | null;
  email: string | null;
  photoProfil: string | null;
  domaines: string[];
  latitude: number | null;
  longitude: number | null;
  /** Note moyenne donnée par les bénévoles (null sans avis). */
  noteMoyenne: number | null;
  nbAvis: number;
  missions: MissionPublique[];
};

async function getProfilPublic(id: number | string): Promise<AssociationPublique> {
  const res = await fetch(`${API_BASE}/api/associations/${id}/profil`)
    .catch(() => { throw new Error("Impossible de joindre le serveur backend."); });
  if (res.status === 404) throw new Error("Cette association n'existe pas ou n'est plus visible.");
  if (!res.ok) throw new Error(`Erreur ${res.status}`);
  return res.json();
}

const associationApi = { getFeaturedAssociations, getProfilPublic };
export default associationApi;
