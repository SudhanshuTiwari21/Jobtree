"use client";

import { DownloadButton } from "@/components/DownloadButton";
import { InteractiveButton } from "@/components/motion/InteractiveButton";
import { Reveal } from "@/components/motion/Reveal";
import { TiltCard } from "@/components/motion/TiltCard";
import { PageHero } from "@/components/PageHero";
import { Inner, PageShell, SurfaceCard } from "@/components/PageShell";
import { useLanguage } from "@/components/LanguageProvider";
import { aboutCopy } from "@/lib/i18n/about";
import { hiFont } from "@/lib/i18n/utils";
import { site } from "@/lib/site";

export function AboutContent() {
  const { lang } = useLanguage();
  const copy = aboutCopy[lang];

  return (
    <PageShell className={hiFont(lang)}>
      <PageHero eyebrow={copy.eyebrow} title={copy.title} subtitle={copy.subtitle} />
      <Inner className="grid gap-5 py-16 md:grid-cols-3">
        {copy.values.map((item, i) => (
          <Reveal key={item.title} delay={i * 0.08}>
            <TiltCard className="rounded-[1.75rem] border border-[#E8ECF4] bg-white p-7 shadow-lift">
              <h2 className="text-lg font-bold text-ink">{item.title}</h2>
              <p className="mt-2 text-sm leading-7 text-slate-600">{item.body}</p>
            </TiltCard>
          </Reveal>
        ))}
      </Inner>
      <Inner className="pb-20">
        <Reveal>
          <SurfaceCard>
            <h2 className="text-2xl font-bold text-ink">{copy.companyTitle}</h2>
            <dl className="mt-6 grid gap-6 sm:grid-cols-2">
              <div>
                <dt className="text-xs font-semibold uppercase tracking-wide text-slate-500">{copy.legalNameLabel}</dt>
                <dd className="mt-1 font-medium text-ink">{site.legalName}</dd>
              </div>
              <div>
                <dt className="text-xs font-semibold uppercase tracking-wide text-slate-500">{copy.supportLabel}</dt>
                <dd className="mt-1">
                  <a href={`mailto:${site.email}`} className="font-medium text-brand hover:underline">
                    {site.email}
                  </a>
                </dd>
              </div>
            </dl>
            <div className="mt-8 flex flex-wrap items-center gap-3">
              <DownloadButton />
              <InteractiveButton href="/contact" variant="light">
                {copy.contact}
              </InteractiveButton>
            </div>
          </SurfaceCard>
        </Reveal>
      </Inner>
    </PageShell>
  );
}
