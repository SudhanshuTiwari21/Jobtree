import type { Lang } from "./language";

export const navLabels: Record<Lang, { home: string; services: string; about: string; contact: string }> = {
  hi: {
    home: "होम",
    services: "सेवाएँ",
    about: "हमारे बारे में",
    contact: "संपर्क",
  },
  en: {
    home: "Home",
    services: "Services",
    about: "About",
    contact: "Contact",
  },
};
