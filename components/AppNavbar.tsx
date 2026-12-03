"use client";

import { Fragment, type ReactNode } from "react";
import { Menu } from "lucide-react";
import HeaderAccount from "@/components/HeaderAccount";
import LanguageToggle from "@/components/i18n/LanguageToggle";
import { useLanguage } from "@/components/i18n/LanguageProvider";
import { useSidebar } from "@/components/SidebarContext";

// Same navbar as the class's combined app (branch Gabungan-D1-D4,
// components/AppNavbar.tsx, Andima CRM week9 style): blue menu button,
// "ANDIMA HRMS", breadcrumb, then on the right, split by thin lines, the EN/ID
// switch, the bell and the account. The combined app has one bell for every
// module; this app only has the D3 ticket bell, which the page passes in.
// Height stays 58px: D3 pages (e.g. face attendance) size themselves from it.
export default function AppNavbar({ breadcrumbs, bell }: { breadcrumbs: ReactNode[]; bell: ReactNode }) {
  const { t } = useLanguage();
  const { toggleSidebar } = useSidebar();
  const actions = [<LanguageToggle key="lang" />, bell];
  const current = breadcrumbs[breadcrumbs.length - 1];

  return (
    <header className="sticky top-0 z-30 flex h-[58px] shrink-0 items-center justify-between gap-2 border-b border-slate-200 bg-white px-3 py-2 shadow-2xs sm:gap-3 sm:px-6">
      <div className="flex min-w-0 flex-1 items-center gap-2 sm:gap-3">
        <button
          type="button"
          onClick={toggleSidebar}
          aria-label={t("toggleNavigation")}
          className="flex size-[36px] shrink-0 cursor-pointer items-center justify-center rounded-[8px] bg-[#1565d8] text-white shadow-xs transition-colors hover:bg-[#0f52b8] focus-visible:outline-none focus-visible:ring-2 focus-visible:ring-[#1565d8]/40"
        >
          <Menu className="h-[18px] w-[18px] text-white" strokeWidth={2.2} aria-hidden="true" />
        </button>

        <span className="hidden whitespace-nowrap text-[15px] font-bold tracking-tight text-slate-900 md:inline">ANDIMA HRMS</span>
        <span className="mx-1 hidden select-none text-sm font-light text-slate-300 md:inline" aria-hidden="true">|</span>

        {/* Phone: only the current page. */}
        <span className="truncate text-[13px] font-semibold text-[#1565d8] sm:hidden">{current}</span>

        {/* Tablet and desktop: the full breadcrumb. */}
        <nav aria-label="Breadcrumb" className="hidden min-w-0 flex-wrap items-center text-[13px] font-medium leading-none sm:flex">
          {breadcrumbs.map((label, index) => {
            const isLast = index === breadcrumbs.length - 1;
            return (
              <span key={index} className="flex items-center">
                {index > 0 && <span className="mx-1.5 select-none text-xs text-slate-400">/</span>}
                <span className={`max-w-[160px] truncate md:max-w-none ${isLast ? "font-semibold text-[#1565d8]" : "text-slate-600"}`}>{label}</span>
              </span>
            );
          })}
        </nav>
      </div>

      <div className="flex shrink-0 items-center gap-2 sm:gap-3.5">
        {actions.map((action, index) => (
          <Fragment key={index}>
            {index > 0 && <div className="hidden h-5 w-px bg-slate-200 sm:block" aria-hidden="true" />}
            <div className="relative flex h-full items-center">{action}</div>
          </Fragment>
        ))}
        <div className="hidden h-5 w-px bg-slate-200 sm:block" aria-hidden="true" />
        <HeaderAccount />
      </div>
    </header>
  );
}
