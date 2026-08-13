"use client";

import Link from "next/link";
import { motion, useReducedMotion } from "framer-motion";

type Props = {
  href: string;
  children: React.ReactNode;
  variant?: "solid" | "ghost" | "light";
  className?: string;
};

export function InteractiveButton({ href, children, variant = "solid", className = "" }: Props) {
  const reduce = useReducedMotion();
  const styles = {
    solid: "bg-white text-brand hover:bg-gold-soft",
    ghost: "border border-white/20 text-white hover:bg-white/10",
    light: "bg-brand text-white hover:bg-brand-deep",
  }[variant];

  return (
    <motion.div
      whileHover={reduce ? undefined : { y: -3, scale: 1.03 }}
      whileTap={reduce ? undefined : { scale: 0.97 }}
      className="inline-flex"
    >
      <Link
        href={href}
        className={`btn-shine relative overflow-hidden rounded-2xl px-5 py-3.5 text-sm font-semibold transition ${styles} ${className}`}
      >
        {children}
      </Link>
    </motion.div>
  );
}
