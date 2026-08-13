import Link from "next/link";
import { PageEyebrow, PageShell, SurfaceCard } from "@/components/PageShell";
import { site } from "@/lib/site";

const highlights = [
  {
    title: "For Salon Owners",
    body: "Post openings, review applicants, chat in-app, and call candidates without sharing personal numbers.",
  },
  {
    title: "For Job Seekers",
    body: "Discover salon jobs, apply in minutes, track updates, and connect with owners when shortlisted.",
  },
  {
    title: "Secure & Reliable",
    body: "OTP login, cloud backend, push notifications, and privacy-first calling on the Jobtree app.",
  },
];

const steps = [
  { n: "01", title: "Create your profile", body: "Salon owners add their business. Seekers add skills, city, and work photos." },
  { n: "02", title: "Post or apply", body: "Owners publish roles. Seekers browse and apply to matching salon jobs." },
  { n: "03", title: "Talk safely", body: "Chat in the app. When you are ready, place a masked call so real numbers stay private." },
  { n: "04", title: "Hire with confidence", body: "Shortlist, schedule interviews, and move candidates through your pipeline." },
];

export default function HomePage() {
  return (
    <PageShell>
      <SurfaceCard>
        <div className="mb-8 flex flex-col items-start justify-between gap-6 sm:flex-row sm:items-center">
          <PageEyebrow>Official Website</PageEyebrow>
          <p className="text-xs font-medium text-slate-500">{site.legalName}</p>
        </div>

        <h1 className="max-w-2xl text-3xl font-bold leading-tight text-slate-900 md:text-4xl">
          {site.tagline}
        </h1>
        <p className="mt-4 max-w-2xl text-base text-slate-600 md:text-lg">
          Jobtree helps salon owners post jobs, manage candidates, and streamline hiring,
          while job seekers discover opportunities and apply in minutes.
        </p>

        <div className="mt-8 flex flex-wrap items-center gap-3">
          <Link
            href="/services"
            className="rounded-xl bg-[#3D3D7B] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[#333366]"
          >
            Our services
          </Link>
          <Link
            href="/contact"
            className="rounded-xl border border-slate-300 bg-white px-5 py-3 text-sm font-semibold text-slate-700 transition hover:bg-slate-100"
          >
            Contact us
          </Link>
        </div>

        <div className="mt-10 grid gap-4 sm:grid-cols-3">
          {highlights.map((item) => (
            <div key={item.title} className="rounded-2xl border border-slate-200 bg-slate-50 p-4">
              <p className="text-sm font-semibold text-slate-900">{item.title}</p>
              <p className="mt-1 text-sm text-slate-600">{item.body}</p>
            </div>
          ))}
        </div>
      </SurfaceCard>

      <section className="mt-8 rounded-3xl border border-slate-200 bg-white/90 p-7 shadow-xl backdrop-blur md:p-10">
        <PageEyebrow>How it works</PageEyebrow>
        <h2 className="mt-5 text-2xl font-bold text-slate-900">From opening to hire, in one app</h2>
        <div className="mt-8 grid gap-4 sm:grid-cols-2">
          {steps.map((step) => (
            <div key={step.n} className="rounded-2xl border border-slate-200 bg-slate-50 p-5">
              <p className="text-xs font-bold tracking-wide text-[#3D3D7B]">{step.n}</p>
              <p className="mt-2 text-base font-semibold text-slate-900">{step.title}</p>
              <p className="mt-1 text-sm text-slate-600">{step.body}</p>
            </div>
          ))}
        </div>
      </section>

      <section className="mt-8 rounded-3xl border border-[#3D3D7B]/15 bg-[#3D3D7B] p-7 text-white shadow-xl md:p-10">
        <h2 className="text-2xl font-bold">Need help or want to partner?</h2>
        <p className="mt-2 max-w-xl text-sm text-white/80">
          Write to us for product support, account questions, or business enquiries.
        </p>
        <div className="mt-6 flex flex-wrap gap-3">
          <Link
            href="/contact"
            className="rounded-xl bg-white px-5 py-3 text-sm font-semibold text-[#3D3D7B] transition hover:bg-slate-100"
          >
            Contact Jobtree
          </Link>
          <Link
            href="/privacy-policy"
            className="rounded-xl border border-white/30 px-5 py-3 text-sm font-semibold text-white transition hover:bg-white/10"
          >
            Privacy Policy
          </Link>
        </div>
      </section>
    </PageShell>
  );
}
