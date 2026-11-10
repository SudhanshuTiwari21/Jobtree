"use client";

import { motion, useReducedMotion } from "framer-motion";
import { useLanguage } from "@/components/LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";
import { hiFont } from "@/lib/i18n/utils";
import { site } from "@/lib/site";

type Props = {
  variant?: "light" | "dark";
  className?: string;
};

export function DownloadButton({ variant = "dark", className = "" }: Props) {
  const { lang } = useLanguage();
  const copy = commonLabels[lang];

  const isLight = variant === "light";
  const reduce = useReducedMotion();

  return (
    <motion.a
      href={site.playStoreUrl}
      target="_blank"
      rel="noopener noreferrer"
      aria-label={copy.downloadOnPlay}
      whileHover={reduce ? undefined : { y: -3, scale: 1.03 }}
      whileTap={reduce ? undefined : { scale: 0.97 }}
      className={`relative inline-flex items-center gap-3 rounded-2xl px-4 py-2.5 ring-1 transition ${
        isLight
          ? "bg-white text-ink ring-white/20"
          : "bg-brand-deep text-white ring-brand-deep/20 shadow-sm"
      } ${className} ${hiFont(lang)}`}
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
    </motion.a>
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
