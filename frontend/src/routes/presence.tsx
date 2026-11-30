import { createFileRoute, Link } from '@tanstack/react-router';
import { useEffect, useState } from 'react';
import { z } from 'zod';
import { CalendarDays, Check, Clock, Loader2, MapPin, X } from 'lucide-react';
import { Header } from '@/components/site/Header';
import { Footer } from '@/components/site/Footer';
import { cn } from '@/lib/utils';
import { presenceApi, type PresenceInfo } from '@/services/presenceApi';

export const Route = createFileRoute('/presence')({
  validateSearch: z.object({
    jeton: z.string().catch(''),
    reponse: z.enum(['oui', 'non']).optional().catch(undefined),
  }),
  head: () => ({ meta: [{ title: 'Ma présence — CountMeIn' }] }),
  component: PagePresence,
});

const dateHeure = (iso: string) =>
  new Date(iso).toLocaleString('fr-FR', { weekday: 'long', day: 'numeric', month: 'long', hour: '2-digit', minute: '2-digit' });

/**
 * Réponse à une demande de présence, ouverte depuis l'e-mail (sans connexion).
 * Le bouton de l'e-mail présélectionne la réponse ; un clic de validation évite
 * qu'une messagerie qui ouvre les liens réponde à la place du bénévole.
 */
function PagePresence() {
  const { jeton, reponse } = Route.useSearch();
  const [info, setInfo] = useState<PresenceInfo | null>(null);
  const [erreur, setErreur] = useState<string | null>(null);
  const [loading, setLoading] = useState(true);
  const [envoi, setEnvoi] = useState<'oui' | 'non' | null>(null);

  useEffect(() => {
    if (!jeton) { setErreur("Ce lien n'est pas valide."); setLoading(false); return; }
    setLoading(true);
    presenceApi.info(jeton)
      .then((i) => { setInfo(i); setErreur(null); })
      .catch((e: Error) => setErreur(e.message))
      .finally(() => setLoading(false));
  }, [jeton]);

  async function repondre(choix: 'oui' | 'non') {
    setEnvoi(choix);
    setErreur(null);
    try {
      setInfo(await presenceApi.repondre(jeton, choix === 'oui'));
    } catch (e) {
      setErreur(e instanceof Error ? e.message : "La réponse n'a pas pu être enregistrée.");
      // L'état a pu changer entre-temps (place attribuée, mission commencée…)
      presenceApi.info(jeton).then(setInfo).catch(() => {});
    } finally {
      setEnvoi(null);
    }
  }

  return (
    <div className="flex min-h-screen flex-col bg-paper">
      <Header />
      <main className="mx-auto w-full max-w-xl flex-1 px-4 py-12">
        <div className="rounded-2xl border-2 border-ink bg-white p-6 shadow-[6px_6px_0_var(--color-ink)] sm:p-8">
          {loading ? (
            <div className="flex justify-center py-10"><Loader2 className="h-8 w-8 animate-spin text-muted-foreground" /></div>
          ) : (
            <>
              {info && (
                <>
                  <p className="text-sm text-muted-foreground">Bonjour {info.prenom},</p>
                  <h1 className="mt-1 font-display text-2xl font-black text-ink">{titre(info)}</h1>
                  <div className="mt-5 space-y-1.5 rounded-xl border-2 border-ink bg-mustard/20 p-4 text-sm text-ink">
                    <p className="font-bold">{info.missionTitre}</p>
                    <p className="text-muted-foreground">{info.association}</p>
                    <p className="flex items-center gap-2">
                      <CalendarDays className="h-4 w-4 shrink-0" aria-hidden="true" /> {dateHeure(info.dateDebut)}
                    </p>
                    {info.adresse && (
                      <p className="flex items-center gap-2">
                        <MapPin className="h-4 w-4 shrink-0" aria-hidden="true" /> {info.adresse}
                      </p>
                    )}
                    {info.etat === 'A_REPONDRE' && info.expireLe && (
                      <p className="flex items-center gap-2 font-semibold">
                        <Clock className="h-4 w-4 shrink-0" aria-hidden="true" /> Place réservée jusqu'à {dateHeure(info.expireLe)}
                      </p>
                    )}
                  </div>
                  <p className="mt-4 text-sm text-ink">{explication(info)}</p>
                </>
              )}
              {erreur && <p role="alert" className="mt-4 text-sm font-semibold text-red-600">{erreur}</p>}
              {info?.etat === 'A_REPONDRE' && (
                <div className="mt-6 flex flex-col gap-3 sm:flex-row">
                  <BoutonReponse choix="oui" mis={reponse !== 'non'} envoi={envoi} onClick={repondre} />
                  <BoutonReponse choix="non" mis={reponse === 'non'} envoi={envoi} onClick={repondre} />
                </div>
              )}
              {info?.etat === 'CONFIRMEE' && (
                <div className="mt-6">
                  <BoutonReponse choix="non" mis={reponse === 'non'} envoi={envoi} onClick={repondre} />
                </div>
              )}
              {info && (
                <Link to="/missions/$id" params={{ id: String(info.missionId) }}
                  className="mt-6 inline-block text-sm font-bold text-ink underline underline-offset-4 hover:text-pink">
                  Voir la mission
                </Link>
              )}
            </>
          )}
        </div>
      </main>
      <Footer />
    </div>
  );
}

function titre(i: PresenceInfo): string {
  switch (i.etat) {
    case 'A_REPONDRE': return i.proposition ? "Une place s'est libérée : pouvez-vous venir ?" : 'Venez-vous à la mission ?';
    case 'CONFIRMEE': return 'Votre présence est confirmée';
    case 'DECLINEE': return 'Vous ne participez plus à cette mission';
    case 'EXPIREE': return "Cette place n'est plus disponible";
    case 'FERMEE': return "Il n'est plus possible de répondre";
  }
}

function explication(i: PresenceInfo): string {
  switch (i.etat) {
    case 'A_REPONDRE': return i.proposition
      ? 'Si vous déclinez, la place est proposée à la personne suivante et vous quittez la liste d\'attente.'
      : "Si vous ne pouvez plus venir, votre place est proposée à la liste d'attente.";
    case 'CONFIRMEE': return 'Merci ! Un imprévu ? Prévenez-nous dès que possible pour que nous cherchions un remplaçant.';
    case 'DECLINEE': return "Merci d'avoir prévenu. L'association a été informée.";
    case 'EXPIREE': return 'Elle a été proposée à une autre personne. Vous restez en liste d\'attente.';
    case 'FERMEE': return "La mission a commencé, est terminée ou a été annulée.";
  }
}

function BoutonReponse({ choix, mis, envoi, onClick }: {
  choix: 'oui' | 'non';
  /** Réponse mise en avant (celle du bouton cliqué dans l'e-mail). */
  mis: boolean;
  envoi: 'oui' | 'non' | null;
  onClick: (choix: 'oui' | 'non') => void;
}) {
  const Icone = envoi === choix ? Loader2 : choix === 'oui' ? Check : X;
  return (
    <button
      type="button"
      disabled={envoi !== null}
      onClick={() => onClick(choix)}
      className={cn(
        'press inline-flex flex-1 items-center justify-center gap-2 rounded-xl border-2 border-ink px-4 py-3 text-sm font-bold shadow-[3px_3px_0_var(--color-ink)] disabled:opacity-60',
        !mis ? 'bg-paper text-ink hover:bg-muted' : choix === 'oui' ? 'bg-emerald text-emerald-foreground' : 'bg-red-500 text-white',
      )}
    >
      <Icone className={cn('h-4 w-4', envoi === choix && 'animate-spin')} aria-hidden="true" />
      {choix === 'oui' ? 'Je serai là' : 'Je ne peux plus venir'}
    </button>
  );
}
