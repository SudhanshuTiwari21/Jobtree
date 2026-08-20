"use client";

import { AnimatePresence, motion } from "framer-motion";
import { useState } from "react";
import { Inner } from "@/components/PageShell";

const items = [
  {
    id: "owners",
    title: "Built for both sides",
    short: "Job owners hire. Job seekers apply.",
    detail: "One platform for business owners and professionals, with balanced tools for posting, applying, screening, and hiring.",
    icon: (
      <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8">
        <path d="M8 14a4 4 0 1 0-4-4 4 4 0 0 0 4 4Zm8 0a4 4 0 1 0-4-4 4 4 0 0 0 4 4Z" />
        <path d="M2.5 20a5.5 5.5 0 0 1 11 0M10.5 20a5.5 5.5 0 0 1 11 0" />
      </svg>
    ),
  },
  {
    id: "otp",
    title: "OTP, not passwords",
    short: "Sign in with your phone.",
    detail: "Owners and seekers log in with a one-time code. No weak passwords sitting on a shared salon phone.",
    icon: (
      <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8">
        <rect x="6" y="3" width="12" height="18" rx="2.5" />
        <path d="M10 17h4" />
      </svg>
    ),
  },
  {
    id: "mask",
    title: "Numbers stay private",
    short: "Masked calling by default.",
    detail: "When you tap Call, both sides see a Jobtree number — not each other’s personal mobile.",
    icon: (
      <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8">
        <path d="M7 8a5 5 0 0 1 10 0v3a5 5 0 0 1-10 0V8Z" />
        <path d="M12 14v3M9 20h6" />
      </svg>
    ),
  },
  {
    id: "india",
    title: "Made for beauty hiring in India",
    short: "City, shift, and role first.",
    detail: "Hiring is local and shift-based. Jobtree is designed for salons, wellness spas, and beauty clinics.",
    icon: (
      <svg viewBox="0 0 24 24" className="h-5 w-5" fill="none" stroke="currentColor" strokeWidth="1.8">
        <path d="M12 21s7-5.4 7-11a7 7 0 1 0-14 0c0 5.6 7 11 7 11Z" />
        <circle cx="12" cy="10" r="2.2" />
      </svg>
    ),
  },
];

export function TrustHighlights() {
  const [active, setActive] = useState(items[0].id);
  const current = items.find((item) => item.id === active) ?? items[0];

  return (
    <div className="relative z-20 -mt-2 pb-6">
      <Inner>
        <div className="rounded-[1.75rem] border border-white/10 bg-white/10 p-3 shadow-phone backdrop-blur-xl md:p-4">
          <div className="grid gap-2 sm:grid-cols-2 lg:grid-cols-4">
            {items.map((item) => {
              const selected = item.id === active;
              return (
                <motion.button
                  key={item.id}
                  type="button"
                  onClick={() => setActive(item.id)}
                  whileHover={{ y: -3 }}
                  whileTap={{ scale: 0.98 }}
                  className={`rounded-2xl px-4 py-4 text-left transition ${
                    selected
                      ? "bg-white text-ink shadow-lift"
                      : "bg-white/5 text-white hover:bg-white/10"
                  }`}
                >
                  <span
                    className={`inline-flex h-9 w-9 items-center justify-center rounded-xl ${
                      selected ? "bg-gold-soft text-brand" : "bg-white/10 text-gold"
                    }`}
                  >
                    {item.icon}
                  </span>
                  <p className="mt-3 text-sm font-semibold">{item.title}</p>
                  <p className={`mt-1 text-xs leading-5 ${selected ? "text-slate-500" : "text-white/55"}`}>
                    {item.short}
                  </p>
                </motion.button>
              );
            })}
          </div>

          <AnimatePresence mode="wait">
            <motion.p
              key={current.id}
              initial={{ opacity: 0, y: 8 }}
              animate={{ opacity: 1, y: 0 }}
              exit={{ opacity: 0, y: -6 }}
              transition={{ duration: 0.25 }}
              className="mt-3 rounded-2xl bg-brand-deep/40 px-4 py-3 text-sm leading-6 text-white/80"
            >
              <span className="font-semibold text-gold">{current.title}. </span>
              {current.detail}
            </motion.p>
          </AnimatePresence>
        </div>
      </Inner>
    </div>
  );
}
