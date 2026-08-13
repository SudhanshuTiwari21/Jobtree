import Link from "next/link";
import { DownloadButton } from "@/components/DownloadButton";
import { Inner, PageEyebrow, PageShell } from "@/components/PageShell";
import { PhoneMock } from "@/components/PhoneMock";
import { site } from "@/lib/site";

const stats = [
  { value: "2 sides", label: "Owners & seekers" },
  { value: "OTP", label: "Secure phone login" },
  { value: "Masked", label: "Private calling" },
  { value: "India", label: "Built for salon hiring" },
];

const audiences = [
  {
    kicker: "Salon owners",
    title: "Hire the floor without sharing your number.",
    body: "Post a role, review applicants, shortlist, and talk — chat and masked calls stay inside Jobtree until you choose otherwise.",
    points: ["Job posts with city, shift, and skills", "Applicant pipeline", "In-app chat + masked call"],
  },
  {
    kicker: "Beauty professionals",
    title: "Find salon work. Apply in minutes.",
    body: "Build a profile with skills and work photos. Browse openings near you and track every application.",
    points: ["Role and city discovery", "One-tap apply", "Updates when you are shortlisted"],
  },
];

const features = [
  { title: "Job posting", body: "Publish salon roles with pay range, shift, and must-have skills." },
  { title: "Smart apply", body: "Seekers apply from the job card. Owners see a clean candidate list." },
  { title: "In-app chat", body: "Conversation stays on the application. No leaked WhatsApp groups." },
  { title: "Masked calling", body: "Both sides dial a Jobtree number. Real mobiles stay hidden." },
  { title: "Interviews", body: "Move people from shortlist to interview without leaving the app." },
  { title: "Notifications", body: "Push alerts when someone applies, replies, or schedules a call." },
];

const steps = [
  { n: "01", title: "Create a profile", body: "Salon details for owners. Skills, city, and work photos for seekers." },
  { n: "02", title: "Post or apply", body: "Owners publish openings. Professionals apply to roles that fit." },
  { n: "03", title: "Talk privately", body: "Chat first. When it is time, place a masked call from the app." },
  { n: "04", title: "Hire", body: "Shortlist, interview, and close the role with a clear pipeline." },
];

export default function HomePage() {
  return (
    <PageShell>
      <section className="relative overflow-hidden bg-brand-deep text-white">
        <div className="pointer-events-none absolute inset-0 grid-fade" />
        <div className="pointer-events-none absolute -left-32 top-10 h-80 w-80 rounded-full bg-brand-mid/30 blur-3xl" />
        <div className="pointer-events-none absolute right-0 top-24 h-72 w-72 rounded-full bg-gold/20 blur-3xl" />

        <Inner className="relative z-10 grid items-center gap-14 py-16 lg:grid-cols-2 lg:py-24">
          <div>
            <PageEyebrow>Official product site</PageEyebrow>
            <h1 className="mt-6 max-w-xl text-4xl font-bold leading-[1.1] tracking-tight sm:text-5xl lg:text-[3.4rem]">
              The hiring app for{" "}
              <span className="text-gold">salons</span> and beauty professionals.
            </h1>
            <p className="mt-5 max-w-lg text-base leading-7 text-white/70 md:text-lg">
              {site.description}
            </p>
            <div className="mt-8 flex flex-wrap items-center gap-4">
              <DownloadButton variant="light" />
              <Link
                href="/services"
                className="rounded-2xl border border-white/20 px-5 py-3.5 text-sm font-semibold text-white transition hover:bg-white/10"
              >
                Explore services
              </Link>
            </div>
            <p className="mt-4 text-xs text-white/45">
              Android app on Google Play — listing goes live soon.
            </p>
          </div>
          <PhoneMock />
        </Inner>

        <div className="relative z-10 border-t border-white/10">
          <Inner className="grid grid-cols-2 gap-6 py-8 md:grid-cols-4">
            {stats.map((item) => (
              <div key={item.label}>
                <p className="text-xl font-bold text-white md:text-2xl">{item.value}</p>
                <p className="mt-1 text-xs text-white/50">{item.label}</p>
              </div>
            ))}
          </Inner>
        </div>
      </section>

      <section className="py-20 md:py-24">
        <Inner>
          <div className="max-w-2xl">
            <PageEyebrow>Who it is for</PageEyebrow>
            <h2 className="mt-4 text-3xl font-bold tracking-tight text-ink md:text-4xl">
              One platform. Two clear sides.
            </h2>
          </div>
          <div className="mt-10 grid gap-6 lg:grid-cols-2">
            {audiences.map((item) => (
              <article
                key={item.kicker}
                className="rounded-[1.75rem] border border-[#E8ECF4] bg-white p-8 shadow-lift"
              >
                <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-brand">{item.kicker}</p>
                <h3 className="mt-3 text-2xl font-bold tracking-tight text-ink">{item.title}</h3>
                <p className="mt-3 text-sm leading-7 text-slate-600">{item.body}</p>
                <ul className="mt-6 space-y-2">
                  {item.points.map((point) => (
                    <li key={point} className="flex items-start gap-2 text-sm text-ink">
                      <span className="mt-1.5 h-1.5 w-1.5 shrink-0 rounded-full bg-gold" />
                      {point}
                    </li>
                  ))}
                </ul>
              </article>
            ))}
          </div>
        </Inner>
      </section>

      <section className="bg-white py-20 md:py-24">
        <Inner>
          <div className="max-w-2xl">
            <PageEyebrow>Product</PageEyebrow>
            <h2 className="mt-4 text-3xl font-bold tracking-tight text-ink md:text-4xl">
              Everything you need to hire — or get hired
            </h2>
          </div>
          <div className="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {features.map((item, i) => (
              <article key={item.title} className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-6">
                <p className="text-xs font-bold text-brand">{String(i + 1).padStart(2, "0")}</p>
                <h3 className="mt-3 text-lg font-semibold text-ink">{item.title}</h3>
                <p className="mt-2 text-sm leading-6 text-slate-600">{item.body}</p>
              </article>
            ))}
          </div>
        </Inner>
      </section>

      <section className="py-20 md:py-24">
        <Inner>
          <div className="max-w-2xl">
            <PageEyebrow>How it works</PageEyebrow>
            <h2 className="mt-4 text-3xl font-bold tracking-tight text-ink md:text-4xl">
              From opening to offer
            </h2>
          </div>
          <ol className="mt-12 grid gap-8 md:grid-cols-4">
            {steps.map((step, i) => (
              <li key={step.n} className="relative">
                {i < steps.length - 1 && (
                  <span className="absolute left-8 top-4 hidden h-px w-[calc(100%-1rem)] bg-[#E8ECF4] md:block" />
                )}
                <span className="relative z-10 inline-flex h-8 w-8 items-center justify-center rounded-full bg-brand text-xs font-bold text-white">
                  {step.n}
                </span>
                <h3 className="mt-4 text-lg font-semibold text-ink">{step.title}</h3>
                <p className="mt-2 text-sm leading-6 text-slate-600">{step.body}</p>
              </li>
            ))}
          </ol>
        </Inner>
      </section>

      <section className="pb-20 md:pb-24">
        <Inner>
          <div className="overflow-hidden rounded-[2rem] bg-brand px-8 py-12 text-white md:px-14 md:py-16">
            <div className="grid items-center gap-10 lg:grid-cols-[1.3fr_0.7fr]">
              <div>
                <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-gold">Get the app</p>
                <h2 className="mt-3 text-3xl font-bold tracking-tight md:text-4xl">
                  Jobtree is coming to Google Play
                </h2>
                <p className="mt-4 max-w-xl text-sm leading-7 text-white/70">
                  The Android listing is not live yet. Use the button to see where it will appear,
                  or write to us if you want early access or a salon partnership.
                </p>
                <div className="mt-8 flex flex-wrap items-center gap-4">
                  <DownloadButton variant="light" />
                  <Link
                    href="/contact"
                    className="rounded-2xl bg-white px-5 py-3.5 text-sm font-semibold text-brand transition hover:bg-gold-soft"
                  >
                    Notify me
                  </Link>
                </div>
              </div>
              <div className="rounded-3xl bg-white/10 p-6 ring-1 ring-white/15">
                <p className="text-sm font-semibold">Need help now?</p>
                <p className="mt-2 text-sm text-white/70">
                  Support is already open for product and privacy questions.
                </p>
                <a href={`mailto:${site.email}`} className="mt-4 inline-block text-sm font-semibold text-gold hover:underline">
                  {site.email}
                </a>
              </div>
            </div>
          </div>
        </Inner>
      </section>
    </PageShell>
  );
}
