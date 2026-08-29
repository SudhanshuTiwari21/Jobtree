import type { Lang } from "./language";

export function hiFont(lang: Lang) {
  return lang === "hi" ? "font-[family-name:var(--font-devanagari)]" : "";
}
