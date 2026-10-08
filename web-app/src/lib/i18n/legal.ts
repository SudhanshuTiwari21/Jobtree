import { site } from "@/lib/site";
import type { Lang } from "./language";

export type LegalSection = { title: string; body: string };

type LegalPageCopy = {
  title: string;
  subtitle: string;
  sections: LegalSection[];
};

export const termsCopy: Record<Lang, LegalPageCopy> = {
  en: {
    title: "Terms and Conditions",
    subtitle: `Owned and operated by ${site.legalName}`,
    sections: [
      {
        title: "1. Introduction",
        body: `These Terms and Conditions govern the use of the Jobtree mobile application and website ("Platform"), owned and operated by Jobtree Technologies Private Limited.

By accessing or using the Platform, you agree to comply with these Terms. If you do not agree with these Terms, please do not use the Platform.

For the purpose of these Terms:
• "User" refers to any individual or organization accessing the Platform.
• "Job Seeker" refers to individuals searching for employment opportunities.
• "Recruiter/Employer" refers to individuals or organizations posting job opportunities.`,
      },
      {
        title: "2. Purpose of the Platform",
        body: `Jobtree is a digital platform that connects:
• Job seekers looking for employment opportunities.
• Recruiters or businesses seeking to hire employees.

The Platform only facilitates communication and information exchange between users and does not guarantee job placement or hiring.`,
      },
      {
        title: "3. Acceptance of Terms",
        body: `By registering or using Jobtree, you acknowledge that:
• You have read and understood these Terms.
• You agree to comply with all applicable laws and regulations.
• You accept full responsibility for your activities on the Platform.`,
      },
      {
        title: "4. Eligibility",
        body: `To use the Platform, you must:
• Be at least 18 years old.
• Be legally capable of entering into a binding agreement under Indian law.`,
      },
      {
        title: "5. User Responsibilities",
        body: `Users agree that:
• All information provided must be true, accurate, and updated.
• They will not impersonate another individual or company.
• They will use the Platform only for legitimate job-related purposes.`,
      },
      {
        title: "6. Prohibited Activities",
        body: `Users are strictly prohibited from:
• Copying or downloading user data from the Platform.
• Using automated tools, bots, crawlers, or scraping software.
• Posting fraudulent, misleading, or fake job listings.
• Harassing, threatening, or abusing other users.
• Sending spam or promotional messages unrelated to recruitment or job searching.
• Charging job seekers any unauthorized fees and job seekers demanding any money from the employers through Jobtree.

Any violation may result in account suspension or termination.`,
      },
      {
        title: "7. User Account and Security",
        body: `Users are responsible for maintaining the confidentiality of their account credentials.

You must immediately notify Jobtree if:
• Your account is accessed without authorization.
• You suspect misuse of your account.

Jobtree will not be liable for losses caused by unauthorized account use.`,
      },
      {
        title: "8. Accuracy of Information",
        body: `Users must ensure that all information provided, including:
• Resumes
• Job descriptions
• Company information
is accurate and not misleading.

Jobtree reserves the right to remove or suspend accounts containing false or outdated information.`,
      },
      {
        title: "9. Platform Role (Important Disclaimer)",
        body: `Jobtree acts only as an intermediary platform connecting employers and job seekers.

Jobtree does not:
• Guarantee employment.
• Guarantee candidate selection.
• Verify all employers or candidates.

Users must conduct their own due diligence before accepting job offers or making hiring decisions.`,
      },
      {
        title: "10. Third-Party Links",
        body: `The Platform may contain links to third-party websites.
Jobtree is not responsible for the content, services, or privacy practices of those websites.`,
      },
      {
        title: "11. Payments and Refund Policy",
        body: `Some services on the Platform may require payment.

Key payment terms:
• Payments must be made in advance.
• Fees once paid are non-refundable unless stated otherwise.
• All applicable taxes including GST may apply.

See also our Refund Policy page for a short summary.`,
      },
      {
        title: "12. Limitation of Liability",
        body: `To the maximum extent permitted by law, Jobtree shall not be liable for:
• Loss of business opportunities
• Loss of data
• Employment decisions made by users
• Any indirect or consequential damages`,
      },
      {
        title: "13. Privacy",
        body: `User data will be handled according to Jobtree's Privacy Policy.

By using the Platform, you consent to the collection and use of your data for:
• Job matching
• Notifications
• Platform improvements`,
      },
      {
        title: "14. Intellectual Property",
        body: `All content on the Platform including:
• Logos
• Designs
• Databases
• Software
is the intellectual property of Jobtree and may not be copied, reproduced, or distributed without written permission.`,
      },
      {
        title: "15. Suspension or Termination",
        body: `Jobtree reserves the right to:
• Suspend
• Restrict
• Terminate
any user account that violates these Terms.`,
      },
      {
        title: "16. Changes to Terms",
        body: `Jobtree may update these Terms from time to time.
Continued use of the Platform after updates constitutes acceptance of the revised Terms.`,
      },
      {
        title: "17. Governing Law",
        body: `These Terms are governed by the laws of India.
Any disputes shall be subject to the jurisdiction of courts located in India.`,
      },
      {
        title: "18. Contact Information",
        body: `For support or complaints, please contact:
Email: ${site.email}
Phone / WhatsApp: ${site.phoneDisplay}`,
      },
    ],
  },
  hi: {
    title: "सेवा की शर्तें और नियम",
    subtitle: `${site.legalName} के स्वामित्व और संचालन में`,
    sections: [
      {
        title: "1. परिचय",
        body: `ये सेवा की शर्तें और नियम Jobtree मोबाइल ऐप और वेबसाइट ("प्लेटफ़ॉर्म") के उपयोग को नियंत्रित करते हैं, जो Jobtree Technologies Private Limited के स्वामित्व और संचालन में है।

प्लेटफ़ॉर्म का उपयोग करके आप इन शर्तों का पालन करने के लिए सहमत होते हैं। यदि आप सहमत नहीं हैं, तो प्लेटफ़ॉर्म का उपयोग न करें।

इन शर्तों में:
• "उपयोगकर्ता" — प्लेटफ़ॉर्म का उपयोग करने वाला कोई भी व्यक्ति या संगठन।
• "जॉब सीकर" — रोज़गार खोजने वाले व्यक्ति।
• "रिक्रूटर/नियोक्ता" — नौकरी पोस्ट करने वाले व्यक्ति या संगठन।`,
      },
      {
        title: "2. प्लेटफ़ॉर्म का उद्देश्य",
        body: `Jobtree एक डिजिटल प्लेटफ़ॉर्म है जो जोड़ता है:
• रोज़गार खोजने वाले जॉब सीकर।
• कर्मचारी भर्ती करने वाले रिक्रूटर या व्यवसाय।

प्लेटफ़ॉर्म केवल उपयोगकर्ताओं के बीच संचार और जानकारी साझा करने की सुविधा देता है। नौकरी या भर्ती की गारंटी नहीं देता।`,
      },
      {
        title: "3. शर्तों की स्वीकृति",
        body: `Jobtree पर पंजीकरण या उपयोग करके आप स्वीकार करते हैं कि:
• आपने इन शर्तों को पढ़ और समझ लिया है।
• आप सभी लागू कानूनों का पालन करेंगे।
• प्लेटफ़ॉर्म पर आपकी गतिविधियों की पूरी जिम्मेदारी आपकी है।`,
      },
      {
        title: "4. पात्रता",
        body: `प्लेटफ़ॉर्म का उपयोग करने के लिए:
• आपकी आयु कम से कम 18 वर्ष होनी चाहिए।
• भारतीय कानून के तहत बाध्यकारी समझौता करने की कानूनी क्षमता होनी चाहिए।`,
      },
      {
        title: "5. उपयोगकर्ता की जिम्मेदारियाँ",
        body: `उपयोगकर्ता सहमत हैं कि:
• दी गई सभी जानकारी सत्य, सटीक और अद्यतन होगी।
• किसी अन्य व्यक्ति या कंपनी का प्रतिरूपण नहीं करेंगे।
• प्लेटफ़ॉर्म का उपयोग केवल वैध नौकरी-संबंधी उद्देश्यों के लिए करेंगे।`,
      },
      {
        title: "6. निषिद्ध गतिविधियाँ",
        body: `उपयोगकर्ताओं को सख्ती से निषिद्ध है:
• प्लेटफ़ॉर्म से उपयोगकर्ता डेटा कॉपी या डाउनलोड करना।
• बॉट, क्रॉलर या स्क्रैपिंग सॉफ़्टवेयर का उपयोग।
• धोखाधड़ी, भ्रामक या नकली नौकरी पोस्ट करना।
• अन्य उपयोगकर्ताओं को परेशान, धमकाना या अपमानित करना।
• भर्ती/नौकरी खोज से असंबंधित स्पैम या प्रचार संदेश भेजना।
• जॉब सीकर से अनधिकृत फीस लेना या जॉब सीकर का नियोक्ताओं से Jobtree के माध्यम से पैसे मांगना।

उल्लंघन पर खाता निलंबित या समाप्त किया जा सकता है।`,
      },
      {
        title: "7. खाता और सुरक्षा",
        body: `खाते की साख की गोपनीयता बनाए रखने की जिम्मेदारी उपयोगकर्ता की है।

Jobtree को तुरंत सूचित करें यदि:
• आपका खाता बिना अनुमति के एक्सेस किया गया।
• खाते का दुरुपयोग संदेह है।

अनधिकृत उपयोग से हुए नुकसान के लिए Jobtree उत्तरदायी नहीं होगा।`,
      },
      {
        title: "8. जानकारी की सटीकता",
        body: `उपयोगकर्ता सुनिश्चित करें कि सभी जानकारी — रिज़्यूमे, नौकरी विवरण, कंपनी जानकारी — सटीक और भ्रामक न हो।

झूठी या पुरानी जानकारी वाले खाते हटाने या निलंबित करने का अधिकार Jobtree को है।`,
      },
      {
        title: "9. प्लेटफ़ॉर्म की भूमिका (महत्वपूर्ण)",
        body: `Jobtree केवल नियोक्ताओं और जॉब सीकर को जोड़ने वाला मध्यस्थ प्लेटफ़ॉर्म है।

Jobtree यह गारंटी नहीं देता:
• रोज़गार।
• कैंडिडेट चयन।
• सभी नियोक्ताओं या कैंडिडेट की पूर्ण सत्यापन।

नौकरी स्वीकार करने या भर्ती निर्णय लेने से पहले अपनी जाँच करें।`,
      },
      {
        title: "10. तृतीय-पक्ष लिंक",
        body: `प्लेटफ़ॉर्म पर तृतीय-पक्ष वेबसाइटों के लिंक हो सकते हैं।
उन वेबसाइटों की सामग्री, सेवाएँ या प्राइवेसी प्रथाओं के लिए Jobtree उत्तरदायी नहीं है।`,
      },
      {
        title: "11. भुगतान और रिफंड नीति",
        body: `कुछ सेवाओं के लिए भुगतान आवश्यक हो सकता है।

मुख्य शर्तें:
• भुगतान अग्रिम किया जाना चाहिए।
• शुल्क, जहाँ अन्यथा न कहा गया हो, वापसी योग्य नहीं।
• GST सहित लागू कर लागू हो सकते हैं।

संक्षिप्त सारांश के लिए रिफंड नीति पेज देखें।`,
      },
      {
        title: "12. दायित्व की सीमा",
        body: `कानून की अनुमत अधिकतम सीमा तक Jobtree उत्तरदायी नहीं होगा:
• व्यावसायिक अवसरों की हानि
• डेटा की हानि
• उपयोगकर्ताओं के रोज़गार निर्णय
• कोई भी अप्रत्यक्ष या परिणामी नुकसान`,
      },
      {
        title: "13. प्राइवेसी",
        body: `उपयोगकर्ता डेटा Jobtree की प्राइवेसी नीति के अनुसार संभाला जाएगा।

प्लेटफ़ॉर्म का उपयोग करके आप डेटा संग्रह और उपयोग के लिए सहमत हैं:
• नौकरी मिलान
• सूचनाएँ
• प्लेटफ़ॉर्म सुधार`,
      },
      {
        title: "14. बौद्धिक संपदा",
        body: `प्लेटफ़ॉर्म पर सभी सामग्री — लोगो, डिज़ाइन, डेटाबेस, सॉफ़्टवेयर — Jobtree की बौद्धिक संपदा है और बिना लिखित अनुमति कॉपी, पुनर्प्रकाशित या वितरित नहीं की जा सकती।`,
      },
      {
        title: "15. निलंबन या समाप्ति",
        body: `Jobtree को अधिकार है कि वह इन शर्तों का उल्लंघन करने वाले किसी भी खाते को:
• निलंबित
• प्रतिबंधित
• समाप्त
कर सके।`,
      },
      {
        title: "16. शर्तों में परिवर्तन",
        body: `Jobtree समय-समय पर इन शर्तों को अपडेट कर सकता है।
अपडेट के बाद प्लेटफ़ॉर्म का निरंतर उपयोग संशोधित शर्तों की स्वीकृति माना जाएगा।`,
      },
      {
        title: "17. शासी कानून",
        body: `ये शर्तें भारत के कानूनों के अधीन हैं।
कोई भी विवाद भारत में स्थित अदालतों के अधिकार क्षेत्र में होगा।`,
      },
      {
        title: "18. संपर्क जानकारी",
        body: `सपोर्ट या शिकायत के लिए:
ईमेल: ${site.email}
फोन / WhatsApp: ${site.phoneDisplay}`,
      },
    ],
  },
};

export const privacyCopy: Record<Lang, LegalPageCopy> = {
  en: {
    title: "Privacy Policy",
    subtitle: `Effective Date: ${site.privacyEffective}`,
    sections: [
      {
        title: "1. Introduction",
        body: `Welcome to Jobtree ("Platform"), owned and operated by Jobtree Technologies Private Limited ("we", "our", or "us").

This Privacy Policy explains how we collect, use, store, and protect your personal information when you use the Jobtree mobile application, website, or services.

By using the Platform, you consent to the collection and use of your information in accordance with this Privacy Policy.`,
      },
      {
        title: "2. Information We Collect",
        body: `We may collect the following types of information:

a) Personal Information
When you create an account or use the Platform, we may collect:
• Name
• Phone number
• Email address
• Location (city/state)
• Resume/CV
• Employment history
• Skills and qualifications
• Profile photo (optional)
• Work Photos (optional)
• Business Photos (optional)

b) Recruiter / Business / Organization Information
If you are an employer or recruiter, we may collect:
• Business / Company name
• Business address
• Contact details
• Job listings posted
• Hiring preferences

c) Device & Technical Information
When you use the Platform, we may automatically collect:
• Device type
• IP address
• App version
• Operating system
• Usage activity within the app`,
      },
      {
        title: "3. How We Use Your Information",
        body: `Your information may be used for the following purposes:
• To create and manage user accounts
• To match job seekers with suitable job opportunities
• To allow recruiters to contact job seekers
• To send job alerts, notifications, and updates
• To improve the performance and functionality of the Platform
• To prevent fraud or misuse of the Platform
• To comply with legal requirements`,
      },
      {
        title: "4. Sharing of Information",
        body: `We may share your information in the following cases:

With Recruiters / Employers
Your profile and resume may be shared with employers or recruiters who post jobs relevant to your profile.

With Service Providers
We may share limited information with trusted service providers who assist us in:
• Hosting
• Analytics
• Messaging services
• Payment processing
• Voice / call-masking providers (so salon owners and job seekers can call without sharing personal numbers)

Legal Requirements
We may disclose your information if required by law, court order, or government authorities.`,
      },
      {
        title: "5. Data Security",
        body: `We take reasonable security measures to protect your personal data from:
• Unauthorized access
• Data breaches
• Loss or misuse of information

However, no digital platform can guarantee 100% security.`,
      },
      {
        title: "6. Your Rights",
        body: `You have the right to:
• Access your personal data
• Update or correct your information
• Delete your account
• Withdraw consent for communication

To request account and data deletion, visit ${site.url}/delete-account or email ${site.email}.
You can also manage preferences through your account settings or by contacting us.`,
      },
      {
        title: "7. Data Retention",
        body: `We retain your personal data only as long as necessary to:
• Provide services
• Maintain legal compliance
• Improve the Platform

Once data is no longer required, it may be deleted or anonymized.`,
      },
      {
        title: "8. Cookies & Tracking",
        body: `The Platform may use cookies or similar technologies to:
• Improve user experience
• Analyze platform usage
• Provide personalized recommendations

You can control cookies through your device settings.`,
      },
      {
        title: "9. Third-Party Links",
        body: `The Platform may contain links to third-party websites or services.
We are not responsible for the privacy practices of those third parties.`,
      },
      {
        title: "10. Children's Privacy",
        body: `Jobtree services are intended for individuals 18 years or older.
We do not knowingly collect personal data from minors.`,
      },
      {
        title: "11. Changes to Privacy Policy",
        body: `We may update this Privacy Policy from time to time.
Updated policies will be posted on the Platform, and continued use of the Platform indicates acceptance of the updated policy.`,
      },
      {
        title: "12. Contact Information",
        body: `If you have any questions or complaints regarding this Privacy Policy, please contact us at:
Email: ${site.email}
Phone / WhatsApp: ${site.phoneDisplay}`,
      },
    ],
  },
  hi: {
    title: "प्राइवेसी नीति",
    subtitle: `प्रभावी तिथि: ${site.privacyEffective}`,
    sections: [
      {
        title: "1. परिचय",
        body: `Jobtree ("प्लेटफ़ॉर्म") में आपका स्वागत है — Jobtree Technologies Private Limited ("हम") के स्वामित्व और संचालन में।

यह प्राइवेसी नीति बताती है कि Jobtree मोबाइल ऐप, वेबसाइट या सेवाओं का उपयोग करते समय हम आपकी व्यक्तिगत जानकारी कैसे संग्रहीत, उपयोग, संग्रह और सुरक्षा करते हैं।

प्लेटफ़ॉर्म का उपयोग करके आप इस नीति के अनुसार जानकारी संग्रह और उपयोग के लिए सहमत होते हैं।`,
      },
      {
        title: "2. हम कौन सी जानकारी संग्रहीत करते हैं",
        body: `हम निम्न प्रकार की जानकारी संग्रहीत कर सकते हैं:

a) व्यक्तिगत जानकारी
खाता बनाने या प्लेटफ़ॉर्म उपयोग करने पर:
• नाम
• फोन नंबर
• ईमेल पता
• स्थान (शहर/राज्य)
• रिज़्यूमे/CV
• रोज़गार इतिहास
• स्किल और योग्यता
• प्रोफ़ाइल फोटो (वैकल्पिक)
• काम की फोटो (वैकल्पिक)
• व्यवसाय की फोटो (वैकल्पिक)

b) रिक्रूटर / व्यवसाय / संगठन की जानकारी
नियोक्ता या रिक्रूटर के लिए:
• व्यवसाय / कंपनी का नाम
• व्यवसाय का पता
• संपर्क विवरण
• पोस्ट की गई नौकरी सूची
• भर्ती प्राथमिकताएँ

c) डिवाइस और तकनीकी जानकारी
• डिवाइस प्रकार
• IP पता
• ऐप संस्करण
• ऑपरेटिंग सिस्टम
• ऐप में उपयोग गतिविधि`,
      },
      {
        title: "3. जानकारी का उपयोग",
        body: `आपकी जानकारी इन उद्देश्यों के लिए उपयोग की जा सकती है:
• उपयोगकर्ता खाते बनाना और प्रबंधित करना
• जॉब सीकर को उपयुक्त नौकरियों से मिलाना
• रिक्रूटर को जॉब सीकर से संपर्क करने की अनुमति
• नौकरी अलर्ट, सूचनाएँ और अपडेट भेजना
• प्लेटफ़ॉर्म का प्रदर्शन और कार्यक्षमता सुधारना
• धोखाधड़ी या दुरुपयोग रोकना
• कानूनी आवश्यकताओं का पालन`,
      },
      {
        title: "4. जानकारी साझा करना",
        body: `हम आपकी जानकारी इन मामलों में साझा कर सकते हैं:

रिक्रूटर / नियोक्ताओं के साथ
आपकी प्रोफ़ाइल और रिज़्यूमे उन नियोक्ताओं या रिक्रूटरों के साथ साझा हो सकती है जो आपकी प्रोफ़ाइल से मेल खाती नौकरियाँ पोस्ट करते हैं।

सेवा प्रदाताओं के साथ
हम विश्वसनीय सेवा प्रदाताओं के साथ सीमित जानकारी साझा कर सकते हैं:
• होस्टिंग
• एनालिटिक्स
• मैसेजिंग सेवाएँ
• भुगतान प्रसंस्करण
• वॉयस / कॉल-मास्किंग प्रदाता (व्यक्तिगत नंबर साझा किए बिना कॉल के लिए)

कानूनी आवश्यकताएँ
कानून, अदालत के आदेश या सरकारी अधिकारियों की आवश्यकता पर जानकारी दी जा सकती है।`,
      },
      {
        title: "5. डेटा सुरक्षा",
        body: `हम आपके व्यक्तिगत डेटा की सुरक्षा के लिए उचित कदम उठाते हैं:
• अनधिकृत एक्सेस
• डेटा उल्लंघन
• जानकारी की हानि या दुरुपयोग

हालाँकि, कोई भी डिजिटल प्लेटफ़ॉर्म 100% सुरक्षा की गारंटी नहीं दे सकता।`,
      },
      {
        title: "6. आपके अधिकार",
        body: `आपको अधिकार है:
• अपना व्यक्तिगत डेटा देखने का
• जानकारी अपडेट या सुधारने का
• खाता हटाने का
• संचार की सहमति वापस लेने का

खाता और डेटा हटाने का अनुरोध करने के लिए ${site.url}/delete-account पर जाएँ या ${site.email} पर ईमेल करें।
इन्हें खाता सेटिंग्स या हमसे संपर्क करके भी प्रबंधित कर सकते हैं।`,
      },
      {
        title: "7. डेटा संग्रहण",
        body: `हम व्यक्तिगत डेटा केवल आवश्यक अवधि तक रखते हैं:
• सेवाएँ प्रदान करने के लिए
• कानूनी अनुपालन बनाए रखने के लिए
• प्लेटफ़ॉर्म सुधारने के लिए

आवश्यकता समाप्त होने पर डेटा हटाया या अनाम किया जा सकता है।`,
      },
      {
        title: "8. कुकीज़ और ट्रैकिंग",
        body: `प्लेटफ़ॉर्म कुकीज़ या समान तकनीकों का उपयोग कर सकता है:
• उपयोगकर्ता अनुभव सुधारने के लिए
• प्लेटफ़ॉर्म उपयोग का विश्लेषण
• व्यक्तिगत सुझाव देने के लिए

कुकीज़ डिवाइस सेटिंग्स से प्रबंधित कर सकते हैं।`,
      },
      {
        title: "9. तृतीय-पक्ष लिंक",
        body: `प्लेटफ़ॉर्म पर तृतीय-पक्ष वेबसाइटों या सेवाओं के लिंक हो सकते हैं।
उन तृतीय पक्षों की प्राइवेसी प्रथाओं के लिए हम उत्तरदायी नहीं हैं।`,
      },
      {
        title: "10. बच्चों की प्राइवेसी",
        body: `Jobtree सेवाएँ 18 वर्ष या अधिक व्यक्तियों के लिए हैं।
हम जानबूझकर नाबालिगों से व्यक्तिगत डेटा संग्रहीत नहीं करते।`,
      },
      {
        title: "11. प्राइवेसी नीति में परिवर्तन",
        body: `हम समय-समय पर इस नीति को अपडेट कर सकते हैं।
अपडेट प्लेटफ़ॉर्म पर पोस्ट किए जाएंगे; निरंतर उपयोग अपडेट की स्वीकृति माना जाएगा।`,
      },
      {
        title: "12. संपर्क जानकारी",
        body: `इस प्राइवेसी नीति के बारे में प्रश्न या शिकायत के लिए:
ईमेल: ${site.email}
फोन / WhatsApp: ${site.phoneDisplay}`,
      },
    ],
  },
};

export const refundCopy: Record<Lang, LegalPageCopy> = {
  en: {
    title: "Refund Policy",
    subtitle: "How payments and refunds work on Jobtree",
    sections: [
      {
        title: "1. Overview",
        body: `Some Jobtree services may be paid (for example, hiring or visibility features). This Refund Policy explains when fees are refundable.

This page should be read with our Terms of Service.`,
      },
      {
        title: "2. When fees are charged",
        body: `Paid features, if offered, are described in the app before you pay. Payments must be made in advance. Applicable taxes including GST may apply.`,
      },
      {
        title: "3. Refunds",
        body: `Fees once paid are non-refundable unless:
• We are required to refund you under applicable Indian law, or
• We have stated otherwise for a specific paid feature, or
• A payment was charged in error due to a technical fault on our side.

Jobtree does not refund fees because a hire was not made. The Platform is an intermediary and does not guarantee employment or candidate selection.`,
      },
      {
        title: "4. How to request a review",
        body: `Email ${site.email} with your registered phone number, payment reference, and reason. We will review genuine billing errors.`,
      },
    ],
  },
  hi: {
    title: "रिफंड नीति",
    subtitle: "Jobtree पर भुगतान और रिफंड कैसे काम करते हैं",
    sections: [
      {
        title: "1. अवलोकन",
        body: `कुछ Jobtree सेवाएँ भुगतान योग्य हो सकती हैं (उदाहरण: भर्ती या विज़िबिलिटी फीचर्स)। यह रिफंड नीति बताती है कि शुल्क कब वापसी योग्य हैं।

इस पेज को हमारी सेवा की शर्तों के साथ पढ़ें।`,
      },
      {
        title: "2. शुल्क कब लगता है",
        body: `भुगतान योग्य फीचर्स, यदि उपलब्ध, भुगतान से पहले ऐप में बताए जाते हैं। भुगतान अग्रिम किया जाना चाहिए। GST सहित लागू कर लागू हो सकते हैं।`,
      },
      {
        title: "3. रिफंड",
        body: `एक बार भुगतान किया शुल्क वापसी योग्य नहीं, सिवाय:
• लागू भारतीय कानून के तहत रिफंड आवश्यक हो, या
• किसी विशिष्ट फीचर के लिए हम अन्यथा कहें, या
• हमारी तकनीकी त्रुटि से गलत भुगतान लिया गया हो।

भर्ती न होने पर Jobtree शुल्क वापस नहीं करता। प्लेटफ़ॉर्म मध्यस्थ है — रोज़गार या कैंडिडेट चयन की गारंटी नहीं देता।`,
      },
      {
        title: "4. समीक्षा का अनुरोध कैसे करें",
        body: `पंजीकृत फोन नंबर, भुगतान संदर्भ और कारण के साथ ${site.email} पर ईमेल करें। हम वास्तविक बिलिंग त्रुटियों की समीक्षा करेंगे।`,
      },
    ],
  },
};
