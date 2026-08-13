import type { Metadata } from "next";
import Link from "next/link";
import { DownloadButton } from "@/components/DownloadButton";
import { Inner, PageHero, PageShell, SurfaceCard } from "@/components/PageShell";

export const metadata: Metadata = {
  title: "Services",
  description:
    "Jobtree services for salon owners and beauty professionals — job posting, applications, chat, and masked calling.",
};

const ownerServices = [
  { title: "Job posting", body: "Create salon roles with city, shift, and skill requirements so the right candidates can find you." },
  { title: "Applicant pipeline", body: "Review applications, shortlist talent, and move people to interview without leaving the app." },
  { title: "In-app chat", body: "Message shortlisted candidates on the application thread. History stays with the job." },
  { title: "Masked calling", body: "Call a candidate from the app. Both sides see a Jobtree number, not each other’s personal phone." },
];

const seekerServices = [
  { title: "Job discovery", body: "Browse salon openings by role, city, and shift. Apply in a few taps." },
  { title: "Professional profile", body: "Add skills, experience, city, and work photos so owners can assess fit quickly." },
  { title: "Application tracking", body: "See updates when an owner views, shortlists, or schedules you." },
  { title: "Private contact", body: "Chat and call only after the owner engages. Your number is not shown on the job card." },
];

export default function ServicesPage() {
  return (
    <PageShell>
      <PageHero
        eyebrow="Services"
        title="Hiring tools built for salons and beauty professionals"
        subtitle="Jobtree is a mobile hiring platform. This website is for product information, support, and legal documents. Hiring happens in the app."
      />
      <Inner className="grid gap-6 py-16 lg:grid-cols-2">
        <SurfaceCard>
          <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-brand">Salon owners</p>
          <h2 className="mt-2 text-2xl font-bold text-ink">Run hiring from your phone</h2>
          <ul className="mt-6 space-y-4">
            {ownerServices.map((item) => (
              <li key={item.title} className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-4">
                <p className="text-sm font-semibold text-ink">{item.title}</p>
                <p className="mt-1 text-sm leading-6 text-slate-600">{item.body}</p>
              </li>
            ))}
          </ul>
        </SurfaceCard>
        <SurfaceCard>
          <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-brand">Job seekers</p>
          <h2 className="mt-2 text-2xl font-bold text-ink">Find work without spam</h2>
          <ul className="mt-6 space-y-4">
            {seekerServices.map((item) => (
              <li key={item.title} className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-4">
                <p className="text-sm font-semibold text-ink">{item.title}</p>
                <p className="mt-1 text-sm leading-6 text-slate-600">{item.body}</p>
              </li>
            ))}
          </ul>
        </SurfaceCard>
      </Inner>
      <Inner className="pb-20">
        <SurfaceCard className="flex flex-col items-start justify-between gap-6 md:flex-row md:items-center">
          <div>
            <h2 className="text-xl font-bold text-ink">What Jobtree does not do</h2>
            <p className="mt-2 max-w-xl text-sm leading-7 text-slate-600">
              We do not guarantee a job or a hire. We do not charge job seekers unauthorized
              placement fees. We connect both sides so they can talk safely.
            </p>
          </div>
          <div className="flex flex-wrap items-center gap-3">
            <DownloadButton />
            <Link
              href="/contact"
              className="rounded-2xl bg-brand px-5 py-3 text-sm font-semibold text-white hover:bg-brand-deep"
            >
              Talk to us
            </Link>
          </div>
        </SurfaceCard>
      </Inner>
    </PageShell>
  );
}
