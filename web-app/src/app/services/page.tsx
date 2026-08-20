import type { Metadata } from "next";
import { DownloadButton } from "@/components/DownloadButton";
import { InteractiveButton } from "@/components/motion/InteractiveButton";
import { Reveal } from "@/components/motion/Reveal";
import { TiltCard } from "@/components/motion/TiltCard";
import { PageHero } from "@/components/PageHero";
import { Inner, PageShell, SurfaceCard } from "@/components/PageShell";

export const metadata: Metadata = {
  title: "Services",
  description:
    "Jobtree services for job owners and job seekers across salons, wellness spas, and beauty clinics.",
};

const ownerServices = [
  { title: "Role posting", body: "Create roles for salons, wellness spas, and beauty clinics with city, shift, and skill requirements." },
  { title: "Applicant pipeline", body: "Review applications, shortlist candidates, and move to interview without leaving the app." },
  { title: "In-app chat", body: "Message shortlisted candidates inside each application thread for clear context." },
  { title: "Masked calling", body: "Call from the app while both sides see a Jobtree number, not personal numbers." },
];

const seekerServices = [
  { title: "Job discovery", body: "Browse openings by role, city, and shift across salons, wellness spas, and beauty clinics." },
  { title: "Professional profile", body: "Add skills, experience, city, and work photos so job owners can assess fit quickly." },
  { title: "Application tracking", body: "Track updates when a job owner views, shortlists, or schedules your interview." },
  { title: "Private contact", body: "Chat and call only when engaged by a job owner. Your personal number stays private." },
];

export default function ServicesPage() {
  return (
    <PageShell>
      <PageHero
        eyebrow="Services"
        title="Hiring tools for salons, wellness spas, and beauty clinics"
        subtitle="Jobtree is a mobile hiring platform with balanced tools for both job owners and job seekers. This website provides product, support, and legal information."
      />
      <Inner className="grid gap-6 py-16 lg:grid-cols-2">
        <Reveal>
          <SurfaceCard>
            <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-brand">Job owners</p>
            <h2 className="mt-2 text-2xl font-bold text-ink">Run hiring from your phone</h2>
            <ul className="mt-6 space-y-4">
              {ownerServices.map((item) => (
                <li key={item.title}>
                  <TiltCard className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-4">
                    <p className="text-sm font-semibold text-ink">{item.title}</p>
                    <p className="mt-1 text-sm leading-6 text-slate-600">{item.body}</p>
                  </TiltCard>
                </li>
              ))}
            </ul>
          </SurfaceCard>
        </Reveal>
        <Reveal delay={0.1}>
          <SurfaceCard>
            <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-brand">Job seekers</p>
            <h2 className="mt-2 text-2xl font-bold text-ink">Find work without spam</h2>
            <ul className="mt-6 space-y-4">
              {seekerServices.map((item) => (
                <li key={item.title}>
                  <TiltCard className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-4">
                    <p className="text-sm font-semibold text-ink">{item.title}</p>
                    <p className="mt-1 text-sm leading-6 text-slate-600">{item.body}</p>
                  </TiltCard>
                </li>
              ))}
            </ul>
          </SurfaceCard>
        </Reveal>
      </Inner>
      <Inner className="pb-20">
        <Reveal>
          <SurfaceCard className="flex flex-col items-start justify-between gap-6 md:flex-row md:items-center">
            <div>
              <h2 className="text-xl font-bold text-ink">What Jobtree does not do</h2>
              <p className="mt-2 max-w-xl text-sm leading-7 text-slate-600">
                Jobtree is an intermediary platform. We do not guarantee placement or hiring outcomes.
                We also do not support unauthorized placement fees. We help both sides connect and hire safely.
              </p>
            </div>
            <div className="flex flex-wrap items-center gap-3">
              <DownloadButton />
              <InteractiveButton href="/contact" variant="light">
                Talk to us
              </InteractiveButton>
            </div>
          </SurfaceCard>
        </Reveal>
      </Inner>
    </PageShell>
  );
}
