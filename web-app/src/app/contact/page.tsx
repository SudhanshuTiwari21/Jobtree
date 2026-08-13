import type { Metadata } from "next";
import { ContactForm } from "@/components/ContactForm";
import { DownloadButton } from "@/components/DownloadButton";
import { PageHero } from "@/components/PageHero";
import { Inner, PageShell, SurfaceCard } from "@/components/PageShell";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Contact",
  description: "Contact Jobtree support by email, phone, or WhatsApp.",
};

export default function ContactPage() {
  return (
    <PageShell>
      <PageHero
        eyebrow="Contact"
        title="We are here to help"
        subtitle="Product support, account help, privacy requests, early-access notes, and partnership enquiries all go to the same team."
      />
      <Inner className="grid gap-6 py-16 lg:grid-cols-5">
        <SurfaceCard className="lg:col-span-3">
          <h2 className="text-xl font-bold text-ink">Send a message</h2>
          <p className="mt-2 text-sm text-slate-600">Opens your email app addressed to Jobtree support.</p>
          <div className="mt-8">
            <ContactForm />
          </div>
        </SurfaceCard>
        <div className="space-y-4 lg:col-span-2">
          {[
            { label: "Email", href: `mailto:${site.email}`, value: site.email },
            { label: "Phone", href: `tel:${site.phoneTel}`, value: site.phoneDisplay },
            { label: "WhatsApp", href: `https://wa.me/${site.whatsappDigits}`, value: site.whatsappDisplay },
          ].map((item) => (
            <SurfaceCard key={item.label}>
              <p className="text-xs font-bold uppercase tracking-wide text-slate-500">{item.label}</p>
              <a href={item.href} className="mt-2 block text-sm font-semibold text-brand hover:underline">
                {item.value}
              </a>
            </SurfaceCard>
          ))}
          <SurfaceCard>
            <p className="text-xs font-bold uppercase tracking-wide text-slate-500">Organization</p>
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
