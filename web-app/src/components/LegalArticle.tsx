import Link from "next/link";
import type { LegalSection } from "@/lib/legal";
import { PageEyebrow, SurfaceCard } from "./PageShell";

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
    <SurfaceCard>
      <PageEyebrow>{eyebrow}</PageEyebrow>
      <h1 className="mt-5 text-3xl font-bold leading-tight text-slate-900 md:text-4xl">{title}</h1>
      <p className="mt-3 text-sm text-slate-500">{subtitle}</p>

      <div className="mt-8 space-y-7 text-sm leading-7 text-slate-700">
        {sections.map((section) => (
          <section key={section.title}>
            <h2 className="text-lg font-semibold text-slate-900">{section.title}</h2>
            <p className="mt-2 whitespace-pre-line">{section.body}</p>
          </section>
        ))}
      </div>

      <div className="mt-10 flex flex-wrap gap-4 border-t border-slate-200 pt-6">
        <Link href="/terms" className="text-sm font-medium text-[#3D3D7B] hover:underline">
          Terms
        </Link>
        <Link href="/privacy-policy" className="text-sm font-medium text-[#3D3D7B] hover:underline">
          Privacy
        </Link>
        <Link href="/refund-policy" className="text-sm font-medium text-[#3D3D7B] hover:underline">
          Refunds
        </Link>
        <Link href="/contact" className="text-sm font-medium text-[#3D3D7B] hover:underline">
          Contact
        </Link>
      </div>
    </SurfaceCard>
  );
}
