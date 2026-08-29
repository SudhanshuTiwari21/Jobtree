"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { motion } from "framer-motion";
import { BrandMark } from "./BrandMark";
import { DownloadButton } from "./DownloadButton";
import { LanguageSwitch } from "./LanguageSwitch";
import { useLanguage } from "./LanguageProvider";
import { commonLabels } from "@/lib/i18n/common";
import { navLabels } from "@/lib/i18n/nav";
import { hiFont } from "@/lib/i18n/utils";
import { nav } from "@/lib/site";

export function SiteHeader() {
  const pathname = usePathname();
  const { lang } = useLanguage();
  const common = commonLabels[lang];
  const labels = navLabels[lang];
  const [open, setOpen] = useState(false);
  const [scrolled, setScrolled] = useState(false);

  useEffect(() => {
    const onScroll = () => setScrolled(window.scrollY > 16);
    onScroll();
    window.addEventListener("scroll", onScroll, { passive: true });
    return () => window.removeEventListener("scroll", onScroll);
  }, []);

  const navItems = nav.map((item) => ({
    ...item,
    label:
      item.href === "/"
        ? labels.home
        : item.href === "/services"
          ? labels.services
          : item.href === "/about"
            ? labels.about
            : labels.contact,
  }));

  return (
    <motion.header
      animate={{
        backgroundColor: scrolled ? "rgba(255, 255, 255, 0.97)" : "rgba(255, 255, 255, 1)",
        boxShadow: scrolled
          ? "0 8px 24px -16px rgba(18, 26, 44, 0.18)"
          : "0 0 0 0 rgba(0,0,0,0)",
        paddingTop: scrolled ? 8 : 14,
        paddingBottom: scrolled ? 8 : 14,
      }}
      className={`sticky top-0 z-40 border-b border-[#E8ECF4] backdrop-blur-xl ${hiFont(lang)}`}
    >
      <div className="mx-auto flex w-full max-w-site items-center justify-between px-5">
        <BrandMark />

        <nav className="hidden items-center gap-1 lg:flex">
          {navItems.map((item) => {
            const active = pathname === item.href;
            return (
              <Link
                key={item.href}
                href={item.href}
                className={`group relative rounded-full px-3.5 py-2 text-[13px] font-semibold transition ${
                  active ? "text-brand" : "text-slate-600 hover:text-ink"
                }`}
              >
                {item.label}
                <span
                  className={`absolute inset-x-3 -bottom-0.5 h-0.5 origin-left rounded-full bg-gold transition-transform ${
                    active ? "scale-x-100" : "scale-x-0 group-hover:scale-x-100"
                  }`}
                />
              </Link>
            );
          })}
        </nav>

        <div className="hidden items-center gap-3 lg:flex">
          <LanguageSwitch />
          <DownloadButton variant="dark" />
        </div>

        <div className="flex items-center gap-2 lg:hidden">
          <LanguageSwitch />
          <motion.button
            type="button"
            whileTap={{ scale: 0.96 }}
            className="rounded-xl border border-[#E8ECF4] px-3 py-2 text-sm font-semibold text-ink"
            aria-expanded={open}
            aria-label="Toggle menu"
            onClick={() => setOpen((v) => !v)}
          >
            {open ? common.close : common.menu}
          </motion.button>
        </div>
      </div>

      {open && (
        <motion.div
          initial={{ opacity: 0, height: 0 }}
          animate={{ opacity: 1, height: "auto" }}
          className="border-t border-[#E8ECF4] bg-white px-5 py-4 lg:hidden"
        >
          <nav className="flex flex-col gap-1">
            {navItems.map((item) => (
              <Link
                key={item.href}
                href={item.href}
                onClick={() => setOpen(false)}
                className="rounded-xl px-3 py-2.5 text-sm font-semibold text-slate-700 hover:bg-slate-50"
              >
                {item.label}
              </Link>
            ))}
          </nav>
          <div className="mt-4">
            <DownloadButton variant="dark" />
          </div>
        </motion.div>
      )}
    </motion.header>
  );
}
