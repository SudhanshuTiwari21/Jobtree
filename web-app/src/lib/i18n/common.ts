import type { Lang } from "./language";

export const commonLabels: Record<
  Lang,
  {
    menu: string;
    close: string;
    comingSoon: string;
    getItOn: string;
    downloadOnPlay: string;
    playAlmostReady: string;
    playAlmostReadyBody: string;
    notifyMe: string;
    footerCompany: string;
    footerLegal: string;
    footerContact: string;
    footerTagline: string;
    footerCopyrightSuffix: string;
    whatsapp: string;
    legalNav: { terms: string; privacy: string; refund: string; deleteAccount: string };
    legalEyebrow: string;
    legalLinks: { terms: string; privacy: string; refund: string; deleteAccount: string; contact: string };
    notFoundEyebrow: string;
    notFoundTitle: string;
    notFoundBody: string;
    notFoundCta: string;
  }
> = {
  hi: {
    menu: "मेन्यू",
    close: "बंद",
    comingSoon: "जल्द आ रहा है",
    getItOn: "डाउनलोड करें",
    downloadOnPlay: "Google Play पर Jobtree डाउनलोड करें",
    playAlmostReady: "Google Play पर उपलब्ध",
    playAlmostReadyBody: "Android ऐप Google Play पर लाइव है — अभी डाउनलोड करें।",
    notifyMe: "मुझे सूचित करें",
    footerCompany: "कंपनी",
    footerLegal: "कानूनी",
    footerContact: "संपर्क",
    footerTagline: "सैलून भर्ती — भारत के लिए बना।",
    footerCopyrightSuffix: "भारत में ब्यूटी भर्ती के लिए बना।",
    whatsapp: "WhatsApp",
    legalNav: {
      terms: "सेवा की शर्तें",
      privacy: "प्राइवेसी नीति",
      refund: "रिफंड नीति",
      deleteAccount: "खाता हटाएँ",
    },
    legalEyebrow: "कानूनी",
    legalLinks: {
      terms: "शर्तें",
      privacy: "प्राइवेसी",
      refund: "रिफंड",
      deleteAccount: "खाता हटाएँ",
      contact: "संपर्क",
    },
    notFoundEyebrow: "404",
    notFoundTitle: "पेज नहीं मिला",
    notFoundBody: "यह लिंक Jobtree वेबसाइट पर मौजूद नहीं है।",
    notFoundCta: "होम पर वापस",
  },
  en: {
    menu: "Menu",
    close: "Close",
    comingSoon: "Coming soon",
    getItOn: "GET IT ON",
    downloadOnPlay: "Download Jobtree on Google Play",
    playAlmostReady: "Available on Google Play",
    playAlmostReadyBody: "The Android app is live on Google Play — download it now.",
    notifyMe: "Notify me",
    footerCompany: "Company",
    footerLegal: "Legal",
    footerContact: "Contact",
    footerTagline: "Salon hiring, built for India.",
    footerCopyrightSuffix: "Salon hiring, built for India.",
    whatsapp: "WhatsApp",
    legalNav: {
      terms: "Terms of Service",
      privacy: "Privacy Policy",
      refund: "Refund Policy",
      deleteAccount: "Delete account",
    },
    legalEyebrow: "Legal",
    legalLinks: {
      terms: "Terms",
      privacy: "Privacy",
      refund: "Refunds",
      deleteAccount: "Delete account",
      contact: "Contact",
    },
    notFoundEyebrow: "404",
    notFoundTitle: "Page not found",
    notFoundBody: "That link does not exist on the Jobtree website.",
    notFoundCta: "Back to home",
  },
};
