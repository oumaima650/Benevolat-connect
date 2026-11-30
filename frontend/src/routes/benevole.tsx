import { createFileRoute, Outlet, Link, Navigate, useNavigate, useMatchRoute } from '@tanstack/react-router';
import { useState } from 'react';
import {
  LayoutDashboard, Search, Sparkles, BookOpen, Award,
  ScrollText, Bell, UserCircle, Menu, LogOut, ChevronDown, Mail,
} from 'lucide-react';
import { Toaster } from '@/components/ui/sonner';
import { EmailComposer } from '@/components/dashboard/EmailComposer';
import { CelebrationBadges } from '@/components/gamification/CelebrationBadges';
import { useUnreadNotifications } from '@/hooks/use-unread-notifications';
import { useAuth, getInitial } from '@/context/AuthContext';
import { UserAvatar } from '@/components/common/UserAvatar';
import logoImage from '@/assets/logo.png';
import {
  DropdownMenu,
  DropdownMenuContent,
  DropdownMenuItem,
  DropdownMenuTrigger,
} from '@/components/ui/dropdown-menu';
import { Sheet, SheetContent } from '@/components/ui/sheet';
import { cn } from '@/lib/utils';

export const Route = createFileRoute('/benevole')({
  component: BenevoleLayout,
});

const navItems = [
  { label: 'Tableau de bord', to: '/benevole' as const, icon: LayoutDashboard, exact: true },
  { label: 'Explorer les missions', to: '/benevole/explorer' as const, icon: Search, exact: false },
  { label: 'Recommandations', to: '/benevole/recommandations' as const, icon: Sparkles, exact: false },
  { label: 'Mon parcours', to: '/benevole/parcours' as const, icon: BookOpen, exact: false },
  { label: 'Mes certificats', to: '/benevole/certificats' as const, icon: ScrollText, exact: false },
  { label: 'Badges & niveau', to: '/benevole/badges' as const, icon: Award, exact: false },
  { label: 'Notifications', to: '/benevole/notifications' as const, icon: Bell, exact: false, badge: 'notifications' },
  { label: 'Mon profil', to: '/benevole/profil' as const, icon: UserCircle, exact: false },
] as const;

function SidebarContent({ onClose, nonLues, onOpenEmail }: {
  onClose?: () => void; nonLues: number; onOpenEmail: () => void;
}) {
  const matchRoute = useMatchRoute();
  const { logout } = useAuth();
  const navigate = useNavigate();

  function handleLogout() {
    navigate({ to: '/' }).then(logout);
  }

  return (
    <div className="flex h-full flex-col bg-paper">
      {/* Logo */}
      <div className="flex h-16 items-center border-b-2 border-ink px-4">
        <Link to="/" onClick={onClose} className="flex items-center gap-2">
          <img src={logoImage} alt="CountMeIn" className="h-8 w-auto" />
        </Link>
      </div>

      {/* Nav */}
      <nav className="flex-1 overflow-y-auto py-4" aria-label="Navigation bénévole">
        <ul className="space-y-1 px-2">
          {navItems.map(({ label, to, icon: Icon, exact, ...rest }) => {
            const badge = 'badge' in rest ? nonLues : undefined;
            const isActive = exact
              ? !!matchRoute({ to, fuzzy: false })
              : !!matchRoute({ to, fuzzy: true });
            return (
              <li key={to}>
                <Link
                  to={to}
                  onClick={onClose}
                  className={cn(
                    'flex items-center gap-3 rounded-xl px-3 py-2.5 text-sm font-semibold transition-colors',
                    isActive
                      ? 'bg-mustard border-l-4 border-ink font-bold text-ink'
                      : 'text-ink/70 hover:bg-muted hover:text-ink',
                  )}
                  aria-current={isActive ? 'page' : undefined}
                >
                  <Icon className="h-4 w-4 shrink-0" aria-hidden="true" />
                  <span className="flex-1">{label}</span>
                  {badge != null && badge > 0 && (
                    <span className="flex h-5 min-w-5 items-center justify-center rounded-full border border-ink bg-pink px-1 text-[10px] font-bold text-ink">
                      {badge > 99 ? '99+' : badge}
                    </span>
                  )}
                </Link>
              </li>
            );
          })}
          <li>
            <button
              type="button"
              onClick={() => { onClose?.(); onOpenEmail(); }}
              className="flex w-full items-center gap-3 rounded-xl px-3 py-2.5 text-left text-sm font-semibold text-ink/70 transition-colors hover:bg-muted hover:text-ink"
            >
              <Mail className="h-4 w-4 shrink-0" aria-hidden="true" />
              Envoyer un email
            </button>
          </li>
        </ul>
      </nav>

      {/* Logout + Retour accueil */}
      <div className="border-t-2 border-ink p-4 space-y-2">
        <Link
          to="/"
          onClick={onClose}
          className="flex w-full items-center gap-3 rounded-xl border-2 border-ink bg-mustard px-3 py-2.5 text-sm font-semibold text-ink shadow-[3px_3px_0_var(--color-ink)] hover:bg-mustard/80"
        >
          <span aria-hidden="true">←</span>
          Retour à l'accueil
        </Link>
        <button
          onClick={handleLogout}
          className="flex w-full items-center gap-3 rounded-xl border-2 border-ink bg-paper px-3 py-2.5 text-sm font-semibold text-ink shadow-[3px_3px_0_var(--color-ink)] hover:bg-muted"
        >
          <LogOut className="h-4 w-4" aria-hidden="true" />
          Déconnexion
        </button>
      </div>
    </div>
  );
}

function BenevoleLayout() {
  const [sidebarOpen, setSidebarOpen] = useState(false);
  const [emailOpen, setEmailOpen] = useState(false);
  const { user, logout } = useAuth();
  const navigate = useNavigate();
  const userInitial = getInitial(user);
  const nonLues = useUnreadNotifications(user?.role === 'BENEVOLE');

  // Protection d'accès : redirige si non connecté ou mauvais rôle
  if (!user) return <Navigate to="/login" />;
  if (user.role === 'ASSOCIATION') return <Navigate to="/association" />;
  if (user.role === 'ADMIN') return <Navigate to="/admin" />;

  function handleLogout() {
    navigate({ to: '/' }).then(logout);
  }

  return (
    <div className="flex h-screen overflow-hidden bg-paper">
      {/* Desktop Sidebar — fixe, ne scroll pas */}
      <aside className="hidden w-64 shrink-0 border-r-2 border-ink bg-paper lg:flex lg:flex-col h-screen sticky top-0">
        <SidebarContent nonLues={nonLues} onOpenEmail={() => setEmailOpen(true)} />
      </aside>

      {/* Mobile Sidebar */}
      <Sheet open={sidebarOpen} onOpenChange={setSidebarOpen}>
        <SheetContent side="left" className="w-64 p-0 border-r-2 border-ink bg-paper">
          <SidebarContent nonLues={nonLues} onOpenEmail={() => setEmailOpen(true)} onClose={() => setSidebarOpen(false)} />
        </SheetContent>
      </Sheet>

      <EmailComposer mode="benevole" open={emailOpen} onOpenChange={setEmailOpen} />

      {/* Main */}
      <div className="flex flex-1 flex-col min-w-0 overflow-hidden">
        {/* Header */}
        <header className="sticky top-0 z-30 flex h-16 items-center justify-between border-b-2 border-ink bg-paper px-4">
          <div className="flex items-center gap-3">
            <button
              onClick={() => setSidebarOpen(true)}
              className="rounded-lg border-2 border-ink bg-paper p-1.5 shadow-[2px_2px_0_var(--color-ink)] hover:bg-muted lg:hidden"
              aria-label="Ouvrir le menu"
            >
              <Menu className="h-5 w-5" aria-hidden="true" />
            </button>
            <h2 className="font-display text-xl font-black text-ink hidden sm:block">Espace Bénévole</h2>
          </div>

          <div className="flex items-center gap-3">
            {/* Notifications bell */}
            <Link
              to="/benevole/notifications"
              className="relative rounded-lg border-2 border-ink bg-paper p-1.5 shadow-[2px_2px_0_var(--color-ink)] hover:bg-muted"
              aria-label={`Notifications (${nonLues} non lues)`}
            >
              <Bell className="h-5 w-5" aria-hidden="true" />
              {nonLues > 0 && (
                <span className="absolute -right-1.5 -top-1.5 flex h-4 min-w-4 items-center justify-center rounded-full border border-ink bg-pink px-0.5 text-[9px] font-bold text-ink">
                  {nonLues > 9 ? '9+' : nonLues}
                </span>
              )}
            </Link>

            {/* Avatar dropdown */}
            <DropdownMenu>
              <DropdownMenuTrigger asChild>
                <div className="flex items-center gap-1.5 cursor-pointer rounded-xl border-2 border-ink shadow-[2px_2px_0_var(--color-ink)] overflow-hidden hover:opacity-90">
                  <UserAvatar user={user} size="sm" />
                  <ChevronDown className="h-3.5 w-3.5 mr-2 text-ink" aria-hidden="true" />
                </div>
              </DropdownMenuTrigger>
              <DropdownMenuContent align="end" className="border-2 border-ink shadow-[3px_3px_0_var(--color-ink)]">
                <DropdownMenuItem asChild>
                  <Link to="/benevole/profil" className="cursor-pointer">
                    <UserCircle className="mr-2 h-4 w-4" />
                    Mon profil
                  </Link>
                </DropdownMenuItem>
                <DropdownMenuItem onClick={handleLogout} className="cursor-pointer text-red-600">
                  <LogOut className="mr-2 h-4 w-4" />
                  Déconnexion
                </DropdownMenuItem>
              </DropdownMenuContent>
            </DropdownMenu>
          </div>
        </header>

        {/* Page content */}
        <main className="flex-1 overflow-y-auto">
          <div className="w-full px-4 py-6 sm:px-6 sm:py-8">
            <Outlet />
          </div>
        </main>
      </div>
      <Toaster richColors position="top-right" />
      <CelebrationBadges />
    </div>
  );
}
