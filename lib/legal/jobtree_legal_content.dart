/// Final Jobtree Terms & Conditions and Privacy Policy (EN + HI).
/// Contact: support@jobtree.org.in · Effective privacy date: 01/08/2026

class LegalSection {
  final String title;
  final String body;
  const LegalSection(this.title, this.body);
}

class JobtreeLegalContent {
  static const supportEmail = 'support@jobtree.org.in';
  static const supportWhatsAppDisplay = '+91 91490 67934';
  static const supportWhatsAppDigits = '919149067934';
  static const supportPhoneTel = '+919149067934';
  static const privacyEffectiveDate = '01/08/2026';
  static const deleteAccountUrl = 'https://jobtree.org.in/delete-account';

  static Uri get supportEmailUri =>
      Uri.parse('mailto:$supportEmail?subject=${Uri.encodeComponent('Jobtree Support')}');

  static Uri get deleteAccountUri => Uri.parse(deleteAccountUrl);

  static Uri get supportWhatsAppUri =>
      Uri.parse('https://wa.me/$supportWhatsAppDigits');

  static Uri get supportTelUri => Uri.parse('tel:$supportPhoneTel');

  static List<LegalSection> terms({required bool hindi}) =>
      hindi ? _termsHi : _termsEn;

  static List<LegalSection> privacy({required bool hindi}) =>
      hindi ? _privacyHi : _privacyEn;

  static const _termsEn = <LegalSection>[
    LegalSection(
      '1. Introduction',
      'These Terms and Conditions govern the use of the Jobtree mobile application and website (“Platform”), owned and operated by Jobtree Technologies Private Limited.\n\n'
      'By accessing or using the Platform, you agree to comply with these Terms. If you do not agree with these Terms, please do not use the Platform.\n\n'
      'For the purpose of these Terms:\n'
      '• “User” refers to any individual or organization accessing the Platform.\n'
      '• “Job Seeker” refers to individuals searching for employment opportunities.\n'
      '• “Recruiter/Employer” refers to individuals or organizations posting job opportunities.',
    ),
    LegalSection(
      '2. Purpose of the Platform',
      'Jobtree is a digital platform that connects:\n'
      '• Job seekers looking for employment opportunities.\n'
      '• Recruiters or businesses seeking to hire employees.\n\n'
      'The Platform only facilitates communication and information exchange between users and does not guarantee job placement or hiring.',
    ),
    LegalSection(
      '3. Acceptance of Terms',
      'By registering or using Jobtree, you acknowledge that:\n'
      '• You have read and understood these Terms.\n'
      '• You agree to comply with all applicable laws and regulations.\n'
      '• You accept full responsibility for your activities on the Platform.',
    ),
    LegalSection(
      '4. Eligibility',
      'To use the Platform, you must:\n'
      '• Be at least 18 years old.\n'
      '• Be legally capable of entering into a binding agreement under Indian law.',
    ),
    LegalSection(
      '5. User Responsibilities',
      'Users agree that:\n'
      '• All information provided must be true, accurate, and updated.\n'
      '• They will not impersonate another individual or company.\n'
      '• They will use the Platform only for legitimate job-related purposes.',
    ),
    LegalSection(
      '6. Prohibited Activities',
      'Users are strictly prohibited from:\n'
      '• Copying or downloading user data from the Platform.\n'
      '• Using automated tools, bots, crawlers, or scraping software.\n'
      '• Posting fraudulent, misleading, or fake job listings.\n'
      '• Harassing, threatening, or abusing other users.\n'
      '• Sending spam or promotional messages unrelated to recruitment or job searching.\n'
      '• Charging job seekers any unauthorized fees and job seekers demanding any money from the employers through Jobtree.\n\n'
      'Any violation may result in account suspension or termination.',
    ),
    LegalSection(
      '7. User Account and Security',
      'Users are responsible for maintaining the confidentiality of their account credentials.\n\n'
      'You must immediately notify Jobtree if:\n'
      '• Your account is accessed without authorization.\n'
      '• You suspect misuse of your account.\n\n'
      'Jobtree will not be liable for losses caused by unauthorized account use.',
    ),
    LegalSection(
      '8. Accuracy of Information',
      'Users must ensure that all information provided, including:\n'
      '• Resumes\n'
      '• Job descriptions\n'
      '• Company information\n'
      'is accurate and not misleading.\n\n'
      'Jobtree reserves the right to remove or suspend accounts containing false or outdated information.',
    ),
    LegalSection(
      '9. Platform Role (Important Disclaimer)',
      'Jobtree acts only as an intermediary platform connecting employers and job seekers.\n\n'
      'Jobtree does not:\n'
      '• Guarantee employment.\n'
      '• Guarantee candidate selection.\n'
      '• Verify all employers or candidates.\n\n'
      'Users must conduct their own due diligence before accepting job offers or making hiring decisions.',
    ),
    LegalSection(
      '10. Third-Party Links',
      'The Platform may contain links to third-party websites.\n'
      'Jobtree is not responsible for the content, services, or privacy practices of those websites.',
    ),
    LegalSection(
      '11. Payments and Refund Policy',
      'Some services on the Platform may require payment.\n\n'
      'Key payment terms:\n'
      '• Payments must be made in advance.\n'
      '• Fees once paid are non-refundable unless stated otherwise.\n'
      '• All applicable taxes including GST may apply.',
    ),
    LegalSection(
      '12. Limitation of Liability',
      'To the maximum extent permitted by law, Jobtree shall not be liable for:\n'
      '• Loss of business opportunities\n'
      '• Loss of data\n'
      '• Employment decisions made by users\n'
      '• Any indirect or consequential damages',
    ),
    LegalSection(
      '13. Privacy',
      'User data will be handled according to Jobtree’s Privacy Policy.\n\n'
      'By using the Platform, you consent to the collection and use of your data for:\n'
      '• Job matching\n'
      '• Notifications\n'
      '• Platform improvements',
    ),
    LegalSection(
      '14. Intellectual Property',
      'All content on the Platform including:\n'
      '• Logos\n'
      '• Designs\n'
      '• Databases\n'
      '• Software\n'
      'is the intellectual property of Jobtree and may not be copied, reproduced, or distributed without written permission.',
    ),
    LegalSection(
      '15. Suspension or Termination',
      'Jobtree reserves the right to:\n'
      '• Suspend\n'
      '• Restrict\n'
      '• Terminate\n'
      'any user account that violates these Terms.',
    ),
    LegalSection(
      '16. Changes to Terms',
      'Jobtree may update these Terms from time to time.\n'
      'Continued use of the Platform after updates constitutes acceptance of the revised Terms.',
    ),
    LegalSection(
      '17. Governing Law',
      'These Terms are governed by the laws of India.\n'
      'Any disputes shall be subject to the jurisdiction of courts located in India.',
    ),
    LegalSection(
      '18. Contact Information',
      'For support or complaints, please contact:\n'
      'Email: $supportEmail',
    ),
  ];

  static const _termsHi = <LegalSection>[
    LegalSection(
      '1. परिचय',
      'यह नियम एवं शर्तें Jobtree मोबाइल ऐप और वेबसाइट (“प्लेटफॉर्म”) के उपयोग को नियंत्रित करती हैं, जिसे Jobtree Technologies Private Limited द्वारा संचालित किया जाता है।\n\n'
      'प्लेटफॉर्म का उपयोग करके आप इन नियमों और शर्तों से सहमत होते हैं।',
    ),
    LegalSection(
      '2. प्लेटफॉर्म का उद्देश्य',
      'Jobtree एक डिजिटल प्लेटफॉर्म है जो:\n'
      '• नौकरी खोजने वाले लोगों (Job Seekers)\n'
      '• और कर्मचारियों की तलाश करने वाले नियोक्ताओं (Recruiters / Employers), Organizations\n'
      'को आपस में जोड़ता है।\n\n'
      'यह प्लेटफॉर्म केवल संपर्क स्थापित करने का माध्यम है। Jobtree नौकरी मिलने या भर्ती होने की कोई गारंटी नहीं देता।',
    ),
    LegalSection(
      '3. नियमों की स्वीकृति',
      'प्लेटफॉर्म का उपयोग करके आप यह स्वीकार करते हैं कि:\n'
      '• आपने इन नियमों को पढ़ लिया है।\n'
      '• आप इनका पालन करेंगे।\n'
      '• प्लेटफॉर्म पर की गई अपनी गतिविधियों के लिए आप स्वयं जिम्मेदार हैं।',
    ),
    LegalSection(
      '4. पात्रता',
      'प्लेटफॉर्म का उपयोग करने के लिए:\n'
      '• आपकी आयु कम से कम 18 वर्ष होनी चाहिए।\n'
      '• आप भारतीय कानून के अनुसार वैध अनुबंध करने के योग्य होने चाहिए।',
    ),
    LegalSection(
      '5. उपयोगकर्ता की जिम्मेदारी',
      'उपयोगकर्ता यह सुनिश्चित करेंगे कि:\n'
      '• दी गई सभी जानकारी सही और अद्यतन हो।\n'
      '• किसी अन्य व्यक्ति या कंपनी का गलत प्रतिनिधित्व न किया जाए।\n'
      '• प्लेटफॉर्म का उपयोग केवल नौकरी से संबंधित उद्देश्यों के लिए किया जाए।',
    ),
    LegalSection(
      '6. प्रतिबंधित गतिविधियां',
      'निम्नलिखित गतिविधियाँ सख्त रूप से प्रतिबंधित हैं:\n'
      '• प्लेटफॉर्म से डेटा कॉपी या डाउनलोड करना\n'
      '• बॉट या स्क्रैपिंग टूल का उपयोग करना\n'
      '• फर्जी नौकरी पोस्ट करना\n'
      '• अन्य उपयोगकर्ताओं को परेशान या धोखा देना\n'
      '• स्पैम या अनचाहे संदेश भेजना\n'
      '• नौकरी खोजने वालों से अनधिकृत शुल्क लेना और Jobtree के माध्यम से नियोक्ताओं से पैसे मांगना\n\n'
      'ऐसी स्थिति में अकाउंट को सस्पेंड या बंद किया जा सकता है।',
    ),
    LegalSection(
      '7. अकाउंट सुरक्षा',
      'आप अपने लॉगिन और पासवर्ड की सुरक्षा के लिए जिम्मेदार हैं।\n'
      'यदि आपके अकाउंट का गलत उपयोग होता है तो तुरंत Jobtree को सूचित करें।',
    ),
    LegalSection(
      '8. जानकारी की सत्यता',
      'सभी उपयोगकर्ता यह सुनिश्चित करेंगे कि:\n'
      '• रिज्यूमे\n'
      '• कंपनी की जानकारी\n'
      '• नौकरी की जानकारी\n'
      'सही और सटीक हो।\n\n'
      'गलत जानकारी मिलने पर Jobtree प्रोफाइल हटाने का अधिकार रखता है।',
    ),
    LegalSection(
      '9. प्लेटफॉर्म की भूमिका',
      'Jobtree केवल एक मध्यस्थ प्लेटफॉर्म है।\n\n'
      'Jobtree:\n'
      '• नौकरी की गारंटी नहीं देता\n'
      '• किसी उम्मीदवार या नियोक्ता की पूरी तरह पुष्टि नहीं करता\n\n'
      'इसलिए उपयोगकर्ताओं को स्वयं जांच करनी चाहिए।',
    ),
    LegalSection(
      '10. भुगतान नीति',
      'कुछ सेवाएं भुगतान आधारित हो सकती हैं।\n'
      '• भुगतान पहले से करना होगा।\n'
      '• भुगतान सामान्यतः नॉन-रिफंडेबल होगा।\n'
      '• लागू कर (GST) अलग से लागू हो सकते हैं।',
    ),
    LegalSection(
      '11. बौद्धिक संपदा',
      'प्लेटफॉर्म पर मौजूद सभी सामग्री जैसे:\n'
      '• लोगो\n'
      '• सॉफ्टवेयर\n'
      '• डिजाइन\n'
      '• डेटाबेस\n'
      'Jobtree की संपत्ति हैं और बिना अनुमति उपयोग नहीं किए जा सकते।',
    ),
    LegalSection(
      '12. अकाउंट समाप्ति',
      'नियमों का उल्लंघन होने पर Jobtree किसी भी समय अकाउंट को बंद या सीमित कर सकता है।',
    ),
    LegalSection(
      '13. कानून और अधिकार क्षेत्र',
      'यह नियम भारत के कानूनों के अनुसार संचालित होंगे।\n'
      'किसी भी विवाद की स्थिति में भारतीय न्यायालयों का अधिकार क्षेत्र लागू होगा।',
    ),
    LegalSection(
      '14. संपर्क',
      'सहायता या शिकायत के लिए संपर्क करें:\n'
      'Email: $supportEmail',
    ),
  ];

  static const _privacyEn = <LegalSection>[
    LegalSection(
      '1. Introduction',
      'Welcome to Jobtree (“Platform”), owned and operated by Jobtree Technologies Private Limited (“we”, “our”, or “us”).\n\n'
      'This Privacy Policy explains how we collect, use, store, and protect your personal information when you use the Jobtree mobile application, website, or services.\n\n'
      'By using the Platform, you consent to the collection and use of your information in accordance with this Privacy Policy.\n\n'
      'Effective Date: $privacyEffectiveDate',
    ),
    LegalSection(
      '2. Information We Collect',
      'We may collect the following types of information:\n\n'
      'a) Personal Information\n'
      'When you create an account or use the Platform, we may collect:\n'
      '• Name\n'
      '• Phone number\n'
      '• Email address\n'
      '• Location (city/state)\n'
      '• Resume/CV\n'
      '• Employment history\n'
      '• Skills and qualifications\n'
      '• Profile photo (optional)\n'
      '• Work Photos (optional)\n'
      '• Business Photos (optional)\n\n'
      'b) Recruiter / Business / Organization Information\n'
      'If you are an employer or recruiter, we may collect:\n'
      '• Business / Company name\n'
      '• Business address\n'
      '• Contact details\n'
      '• Job listings posted\n'
      '• Hiring preferences\n\n'
      'c) Device & Technical Information\n'
      'When you use the Platform, we may automatically collect:\n'
      '• Device type\n'
      '• IP address\n'
      '• App version\n'
      '• Operating system\n'
      '• Usage activity within the app',
    ),
    LegalSection(
      '3. How We Use Your Information',
      'Your information may be used for the following purposes:\n'
      '• To create and manage user accounts\n'
      '• To match job seekers with suitable job opportunities\n'
      '• To allow recruiters to contact job seekers\n'
      '• To send job alerts, notifications, and updates\n'
      '• To improve the performance and functionality of the Platform\n'
      '• To prevent fraud or misuse of the Platform\n'
      '• To comply with legal requirements',
    ),
    LegalSection(
      '4. Sharing of Information',
      'We may share your information in the following cases:\n\n'
      'With Recruiters / Employers\n'
      'Your profile and resume may be shared with employers or recruiters who post jobs relevant to your profile.\n\n'
      'With Service Providers\n'
      'We may share limited information with trusted service providers who assist us in:\n'
      '• Hosting\n'
      '• Analytics\n'
      '• Messaging services\n'
      '• Payment processing\n\n'
      'Legal Requirements\n'
      'We may disclose your information if required by law, court order, or government authorities.',
    ),
    LegalSection(
      '5. Data Security',
      'We take reasonable security measures to protect your personal data from:\n'
      '• Unauthorized access\n'
      '• Data breaches\n'
      '• Loss or misuse of information\n\n'
      'However, no digital platform can guarantee 100% security.',
    ),
    LegalSection(
      '6. Your Rights',
      'You have the right to:\n'
      '• Access your personal data\n'
      '• Update or correct your information\n'
      '• Delete your account\n'
      '• Withdraw consent for communication\n\n'
      'To request account and data deletion, visit $deleteAccountUrl or email $supportEmail.\n'
      'You can also manage preferences through your account settings or by contacting us.',
    ),
    LegalSection(
      '7. Data Retention',
      'We retain your personal data only as long as necessary to:\n'
      '• Provide services\n'
      '• Maintain legal compliance\n'
      '• Improve the Platform\n\n'
      'Once data is no longer required, it may be deleted or anonymized.',
    ),
    LegalSection(
      '8. Cookies & Tracking',
      'The Platform may use cookies or similar technologies to:\n'
      '• Improve user experience\n'
      '• Analyze platform usage\n'
      '• Provide personalized recommendations\n\n'
      'You can control cookies through your device settings.',
    ),
    LegalSection(
      '9. Third-Party Links',
      'The Platform may contain links to third-party websites or services.\n'
      'We are not responsible for the privacy practices of those third parties.',
    ),
    LegalSection(
      '10. Children’s Privacy',
      'Jobtree services are intended for individuals 18 years or older.\n'
      'We do not knowingly collect personal data from minors.',
    ),
    LegalSection(
      '11. Changes to Privacy Policy',
      'We may update this Privacy Policy from time to time.\n'
      'Updated policies will be posted on the Platform, and continued use of the Platform indicates acceptance of the updated policy.',
    ),
    LegalSection(
      '12. Contact Information',
      'If you have any questions or complaints regarding this Privacy Policy, please contact us at:\n'
      'Email: $supportEmail',
    ),
  ];

  static const _privacyHi = <LegalSection>[
    LegalSection(
      '1. परिचय',
      'यह गोपनीयता नीति बताती है कि Jobtree ऐप और वेबसाइट का उपयोग करते समय आपकी व्यक्तिगत जानकारी कैसे एकत्रित, उपयोग और सुरक्षित की जाती है।\n\n'
      'प्लेटफॉर्म का उपयोग करके आप इस नीति से सहमति देते हैं।\n\n'
      'प्रभावी तिथि: $privacyEffectiveDate',
    ),
    LegalSection(
      '2. हम कौन-सी जानकारी एकत्रित करते हैं',
      'व्यक्तिगत जानकारी\n'
      '• नाम\n'
      '• मोबाइल नंबर\n'
      '• ईमेल\n'
      '• स्थान (शहर/राज्य)\n'
      '• रिज्यूमे / CV\n'
      '• कौशल और अनुभव\n\n'
      'नियोक्ता की जानकारी\n'
      '• कंपनी का नाम\n'
      '• व्यवसाय का पता\n'
      '• संपर्क विवरण\n'
      '• नौकरी की जानकारी\n\n'
      'तकनीकी जानकारी\n'
      '• डिवाइस जानकारी\n'
      '• IP एड्रेस\n'
      '• ऐप उपयोग डेटा',
    ),
    LegalSection(
      '3. जानकारी का उपयोग',
      'आपकी जानकारी का उपयोग निम्नलिखित उद्देश्यों के लिए किया जा सकता है:\n'
      '• नौकरी खोजने में मदद करना\n'
      '• नियोक्ताओं को उम्मीदवारों से जोड़ना\n'
      '• नौकरी से संबंधित सूचनाएँ भेजना\n'
      '• प्लेटफॉर्म को बेहतर बनाना\n'
      '• धोखाधड़ी रोकना',
    ),
    LegalSection(
      '4. जानकारी साझा करना',
      'आपकी जानकारी निम्न स्थितियों में साझा की जा सकती है:\n'
      '• संबंधित नियोक्ताओं के साथ\n'
      '• तकनीकी सेवा प्रदाताओं के साथ\n'
      '• कानून के अनुसार सरकारी एजेंसियों के साथ',
    ),
    LegalSection(
      '5. डेटा सुरक्षा',
      'हम आपकी जानकारी को सुरक्षित रखने के लिए उचित तकनीकी और प्रशासनिक उपाय अपनाते हैं।\n'
      'फिर भी इंटरनेट पर कोई भी प्रणाली पूरी तरह सुरक्षित नहीं होती।',
    ),
    LegalSection(
      '6. आपके अधिकार',
      'आपको निम्न अधिकार प्राप्त हैं:\n'
      '• अपनी जानकारी देखना\n'
      '• जानकारी अपडेट करना\n'
      '• अकाउंट हटाना\n'
      '• नोटिफिकेशन से बाहर निकलना\n\n'
      'खाता और डेटा हटाने का अनुरोध: $deleteAccountUrl या $supportEmail पर ईमेल करें।',
    ),
    LegalSection(
      '7. डेटा संग्रह अवधि',
      'हम आपकी जानकारी केवल उतनी अवधि तक रखते हैं जितनी सेवा प्रदान करने के लिए आवश्यक हो।',
    ),
    LegalSection(
      '8. कुकीज़',
      'प्लेटफॉर्म उपयोग अनुभव बेहतर बनाने के लिए कुकीज़ का उपयोग कर सकता है।',
    ),
    LegalSection(
      '9. तृतीय पक्ष लिंक',
      'प्लेटफॉर्म पर अन्य वेबसाइटों के लिंक हो सकते हैं, जिनकी गोपनीयता नीति के लिए Jobtree जिम्मेदार नहीं होगा।',
    ),
    LegalSection(
      '10. बच्चों की गोपनीयता',
      'यह प्लेटफॉर्म 18 वर्ष से कम आयु के उपयोगकर्ताओं के लिए नहीं है।',
    ),
    LegalSection(
      '11. नीति में बदलाव',
      'समय-समय पर इस नीति में बदलाव किया जा सकता है।',
    ),
    LegalSection(
      '12. संपर्क',
      'किसी भी प्रश्न के लिए संपर्क करें:\n'
      'Email: $supportEmail',
    ),
  ];
}
