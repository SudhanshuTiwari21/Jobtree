"use client";

import { ContactForm } from "@/components/ContactForm";
import { DownloadButton } from "@/components/DownloadButton";
import { PageHero } from "@/components/PageHero";
import { Inner, PageShell, SurfaceCard } from "@/components/PageShell";
import { useLanguage } from "@/components/LanguageProvider";
import { contactCopy } from "@/lib/i18n/contact";
import { hiFont } from "@/lib/i18n/utils";
import { site } from "@/lib/site";

export function ContactContent() {
  const { lang } = useLanguage();
  const copy = contactCopy[lang];

  return (
    <PageShell className={hiFont(lang)}>
      <PageHero eyebrow={copy.eyebrow} title={copy.title} subtitle={copy.subtitle} />
      <Inner className="grid gap-6 py-16 lg:grid-cols-5">
        <SurfaceCard className="lg:col-span-3">
          <h2 className="text-xl font-bold text-ink">{copy.sendTitle}</h2>
          <p className="mt-2 text-sm text-slate-600">{copy.sendBody}</p>
          <div className="mt-8">
            <ContactForm />
          </div>
        </SurfaceCard>
        <div className="space-y-4 lg:col-span-2">
          {[
            { label: copy.emailLabel, href: `mailto:${site.email}`, value: site.email },
            { label: copy.phoneLabel, href: `tel:${site.phoneTel}`, value: site.phoneDisplay },
            { label: copy.whatsappLabel, href: `https://wa.me/${site.whatsappDigits}`, value: site.whatsappDisplay },
          ].map((item) => (
            <SurfaceCard key={item.label}>
              <p className="text-xs font-bold uppercase tracking-wide text-slate-500">{item.label}</p>
              <a href={item.href} className="mt-2 block text-sm font-semibold text-brand hover:underline">
                {item.value}
              </a>
            </SurfaceCard>
          ))}
          <SurfaceCard>
            <p className="text-xs font-bold uppercase tracking-wide text-slate-500">{copy.orgLabel}</p>
            <p className="mt-2 text-sm font-medium text-ink">{site.legalName}</p>
            <div className="mt-5">
              <DownloadButton />
            </div>
          </SurfaceCard>
        </div>
      </Inner>
    </PageShell>
  );
}
