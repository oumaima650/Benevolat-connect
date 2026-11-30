import { useEffect, useState } from 'react';
import { Loader2, Star } from 'lucide-react';
import { toast } from 'sonner';
import {
  Dialog, DialogContent, DialogDescription, DialogHeader, DialogTitle,
} from '@/components/ui/dialog';
import { Button } from '@/components/ui/button';
import { Textarea } from '@/components/ui/textarea';
import { cn } from '@/lib/utils';
import type { Avis } from '@/services/avisApi';

const NOTES = [1, 2, 3, 4, 5];

/** Note en lecture seule. */
export function Etoiles({ note, className = 'h-4 w-4' }: { note: number; className?: string }) {
  return (
    <span className="inline-flex items-center gap-0.5" role="img" aria-label={`${note} sur 5`}>
      {NOTES.map((n) => (
        <Star key={n} className={cn(className, n <= Math.round(note) ? 'fill-mustard text-ink' : 'text-ink/30')} />
      ))}
    </span>
  );
}

/** Saisie ou modification d'un avis (note de 1 à 5 et commentaire facultatif). */
export function AvisDialog({ open, onClose, titre, description, avis, onEnvoyer }: {
  open: boolean;
  onClose: () => void;
  titre: string;
  description: string;
  /** Avis existant à modifier. */
  avis: Avis | null;
  onEnvoyer: (note: number, commentaire: string) => Promise<void>;
}) {
  const [note, setNote] = useState(0);
  const [commentaire, setCommentaire] = useState('');
  const [envoi, setEnvoi] = useState(false);

  useEffect(() => {
    if (!open) return;
    setNote(avis?.note ?? 0);
    setCommentaire(avis?.commentaire ?? '');
    // eslint-disable-next-line react-hooks/exhaustive-deps
  }, [open]);

  async function envoyer() {
    setEnvoi(true);
    try {
      await onEnvoyer(note, commentaire.trim());
      toast.success(avis ? 'Avis modifié.' : 'Merci pour votre avis !');
      onClose();
    } catch (e) {
      toast.error(e instanceof Error ? e.message : "L'avis n'a pas pu être enregistré.");
    } finally {
      setEnvoi(false);
    }
  }

  return (
    <Dialog open={open} onOpenChange={(v) => !v && onClose()}>
      <DialogContent className="rounded-2xl border-2 border-ink bg-paper shadow-[6px_6px_0_var(--color-ink)] sm:max-w-md">
        <DialogHeader>
          <DialogTitle className="font-display font-black text-ink">{titre}</DialogTitle>
          <DialogDescription>{description}</DialogDescription>
        </DialogHeader>
        <div className="flex justify-center gap-1" role="radiogroup" aria-label="Note">
          {NOTES.map((n) => (
            <button
              key={n}
              type="button"
              role="radio"
              aria-checked={note === n}
              aria-label={`${n} sur 5`}
              onClick={() => setNote(n)}
              className="rounded-lg p-1 transition-transform hover:scale-110"
            >
              <Star className={cn('h-9 w-9', n <= note ? 'fill-mustard text-ink' : 'text-ink/30')} />
            </button>
          ))}
        </div>
        <Textarea
          value={commentaire}
          onChange={(e) => setCommentaire(e.target.value)}
          maxLength={1000}
          placeholder="Votre commentaire (facultatif)"
          aria-label="Commentaire"
          className="min-h-24 resize-none rounded-xl border-2 border-ink"
        />
        <Button
          onClick={envoyer}
          disabled={envoi || note === 0}
          className="rounded-xl border-2 border-ink bg-emerald font-bold text-emerald-foreground shadow-[3px_3px_0_var(--color-ink)] hover:opacity-90"
        >
          {envoi && <Loader2 className="mr-2 h-4 w-4 animate-spin" />}
          {avis ? "Modifier l'avis" : "Envoyer l'avis"}
        </Button>
      </DialogContent>
    </Dialog>
  );
}
