"use client";

import Link from "next/link";
import { PageHero } from "@/components/PageHero";
import { Inner, PageShell, SurfaceCard } from "@/components/PageShell";
import { useLanguage } from "@/components/LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";
import { deleteAccountCopy, deleteAccountMailto } from "@/lib/i18n/deleteAccount";
import { hiFont } from "@/lib/i18n/utils";
import { site } from "@/lib/site";

export function DeleteAccountContent() {
  const { lang } = useLanguage();
  const copy = deleteAccountCopy[lang];
  const links = commonLabels[lang].legalLinks;

  return (
    <PageShell className={hiFont(lang)}>
      <PageHero eyebrow={copy.eyebrow} title={copy.title} subtitle={copy.subtitle} />
      <Inner className="space-y-6 py-12 md:py-16">
        <SurfaceCard>
          <h2 className="text-lg font-semibold text-ink">{copy.howTitle}</h2>
          <ol className="mt-4 list-decimal space-y-3 pl-5 text-sm leading-7 text-slate-700">
            {copy.howSteps.map((step) => (
              <li key={step}>{step}</li>
            ))}
          </ol>
          <a
            href={deleteAccountMailto}
            className="mt-8 inline-flex items-center justify-center rounded-full bg-brand px-6 py-3 text-sm font-semibold text-white transition hover:bg-brand-deep"
          >
            {copy.emailCta}
          </a>
          <p className="mt-3 text-xs text-slate-500">{site.email}</p>
        </SurfaceCard>

        <SurfaceCard>
          <h2 className="text-lg font-semibold text-ink">{copy.whatDeletedTitle}</h2>
          <ul className="mt-4 list-disc space-y-2 pl-5 text-sm leading-7 text-slate-700">
            {copy.whatDeleted.map((item) => (
              <li key={item}>{item}</li>
            ))}
          </ul>
        </SurfaceCard>

        <SurfaceCard>
          <h2 className="text-lg font-semibold text-ink">{copy.retainedTitle}</h2>
          <p className="mt-3 whitespace-pre-line text-sm leading-7 text-slate-700">{copy.retainedBody}</p>
        </SurfaceCard>

        <SurfaceCard>
          <h2 className="text-lg font-semibold text-ink">{copy.timelineTitle}</h2>
          <p className="mt-3 whitespace-pre-line text-sm leading-7 text-slate-700">{copy.timelineBody}</p>
        </SurfaceCard>

        <SurfaceCard>
          <h2 className="text-lg font-semibold text-ink">{copy.noteTitle}</h2>
          <p className="mt-3 whitespace-pre-line text-sm leading-7 text-slate-700">{copy.noteBody}</p>
          <div className="mt-8 flex flex-wrap gap-4 border-t border-[#E8ECF4] pt-6">
            <Link href="/privacy-policy" className="text-sm font-medium text-brand hover:underline">
              {links.privacy}
            </Link>
            <Link href="/terms" className="text-sm font-medium text-brand hover:underline">
              {links.terms}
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
