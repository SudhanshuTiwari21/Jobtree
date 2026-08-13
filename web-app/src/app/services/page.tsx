import type { Metadata } from "next";
import Link from "next/link";
import { PageEyebrow, PageShell, SurfaceCard } from "@/components/PageShell";

export const metadata: Metadata = {
  title: "Services",
  description:
    "Jobtree services for salon owners and beauty professionals — job posting, applications, chat, and masked calling.",
};

const ownerServices = [
  {
    title: "Job posting",
    body: "Create salon roles with city, shift, and skill requirements so the right candidates can find you.",
  },
  {
    title: "Applicant pipeline",
    body: "Review applications, shortlist talent, and move people to interview without leaving the app.",
  },
  {
    title: "In-app chat",
    body: "Message shortlisted candidates on the application thread. History stays with the job.",
  },
  {
    title: "Masked calling",
    body: "Call a candidate from the app. Both sides see a Jobtree number, not each other’s personal phone.",
  },
];

const seekerServices = [
  {
    title: "Job discovery",
    body: "Browse salon openings by role, city, and shift. Apply in a few taps.",
  },
  {
    title: "Professional profile",
    body: "Add skills, experience, city, and work photos so owners can assess fit quickly.",
  },
  {
    title: "Application tracking",
    body: "See updates when an owner views, shortlists, or schedules you.",
  },
  {
    title: "Private contact",
    body: "Chat and call only after the owner engages. Your number is not shown on the job card.",
  },
];

export default function ServicesPage() {
  return (
    <PageShell>
      <SurfaceCard>
        <PageEyebrow>Services</PageEyebrow>
        <h1 className="mt-5 max-w-2xl text-3xl font-bold leading-tight text-slate-900 md:text-4xl">
          Hiring tools built for salons and beauty professionals
        </h1>
        <p className="mt-4 max-w-2xl text-base text-slate-600">
          Jobtree is a mobile hiring platform. The website is for product information, support,
          and legal documents. Hiring happens in the Jobtree app.
        </p>
      </SurfaceCard>

      <div className="mt-8 grid gap-6 lg:grid-cols-2">
        <SurfaceCard>
          <h2 className="text-xl font-bold text-slate-900">For salon owners</h2>
          <ul className="mt-5 space-y-4">
            {ownerServices.map((item) => (
              <li key={item.title} className="rounded-2xl border border-slate-200 bg-slate-50 p-4">
                <p className="text-sm font-semibold text-slate-900">{item.title}</p>
                <p className="mt-1 text-sm text-slate-600">{item.body}</p>
              </li>
            ))}
          </ul>
        </SurfaceCard>
        <SurfaceCard>
          <h2 className="text-xl font-bold text-slate-900">For job seekers</h2>
          <ul className="mt-5 space-y-4">
            {seekerServices.map((item) => (
              <li key={item.title} className="rounded-2xl border border-slate-200 bg-slate-50 p-4">
                <p className="text-sm font-semibold text-slate-900">{item.title}</p>
                <p className="mt-1 text-sm text-slate-600">{item.body}</p>
              </li>
            ))}
          </ul>
        </SurfaceCard>
      </div>

      <SurfaceCard className="mt-8">
        <h2 className="text-xl font-bold text-slate-900">What Jobtree does not do</h2>
        <p className="mt-3 text-sm leading-7 text-slate-600">
          We do not guarantee a job or a hire. We do not charge job seekers unauthorized placement
          fees. We act as an intermediary so both sides can discover, apply, and talk safely.
        </p>
        <Link
          href="/contact"
          className="mt-6 inline-flex rounded-xl bg-[#3D3D7B] px-5 py-3 text-sm font-semibold text-white transition hover:bg-[#333366]"
        >
          Talk to us
        </Link>
      </SurfaceCard>
    </PageShell>
  );
}
