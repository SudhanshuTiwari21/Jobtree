"use client";

import { DownloadButton } from "@/components/DownloadButton";
import { InteractiveButton } from "@/components/motion/InteractiveButton";
import { Reveal } from "@/components/motion/Reveal";
import { TiltCard } from "@/components/motion/TiltCard";
import { PageHero } from "@/components/PageHero";
import { Inner, PageShell, SurfaceCard } from "@/components/PageShell";
import { useLanguage } from "@/components/LanguageProvider";
import { servicesCopy } from "@/lib/i18n/services";
import { hiFont } from "@/lib/i18n/utils";

export function ServicesContent() {
  const { lang } = useLanguage();
  const copy = servicesCopy[lang];

  return (
    <PageShell className={hiFont(lang)}>
      <PageHero eyebrow={copy.eyebrow} title={copy.title} subtitle={copy.subtitle} />
      <Inner className="grid gap-6 py-16 lg:grid-cols-2">
        <Reveal>
          <SurfaceCard>
            <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-brand">{copy.ownersKicker}</p>
            <h2 className="mt-2 text-2xl font-bold text-ink">{copy.ownersTitle}</h2>
            <ul className="mt-6 space-y-4">
              {copy.ownerServices.map((item) => (
                <li key={item.title}>
                  <TiltCard className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-4">
                    <p className="text-sm font-semibold text-ink">{item.title}</p>
                    <p className="mt-1 text-sm leading-6 text-slate-600">{item.body}</p>
                  </TiltCard>
                </li>
              ))}
            </ul>
          </SurfaceCard>
        </Reveal>
        <Reveal delay={0.1}>
          <SurfaceCard>
            <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-brand">{copy.seekersKicker}</p>
            <h2 className="mt-2 text-2xl font-bold text-ink">{copy.seekersTitle}</h2>
            <ul className="mt-6 space-y-4">
              {copy.seekerServices.map((item) => (
                <li key={item.title}>
                  <TiltCard className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-4">
                    <p className="text-sm font-semibold text-ink">{item.title}</p>
                    <p className="mt-1 text-sm leading-6 text-slate-600">{item.body}</p>
                  </TiltCard>
                </li>
              ))}
            </ul>
          </SurfaceCard>
        </Reveal>
      </Inner>
      <Inner className="pb-20">
        <Reveal>
          <SurfaceCard className="flex flex-col items-start justify-between gap-6 md:flex-row md:items-center">
            <div>
              <h2 className="text-xl font-bold text-ink">{copy.notTitle}</h2>
              <p className="mt-2 max-w-xl text-sm leading-7 text-slate-600">{copy.notBody}</p>
            </div>
            <div className="flex flex-wrap items-center gap-3">
              <DownloadButton />
              <InteractiveButton href="/contact" variant="light">
                {copy.talkToUs}
              </InteractiveButton>
            </div>
          </SurfaceCard>
        </Reveal>
      </Inner>
    </PageShell>
  );
}
