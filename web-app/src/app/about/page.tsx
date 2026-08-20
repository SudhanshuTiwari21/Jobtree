import type { Metadata } from "next";
import { DownloadButton } from "@/components/DownloadButton";
import { InteractiveButton } from "@/components/motion/InteractiveButton";
import { Reveal } from "@/components/motion/Reveal";
import { TiltCard } from "@/components/motion/TiltCard";
import { PageHero } from "@/components/PageHero";
import { Inner, PageShell, SurfaceCard } from "@/components/PageShell";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "About",
  description: "About Jobtree Technologies Private Limited — hiring platform for salons, wellness spas, and beauty clinics.",
};

const values = [
  { title: "Balanced marketplace", body: "We support both job owners and job seekers with equal product focus and clear workflows." },
  { title: "Privacy first", body: "OTP login, in-app chat, and masked calls keep personal numbers protected until users choose otherwise." },
  { title: "Beauty hiring focused", body: "Built specifically for salons, wellness spas, and beauty clinics in India." },
];

export default function AboutPage() {
  return (
    <PageShell>
      <PageHero
        eyebrow="About"
        title="Built for beauty hiring in India"
        subtitle={`${site.legalName} helps job owners hire faster and helps job seekers find better opportunities across salons, wellness spas, and beauty clinics.`}
      />
      <Inner className="grid gap-5 py-16 md:grid-cols-3">
        {values.map((item, i) => (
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
            <h2 className="text-2xl font-bold text-ink">Company</h2>
            <dl className="mt-6 grid gap-6 sm:grid-cols-2">
              <div>
                <dt className="text-xs font-semibold uppercase tracking-wide text-slate-500">Legal name</dt>
                <dd className="mt-1 font-medium text-ink">{site.legalName}</dd>
              </div>
              <div>
                <dt className="text-xs font-semibold uppercase tracking-wide text-slate-500">Support</dt>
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
                Contact
              </InteractiveButton>
            </div>
          </SurfaceCard>
        </Reveal>
      </Inner>
    </PageShell>
  );
}
