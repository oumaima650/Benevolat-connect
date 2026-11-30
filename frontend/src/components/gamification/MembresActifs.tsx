import { useEffect, useState } from 'react';
import { Link } from '@tanstack/react-router';
import { addMonths, format, isSameMonth } from 'date-fns';
import { fr } from 'date-fns/locale';
import { ChevronLeft, ChevronRight, Loader2, Trophy } from 'lucide-react';
import { Reveal } from '@/components/site/Reveal';
import { useAuth } from '@/context/AuthContext';
import { cn } from '@/lib/utils';
import { PastilleNiveau } from './BanniereBenevole';
import { getMembresActifs, type MembreActif } from '@/services/membresActifsApi';

const PODIUM = ['bg-mustard', 'bg-muted', 'bg-pink/40'];

/** Membres actifs du mois : les 3 bénévoles ayant réalisé le plus de missions certifiées. */
export function MembresActifs() {
  const [mois, setMois] = useState(() => new Date());
  const [membres, setMembres] = useState<MembreActif[]>([]);
  const [loading, setLoading] = useState(true);
  const [erreur, setErreur] = useState<string | null>(null);
  const moisCourant = isSameMonth(mois, new Date());

  useEffect(() => {
    let annule = false;
    setLoading(true);
    getMembresActifs(format(mois, 'yyyy-MM'))
      .then((m) => { if (!annule) { setMembres(m); setErreur(null); } })
      .catch((e: Error) => { if (!annule) setErreur(e.message); })
      .finally(() => { if (!annule) setLoading(false); });
    return () => { annule = true; };
  }, [mois]);

  return (
    <section className="rounded-2xl border-2 border-ink bg-paper p-5 shadow-[4px_4px_0_var(--color-ink)]">
      <div className="mb-4 flex flex-wrap items-center justify-between gap-3">
        <h2 className="flex items-center gap-2 font-display font-bold text-ink">
          <Trophy className="h-4 w-4 text-mustard" aria-hidden="true" /> Membres actifs du mois
        </h2>
        <div className="flex items-center gap-2 text-sm font-semibold text-ink">
          <BoutonMois label="Mois précédent" onClick={() => setMois((m) => addMonths(m, -1))}>
            <ChevronLeft className="h-4 w-4" />
          </BoutonMois>
          <span className="min-w-32 text-center capitalize">{format(mois, 'MMMM yyyy', { locale: fr })}</span>
          <BoutonMois label="Mois suivant" disabled={moisCourant} onClick={() => setMois((m) => addMonths(m, 1))}>
            <ChevronRight className="h-4 w-4" />
          </BoutonMois>
        </div>
      </div>

      {loading ? (
        <div className="flex justify-center py-6"><Loader2 className="h-6 w-6 animate-spin text-muted-foreground" /></div>
      ) : erreur ? (
        <p className="text-sm text-red-600">{erreur}</p>
      ) : membres.length === 0 ? (
        <p className="text-sm text-muted-foreground">
          {moisCourant ? 'Aucune mission certifiée ce mois-ci pour le moment.' : 'Aucune mission certifiée ce mois-là.'}
        </p>
      ) : (
        <ol className="space-y-2">
          {membres.map((m) => <LigneMembre key={m.benevoleId} membre={m} />)}
        </ol>
      )}
    </section>
  );
}

function BoutonMois({ label, children, ...props }: React.ComponentProps<'button'> & { label: string }) {
  return (
    <button
      type="button"
      aria-label={label}
      className="rounded-lg border-2 border-ink bg-paper p-1 shadow-[2px_2px_0_var(--color-ink)] hover:bg-muted disabled:opacity-30"
      {...props}
    >
      {children}
    </button>
  );
}

const nomMembre = (m: MembreActif) => [m.prenom, m.nomInitiale].filter(Boolean).join(' ') || 'Bénévole';

function Rang({ rang }: { rang: number }) {
  return (
    <span className={cn(
      'flex h-8 w-8 shrink-0 items-center justify-center rounded-full border-2 border-ink text-sm font-black text-ink',
      PODIUM[rang - 1] ?? 'bg-paper',
    )}>
      {rang}
    </span>
  );
}

function AvatarMembre({ membre: m, className }: { membre: MembreActif; className: string }) {
  if (m.photoUrl) {
    return <img src={m.photoUrl} alt="" className={cn('shrink-0 rounded-full border-2 border-ink object-cover', className)} />;
  }
  const initiales = ((m.prenom?.[0] ?? '') + (m.nomInitiale?.[0] ?? '')).toUpperCase() || '?';
  return (
    <span className={cn('flex shrink-0 items-center justify-center rounded-full border-2 border-ink bg-mustard/40 font-black text-ink', className)}>
      {initiales}
    </span>
  );
}

function LigneMembre({ membre: m }: { membre: MembreActif }) {
  return (
    <li>
      <Link
        to="/benevoles/$id"
        params={{ id: String(m.benevoleId) }}
        className="flex items-center gap-3 rounded-xl border-2 border-ink bg-paper p-2.5 transition-colors hover:bg-muted"
      >
        <Rang rang={m.rang} />
        <AvatarMembre membre={m} className="h-10 w-10 text-sm" />
        <span className="min-w-0 flex-1">
          <span className="flex flex-wrap items-center gap-2 text-sm font-bold text-ink">
            {nomMembre(m)}
            <PastilleNiveau theme={m.gamification.theme} niveau={m.gamification.niveau} nomNiveau={m.gamification.nomNiveau} />
          </span>
          {m.ville && <span className="block truncate text-xs text-muted-foreground">{m.ville}</span>}
        </span>
        <span className="shrink-0 text-right text-xs text-muted-foreground">
          <span className="block text-sm font-black text-ink">
            {m.nbMissions} mission{m.nbMissions > 1 ? 's' : ''}
          </span>
          {m.heures} h
        </span>
      </Link>
    </li>
  );
}

/**
 * Membres du mois sur la page d'accueil, pour les utilisateurs connectés.
 * En début de mois (aucune mission certifiée), affiche ceux du mois précédent.
 */
export function MembresDuMoisAccueil() {
  const { token } = useAuth();
  const [mois, setMois] = useState(() => new Date());
  const [membres, setMembres] = useState<MembreActif[]>([]);

  useEffect(() => {
    let annule = false;
    setMembres([]);
    if (!token) return;
    const charger = async () => {
      const courant = new Date();
      for (const m of [courant, addMonths(courant, -1)]) {
        const liste = await getMembresActifs(format(m, 'yyyy-MM'));
        if (annule) return;
        if (liste.length > 0) { setMois(m); setMembres(liste); return; }
      }
    };
    // Section facultative : masquée si elle ne peut pas être chargée (session expirée…)
    charger().catch(() => {});
    return () => { annule = true; };
  }, [token]);

  if (!token || membres.length === 0) return null;
  return (
    <section id="membres-du-mois" className="scroll-mt-20 border-b-4 border-ink bg-paper">
      <div className="mx-auto max-w-6xl px-5 py-14 lg:py-20">
        <Reveal>
          <h2 className="text-3xl sm:text-4xl">Les membres du mois</h2>
          <p className="mt-3 text-muted-foreground">
            Nos bénévoles les plus actifs en {format(mois, 'MMMM yyyy', { locale: fr })}.
          </p>
        </Reveal>
        <ol className="mt-10 grid gap-6 sm:grid-cols-3">
          {membres.map((m) => (
            <li key={m.benevoleId}>
              <Reveal delay={(m.rang - 1) * 100} className="h-full">
                <Link
                  to="/benevoles/$id"
                  params={{ id: String(m.benevoleId) }}
                  className="relative flex h-full flex-col items-center gap-2 rounded-2xl border-2 border-ink bg-paper p-6 text-center shadow-[4px_4px_0_var(--color-ink)] transition-all hover:-translate-y-1"
                >
                  <span className="absolute left-4 top-4"><Rang rang={m.rang} /></span>
                  <AvatarMembre membre={m} className="h-20 w-20 text-2xl" />
                  <span className="font-display text-lg font-bold text-ink">{nomMembre(m)}</span>
                  <PastilleNiveau theme={m.gamification.theme} niveau={m.gamification.niveau} nomNiveau={m.gamification.nomNiveau} />
                  {m.ville && <span className="text-xs text-muted-foreground">{m.ville}</span>}
                  <span className="mt-auto pt-2 text-sm text-muted-foreground">
                    <span className="font-black text-ink">{m.nbMissions} mission{m.nbMissions > 1 ? 's' : ''}</span> · {m.heures} h
                  </span>
                </Link>
              </Reveal>
            </li>
          ))}
        </ol>
      </div>
    </section>
  );
}
