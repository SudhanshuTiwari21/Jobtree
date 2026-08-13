import type { Metadata } from "next";
import Link from "next/link";
import { PageEyebrow, PageShell, SurfaceCard } from "@/components/PageShell";
import { site } from "@/lib/site";

export const metadata: Metadata = {
  title: "About",
  description: "About Jobtree Technologies Private Limited — salon hiring platform for India.",
};

export default function AboutPage() {
  return (
    <PageShell>
      <SurfaceCard>
        <PageEyebrow>About</PageEyebrow>
        <h1 className="mt-5 max-w-2xl text-3xl font-bold leading-tight text-slate-900 md:text-4xl">
          Built for salon hiring in India
        </h1>
        <p className="mt-4 max-w-2xl text-base leading-7 text-slate-600">
          Jobtree is owned and operated by {site.legalName}. We help salon owners find stylists,
          therapists, and salon staff, and help beauty professionals find work — without exposing
          personal phone numbers on day one.
        </p>
      </SurfaceCard>

      <div className="mt-8 grid gap-4 md:grid-cols-3">
        {[
          { title: "Intermediary", body: "We connect both sides. Hiring decisions stay with the salon and the professional." },
          { title: "Privacy first", body: "OTP accounts, in-app chat, and masked calls so numbers are shared only when needed." },
          { title: "India focused", body: "City-based jobs, Indian phone login, and support in the languages our users work in." },
        ].map((item) => (
          <div key={item.title} className="rounded-3xl border border-slate-200 bg-white/90 p-6 shadow-xl">
            <p className="font-semibold text-slate-900">{item.title}</p>
            <p className="mt-2 text-sm text-slate-600">{item.body}</p>
          </div>
        ))}
      </div>

      <SurfaceCard className="mt-8">
        <h2 className="text-xl font-bold text-slate-900">Company</h2>
        <dl className="mt-5 space-y-3 text-sm">
          <div>
            <dt className="text-slate-500">Legal name</dt>
            <dd className="font-medium text-slate-900">{site.legalName}</dd>
          </div>
          <div>
            <dt className="text-slate-500">Support</dt>
            <dd>
              <a href={`mailto:${site.email}`} className="font-medium text-[#3D3D7B] hover:underline">
                {site.email}
              </a>
            </dd>
          </div>
        </dl>
        <Link
          href="/contact"
          className="mt-6 inline-flex rounded-xl border border-slate-300 bg-white px-5 py-3 text-sm font-semibold text-slate-700 transition hover:bg-slate-100"
        >
          Contact
        </Link>
      </SurfaceCard>
    </PageShell>
  );
}
