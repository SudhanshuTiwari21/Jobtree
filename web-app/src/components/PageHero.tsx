"use client";

import { motion, useScroll, useTransform } from "framer-motion";
import { Inner, PageEyebrow } from "./PageShell";
import { ParallaxBlob } from "./motion/ParallaxBlob";

export function PageHero({
  eyebrow,
  title,
  subtitle,
}: {
  eyebrow: string;
  title: string;
  subtitle: string;
}) {
  const { scrollY } = useScroll();
  const y = useTransform(scrollY, [0, 280], [0, 70]);
  const opacity = useTransform(scrollY, [0, 220], [1, 0.55]);

  return (
    <section className="relative overflow-hidden bg-brand-deep text-white">
      <div className="pointer-events-none absolute inset-0 grid-fade opacity-60" />
      <ParallaxBlob speed={70} className="-left-24 top-0 h-64 w-64 rounded-full bg-brand-mid/40 blur-3xl" />
      <ParallaxBlob speed={-50} className="-right-16 bottom-0 h-56 w-56 rounded-full bg-gold/15 blur-3xl" />
      <Inner className="relative z-10 py-16 md:py-20">
        <motion.div style={{ y, opacity }}>
          <PageEyebrow>{eyebrow}</PageEyebrow>
          <h1 className="mt-5 max-w-3xl text-4xl font-bold tracking-tight md:text-5xl">{title}</h1>
          <p className="mt-4 max-w-2xl text-base leading-7 text-white/70 md:text-lg">{subtitle}</p>
        </motion.div>
      </Inner>
    </section>
  );
}
