import { createFileRoute, Link } from '@tanstack/react-router';
import { useEffect, useState } from 'react';
import { toast } from 'sonner';
import { FileText, CalendarDays, Building2, Sparkles, Hourglass, CheckCircle2, XCircle, Eye, MapPin, Mail, Star, UserCheck } from 'lucide-react';
import { Select, SelectContent, SelectItem, SelectTrigger, SelectValue } from '@/components/ui/select';
import { Button } from '@/components/ui/button';
import { ConfirmDialog } from '@/components/dashboard/ConfirmDialog';
import { EmptyState } from '@/components/dashboard/EmptyState';
import { formaterDate } from '@/components/dashboard/data';
import type { InscriptionBenevole } from '@/components/dashboard/data';
import { useAuth } from '@/context/AuthContext';
import { inscriptionApi, type BenevoleInscription } from '@/services/missionApi';
import { avisApi, type AvisInscription } from '@/services/avisApi';
import { AvisDialog, Etoiles } from '@/components/common/Avis';
import { EmailComposer } from '@/components/dashboard/EmailComposer';
import { ApercuMissionDialog } from '@/components/benevole/ApercuMissionDialog';
import { cn } from '@/lib/utils';

export const Route = createFileRoute('/benevole/parcours')({
  component: MonParcours,
});

/** Inscription affichée, avec la demande de présence et l'association à contacter. */
type Inscription = InscriptionBenevole
  & Pick<BenevoleInscription, 'associationId' | 'statutMission' | 'statutPresence' | 'jetonPresence' | 'propositionExpireLe'>;

function mapApiToInscription(b: BenevoleInscription): Inscription {
  const base = {
    id: String(b.idInscription),
    missionId: String(b.missionId),
    missionTitre: b.missionTitre,
    association: b.association ?? 'Association',
    domaine: b.domaine ?? '',
    dateDebut: b.dateDebut,
    dateFin: b.dateFin,
    ville: b.ville ?? '',
    statut: b.statut,
    dateInscription: b.dateInscription,
    associationId: b.associationId,
    statutMission: b.statutMission,
    statutPresence: b.statutPresence,
    jetonPresence: b.jetonPresence,
    propositionExpireLe: b.propositionExpireLe,
  };
  return b.rang != null ? { ...base, rang: b.rang } : base;
}

function MonParcours() {
  const { user, token } = useAuth();
  const [inscriptions, setInscriptions] = useState<Inscription[]>([]);
  const [loading, setLoading] = useState(true);
  const [filtreStatut, setFiltreStatut] = useState<string>('Tous');
  const [confirmId, setConfirmId] = useState<string | null>(null);
  const [apercuId, setApercuId] = useState<string | null>(null);
  const [avis, setAvis] = useState<Record<string, AvisInscription>>({});
  const [avisItem, setAvisItem] = useState<Inscription | null>(null);
  const [contact, setContact] = useState<Inscription | null>(null);

  useEffect(() => {
    if (!user || !token) { setLoading(false); return; }
    inscriptionApi
      .getMesInscriptions(token)
      .then((data) => setInscriptions(data.map(mapApiToInscription)))
      .catch(() => toast.error('Erreur lors du chargement des inscriptions.'))
      .finally(() => setLoading(false));
    avisApi.mesAvis()
      .then((liste) => setAvis(Object.fromEntries(liste.map((a) => [String(a.inscriptionId), a]))))
      .catch((e: Error) => toast.error(e.message));
  }, [user, token]);

  async function noter(note: number, commentaire: string) {
    if (!avisItem) return;
    const enregistre = await avisApi.noterMission(avisItem.id, note, commentaire);
    setAvis((prev) => ({
      ...prev,
      [avisItem.id]: {
        inscriptionId: Number(avisItem.id),
        avisAssociation: prev[avisItem.id]?.avisAssociation ?? null,
        avisBenevole: enregistre,
      },
    }));
  }

  const filteredInscriptions =
    filtreStatut === 'Tous' ? inscriptions : inscriptions.filter((i) => i.statut === filtreStatut);

  async function annulerInscription(id: string) {
    const item = inscriptions.find((i) => i.id === id);
    if (!item || !token) return;
    try {
      await inscriptionApi.annuler(token, item.missionId);
      setInscriptions((prev) =>
        prev.map((i) => {
          if (i.id !== id) return i;
          const { rang, ...rest } = i;
          return { ...rest, statut: 'ANNULEE' as const };
        }),
      );
      toast.success('Inscription annulée.');
    } catch (err: any) {
      toast.error(err?.message || "Erreur lors de l'annulation.");
    } finally {
      setConfirmId(null);
    }
  }

  const confirmItem = inscriptions.find((i) => i.id === confirmId);

  return (
    <div className="space-y-6">
      <div>
        <h1 className="font-display text-2xl font-black text-ink">Mon parcours</h1>
        <p className="mt-1 text-sm text-muted-foreground">
          Retrouvez vos inscriptions, les photos des missions et partagez les vôtres.
        </p>
      </div>

      <div className="space-y-4">
        {/* Inscriptions */}
        <div className="flex items-center gap-3 flex-wrap">
          <Select value={filtreStatut} onValueChange={setFiltreStatut}>
            <SelectTrigger className="w-52 rounded-xl border-2 border-ink">
              <SelectValue placeholder="Filtrer par statut" />
            </SelectTrigger>
            <SelectContent>
              <SelectItem value="Tous">Tous les statuts</SelectItem>
              <SelectItem value="CONFIRMEE">Confirmée</SelectItem>
              <SelectItem value="EN_LISTE_ATTENTE">En liste d'attente</SelectItem>
              <SelectItem value="ANNULEE">Annulée</SelectItem>
            </SelectContent>
          </Select>
          <span className="text-sm text-muted-foreground">
            {filteredInscriptions.length} résultat{filteredInscriptions.length > 1 ? 's' : ''}
          </span>
        </div>

        {loading ? (
          <p className="text-sm text-muted-foreground">Chargement de vos inscriptions…</p>
        ) : filteredInscriptions.length === 0 ? (
          <EmptyState
            icon={FileText}
            title="Aucune inscription"
            description="Aucune inscription ne correspond à ce filtre."
          />
        ) : (
          <div className="grid gap-4 sm:grid-cols-2">
            {filteredInscriptions.map((i) => {
              const isConfirmed = i.statut === 'CONFIRMEE';
              const isWaiting = i.statut === 'EN_LISTE_ATTENTE';
              const isCancelled = i.statut === 'ANNULEE';
              const aVenir = new Date(i.dateDebut) > new Date();
              const presenceDemandee = aVenir && !!i.jetonPresence
                && ((isConfirmed && i.statutPresence != null) || !!i.propositionExpireLe);
              const terminee = isConfirmed && ['TERMINEE', 'CLOTUREE'].includes(i.statutMission);
              const mesAvis = avis[i.id];
              return (
                <div
                  key={i.id}
                  className={cn(
                    'flex flex-col rounded-xl border-2 border-ink bg-white p-4 shadow-[3px_3px_0_var(--color-ink)] transition-transform hover:-translate-y-0.5',
                    isCancelled && 'opacity-60',
                  )}
                >
                  <div className="flex items-start justify-between gap-2">
                    <div className="min-w-0">
                      <h3 className="text-sm font-bold leading-tight text-ink truncate">{i.missionTitre}</h3>
                      {i.association && (
                        <p className="mt-1 flex items-center gap-1 text-xs text-muted-foreground truncate">
                          <Building2 className="h-3.5 w-3.5 shrink-0" /> {i.association}
                        </p>
                      )}
                    </div>
                    <span
                      className={cn(
                        'inline-flex shrink-0 items-center gap-1 rounded-full border-2 px-2 py-0.5 text-[11px] font-bold',
                        isConfirmed && 'border-emerald-600 bg-emerald-100 text-emerald-700',
                        isWaiting && 'border-amber-500 bg-amber-100 text-amber-700',
                        isCancelled && 'border-gray-400 bg-gray-100 text-gray-600',
                      )}
                    >
                      {isConfirmed && <CheckCircle2 className="h-3 w-3" />}
                      {isWaiting && <Hourglass className="h-3 w-3" />}
                      {isCancelled && <XCircle className="h-3 w-3" />}
                      {isConfirmed ? 'Confirmée' : isWaiting ? "Liste d'attente" : 'Annulée'}
                    </span>
                  </div>

                  {isWaiting && i.rang != null && (
                    <div className="mt-3 flex items-center gap-1.5 rounded-lg border-2 border-amber-400 bg-amber-50 px-3 py-1.5 text-xs font-bold text-amber-800">
                      <Hourglass className="h-3.5 w-3.5" />
                      Vous êtes n°{i.rang} dans la liste d'attente
                    </div>
                  )}

                  <div className="mt-3 space-y-1 text-xs text-muted-foreground">
                    {i.domaine && (
                      <p className="flex items-center gap-1.5">
                        <Sparkles className="h-3.5 w-3.5 shrink-0" /> {i.domaine}
                      </p>
                    )}
                    <p className="flex items-center gap-1.5">
                      <CalendarDays className="h-3.5 w-3.5 shrink-0" />
                      {formaterDate(i.dateDebut)}
                      {i.dateFin && i.dateFin !== i.dateDebut && <> → {formaterDate(i.dateFin)}</>}
                    </p>
                    {i.ville && (
                      <p className="flex items-center gap-1.5">
                        <MapPin className="h-3.5 w-3.5 shrink-0" /> {i.ville}
                      </p>
                    )}
                  </div>

                  {presenceDemandee && (
                    <Link
                      to="/presence"
                      search={{ jeton: i.jetonPresence! }}
                      className={cn(
                        'mt-3 flex items-center gap-1.5 rounded-lg border-2 border-ink px-3 py-1.5 text-xs font-bold text-ink hover:opacity-90',
                        i.statutPresence === 'CONFIRMEE' ? 'bg-emerald-100' : 'bg-mustard',
                      )}
                    >
                      <UserCheck className="h-3.5 w-3.5 shrink-0" />
                      {i.propositionExpireLe ? "Une place s'est libérée : répondre"
                        : i.statutPresence === 'CONFIRMEE' ? 'Présence confirmée' : 'Confirmer ma présence'}
                    </Link>
                  )}

                  {(mesAvis?.avisBenevole || mesAvis?.avisAssociation) && (
                    <div className="mt-3 space-y-2 rounded-lg border-2 border-ink/20 bg-muted/40 px-3 py-2 text-xs text-ink">
                      {mesAvis.avisBenevole && (
                        <p className="flex items-center gap-2">Mon avis <Etoiles note={mesAvis.avisBenevole.note} className="h-3.5 w-3.5" /></p>
                      )}
                      {mesAvis.avisAssociation && (
                        <div>
                          <p className="flex items-center gap-2">
                            Retour de l'association <Etoiles note={mesAvis.avisAssociation.note} className="h-3.5 w-3.5" />
                          </p>
                          {mesAvis.avisAssociation.commentaire && (
                            <p className="mt-1 whitespace-pre-line text-muted-foreground">{mesAvis.avisAssociation.commentaire}</p>
                          )}
                        </div>
                      )}
                    </div>
                  )}

                  <div className="mt-3 flex flex-wrap gap-2">
                    {terminee && (
                      <button
                        type="button"
                        onClick={() => setAvisItem(i)}
                        className="press inline-flex items-center gap-1.5 rounded-lg border-2 border-ink bg-mustard px-3 py-1.5 text-xs font-bold text-ink shadow-[2px_2px_0_var(--color-ink)]"
                      >
                        <Star className="h-3.5 w-3.5" /> {mesAvis?.avisBenevole ? 'Modifier mon avis' : 'Noter la mission'}
                      </button>
                    )}
                    {!isCancelled && i.associationId != null && (
                      <button
                        type="button"
                        onClick={() => setContact(i)}
                        className="press inline-flex items-center gap-1.5 rounded-lg border-2 border-ink bg-paper px-3 py-1.5 text-xs font-bold text-ink shadow-[2px_2px_0_var(--color-ink)] hover:bg-mustard/20"
                      >
                        <Mail className="h-3.5 w-3.5" /> Contacter l'association
                      </button>
                    )}
                    <button
                      type="button"
                      onClick={() => setApercuId(i.id)}
                      className="press inline-flex flex-1 items-center justify-center gap-1.5 rounded-lg border-2 border-ink bg-paper px-3 py-1.5 text-xs font-bold text-ink shadow-[2px_2px_0_var(--color-ink)] hover:bg-mustard/20"
                    >
                      <Eye className="h-3.5 w-3.5" /> Voir la mission
                    </button>
                    {!isCancelled && aVenir && (
                      <Button
                        variant="outline"
                        size="sm"
                        onClick={() => setConfirmId(i.id)}
                        className="shrink-0 rounded-lg border-2 border-ink text-red-600 shadow-[2px_2px_0_var(--color-ink)] hover:bg-red-50"
                      >
                        Annuler
                      </Button>
                    )}
                  </div>
                </div>
              );
            })}
          </div>
        )}
      </div>

      <ApercuMissionDialog inscriptionId={apercuId} onClose={() => setApercuId(null)} />

      <AvisDialog
        open={!!avisItem}
        onClose={() => setAvisItem(null)}
        titre="Noter la mission"
        description={avisItem?.missionTitre ?? ''}
        avis={(avisItem && avis[avisItem.id]?.avisBenevole) || null}
        onEnvoyer={noter}
      />

      <EmailComposer
        mode="benevole"
        open={!!contact}
        onOpenChange={(v) => !v && setContact(null)}
        destinataireInitial={contact?.associationId ?? null}
        sujetInitial={contact ? `Mission « ${contact.missionTitre} »` : ''}
      />

      {/* Confirm dialog */}
      <ConfirmDialog
        open={!!confirmId}
        onOpenChange={(v) => !v && setConfirmId(null)}
        title="Annuler l'inscription"
        description={`Êtes-vous sûr(e) de vouloir annuler votre inscription à "${confirmItem?.missionTitre ?? ''}" ? Cette action est irréversible.`}
        confirmLabel="Annuler l'inscription"
        variant="destructive"
        onConfirm={() => {
          if (confirmId) annulerInscription(confirmId);
        }}
      />
    </div>
  );
}
