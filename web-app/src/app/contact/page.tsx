import type { Metadata } from "next";
import { ContactForm } from "@/components/ContactForm";
import { PageEyebrow, PageShell, SurfaceCard } from "@/components/PageShell";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "Contact",
  description: "Contact Jobtree support by email, phone, or WhatsApp.",
};

export default function ContactPage() {
  return (
    <PageShell>
      <div className="grid gap-6 lg:grid-cols-5">
        <SurfaceCard className="lg:col-span-3">
          <PageEyebrow>Contact</PageEyebrow>
          <h1 className="mt-5 text-3xl font-bold text-slate-900 md:text-4xl">We are here to help</h1>
          <p className="mt-3 text-base text-slate-600">
            Product support, account help, privacy requests, and partnership notes all go to the
            same team.
          </p>
          <div className="mt-8">
            <ContactForm />
          </div>
        </SurfaceCard>

        <div className="space-y-4 lg:col-span-2">
          <SurfaceCard>
            <p className="text-sm font-semibold text-slate-900">Email</p>
            <a href={`mailto:${site.email}`} className="mt-2 block text-sm text-[#3D3D7B] hover:underline">
              {site.email}
            </a>
          </SurfaceCard>
          <SurfaceCard>
            <p className="text-sm font-semibold text-slate-900">Phone</p>
            <a href={`tel:${site.phoneTel}`} className="mt-2 block text-sm text-[#3D3D7B] hover:underline">
              {site.phoneDisplay}
            </a>
          </SurfaceCard>
          <SurfaceCard>
            <p className="text-sm font-semibold text-slate-900">WhatsApp</p>
            <a
              href={`https://wa.me/${site.whatsappDigits}`}
              target="_blank"
              rel="noreferrer"
              className="mt-2 block text-sm text-[#3D3D7B] hover:underline"
            >
              {site.whatsappDisplay}
            </a>
          </SurfaceCard>
          <SurfaceCard>
            <p className="text-sm font-semibold text-slate-900">Organization</p>
            <p className="mt-2 text-sm text-slate-600">{site.legalName}</p>
          </SurfaceCard>
        </div>
      </div>
    </PageShell>
  );
}
