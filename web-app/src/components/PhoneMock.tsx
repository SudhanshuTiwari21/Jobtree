"use client";

import { motion, useMotionValue, useReducedMotion, useSpring, useTransform } from "framer-motion";
import { useState } from "react";

const jobs = [
  { role: "Hair Stylist", city: "Bengaluru · Full time", pay: "₹18–25k" },
  { role: "Beauty Therapist", city: "Pune · Morning shift", pay: "₹15–22k" },
  { role: "Salon Manager", city: "Delhi · Experienced", pay: "₹30–40k" },
];

export function PhoneMock() {
  const reduce = useReducedMotion();
  const mx = useMotionValue(0);
  const my = useMotionValue(0);
  const rotateX = useSpring(useTransform(my, [-0.5, 0.5], [10, -10]), { stiffness: 160, damping: 18 });
  const rotateY = useSpring(useTransform(mx, [-0.5, 0.5], [-12, 12]), { stiffness: 160, damping: 18 });
  const [active, setActive] = useState(0);

  function onMove(e: React.MouseEvent<HTMLDivElement>) {
    if (reduce) return;
    const rect = e.currentTarget.getBoundingClientRect();
    mx.set((e.clientX - rect.left) / rect.width - 0.5);
    my.set((e.clientY - rect.top) / rect.height - 0.5);
  }

  return (
    <motion.div
      className="relative mx-auto w-[280px] sm:w-[300px]"
      onMouseMove={onMove}
      onMouseLeave={() => {
        mx.set(0);
        my.set(0);
      }}
      style={{ rotateX, rotateY, transformStyle: "preserve-3d" }}
      animate={reduce ? undefined : { y: [0, -12, 0] }}
      transition={{ duration: 6, repeat: Infinity, ease: "easeInOut" }}
    >
      <div className="absolute -inset-8 rounded-[3rem] bg-gold/20 blur-3xl" />
      <div className="relative overflow-hidden rounded-[2.4rem] border-[8px] border-[#0F1220] bg-[#F7F8FC] shadow-phone">
        <div className="absolute left-1/2 top-2 z-10 h-5 w-24 -translate-x-1/2 rounded-full bg-[#0F1220]" />
        <div className="bg-brand px-5 pb-5 pt-8 text-white">
          <p className="text-[10px] font-semibold uppercase tracking-[0.18em] text-white/60">Jobtree</p>
          <p className="mt-1 text-lg font-semibold">Find salon work</p>
          <div className="mt-3 rounded-xl bg-white/15 px-3 py-2 text-xs text-white/80">Search roles, city, shift</div>
        </div>
        <div className="space-y-3 px-3 py-4">
          {jobs.map((job, i) => (
            <button
              key={job.role}
              type="button"
              onClick={() => setActive(i)}
              className={`w-full rounded-2xl border p-3 text-left shadow-sm transition ${
                active === i
                  ? "border-gold bg-gold-soft"
                  : "border-[#E8ECF4] bg-white hover:border-brand/30"
              }`}
            >
              <div className="flex items-start justify-between gap-2">
                <div>
                  <p className="text-sm font-semibold text-ink">{job.role}</p>
                  <p className="mt-0.5 text-[11px] text-slate-500">{job.city}</p>
                </div>
                <span className="rounded-full bg-gold-soft px-2 py-0.5 text-[10px] font-bold text-[#8A5A00]">
                  {job.pay}
                </span>
              </div>
            </button>
          ))}
        </div>
        <div className="flex justify-around border-t border-slate-200 bg-white px-2 py-3 text-[10px] font-semibold text-slate-400">
          {["Jobs", "Apply", "Chat", "Profile"].map((tab, i) => (
            <span key={tab} className={i === 0 ? "text-brand" : ""}>
              {tab}
            </span>
          ))}
        </div>
      </div>
    </motion.div>
  );
}
