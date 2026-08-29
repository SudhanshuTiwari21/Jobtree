import type { Lang } from "./language";

export const servicesCopy: Record<
  Lang,
  {
    eyebrow: string;
    title: string;
    subtitle: string;
    ownersKicker: string;
    ownersTitle: string;
    seekersKicker: string;
    seekersTitle: string;
    notTitle: string;
    notBody: string;
    talkToUs: string;
    ownerServices: { title: string; body: string }[];
    seekerServices: { title: string; body: string }[];
  }
> = {
  hi: {
    eyebrow: "सेवाएँ",
    title: "सैलून, वेलनेस स्पा और ब्यूटी क्लिनिक के लिए भर्ती टूल्स",
    subtitle:
      "Jobtree एक मोबाइल भर्ती प्लेटफ़ॉर्म है — जॉब ओनर और जॉब सीकर दोनों के लिए संतुलित टूल्स। यह वेबसाइट प्रोडक्ट, सपोर्ट और कानूनी जानकारी देती है।",
    ownersKicker: "जॉब ओनर",
    ownersTitle: "भर्ती अपने फोन से चलाएँ",
    seekersKicker: "जॉब सीकर",
    seekersTitle: "बिना स्पैम के काम खोजें",
    notTitle: "Jobtree क्या नहीं करता",
    notBody:
      "Jobtree एक मध्यस्थ प्लेटफ़ॉर्म है। हम प्लेसमेंट या भर्ती का परिणाम गारंटी नहीं देते। अनधिकृत प्लेसमेंट फीस भी सपोर्ट नहीं करते। हम दोनों पक्षों को सुरक्षित जुड़ने और भर्ती करने में मदद करते हैं।",
    talkToUs: "हमसे बात करें",
    ownerServices: [
      {
        title: "रोल पोस्टिंग",
        body: "सैलून, वेलनेस स्पा और ब्यूटी क्लिनिक के लिए शहर, शिफ्ट और स्किल के साथ रोल बनाएँ।",
      },
      {
        title: "एप्लिकेंट पाइपलाइन",
        body: "आवेदन देखें, शॉर्टलिस्ट करें और ऐप छोड़े बिना इंटरव्यू तक ले जाएँ।",
      },
      {
        title: "ऐप में चैट",
        body: "हर आवेदन थ्रेड में शॉर्टलिस्ट कैंडिडेट को संदेश भेजें — साफ़ संदर्भ के साथ।",
      },
      {
        title: "मास्क्ड कॉलिंग",
        body: "ऐप से कॉल करें — दोनों पक्ष Jobtree नंबर देखते हैं, व्यक्तिगत नंबर नहीं।",
      },
    ],
    seekerServices: [
      {
        title: "नौकरी खोज",
        body: "सैलून, वेलनेस स्पा और ब्यूटी क्लिनिक में रोल, शहर और शिफ्ट के हिसाब से नौकरियाँ ब्राउज़ करें।",
      },
      {
        title: "प्रोफेशनल प्रोफ़ाइल",
        body: "स्किल, अनुभव, शहर और काम की फोटो जोड़ें ताकि जॉब ओनर जल्दी फिट आंक सकें।",
      },
      {
        title: "आवेदन ट्रैकिंग",
        body: "जॉब ओनर देखे, शॉर्टलिस्ट करे या इंटरव्यू शेड्यूल करे — अपडेट ट्रैक करें।",
      },
      {
        title: "प्राइवेट संपर्क",
        body: "जॉब ओनर जुड़ने पर ही चैट और कॉल। आपका व्यक्तिगत नंबर प्राइवेट रहता है।",
      },
    ],
  },
  en: {
    eyebrow: "Services",
    title: "Hiring tools for salons, wellness spas, and beauty clinics",
    subtitle:
      "Jobtree is a mobile hiring platform with balanced tools for both job owners and job seekers. This website provides product, support, and legal information.",
    ownersKicker: "Job owners",
    ownersTitle: "Run hiring from your phone",
    seekersKicker: "Job seekers",
    seekersTitle: "Find work without spam",
    notTitle: "What Jobtree does not do",
    notBody:
      "Jobtree is an intermediary platform. We do not guarantee placement or hiring outcomes. We also do not support unauthorized placement fees. We help both sides connect and hire safely.",
    talkToUs: "Talk to us",
    ownerServices: [
      {
        title: "Role posting",
        body: "Create roles for salons, wellness spas, and beauty clinics with city, shift, and skill requirements.",
      },
      {
        title: "Applicant pipeline",
        body: "Review applications, shortlist candidates, and move to interview without leaving the app.",
      },
      {
        title: "In-app chat",
        body: "Message shortlisted candidates inside each application thread for clear context.",
      },
      {
        title: "Masked calling",
        body: "Call from the app while both sides see a Jobtree number, not personal numbers.",
      },
    ],
    seekerServices: [
      {
        title: "Job discovery",
        body: "Browse openings by role, city, and shift across salons, wellness spas, and beauty clinics.",
      },
      {
        title: "Professional profile",
        body: "Add skills, experience, city, and work photos so job owners can assess fit quickly.",
      },
      {
        title: "Application tracking",
        body: "Track updates when a job owner views, shortlists, or schedules your interview.",
      },
      {
        title: "Private contact",
        body: "Chat and call only when engaged by a job owner. Your personal number stays private.",
      },
    ],
  },
};
