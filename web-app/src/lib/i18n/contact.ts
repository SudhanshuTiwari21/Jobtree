import type { Lang } from "./language";

export const contactCopy: Record<
  Lang,
  {
    eyebrow: string;
    title: string;
    subtitle: string;
    sendTitle: string;
    sendBody: string;
    emailLabel: string;
    phoneLabel: string;
    whatsappLabel: string;
    orgLabel: string;
    form: {
      name: string;
      email: string;
      topic: string;
      message: string;
      submit: string;
      footnote: string;
      topics: string[];
      subjectPrefix: string;
      visitor: string;
    };
  }
> = {
  hi: {
    eyebrow: "संपर्क",
    title: "हम मदद के लिए यहाँ हैं",
    subtitle:
      "प्रोडक्ट सपोर्ट, अकाउंट मदद, प्राइवेसी अनुरोध, अर्ली एक्सेस और पार्टनरशिप — सब एक ही टीम को।",
    sendTitle: "संदेश भेजें",
    sendBody: "आपका ईमेल ऐप Jobtree सपोर्ट के पते पर खुल जाएगा।",
    emailLabel: "ईमेल",
    phoneLabel: "फोन",
    whatsappLabel: "WhatsApp",
    orgLabel: "संगठन",
    form: {
      name: "नाम",
      email: "ईमेल",
      topic: "विषय",
      message: "संदेश",
      submit: "ईमेल सपोर्ट",
      footnote: "आपका ईमेल ऐप इस पते पर संदेश के साथ खुलता है:",
      topics: [
        "सामान्य",
        "सैलून ओनर सपोर्ट",
        "जॉब सीकर सपोर्ट",
        "प्राइवेसी / अकाउंट हटाना",
        "अर्ली एक्सेस / सूचित करें",
        "पार्टनरशिप",
      ],
      subjectPrefix: "Jobtree वेबसाइट:",
      visitor: "वेबसाइट विज़िटर",
    },
  },
  en: {
    eyebrow: "Contact",
    title: "We are here to help",
    subtitle:
      "Product support, account help, privacy requests, early-access notes, and partnership enquiries all go to the same team.",
    sendTitle: "Send a message",
    sendBody: "Opens your email app addressed to Jobtree support.",
    emailLabel: "Email",
    phoneLabel: "Phone",
    whatsappLabel: "WhatsApp",
    orgLabel: "Organization",
    form: {
      name: "Name",
      email: "Email",
      topic: "Topic",
      message: "Message",
      submit: "Email support",
      footnote: "Opens your email app with a message to",
      topics: [
        "General",
        "Salon owner support",
        "Job seeker support",
        "Privacy / account deletion",
        "Early access / notify me",
        "Partnerships",
      ],
      subjectPrefix: "Jobtree website:",
      visitor: "Website visitor",
    },
  },
};
