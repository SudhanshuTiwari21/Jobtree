"use client";

import Link from "next/link";
import { BrandMark } from "./BrandMark";
import { DownloadButton } from "./DownloadButton";
import { useLanguage } from "./LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";
import { navLabels } from "@/lib/i18n/nav";
import { hiFont } from "@/lib/i18n/utils";
import { nav, site } from "@/lib/site";

const legalPaths = [
  { href: "/terms", key: "terms" as const },
  { href: "/privacy-policy", key: "privacy" as const },
  { href: "/refund-policy", key: "refund" as const },
  { href: "/delete-account", key: "deleteAccount" as const },
];

export function SiteFooter() {
  const { lang } = useLanguage();
  const common = commonLabels[lang];
  const labels = navLabels[lang];

  const navItems = nav.map((item) => ({
    ...item,
    label:
      item.href === "/"
        ? labels.home
        : item.href === "/services"
          ? labels.services
          : item.href === "/about"
            ? labels.about
            : labels.contact,
  }));

  return (
    <footer className={`bg-brand-deep text-white ${hiFont(lang)}`}>
      <div className="mx-auto grid w-full max-w-site gap-10 px-5 py-14 sm:grid-cols-2 lg:grid-cols-12">
        <div className="lg:col-span-5">
          <BrandMark tone="light" />
          <p className="mt-4 max-w-sm text-sm leading-7 text-white/65">{common.footerTagline}</p>
          <div className="mt-6">
            <DownloadButton variant="light" />
          </div>
        </div>

        <div className="lg:col-span-2">
          <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-white/45">{common.footerCompany}</p>
          <ul className="mt-4 space-y-2.5">
            {navItems.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="text-sm text-white/70 transition hover:text-white">
                  {item.label}
                </Link>
              </li>
            ))}
          </ul>
        </div>

        <div className="lg:col-span-2">
          <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-white/45">{common.footerLegal}</p>
          <ul className="mt-4 space-y-2.5">
            {legalPaths.map((item) => (
              <li key={item.href}>
                <Link href={item.href} className="text-sm text-white/70 transition hover:text-white">
                  {common.legalNav[item.key]}
                </Link>
              </li>
            ))}
          </ul>
        </div>

        <div className="lg:col-span-3">
          <p className="text-[11px] font-semibold uppercase tracking-[0.16em] text-white/45">{common.footerContact}</p>
          <ul className="mt-4 space-y-2.5 text-sm text-white/70">
            <li>
              <a href={`mailto:${site.email}`} className="hover:text-white">
                {site.email}
              </a>
            </li>
            <li>
              <a href={`tel:${site.phoneTel}`} className="hover:text-white">
                {site.phoneDisplay}
              </a>
            </li>
            <li>
              <a href={`https://wa.me/${site.whatsappDigits}`} target="_blank" rel="noreferrer" className="hover:text-white">
                {common.whatsapp}
              </a>
            </li>
          </ul>
        </div>
      </div>

      <div className="border-t border-white/10">
        <div className="mx-auto flex w-full max-w-site flex-col gap-2 px-5 py-5 text-xs text-white/40 sm:flex-row sm:items-center sm:justify-between">
          <p>© {new Date().getFullYear()} {site.legalName}</p>
          <p>{common.footerCopyrightSuffix}</p>
        </div>
      </div>
    </footer>
  );
}
