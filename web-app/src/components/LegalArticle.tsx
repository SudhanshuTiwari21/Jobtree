import Link from "next/link";
import type { LegalSection } from "@/lib/legal";
import { Inner, PageEyebrow, PageShell, SurfaceCard } from "./PageShell";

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
  return (
    <PageShell>
      <section className="relative overflow-hidden bg-brand-deep text-white">
        <div className="pointer-events-none absolute inset-0 grid-fade opacity-60" />
        <Inner className="relative z-10 py-16 md:py-20">
          <PageEyebrow>{eyebrow}</PageEyebrow>
          <h1 className="mt-5 max-w-3xl text-4xl font-bold tracking-tight md:text-5xl">{title}</h1>
          <p className="mt-4 text-sm text-white/60">{subtitle}</p>
        </Inner>
      </section>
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
              Terms
            </Link>
            <Link href="/privacy-policy" className="text-sm font-medium text-brand hover:underline">
              Privacy
            </Link>
            <Link href="/refund-policy" className="text-sm font-medium text-brand hover:underline">
              Refunds
            </Link>
            <Link href="/contact" className="text-sm font-medium text-brand hover:underline">
              Contact
            </Link>
          </div>
        </SurfaceCard>
      </Inner>
    </PageShell>
  );
}
