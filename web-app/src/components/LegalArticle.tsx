"use client";

import Link from "next/link";
import type { LegalSection } from "@/lib/i18n/legal";
import { PageHero } from "./PageHero";
import { Inner, PageShell, SurfaceCard } from "./PageShell";
import { useLanguage } from "./LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";

export function LegalArticle({
  eyebrow,
  title,
  subtitle,
  sections,
}: {
  eyebrow: string;
  title: string;
  subtitle: string;
  sections: LegalSection[];
}) {
  const { lang } = useLanguage();
  const links = commonLabels[lang].legalLinks;

  return (
    <PageShell>
      <PageHero eyebrow={eyebrow} title={title} subtitle={subtitle} />
      <Inner className="py-12 md:py-16">
        <SurfaceCard>
          <div className="space-y-8 text-sm leading-7 text-slate-700">
            {sections.map((section) => (
              <section key={section.title}>
                <h2 className="text-lg font-semibold text-ink">{section.title}</h2>
                <p className="mt-2 whitespace-pre-line">{section.body}</p>
              </section>
            ))}
          </div>
          <div className="mt-10 flex flex-wrap gap-4 border-t border-[#E8ECF4] pt-6">
            <Link href="/terms" className="text-sm font-medium text-brand hover:underline">
              {links.terms}
            </Link>
            <Link href="/privacy-policy" className="text-sm font-medium text-brand hover:underline">
              {links.privacy}
            </Link>
            <Link href="/refund-policy" className="text-sm font-medium text-brand hover:underline">
              {links.refund}
            </Link>
            <Link href="/delete-account" className="text-sm font-medium text-brand hover:underline">
              {links.deleteAccount}
            </Link>
            <Link href="/contact" className="text-sm font-medium text-brand hover:underline">
              {links.contact}
            </Link>
          </div>
        </SurfaceCard>
      </Inner>
    </PageShell>
  );
}
