import type { Lang } from "./language";

export const aboutCopy: Record<
  Lang,
  {
    eyebrow: string;
    title: string;
    subtitle: string;
    companyTitle: string;
    legalNameLabel: string;
    supportLabel: string;
    contact: string;
    values: { title: string; body: string }[];
  }
> = {
  hi: {
    eyebrow: "हमारे बारे में",
    title: "भारत में ब्यूटी भर्ती के लिए बना",
    subtitle:
      "Jobtree Technologies Private Limited जॉब ओनर को तेज़ी से भर्ती करने और जॉब सीकर को सैलून, वेलनेस स्पा और ब्यूटी क्लिनिक में बेहतर अवसर खोजने में मदद करता है।",
    companyTitle: "कंपनी",
    legalNameLabel: "कानूनी नाम",
    supportLabel: "सपोर्ट",
    contact: "संपर्क",
    values: [
      {
        title: "संतुलित मार्केटप्लेस",
        body: "जॉब ओनर और जॉब सीकर दोनों को समान प्रोडक्ट फोकस और साफ़ वर्कफ़्लो के साथ सपोर्ट।",
      },
      {
        title: "प्राइवेसी पहले",
        body: "OTP लॉगिन, ऐप में चैट और मास्क्ड कॉल — व्यक्तिगत नंबर सुरक्षित रहते हैं।",
      },
      {
        title: "ब्यूटी भर्ती फोकस",
        body: "भारत में सैलून, वेलनेस स्पा और ब्यूटी क्लिनिक के लिए विशेष बनाया गया।",
      },
    ],
  },
  en: {
    eyebrow: "About",
    title: "Built for beauty hiring in India",
    subtitle:
      "Jobtree Technologies Private Limited helps job owners hire faster and helps job seekers find better opportunities across salons, wellness spas, and beauty clinics.",
    companyTitle: "Company",
    legalNameLabel: "Legal name",
    supportLabel: "Support",
    contact: "Contact",
    values: [
      {
        title: "Balanced marketplace",
        body: "We support both job owners and job seekers with equal product focus and clear workflows.",
      },
      {
        title: "Privacy first",
        body: "OTP login, in-app chat, and masked calls keep personal numbers protected until users choose otherwise.",
      },
      {
        title: "Beauty hiring focused",
        body: "Built specifically for salons, wellness spas, and beauty clinics in India.",
      },
    ],
  },
};
