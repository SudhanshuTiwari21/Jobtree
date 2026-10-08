import { site } from "@/lib/site";
import type { Lang } from "./language";

export type DeleteAccountCopy = {
  title: string;
  subtitle: string;
  eyebrow: string;
  howTitle: string;
  howSteps: string[];
  emailCta: string;
  whatDeletedTitle: string;
  whatDeleted: string[];
  retainedTitle: string;
  retainedBody: string;
  timelineTitle: string;
  timelineBody: string;
  noteTitle: string;
  noteBody: string;
};

export const deleteAccountCopy: Record<Lang, DeleteAccountCopy> = {
  en: {
    eyebrow: "Privacy",
    title: "Request account & data deletion",
    subtitle:
      "Use this page to ask Jobtree to delete your account and associated personal data. This link is also used for Google Play account-deletion requirements.",
    howTitle: "How to request deletion",
    howSteps: [
      `Send an email to ${site.email} with the subject “Account deletion request”.`,
      "Include the phone number registered on your Jobtree account (with country code, e.g. +91XXXXXXXXXX).",
      "Optionally include your name and whether you used the app as a Job Seeker, Salon Owner, or both.",
      "We will verify the request and process deletion. You will receive a confirmation email when it is complete.",
    ],
    emailCta: "Email deletion request",
    whatDeletedTitle: "What we delete",
    whatDeleted: [
      "Your account profile (name, phone, city, role preferences, photos, and related profile fields)",
      "Job applications and in-app chat history tied to your account",
      "Device / push tokens linked to your account",
      "Salon profile and job posts you created (if you are a salon owner), where required for full account closure",
    ],
    retainedTitle: "What we may retain",
    retainedBody:
      "We may keep limited records required by law or for fraud prevention (for example support tickets, security logs, or anonymized analytics) for a limited period. These are not used to continue providing you the Jobtree service.",
    timelineTitle: "How long it takes",
    timelineBody:
      "We aim to complete verified deletion requests within 30 days. Complex cases (e.g. open disputes or legal holds) may take longer; we will tell you if that applies.",
    noteTitle: "Before you delete",
    noteBody:
      "Account deletion is permanent. You will need to register again with a new OTP login if you return to Jobtree later.",
  },
  hi: {
    eyebrow: "प्राइवेसी",
    title: "खाता और डेटा हटाने का अनुरोध",
    subtitle:
      "अपना Jobtree खाता और जुड़ा व्यक्तिगत डेटा हटाने के लिए इस पेज का उपयोग करें। यह लिंक Google Play की खाता-हटाने की आवश्यकता के लिए भी है।",
    howTitle: "हटाने का अनुरोध कैसे करें",
    howSteps: [
      `${site.email} पर ईमेल भेजें, विषय रखें: “Account deletion request”.`,
      "अपने Jobtree खाते में रजिस्टर्ड फ़ोन नंबर लिखें (देश कोड सहित, जैसे +91XXXXXXXXXX)।",
      "वैकल्पिक: अपना नाम और भूमिका (Job Seeker / Salon Owner / दोनों) बताएं।",
      "हम अनुरोध सत्यापित कर हटाने की प्रक्रिया पूरी करेंगे। पूरा होने पर पुष्टि ईमेल भेजी जाएगी।",
    ],
    emailCta: "हटाने का अनुरोध ईमेल करें",
    whatDeletedTitle: "हम क्या हटाते हैं",
    whatDeleted: [
      "आपकी प्रोफ़ाइल (नाम, फ़ोन, शहर, भूमिका, फ़ोटो और संबंधित फ़ील्ड)",
      "आपके खाते से जुड़ी जॉब अर्जियाँ और इन-ऐप चैट",
      "डिवाइस / पुश टोकन",
      "सैलून प्रोफ़ाइल और आपके द्वारा बनाई गई जॉब पोस्ट (यदि आप ओनर हैं), जहाँ पूरा खाता बंद करना ज़रूरी हो",
    ],
    retainedTitle: "क्या रखा जा सकता है",
    retainedBody:
      "कानून या धोखाधड़ी रोकथाम के लिए सीमित रिकॉर्ड (जैसे सपोर्ट टिकट, सुरक्षा लॉग, या अनाम एनालिटिक्स) कुछ समय रखे जा सकते हैं। इनका उपयोग Jobtree सेवा जारी रखने के लिए नहीं किया जाता।",
    timelineTitle: "कितना समय लगता है",
    timelineBody:
      "सत्यापित अनुरोध आमतौर पर 30 दिनों में पूरे होते हैं। जटिल मामलों में अधिक समय लग सकता है; हम आपको बताएंगे।",
    noteTitle: "हटाने से पहले",
    noteBody:
      "खाता हटाना स्थायी है। बाद में Jobtree उपयोग करने के लिए फिर से OTP से रजिस्टर करना होगा।",
  },
};

export const deleteAccountMailto = `mailto:${site.email}?subject=${encodeURIComponent(
  "Account deletion request",
)}&body=${encodeURIComponent(
  "Please delete my Jobtree account and associated personal data.\n\nRegistered phone (with country code):\n+91\n\nRole (Seeker / Owner / Both):\n\nFull name (optional):\n",
)}`;
