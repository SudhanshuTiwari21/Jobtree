export const site = {
  name: "Jobtree",
  legalName: "JOBTREE TECHNOLOGIES PRIVATE LIMITED",
  tagline: "Hiring platform for salons, wellness spas, and beauty clinics.",
  description:
    "Jobtree helps job owners post roles and hire faster, while job seekers discover verified opportunities across salons, wellness spas, and beauty clinics.",
  url: "https://jobtree.org.in",
  email: "support@jobtree.org.in",
  phoneDisplay: "+91 91490 67934",
  phoneTel: "+919149067934",
  whatsappDisplay: "+91 91490 67934",
  whatsappDigits: "919149067934",
  privacyEffective: "01/08/2026",
  playStoreUrl: "https://play.google.com/store/apps/details?id=com.jobtree.app",
} as const;

export const nav = [
  { href: "/", label: "Home" },
  { href: "/services", label: "Services" },
  { href: "/about", label: "About" },
  { href: "/contact", label: "Contact" },
] as const;

export const legalNav = [
  { href: "/terms", label: "Terms of Service" },
  { href: "/privacy-policy", label: "Privacy Policy" },
  { href: "/refund-policy", label: "Refund Policy" },
  { href: "/delete-account", label: "Delete account" },
] as const;
