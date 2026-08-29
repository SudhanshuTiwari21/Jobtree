"use client";

import Link from "next/link";
import { Inner, PageEyebrow, PageShell, SurfaceCard } from "@/components/PageShell";
import { useLanguage } from "@/components/LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";
import { hiFont } from "@/lib/i18n/utils";

export function NotFoundContent() {
  const { lang } = useLanguage();
  const copy = commonLabels[lang];

  return (
    <PageShell className={hiFont(lang)}>
      <Inner className="py-20">
        <SurfaceCard>
          <PageEyebrow>{copy.notFoundEyebrow}</PageEyebrow>
          <h1 className="mt-5 text-3xl font-bold text-ink">{copy.notFoundTitle}</h1>
          <p className="mt-3 text-slate-600">{copy.notFoundBody}</p>
          <Link
            href="/"
            className="mt-6 inline-flex rounded-2xl bg-brand px-5 py-3 text-sm font-semibold text-white hover:bg-brand-deep"
          >
            {copy.notFoundCta}
          </Link>
        </SurfaceCard>
      </Inner>
    </PageShell>
  );
}
