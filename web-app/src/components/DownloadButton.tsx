"use client";

import { AnimatePresence, motion, useReducedMotion } from "framer-motion";
import { useState } from "react";
import Link from "next/link";
import { useLanguage } from "@/components/LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";
import { hiFont } from "@/lib/i18n/utils";

type Props = {
  variant?: "light" | "dark";
  className?: string;
};

export function DownloadButton({ variant = "dark", className = "" }: Props) {
  const { lang } = useLanguage();
  const copy = commonLabels[lang];

  const isLight = variant === "light";
  const reduce = useReducedMotion();
  const [open, setOpen] = useState(false);

  return (
    <span className={`relative inline-flex flex-col items-start ${className} ${hiFont(lang)}`}>
      <motion.button
        type="button"
        aria-haspopup="dialog"
        title={copy.playAlmostReady}
        onClick={() => setOpen((v) => !v)}
        whileHover={reduce ? undefined : { y: -3, scale: 1.03 }}
        whileTap={reduce ? undefined : { scale: 0.97 }}
        className={`relative inline-flex items-center gap-3 rounded-2xl px-4 py-2.5 ring-1 transition ${
          isLight
            ? "bg-white text-ink ring-white/20"
            : "bg-brand-deep text-white ring-brand-deep/20 shadow-sm"
        }`}
      >
        <PlayStoreIcon />
        <span className="text-left leading-none">
          <span
            className={`block text-[10px] font-medium tracking-wide ${
              isLight ? "text-slate-500" : "text-white/70"
            }`}
          >
            {copy.getItOn}
          </span>
          <span className="mt-1 block text-[17px] font-semibold tracking-tight">Google Play</span>
        </span>
        <motion.span
          animate={reduce ? undefined : { scale: [1, 1.08, 1] }}
          transition={{ duration: 1.8, repeat: Infinity, ease: "easeInOut" }}
          className="absolute -right-2 -top-2 rounded-full bg-gold px-2 py-0.5 text-[10px] font-bold uppercase tracking-wide text-ink shadow-sm"
        >
          {copy.comingSoon}
        </motion.span>
      </motion.button>

      <AnimatePresence>
        {open && (
          <motion.div
            initial={{ opacity: 0, y: 8, scale: 0.96 }}
            animate={{ opacity: 1, y: 0, scale: 1 }}
            exit={{ opacity: 0, y: 8, scale: 0.96 }}
            className="absolute left-0 top-[calc(100%+10px)] z-50 w-64 rounded-2xl border border-[#E8ECF4] bg-white p-4 text-left shadow-lift"
          >
            <p className="text-sm font-semibold text-ink">{copy.playAlmostReady}</p>
            <p className="mt-1 text-xs leading-5 text-slate-600">{copy.playAlmostReadyBody}</p>
            <Link
              href="/contact"
              className="mt-3 inline-flex rounded-xl bg-brand px-3 py-2 text-xs font-semibold text-white hover:bg-brand-deep"
              onClick={() => setOpen(false)}
            >
              {copy.notifyMe}
            </Link>
          </motion.div>
        )}
      </AnimatePresence>
    </span>
  );
}

function PlayStoreIcon() {
  return (
    <svg viewBox="0 0 24 24" className="h-8 w-8 shrink-0" aria-hidden>
      <path fill="#EA4335" d="M3.2 2.3 13.4 12 3.2 21.7c-.4-.2-.7-.6-.7-1.1V3.4c0-.5.3-.9.7-1.1z" />
      <path fill="#FBBC04" d="m16.3 9.2-2.9 2.8 2.9 2.8 4.1-2.3c.8-.5.8-1.6 0-2.1l-4.1-1.2z" />
      <path fill="#4285F4" d="M3.2 21.7 13.4 12l2.9 2.8-13.1 6.9z" />
      <path fill="#34A853" d="M16.3 9.2 3.2 2.3l13.1 6.9z" />
    </svg>
  );
}
