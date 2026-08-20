"use client";

import { motion, useScroll, useTransform } from "framer-motion";
import { DownloadButton } from "@/components/DownloadButton";
import { InteractiveButton } from "@/components/motion/InteractiveButton";
import { ParallaxBlob } from "@/components/motion/ParallaxBlob";
import { Reveal } from "@/components/motion/Reveal";
import { TiltCard } from "@/components/motion/TiltCard";
import { Inner, PageEyebrow } from "@/components/PageShell";
import { PhoneMock } from "@/components/PhoneMock";
import { TrustHighlights } from "@/components/TrustHighlights";
import { site } from "@/lib/site";

const audiences = [
  {
    kicker: "Job owners",
    title: "Hire faster across salon, spa, and clinic roles.",
    body: "Post roles, review applicants, shortlist, and coordinate safely. Chat and masked calls stay inside Jobtree until you decide to share more.",
    points: [
      "Post roles for salons, wellness spas, and beauty clinics",
      "Structured applicant pipeline",
      "In-app chat with masked calling",
    ],
  },
  {
    kicker: "Job seekers",
    title: "Discover quality beauty jobs and apply quickly.",
    body: "Build your profile with skills and work photos. Explore nearby roles and track every application from one dashboard.",
    points: [
      "Discover jobs by role, city, and shift",
      "Fast and simple application flow",
      "Status updates when shortlisted or contacted",
    ],
  },
];

const features = [
  { title: "Role posting", body: "Publish openings for salons, wellness spas, and beauty clinics with pay range, shift, and key skills." },
  { title: "Smart applications", body: "Job seekers apply quickly while job owners receive organized candidate lists." },
  { title: "In-app chat", body: "Conversations stay linked to each application for clear context and follow-ups." },
  { title: "Masked calling", body: "Both sides dial a Jobtree number. Real mobiles stay hidden." },
  { title: "Interview flow", body: "Move candidates from shortlist to interview in a simple, trackable process." },
  { title: "Live notifications", body: "Get timely alerts when someone applies, replies, or schedules a call." },
];

const steps = [
  { n: "01", title: "Create a profile", body: "Salon details for owners. Skills, city, and work photos for seekers." },
  { n: "02", title: "Post or apply", body: "Owners publish openings. Professionals apply to roles that fit." },
  { n: "03", title: "Talk privately", body: "Chat first. When it is time, place a masked call from the app." },
  { n: "04", title: "Hire", body: "Shortlist, interview, and close the role with a clear pipeline." },
];

export function HomeExperience() {
  const { scrollY } = useScroll();
  const heroY = useTransform(scrollY, [0, 500], [0, 140]);
  const heroOpacity = useTransform(scrollY, [0, 380], [1, 0.35]);
  const phoneY = useTransform(scrollY, [0, 500], [0, -80]);

  return (
    <>
      <section className="relative overflow-hidden bg-brand-deep text-white">
        <div className="pointer-events-none absolute inset-0 grid-fade" />
        <ParallaxBlob speed={120} className="-left-32 top-10 h-80 w-80 rounded-full bg-brand-mid/30 blur-3xl" />
        <ParallaxBlob speed={-90} className="right-0 top-24 h-72 w-72 rounded-full bg-gold/20 blur-3xl" />

        <Inner className="relative z-10 grid items-center gap-14 py-16 lg:grid-cols-2 lg:pb-10 lg:pt-24">
          <motion.div style={{ y: heroY, opacity: heroOpacity }}>
            <PageEyebrow>Official product site</PageEyebrow>
            <h1 className="mt-6 max-w-xl text-4xl font-bold leading-[1.1] tracking-tight sm:text-5xl lg:text-[3.4rem]">
              Hiring for <span className="text-gold">salons, wellness spas, and beauty clinics</span>.
            </h1>
            <p className="mt-5 max-w-lg text-base leading-7 text-white/70 md:text-lg">
              {site.description}
            </p>
            <div className="mt-8 flex flex-wrap items-center gap-4">
              <DownloadButton variant="light" />
              <InteractiveButton href="/services" variant="ghost">
                Explore services
              </InteractiveButton>
            </div>
            <p className="mt-4 text-xs text-white/45">
              Android app on Google Play. Listing goes live soon.
            </p>
          </motion.div>
          <motion.div style={{ y: phoneY }} className="[perspective:1200px]">
            <PhoneMock />
          </motion.div>
        </Inner>

        <TrustHighlights />
      </section>

      <section className="py-20 md:py-24">
        <Inner>
          <Reveal>
            <PageEyebrow>Who it is for</PageEyebrow>
            <h2 className="mt-4 text-3xl font-bold tracking-tight text-ink md:text-4xl">
              One platform with equal focus on both sides.
            </h2>
          </Reveal>
          <div className="mt-10 grid gap-6 lg:grid-cols-2">
            {audiences.map((item, i) => (
              <Reveal key={item.kicker} delay={i * 0.1}>
                <TiltCard className="rounded-[1.75rem] border border-[#E8ECF4] bg-white p-8 shadow-lift">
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
                </TiltCard>
              </Reveal>
            ))}
          </div>
        </Inner>
      </section>

      <section className="bg-white py-20 md:py-24">
        <Inner>
          <Reveal>
            <PageEyebrow>Product</PageEyebrow>
            <h2 className="mt-4 text-3xl font-bold tracking-tight text-ink md:text-4xl">
              Everything needed to hire or get hired
            </h2>
          </Reveal>
          <div className="mt-10 grid gap-4 sm:grid-cols-2 lg:grid-cols-3">
            {features.map((item, i) => (
              <Reveal key={item.title} delay={i * 0.06}>
                <TiltCard className="rounded-2xl border border-[#E8ECF4] bg-[#F7F8FC] p-6">
                  <p className="text-xs font-bold text-brand">{String(i + 1).padStart(2, "0")}</p>
                  <h3 className="mt-3 text-lg font-semibold text-ink">{item.title}</h3>
                  <p className="mt-2 text-sm leading-6 text-slate-600">{item.body}</p>
                </TiltCard>
              </Reveal>
            ))}
          </div>
        </Inner>
      </section>

      <section className="py-20 md:py-24">
        <Inner>
          <Reveal>
            <PageEyebrow>How it works</PageEyebrow>
            <h2 className="mt-4 text-3xl font-bold tracking-tight text-ink md:text-4xl">
              From opening to final hiring
            </h2>
          </Reveal>
          <ol className="mt-12 grid gap-8 md:grid-cols-4">
            {steps.map((step, i) => (
              <motion.li
                key={step.n}
                className="relative"
                initial={{ opacity: 0, y: 28 }}
                whileInView={{ opacity: 1, y: 0 }}
                viewport={{ once: true, amount: 0.3 }}
                transition={{ delay: i * 0.08, duration: 0.6, ease: [0.22, 1, 0.36, 1] }}
              >
                {i < steps.length - 1 && (
                  <span className="absolute left-8 top-4 hidden h-px w-[calc(100%-1rem)] bg-[#E8ECF4] md:block" />
                )}
                <motion.span
                  whileHover={{ scale: 1.12 }}
                  className="relative z-10 inline-flex h-8 w-8 items-center justify-center rounded-full bg-brand text-xs font-bold text-white"
                >
                  {step.n}
                </motion.span>
                <h3 className="mt-4 text-lg font-semibold text-ink">{step.title}</h3>
                <p className="mt-2 text-sm leading-6 text-slate-600">{step.body}</p>
              </motion.li>
            ))}
          </ol>
        </Inner>
      </section>

      <section className="pb-20 md:pb-24">
        <Inner>
          <Reveal>
            <div className="overflow-hidden rounded-[2rem] bg-brand px-8 py-12 text-white md:px-14 md:py-16">
              <div className="grid items-center gap-10 lg:grid-cols-[1.3fr_0.7fr]">
                <div>
                  <p className="text-[11px] font-bold uppercase tracking-[0.16em] text-gold">Get the app</p>
                  <h2 className="mt-3 text-3xl font-bold tracking-tight md:text-4xl">
                    Jobtree is coming to Google Play
                  </h2>
                  <p className="mt-4 max-w-xl text-sm leading-7 text-white/70">
                    The Android listing is not live yet. Tap the download button for details, or
                    write to us if you want early access or a salon partnership.
                  </p>
                  <div className="mt-8 flex flex-wrap items-center gap-4">
                    <DownloadButton variant="light" />
                    <InteractiveButton href="/contact" variant="solid">
                      Notify me
                    </InteractiveButton>
                  </div>
                </div>
                <TiltCard className="rounded-3xl bg-white/10 p-6 ring-1 ring-white/15">
                  <p className="text-sm font-semibold">Need help now?</p>
                  <p className="mt-2 text-sm text-white/70">
                    Support is already open for product and privacy questions.
                  </p>
                  <a href={`mailto:${site.email}`} className="mt-4 inline-block text-sm font-semibold text-gold hover:underline">
                    {site.email}
                  </a>
                </TiltCard>
              </div>
            </div>
          </Reveal>
        </Inner>
      </section>
    </>
  );
}
