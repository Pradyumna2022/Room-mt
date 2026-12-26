import 'package:rentmt/core/localization/app_language.dart';

/// Strongly-typed 3-language dictionary (Hindi, English, Tamil) for the entire RoomP app.
class AppStrings {
  final AppLanguage language;

  const AppStrings._(this.language);

  static const AppStrings hindi = AppStrings._(AppLanguage.hindi);
  static const AppStrings english = AppStrings._(AppLanguage.english);
  static const AppStrings tamil = AppStrings._(AppLanguage.tamil);

  static AppStrings forLanguage(AppLanguage lang) {
    switch (lang) {
      case AppLanguage.hindi:
        return hindi;
      case AppLanguage.english:
        return english;
      case AppLanguage.tamil:
        return tamil;
    }
  }

  String _pick({
    required String hi,
    required String en,
    required String ta,
  }) {
    switch (language) {
      case AppLanguage.hindi:
        return hi;
      case AppLanguage.english:
        return en;
      case AppLanguage.tamil:
        return ta;
    }
  }

  // ==================== Common ====================
  String get friendFallback => _pick(hi: 'दोस्त', en: 'Friend', ta: 'நண்பரே');
  String get cancel => _pick(hi: 'रद्द करें', en: 'Cancel', ta: 'ரத்து');
  String get delete => _pick(hi: 'हटाएं', en: 'Delete', ta: 'நீக்கு');
  String get edit => _pick(hi: 'बदलें', en: 'Edit', ta: 'திருத்து');
  String get retry => _pick(hi: 'फिर कोशिश करें', en: 'Retry', ta: 'மீண்டும்');
  String get logout => _pick(hi: 'लॉगआउट', en: 'Logout', ta: 'வெளியேறு');
  String get unitLabel => _pick(hi: 'यूनिट', en: 'Unit', ta: 'யூனிட்');
  String errorPrefix(String msg) => _pick(
        hi: 'त्रुटि: $msg',
        en: 'Error: $msg',
        ta: 'பிழை: $msg',
      );
  String get languageLabel => _pick(
        hi: 'भाषा चुनें',
        en: 'Language',
        ta: 'மொழி',
      );

  // ==================== Splash Screen ====================
  String get splashTagline => _pick(
        hi: 'PG • जिम • लाइब्रेरी • लेबर का स्मार्ट मैनेजर',
        en: 'Smart Manager for PG • Gym • Library • Labour',
        ta: 'PG • ஜிம் • நூலகம் • தொழிலாளர் ஸ்மார்ட் மேலாளர்',
      );
  String get splashPillRooms => _pick(
        hi: 'मल्टी बिज़नेस',
        en: 'Multi Business',
        ta: 'பல வணிகம்',
      );
  String get splashPillPaidDue => _pick(
        hi: 'फीस व हाज़िरी',
        en: 'Fees & Hajri',
        ta: 'கட்டணம் & வருகை',
      );
  String get splashPillAlert => _pick(
        hi: 'ड्यू अलर्ट',
        en: 'Due Alerts',
        ta: 'நிலுவை அலர்ட்',
      );
  String get splashOpening => _pick(
        hi: 'ManageX खुल रहा है',
        en: 'Opening ManageX',
        ta: 'ManageX திறக்கிறது',
      );

  // ==================== Login Screen ====================
  String get smartRoomManagement => _pick(
        hi: 'स्मार्ट मल्टी-बिज़नेस मैनेजमेंट',
        en: 'Smart Multi-Business Management',
        ta: 'ஸ்மார்ட் பல-வணிக மேலாண்மை',
      );
  String get loginWithGoogle => _pick(
        hi: 'Google से लॉगिन करें',
        en: 'Sign in with Google',
        ta: 'Google மூலம் உள்நுழையவும்',
      );
  String get oneClickSecureAccess => _pick(
        hi: '1-क्लिक सुरक्षित एक्सेस',
        en: '1-Click Secure Access',
        ta: '1-கிளிக் பாதுகாப்பான அணுகல்',
      );
  String get loginSafeNote => _pick(
        hi: '100% सुरक्षित • डेटा आपके Google अकाउंट में सुरक्षित रहेगा',
        en: '100% Safe • Data stays secure in your Google account',
        ta: '100% பாதுகாப்பு • தரவு உங்கள் Google கணக்கில் இருக்கும்',
      );
  String get loginSuccessfulBadge => _pick(
        hi: 'लॉगिन सफल',
        en: 'LOGIN SUCCESSFUL',
        ta: 'உள்நுழைவு வெற்றி',
      );
  String welcomeName(String name) => _pick(
        hi: 'स्वागत है, $name! 🎉',
        en: 'Welcome, $name! 🎉',
        ta: 'நல்வரவு, $name! 🎉',
      );
  String get registerReady => _pick(
        hi: 'आपका ManageX डैशबोर्ड तैयार है',
        en: 'Your ManageX dashboard is ready',
        ta: 'உங்கள் ManageX டாஷ்போர்டு தயாராக உள்ளது',
      );
  String loginFailed(String msg) => _pick(
        hi: 'लॉगिन नहीं हो पाया: $msg',
        en: 'Login failed: $msg',
        ta: 'உள்நுழைவு தோல்வி: $msg',
      );

  // ==================== Emotional Logout Dialog ====================
  String get logoutHappyTitle => _pick(
        hi: 'वाह! रुकने के लिए धन्यवाद 🥰',
        en: 'Yay! Thanks for Staying 🥰',
        ta: 'நன்றி! இங்கேயே இருந்ததற்கு 🥰',
      );
  String get logoutSadTitle => _pick(
        hi: 'अरे! छोड़कर मत जाओ 🥺',
        en: 'Hey! Please Don’t Leave 🥺',
        ta: 'அய்யோ! விட்டுப் போகாதீர்கள் 🥺',
      );
  String get logoutHappySubtitle => _pick(
        hi: 'चलिए वापस काम शुरू करते हैं!',
        en: 'Let’s get back to work!',
        ta: 'வாருங்கள் மீண்டும் வேலை தொடங்கலாம்!',
      );
  String get logoutSadSubtitle => _pick(
        hi: 'आपके बिना ManageX अकेला पड़ जाएगा... क्या आप सच में लॉगआउट करना चाहते हैं?',
        en: 'ManageX will miss you... Are you sure you want to logout?',
        ta: 'நீங்கள் இல்லாமல் ManageX தனிமையில் இருக்கும்... நிச்சயம் வெளியேற வேண்டுமா?',
      );
  String get logoutDataSafeNote => _pick(
        hi: 'आपके सभी किरायेदार व हिसाब सुरक्षित रहेंगे',
        en: 'All your tenants & records stay completely safe',
        ta: 'உங்கள் வாடகையாளர் மற்றும் கணக்குகள் பாதுகாப்பாக இருக்கும்',
      );
  String get logoutGoingBack => _pick(
        hi: 'वापस जा रहे हैं... ✨',
        en: 'Heading back... ✨',
        ta: 'திரும்புகிறோம்... ✨',
      );
  String get logoutStayButton => _pick(
        hi: 'नहीं, यहीं रुको 💙',
        en: 'No, Stay Here 💙',
        ta: 'இல்லை, இங்கேயே இரு 💙',
      );
  String get logoutConfirmButton => _pick(
        hi: 'हाँ, लॉगआउट करें',
        en: 'Yes, Logout',
        ta: 'ஆம், வெளியேறு',
      );

  // ==================== Access Locked Screen ====================
  String get clockTamperedTitle => _pick(
        hi: 'फ़ोन की तारीख / समय गलत है',
        en: 'Phone Date / Time Incorrect',
        ta: 'தொலைபேசி தேதி / நேரம் தவறானது',
      );
  String get clockTamperedSubtitle => _pick(
        hi: 'आपके फ़ोन की तारीख या समय पीछे सेट किया गया है। सही तारीख/समय सेट करके रिफ्रेश दबाएं।',
        en: 'Your phone clock appears set backward. Set the correct date/time and tap Refresh.',
        ta: 'தொலைபேசி நேரம் பின்னோக்கி மாற்றப்பட்டுள்ளது. சரியான நேரத்தை அமைத்து புதுப்பிக்கவும்.',
      );
  String get appBlockedTitle => _pick(
        hi: 'ऐप एक्सेस बंद है',
        en: 'App Access Blocked',
        ta: 'செயலி அணுகல் முடக்கப்பட்டது',
      );
  String get appBlockedSubtitle => _pick(
        hi: 'एडमिन द्वारा इस फ़ोन का एक्सेस अभी बंद कर दिया गया है। चालू करवाने के लिए संपर्क करें।',
        en: 'Access for this device has been disabled by the Admin. Please contact support to reactivate.',
        ta: 'இந்த சாதனத்தின் அணுகல் நிர்வாகியால் நிறுத்தப்பட்டுள்ளது. மீண்டும் இயக்க தொடர்பு கொள்ளவும்.',
      );
  String get trialExpiredTitle => _pick(
        hi: '7-दिन का फ्री डेमो खत्म',
        en: '7-Day Free Trial Ended',
        ta: '7-நாள் இலவச சோதனை முடிந்தது',
      );
  String get trialExpiredSubtitle => _pick(
        hi: 'इस फ़ोन पर आपका 7-दिन का फ्री ट्रायल पूरा हो चुका है। आगे उपयोग के लिए एडमिन से अप्रूव करवाएं।',
        en: 'Your 7-day free trial on this phone has ended. Please request Admin approval to continue.',
        ta: 'இந்த சாதனத்தில் 7-நாள் சோதனை முடிந்துவிட்டது. தொடர நிர்வாகி அனுமதி பெறவும்.',
      );
  String get deviceCodeInstruction => _pick(
        hi: 'आपका डिवाइस कोड (एडमिन को भेजें)',
        en: 'Your Device Code (Share with Admin)',
        ta: 'உங்கள் சாதனக் குறியீடு (நிர்வாகிக்கு அனுப்பவும்)',
      );
  String get copyCode => _pick(hi: 'कोड कॉपी करें', en: 'Copy Code', ta: 'குறியீடு நகலெடு');
  String get deviceCodeCopied => _pick(
        hi: 'डिवाइस कोड कॉपी हो गया!',
        en: 'Device code copied!',
        ta: 'சாதனக் குறியீடு நகலெடுக்கப்பட்டது!',
      );
  String get checkStatusButton => _pick(
        hi: 'स्टेटस चेक करें',
        en: 'Check Status',
        ta: 'நிலையைச் சரிபார்',
      );
  String get logoutAction => _pick(
        hi: 'लॉगआउट करें',
        en: 'Logout',
        ta: 'வெளியேறு',
      );
  String get requestActivationTitle => _pick(
        hi: 'एक्टिवेशन के लिए अपना मोबाइल नंबर डालें',
        en: 'Enter Mobile Number to Activate',
        ta: 'செயல்படுத்த உங்கள் மொபைல் எண்ணை உள்ளிடவும்',
      );
  String get requestPhoneHint => _pick(
        hi: '10 अंकों का मोबाइल नंबर',
        en: '10-digit mobile number',
        ta: '10 இலக்க மொபைல் எண்',
      );
  String get submitActivationRequestButton => _pick(
        hi: 'एक्टिवेशन रिक्वेस्ट भेजें',
        en: 'Send Activation Request',
        ta: 'செயல்படுத்தல் கோரிக்கை அனுப்பு',
      );
  String get activationRequestSentTitle => _pick(
        hi: 'रिक्वेस्ट भेज दी गई है!',
        en: 'Activation Request Sent!',
        ta: 'கோரிக்கை அனுப்பப்பட்டது!',
      );
  String activationRequestSentDesc(String phone) => _pick(
        hi: 'एडमिन जल्द ही आपके नंबर ($phone) पर कॉल करके प्लान एक्टिवेट करेंगे।',
        en: 'Admin will call you shortly on $phone to activate your plan.',
        ta: 'உங்கள் திட்டத்தைச் செயல்படுத்த நிர்வாகி விரைவில் $phone என்ற எண்ணில் அழைப்பார்.',
      );
  String get activationRequestFailed => _pick(
        hi: 'रिक्वेस्ट नहीं भेजी जा सकी। इंटरनेट चेक करके फिर से प्रयास करें।',
        en: 'Could not send request. Please check your internet and try again.',
        ta: 'கோரிக்கையை அனுப்ப முடியவில்லை. இணையத்தைச் சரிபார்த்து மீண்டும் முயலவும்.',
      );
  String get whatsappActivateButton => _pick(
        hi: 'WhatsApp पर मैसेज करें',
        en: 'Message on WhatsApp',
        ta: 'WhatsApp இல் செய்தி அனுப்பு',
      );
  String get whatsappActivateHint => _pick(
        hi: '1 क्लिक में मैसेज भेजें — हम आपसे तुरंत संपर्क करेंगे',
        en: '1-tap message — We will reach out to you shortly',
        ta: '1-கிளிக் செய்தி — நாங்கள் விரைவில் தொடர்பு கொள்வோம்',
      );
  String get orSendNumberLabel => _pick(
        hi: 'या अपना नंबर भेजें',
        en: 'OR send your number',
        ta: 'அல்லது உங்கள் எண்ணை அனுப்பவும்',
      );
  String get whatsappOpenFailed => _pick(
        hi: 'WhatsApp नहीं खुल सका। नंबर: 7275284364',
        en: 'Could not open WhatsApp. Number: 7275284364',
        ta: 'WhatsApp திறக்க முடியவில்லை. எண்: 7275284364',
      );

  // ==================== Dashboard Screen ====================
  String hiUser(String firstName) => _pick(
        hi: 'नमस्ते, $firstName 👋',
        en: 'Hi, $firstName 👋',
        ta: 'வணக்கம், $firstName 👋',
      );
  String get kirayedarRegister => _pick(
        hi: 'किरायेदार रजिस्टर',
        en: 'Tenant Register',
        ta: 'வாடகையாளர் பதிவேடு',
      );
  String get newTenantFab => _pick(
        hi: 'नया किरायेदार',
        en: 'New Tenant',
        ta: 'புதிய வாடகையாளர்',
      );
  String get tenantListTitle => _pick(
        hi: 'किरायेदार सूची',
        en: 'Tenant List',
        ta: 'வாடகையாளர் பட்டியல்',
      );
  String trialDaysLeft(int days) => _pick(
        hi: 'डेमो ट्रायल चालू: $days दिन बाकी हैं',
        en: 'Demo Trial Active: $days ${days == 1 ? "day" : "days"} left',
        ta: 'டெமோ சோதனை: இன்னும் $days நாட்கள்',
      );
  String get offlineBannerText => _pick(
        hi: 'ऑफलाइन मोड: डेटा फ़ोन में सेव हो रहा है। इंटरनेट आते ही अपने आप सिंक हो जाएगा।',
        en: 'Offline Mode: Data is saved locally. It will auto-sync once internet returns.',
        ta: 'ஆஃப்லைன் நிலை: தரவு உள்ளூரில் சேமிக்கப்படுகிறது. இணையம் வந்ததும் தானாக ஒத்திசைக்கும்.',
      );
  String get searchHint => _pick(
        hi: 'नाम, फ़ोन या कमरा नंबर खोजें...',
        en: 'Search name, phone or room...',
        ta: 'பெயர், எண் அல்லது அறை தேடு...',
      );
  String get clearSearchTooltip => _pick(
        hi: 'खोज साफ करें',
        en: 'Clear search',
        ta: 'தேடலை அழி',
      );
  String filterAll(int count) => _pick(
        hi: 'सभी ($count)',
        en: 'All ($count)',
        ta: 'அனைத்தும் ($count)',
      );
  String filterFullPaid(int count) => _pick(
        hi: 'पूरा जमा ($count)',
        en: 'Full Paid ($count)',
        ta: 'முழுவதும் ($count)',
      );
  String filterPending(int count) => _pick(
        hi: 'किराया बाकी ($count)',
        en: 'Rent Due ($count)',
        ta: 'நிலுவை ($count)',
      );
  String filterDueSoon(int count) => _pick(
        hi: 'खत्म होने वाला ($count)',
        en: 'Due Soon ($count)',
        ta: 'விரைவில் முடிவு ($count)',
      );

  // Metric Cards
  String get metricTotalTenantsTitle => _pick(
        hi: 'कुल किरायेदार',
        en: 'Total Tenants',
        ta: 'மொத்த நபர்கள்',
      );
  String metricTotalTenantsValue(int count) => _pick(
        hi: '$count लोग',
        en: '$count Tenants',
        ta: '$count நபர்',
      );
  String get metricTotalTenantsSub => _pick(
        hi: 'सभी कमरों में',
        en: 'Across all rooms',
        ta: 'எல்லா அறைகளிலும்',
      );
  String get metricCollectedTitle => _pick(
        hi: 'अभी तक जमा',
        en: 'Total Collected',
        ta: 'மொத்த வசூல்',
      );
  String get metricCollectedSub => _pick(
        hi: 'कुल पैसे मिले',
        en: 'Total rent received',
        ta: 'பெற்ற மொத்த தொகை',
      );
  String get metricTotalDueTitle => _pick(
        hi: 'कुल बाकी किराया',
        en: 'Total Rent Due',
        ta: 'மொத்த நிலுவை',
      );
  String get metricTotalDueSub => _pick(
        hi: 'वसूलना बाकी है',
        en: 'Pending collection',
        ta: 'வசூலிக்க வேண்டியது',
      );
  String get metricUnpaidTitle => _pick(
        hi: 'पूरा किराया बाकी',
        en: 'Pending Tenants',
        ta: 'நிலுவை உள்ளவர்',
      );
  String metricUnpaidValue(int count) => _pick(
        hi: '$count किरायेदार',
        en: '$count Tenants',
        ta: '$count நபர்',
      );
  String get metricUnpaidSub => _pick(
        hi: 'पूरा किराया नहीं दिया',
        en: 'Rent not fully paid',
        ta: 'முழு வாடகை பாக்கி',
      );

  // Due Alerts
  String rentExpiryAlertsTitle(int count) => _pick(
        hi: 'किराया खत्म होने वाले अलर्ट ($count)',
        en: 'Rent Cycle Alerts ($count)',
        ta: 'வாடகை எச்சரிக்கைகள் ($count)',
      );
  String get seeAll => _pick(hi: 'सब देखें', en: 'See All', ta: 'அனைத்தும்');
  String alertOverdueSub(int absDays, double due) => _pick(
        hi: '$absDays दिन पहले खत्म • ${due > 0 ? "₹${due.toStringAsFixed(0)} बाकी" : "नया महीना शुरू करें"}',
        en: '$absDays days overdue • ${due > 0 ? "₹${due.toStringAsFixed(0)} due" : "Renew cycle"}',
        ta: '$absDays நாள் தாமதம் • ${due > 0 ? "₹${due.toStringAsFixed(0)} பாக்கி" : "புதிய மாதம்"}',
      );
  String alertDueSoonSub(int days, String dateStr, double due) => _pick(
        hi: '$days दिन में खत्म ($dateStr)${due > 0 ? " • ₹${due.toStringAsFixed(0)} बाकी" : ""}',
        en: 'Ends in $days days ($dateStr)${due > 0 ? " • ₹${due.toStringAsFixed(0)} due" : ""}',
        ta: '$days நாளில் முடியும் ($dateStr)${due > 0 ? " • ₹${due.toStringAsFixed(0)} பாக்கி" : ""}',
      );
  String get overdueBadge => _pick(hi: 'देरी से', en: 'Overdue', ta: 'காலாவதி');
  String get endingToday => _pick(hi: 'आज खत्म', en: 'Ends Today', ta: 'இன்று முடிவு');
  String daysLeftShort(int days) => _pick(
        hi: '$days दिन बाकी',
        en: '${days}d left',
        ta: '$daysநா மீதி',
      );

  // Empty & Pagination
  String get noTenantsAdded => _pick(
        hi: 'अभी कोई किरायेदार नहीं जोड़ा गया है',
        en: 'No tenants added yet',
        ta: 'இன்னும் வாடகையாளர் சேர்க்கப்படவில்லை',
      );
  String get noMatchingTenants => _pick(
        hi: 'कोई मिलता-जुलता किरायेदार नहीं मिला',
        en: 'No matching tenants found',
        ta: 'பொருத்தமான வாடகையாளர் இல்லை',
      );
  String get tapButtonToAddFirst => _pick(
        hi: 'नया किरायेदार जोड़ने के लिए नीचे बटन दबाएं',
        en: 'Tap the button below to add a new tenant',
        ta: 'புதிய வாடகையாளரை சேர்க்க கீழே உள்ள பட்டனை அழுத்தவும்',
      );
  String get tryChangingSearchFilter => _pick(
        hi: 'खोज शब्द या फ़िल्टर बदलकर देखें',
        en: 'Try changing the search text or filter',
        ta: 'தேடல் அல்லது வடிகட்டியை மாற்றி பார்க்கவும்',
      );
  String get addFirstTenant => _pick(
        hi: 'पहला किरायेदार जोड़ें',
        en: 'Add First Tenant',
        ta: 'முதல் நபரைச் சேர்',
      );
  String showingPage(int start, int end, int total) => _pick(
        hi: 'दिखा रहा है: $start-$end / $total',
        en: 'Showing: $start-$end of $total',
        ta: 'காட்டுகிறது: $start-$end / $total',
      );
  String get prevPage => _pick(hi: 'पिछला पेज', en: 'Previous Page', ta: 'முந்தைய பக்கம்');
  String get nextPage => _pick(hi: 'अगला पेज', en: 'Next Page', ta: 'அடுத்த பக்கம்');

  // Kirayedar Card
  String daysOverdueShort(int absDays) => _pick(
        hi: '$absDays दिन देर',
        en: '${absDays}d Overdue',
        ta: '$absDaysநா தாமதம்',
      );
  String daysRemainingLabel(int days) => _pick(
        hi: '$days दिन बाकी',
        en: '$days days left',
        ta: '$days நாள் மீதி',
      );
  String get phoneNotGiven => _pick(
        hi: 'मोबाइल नहीं दिया',
        en: 'No phone added',
        ta: 'எண் இல்லை',
      );
  String fullRentPaidSummary(double fullRent) => _pick(
        hi: '₹${fullRent.toStringAsFixed(0)} पूरा जमा है ✓',
        en: '₹${fullRent.toStringAsFixed(0)} Full Paid ✓',
        ta: '₹${fullRent.toStringAsFixed(0)} முழுதும் செலுத்தப்பட்டது ✓',
      );
  String partialRentSummary(double fullRent, double paid) => _pick(
        hi: '₹${fullRent.toStringAsFixed(0)} में से ₹${paid.toStringAsFixed(0)} जमा है',
        en: 'Paid ₹${paid.toStringAsFixed(0)} of ₹${fullRent.toStringAsFixed(0)}',
        ta: '₹${fullRent.toStringAsFixed(0)} இல் ₹${paid.toStringAsFixed(0)} செலுத்தியது',
      );
  String totalCollectedSoFar(double paid) => _pick(
        hi: 'अभी तक जमा: ₹${paid.toStringAsFixed(0)}',
        en: 'Paid so far: ₹${paid.toStringAsFixed(0)}',
        ta: 'இதுவரை செலுத்தியது: ₹${paid.toStringAsFixed(0)}',
      );
  String get fullPaidBadge => _pick(hi: 'पूरा जमा', en: 'Full Paid', ta: 'முழுதும்');
  String dueBadgeAmount(double due) => _pick(
        hi: '₹${due.toStringAsFixed(0)} बाकी',
        en: '₹${due.toStringAsFixed(0)} Due',
        ta: '₹${due.toStringAsFixed(0)} பாக்கி',
      );
  String get roomArrivedDateCol => _pick(hi: 'कमरा लिया', en: 'Joined', ta: 'சேர்ந்த தேதி');
  String get nextDueDateCol => _pick(hi: 'अगला किराया', en: 'Next Due', ta: 'அடுத்த தேதி');
  String get lastPaidCol => _pick(hi: 'अंतिम जमा', en: 'Last Paid', ta: 'கடைசி கட்டணம்');
  String get notPaidYet => _pick(hi: 'अभी नहीं', en: 'Not Yet', ta: 'இன்னும் இல்லை');
  String get addMoneyButton => _pick(
        hi: '+ पैसे जोड़ें',
        en: '+ Add Payment',
        ta: '+ பணம் சேர்',
      );
  String get editTenantTooltip => _pick(
        hi: 'किरायेदार एडिट करें',
        en: 'Edit Tenant',
        ta: 'தகவலைத் திருத்து',
      );
  String get deleteTenantTooltip => _pick(
        hi: 'किरायेदार हटाएं',
        en: 'Delete Tenant',
        ta: 'வாடகையாளரை நீக்கு',
      );
  String tenantDeletedSnack(String name) => _pick(
        hi: '$name डिलीट हो गए',
        en: '$name has been deleted',
        ta: '$name நீக்கப்பட்டார்',
      );

  // ==================== Add/Edit Tenant Screen ====================
  String get editTenantTitle => _pick(
        hi: 'किरायेदार एडिट करें',
        en: 'Edit Tenant',
        ta: 'விவரங்களைத் திருத்து',
      );
  String get addTenantTitle => _pick(
        hi: 'नया किरायेदार जोड़ें',
        en: 'Add New Tenant',
        ta: 'புதிய வாடகையாளர்',
      );
  String get editTenantSubtitle => _pick(
        hi: 'विवरण व किराया अपडेट करें',
        en: 'Update details & rent info',
        ta: 'விவரம் மற்றும் வாடகையை மாற்றவும்',
      );
  String get addTenantSubtitle => _pick(
        hi: 'कमरा कब लिया, बिजली मीटर व किराया भरें',
        en: 'Enter move-in date, meter & rent',
        ta: 'சேர்ந்த தேதி, மின் மீட்டர் & வாடகை நிரப்பவும்',
      );
  String get sectionTenantRoomMeter => _pick(
        hi: 'किरायेदार, कमरा व बिजली',
        en: 'Tenant, Room & Meter',
        ta: 'நபர், அறை & மின்சாரம்',
      );
  String get fieldNameLabel => _pick(hi: 'नाम *', en: 'Name *', ta: 'பெயர் *');
  String get fieldNameHint => _pick(hi: 'राहुल शर्मा', en: 'Rahul Sharma', ta: 'ராகுல் சர்மா');
  String get errNameRequired => _pick(
        hi: 'नाम जरूरी है',
        en: 'Name required',
        ta: 'பெயர் அவசியம்',
      );
  String get fieldMobileLabel => _pick(
        hi: 'मोबाइल (10 अंक)',
        en: 'Mobile (10 Digits)',
        ta: 'மொபைல் (10 இலக்கம்)',
      );
  String get errMobileTenDigits => _pick(
        hi: '10 अंक डालें',
        en: 'Enter 10 digits',
        ta: '10 இலக்கம் இடவும்',
      );
  String get fieldRoomBedLabel => _pick(
        hi: 'कमरा / बेड',
        en: 'Room / Bed',
        ta: 'அறை / படுக்கை',
      );
  String get fieldRoomBedHint => _pick(
        hi: 'कमरा 101',
        en: 'Room 101',
        ta: 'அறை 101',
      );
  String get fieldMeterLabel => _pick(
        hi: 'बिजली मीटर (यूनिट)',
        en: 'Electric Meter (Unit)',
        ta: 'மின் மீட்டர் (யூனிட்)',
      );
  String get fieldMeterHint => _pick(
        hi: 'जैसे 1420',
        en: 'e.g. 1420',
        ta: 'எ.கா. 1420',
      );
  String get sectionRoomDateCycle => _pick(
        hi: 'कमरा आने की तारीख व चक्र',
        en: 'Move-in Date & Rent Cycle',
        ta: 'அறை சேர்ந்த தேதி & சுழற்சி',
      );
  String get roomArrivalDateLabel => _pick(
        hi: 'कमरा कब आए (आने की तारीख)',
        en: 'Room Move-in Date',
        ta: 'அறைக்கு வந்த தேதி',
      );
  String nextRentDueLine(String dateStr) => _pick(
        hi: 'अगला किराया देय: $dateStr',
        en: 'Next Rent Due: $dateStr',
        ta: 'அடுத்த வாடகை: $dateStr',
      );
  String get changeButton => _pick(hi: 'बदलें', en: 'Change', ta: 'மாற்று');
  String chipToday(String dateStr) => _pick(
        hi: 'आज ($dateStr)',
        en: 'Today ($dateStr)',
        ta: 'இன்று ($dateStr)',
      );
  String chipYesterday(String dateStr) => _pick(
        hi: 'कल ($dateStr)',
        en: 'Yesterday ($dateStr)',
        ta: 'நேற்று ($dateStr)',
      );
  String chipFirstOfMonth(String dateStr) => _pick(
        hi: '1 तारीख ($dateStr)',
        en: '1st ($dateStr)',
        ta: '1-ஆம் தேதி ($dateStr)',
      );
  String get sectionRentCalc => _pick(
        hi: 'किराया / भुगतान हिसाब',
        en: 'Rent & Payment',
        ta: 'வாடகை & கட்டணம்',
      );
  String get fieldFullRentLabel => _pick(
        hi: 'पूरा किराया (₹) *',
        en: 'Full Rent (₹) *',
        ta: 'முழு வாடகை (₹) *',
      );
  String get fieldFullRentHint => _pick(
        hi: 'जैसे 2300',
        en: 'e.g. 2300',
        ta: 'எ.கா. 2300',
      );
  String get errRentRequired => _pick(
        hi: 'किराया डालें',
        en: 'Enter rent',
        ta: 'வாடகை இடவும்',
      );
  String get fieldPaidNowLabel => _pick(
        hi: 'अभी दिया (₹)',
        en: 'Paid Now (₹)',
        ta: 'தற்போது தந்தது (₹)',
      );
  String get fieldPaidNowHint => _pick(
        hi: 'जैसे 500',
        en: 'e.g. 500',
        ta: 'எ.கா. 500',
      );
  String errPaidExceedsRent(double rent) => _pick(
        hi: '₹${rent.toStringAsFixed(0)} से ज्यादा नहीं',
        en: 'Max ₹${rent.toStringAsFixed(0)}',
        ta: '₹${rent.toStringAsFixed(0)} மேல் கூடாது',
      );
  String chipFullPaidQuick(double rent) => _pick(
        hi: 'पूरा जमा (₹${rent.toStringAsFixed(0)})',
        en: 'Full Paid (₹${rent.toStringAsFixed(0)})',
        ta: 'முழுவதும் (₹${rent.toStringAsFixed(0)})',
      );
  String chipHalfPaidQuick(int half) => _pick(
        hi: 'आधा (₹$half)',
        en: 'Half (₹$half)',
        ta: 'பாதி (₹$half)',
      );
  String get chipZeroPaidQuick => _pick(
        hi: 'अभी ₹0 दिया',
        en: '₹0 Paid Now',
        ta: '₹0 இப்போது',
      );
  String previewOverpaidWarning(double rent) => _pick(
        hi: 'जमा राशि पूरा किराया (₹${rent.toStringAsFixed(0)}) से ज्यादा है!',
        en: 'Paid amount exceeds full rent (₹${rent.toStringAsFixed(0)})!',
        ta: 'செலுத்திய தொகை முழு வாடகையை (₹${rent.toStringAsFixed(0)}) விட அதிகம்!',
      );
  String previewPaidSummary(double rent, double paid) => _pick(
        hi: '₹${rent.toStringAsFixed(0)} में से ₹${paid.toStringAsFixed(0)} जमा',
        en: '₹${paid.toStringAsFixed(0)} paid of ₹${rent.toStringAsFixed(0)}',
        ta: '₹${rent.toStringAsFixed(0)} இல் ₹${paid.toStringAsFixed(0)} செலுத்தியது',
      );
  String extraAmountBadge(double extra) => _pick(
        hi: '+₹${extra.toStringAsFixed(0)} ज्यादा',
        en: '+₹${extra.toStringAsFixed(0)} Extra',
        ta: '+₹${extra.toStringAsFixed(0)} அதிகம்',
      );
  String get saveChangesButton => _pick(
        hi: 'बदलाव सेव करें',
        en: 'Save Changes',
        ta: 'மாற்றங்களைச் சேமி',
      );
  String get addTenantSubmitButton => _pick(
        hi: 'किरायेदार जोड़ें',
        en: 'Add Tenant',
        ta: 'வாடகையாளரைச் சேர்',
      );
  String get tenantUpdatedSnack => _pick(
        hi: 'किरायेदार विवरण अपडेट हो गया!',
        en: 'Tenant details updated!',
        ta: 'விவரங்கள் புதுப்பிக்கப்பட்டன!',
      );
  String tenantAddedSnack(String name) => _pick(
        hi: 'किरायेदार $name जुड़ गए!',
        en: 'Tenant $name added!',
        ta: '$name சேர்க்கப்பட்டார்!',
      );

  // ==================== Delete Tenant Dialog ====================
  String get deleteDialogTitle => _pick(
        hi: 'किरायेदार डिलीट करें?',
        en: 'Delete Tenant?',
        ta: 'வாடகையாளரை நீக்கவா?',
      );
  String get deleteDialogWarning => _pick(
        hi: 'यह रिकॉर्ड रजिस्टर से हमेशा के लिए हट जाएगा। वापस नहीं आएगा।',
        en: 'This record will be permanently removed from your register.',
        ta: 'இந்தப் பதிவு பதிவேட்டிலிருந்து நிரந்தரமாக நீக்கப்படும்.',
      );
  String roomJoinedShort(String dateStr) => _pick(
        hi: 'कमरा लिया: $dateStr',
        en: 'Joined: $dateStr',
        ta: 'சேர்ந்தது: $dateStr',
      );
  String get paidChipLabel => _pick(hi: 'जमा किया', en: 'Paid', ta: 'செலுத்தியது');
  String get dueChipLabel => _pick(hi: 'बाकी किराया', en: 'Rent Due', ta: 'நிலுவை');
  String dueRemainingAlert(double due) => _pick(
        hi: '₹${due.toStringAsFixed(0)} बाकी किराया अभी वसूलना बाकी है!',
        en: '₹${due.toStringAsFixed(0)} rent is still pending collection!',
        ta: '₹${due.toStringAsFixed(0)} வாடகை இன்னும் வசூலிக்கப்படவில்லை!',
      );
  String get noCancelButton => _pick(
        hi: 'नहीं, रद्द करें',
        en: 'No, Cancel',
        ta: 'இல்லை, ரத்து',
      );
  String get yesDeleteButton => _pick(
        hi: 'हाँ, डिलीट करें',
        en: 'Yes, Delete',
        ta: 'ஆம், நீக்கு',
      );
  String get checkoutButton => _pick(
        hi: 'चेकआउट',
        en: 'Checkout',
        ta: 'வெளியேற்று',
      );

  // ==================== Collect Rent Dialog ====================
  String get payFullDueQuick => _pick(
        hi: 'पूरा बाकी भरें',
        en: 'Pay Full Due',
        ta: 'முழு பாக்கி செலுத்து',
      );
  String get fullRentCardLabel => _pick(hi: 'पूरा किराया:', en: 'Full Rent:', ta: 'முழு வாடகை:');
  String get paidSoFarCardLabel => _pick(hi: 'अभी तक जमा:', en: 'Paid So Far:', ta: 'இதுவரை செலுத்தியது:');
  String get dueRentCardLabel => _pick(hi: 'बाकी किराया:', en: 'Due Rent:', ta: 'நிலுவை வாடகை:');
  String get enterAmountToPayLabel => _pick(
        hi: 'कितने पैसे जमा करने हैं (₹)',
        en: 'Amount to Pay (₹)',
        ta: 'செலுத்தும் தொகை (₹)',
      );
  String get errValidAmount => _pick(
        hi: 'सही राशि डालें',
        en: 'Enter valid amount',
        ta: 'சரியான தொகை இடவும்',
      );
  String errExceedsFullRent(double rent) => _pick(
        hi: 'पूरा किराया ₹${rent.toStringAsFixed(0)} से ज्यादा नहीं',
        en: 'Cannot exceed full rent ₹${rent.toStringAsFixed(0)}',
        ta: 'முழு வாடகை ₹${rent.toStringAsFixed(0)} க்கு மேல் கூடாது',
      );
  String errExceedsDueRent(double due) => _pick(
        hi: 'बाकी किराया ₹${due.toStringAsFixed(0)} से ज्यादा नहीं',
        en: 'Cannot exceed due rent ₹${due.toStringAsFixed(0)}',
        ta: 'நிலுவை ₹${due.toStringAsFixed(0)} க்கு மேல் கூடாது',
      );
  String get newTotalPaidLabel => _pick(
        hi: 'नया कुल जमा:',
        en: 'New Total Paid:',
        ta: 'புதிய மொத்த வரவு:',
      );
  String get newDueLabel => _pick(hi: 'नया बाकी:', en: 'New Due:', ta: 'புதிய நிலுவை:');
  String get startNextMonthTitle => _pick(
        hi: 'अगला महीना शुरू करें (+1 Month)',
        en: 'Start Next Month (+1 Month)',
        ta: 'அடுத்த மாதம் தொடங்கு (+1 மாதம்)',
      );
  String get startNextMonthSub => _pick(
        hi: 'सिर्फ तब चुनें जब नए महीने का किराया ले रहे हों',
        en: 'Select only when collecting next month’s cycle rent',
        ta: 'அடுத்த மாத வாடகை வசூலிக்கும்போது மட்டும் தேர்ந்தெடுக்கவும்',
      );
  String get paymentModeLabel => _pick(
        hi: 'भुगतान का तरीका',
        en: 'Payment Mode',
        ta: 'கட்டண முறை',
      );
  String get remarksOptionalLabel => _pick(
        hi: 'नोट / टिप्पणी (वैकल्पिक)',
        en: 'Note / Remarks (Optional)',
        ta: 'குறிப்பு (விருப்பத்திற்குரியது)',
      );
  String get savePaymentButton => _pick(
        hi: 'पैसे जमा करें',
        en: 'Save Payment',
        ta: 'கட்டணம் சேமி',
      );
  String paymentSavedSnack(double amount, double updatedPaid) => _pick(
        hi: '₹${amount.toStringAsFixed(0)} जमा हो गए! कुल जमा: ₹${updatedPaid.toStringAsFixed(0)}',
        en: '₹${amount.toStringAsFixed(0)} recorded! Total Paid: ₹${updatedPaid.toStringAsFixed(0)}',
        ta: '₹${amount.toStringAsFixed(0)} சேர்க்கப்பட்டது! மொத்தம்: ₹${updatedPaid.toStringAsFixed(0)}',
      );

  // ==================== Secondary Screens (Tenants / Rooms / Payments) ====================
  String get tenantTrackerTitle => _pick(
        hi: 'किरायेदार व किराया ट्रैकर',
        en: 'Tenant & Rent Tracker',
        ta: 'வாடகையாளர் & வாடகை',
      );
  String get searchTenantsScreenHint => _pick(
        hi: 'किरायेदार का नाम, कमरा या फ़ोन से खोजें...',
        en: 'Search by tenant name, room or phone...',
        ta: 'பெயர், அறை அல்லது எண் மூலம் தேடு...',
      );
  String dueInDaysShort(int days) => _pick(
        hi: '$days दिन में देय',
        en: 'Due in $days d',
        ta: '$days நாளில்',
      );
  String get collectRentBtn => _pick(hi: 'किराया लें', en: 'Collect Rent', ta: 'வாடகை வசூலி');
  String get removeTenantTooltip => _pick(
        hi: 'किरायेदार हटाएं',
        en: 'Remove Tenant',
        ta: 'வாடகையாளரை நீக்கு',
      );
  String get roomsAndBedsTitle => _pick(hi: 'कमरे व बेड', en: 'Rooms & Beds', ta: 'அறைகள் & படுக்கைகள்');
  String get addRoomBtn => _pick(hi: 'कमरा जोड़ें', en: 'Add Room', ta: 'அறை சேர்');
  String get noRoomsYet => _pick(
        hi: 'अभी कोई कमरा नहीं जोड़ा गया है',
        en: 'No rooms added yet',
        ta: 'இன்னும் அறைகள் சேர்க்கப்படவில்லை',
      );
  String get addFirstRoomBtn => _pick(
        hi: 'पहला कमरा जोड़ें',
        en: 'Add First Room',
        ta: 'முதல் அறையைச் சேர்',
      );
  String roomNumberTitle(String num) => _pick(hi: 'कमरा $num', en: 'Room $num', ta: 'அறை $num');
  String floorShort(String floor) => _pick(hi: '• $floor मंज़िल', en: '• $floor Fl', ta: '• $floor தளம்');
  String roomFullBadge(int cap) => _pick(hi: 'भरा ($cap/$cap)', en: 'FULL ($cap/$cap)', ta: 'நிரம்பியது ($cap/$cap)');
  String vacantBedsBadge(int avail) => _pick(hi: '$avail खाली बेड', en: '$avail Vacant Bed(s)', ta: '$avail காலி படுக்கை');
  String rentPerPersonLabel(double rent) => _pick(
        hi: '₹${rent.toStringAsFixed(0)} / व्यक्ति / 30 दिन',
        en: '₹${rent.toStringAsFixed(0)} / person / 30-days',
        ta: '₹${rent.toStringAsFixed(0)} / நபர் / 30 நாட்கள்',
      );
  String get currentOccupantsLabel => _pick(
        hi: 'मौजूदा किरायेदार:',
        en: 'Current Occupants:',
        ta: 'தற்போதைய நபர்கள்:',
      );
  String get noOccupantsText => _pick(
        hi: 'इस कमरे में अभी कोई किरायेदार नहीं है।',
        en: 'No tenants currently assigned to this room.',
        ta: 'இந்த அறையில் தற்போது யாரும் இல்லை.',
      );
  String deleteRoomTitle(String num) => _pick(
        hi: 'कमरा $num डिलीट करें?',
        en: 'Delete Room $num?',
        ta: 'அறை $num நீக்கவா?',
      );
  String get deleteRoomWarning => _pick(
        hi: 'इस कमरे को डिलीट करने पर इसका डेटा हट जाएगा।',
        en: 'Deleting this room will permanently remove its data.',
        ta: 'இந்த அறையை நீக்கினால் இதன் தரவு அழியும்.',
      );
  String get editRoomTitle => _pick(hi: 'कमरा एडिट करें', en: 'Edit Room', ta: 'அறை திருத்து');
  String get addNewRoomTitle => _pick(hi: 'नया कमरा जोड़ें', en: 'Add New Room', ta: 'புதிய அறை சேர்');
  String get roomNumberFieldLabel => _pick(
        hi: 'कमरा नंबर (जैसे 101, A-1)',
        en: 'Room Number (e.g. 101, A-1)',
        ta: 'அறை எண் (எ.கா. 101, A-1)',
      );
  String get errRoomNumberRequired => _pick(
        hi: 'कमरा नंबर जरूरी है',
        en: 'Room number required',
        ta: 'அறை எண் அவசியம்',
      );
  String get floorFieldLabel => _pick(
        hi: 'मंज़िल (जैसे ग्राउंड, 1st)',
        en: 'Floor (e.g. Ground, 1st, 2nd)',
        ta: 'தளம் (எ.கா. தரை, 1-ஆம்)',
      );
  String get capacityFieldLabel => _pick(
        hi: 'क्षमता (बेड)',
        en: 'Capacity (Beds)',
        ta: 'படுக்கை எண்ணிக்கை',
      );
  String get errValidBeds => _pick(hi: 'सही बेड संख्या', en: 'Valid beds count', ta: 'சரியான எண்ணிக்கை');
  String get rentPerPersonFieldLabel => _pick(
        hi: 'किराया / व्यक्ति (₹)',
        en: 'Rent / Person (₹)',
        ta: 'வாடகை / நபர் (₹)',
      );
  String get errValidRent => _pick(hi: 'सही किराया', en: 'Valid rent', ta: 'சரியான வாடகை');
  String get facilitiesFieldLabel => _pick(
        hi: 'नोट्स / सुविधाएं (जैसे AC, वॉशरूम)',
        en: 'Notes / Facilities (e.g. Attached washroom, AC)',
        ta: 'குறிப்புகள் / வசதிகள் (எ.கா. AC)',
      );
  String get updateRoomBtn => _pick(hi: 'कमरा अपडेट करें', en: 'Update Room', ta: 'அறையைப் புதுப்பி');
  String get saveRoomBtn => _pick(hi: 'कमरा सेव करें', en: 'Save Room', ta: 'அறையைச் சேமி');

  String get paymentsHistoryTitle => _pick(
        hi: 'भुगतान व कलेक्शन इतिहास',
        en: 'Payment & Collection History',
        ta: 'கட்டண & வசூல் வரலாறு',
      );
  String get noPaymentsRecorded => _pick(
        hi: 'अभी कोई भुगतान रिकॉर्ड नहीं हुआ है',
        en: 'No payment records found yet',
        ta: 'இன்னும் கட்டணப் பதிவுகள் இல்லை',
      );
  String get totalCollectionsLabel => _pick(
        hi: 'कुल कलेक्शन',
        en: 'Total Collections',
        ta: 'மொத்த வசூல்',
      );
  String get allTimeRecordedLabel => _pick(
        hi: 'अब तक का पूरा रिकॉर्ड',
        en: 'All Time Recorded',
        ta: 'இதுவரை பதிவானது',
      );

  // ==================== Multi-Business Mode (Room/PG, Gym, Library) ====================
  String get selectBusinessTitle => _pick(
        hi: 'अपना बिज़नेस चुनें',
        en: 'Choose Your Business',
        ta: 'உங்கள் வணிகத்தைத் தேர்ந்தெடுக்கவும்',
      );
  String get selectBusinessSubtitle => _pick(
        hi: 'ऐप आपके चुने हुए काम के हिसाब से दिखेगी। आप बाद में भी बदल सकते हैं।',
        en: 'The app will show only what your business needs. You can switch anytime.',
        ta: 'உங்கள் வணிகத்திற்குத் தேவையானவை மட்டுமே தெரியும். எப்போது வேண்டுமானாலும் மாற்றலாம்.',
      );
  String get businessRoomPgTitle => _pick(
        hi: 'रूम / पीजी / हॉस्टल',
        en: 'Room / PG / Hostel',
        ta: 'அறை / பிஜி / விடுதி',
      );
  String get businessRoomPgDesc => _pick(
        hi: 'किरायेदार, रूम नंबर, किराया, बिजली मीटर और ड्यू अलर्ट',
        en: 'Tenants, rooms, monthly rent, meter reading & due alerts',
        ta: 'வாடகையாளர், அறை, வாடகை, மீட்டர் & நிலுவை நினைவூட்டல்',
      );
  String get businessGymTitle => _pick(
        hi: 'जिम / फिटनेस सेंटर',
        en: 'Gym / Fitness Center',
        ta: 'ஜிம் / உடற்பயிற்சி மையம்',
      );
  String get businessGymDesc => _pick(
        hi: 'मेंबर, 1/3/6/12 महीने के प्लान, एक्सपायरी अलर्ट और हाज़िरी',
        en: 'Members, 1/3/6/12 mo plans, expiry alerts & attendance',
        ta: 'உறுப்பினர்கள், 1/3/6/12 மாத திட்டம், காலாவதி & வருகைப்பதிவு',
      );
  String get businessLibraryTitle => _pick(
        hi: 'लाइब्रेरी / स्टडी हॉल',
        en: 'Library / Study Hall',
        ta: 'நூலகம் / படிப்பகம்',
      );
  String get businessLibraryDesc => _pick(
        hi: 'सीट नंबर, शिफ्ट (सुबह/शाम), हाज़िरी और मासिक फीस',
        en: 'Seat number, shift timing, present/absent & monthly fees',
        ta: 'இருக்கை எண், ஷிப்ட், வருகைப்பதிவு & மாதக் கட்டணம்',
      );
  String get continueButton => _pick(
        hi: 'आगे बढ़ें',
        en: 'Continue',
        ta: 'தொடரவும்',
      );
  String get switchBusinessTooltip => _pick(
        hi: 'बिज़नेस बदलें',
        en: 'Switch Business',
        ta: 'வணிகத்தை மாற்று',
      );
  String get gymManagerSubtitle => _pick(
        hi: 'जिम मैनेजर',
        en: 'Gym Manager',
        ta: 'ஜிம் மேலாளர்',
      );
  String get libraryManagerSubtitle => _pick(
        hi: 'लाइब्रेरी मैनेजर',
        en: 'Library Manager',
        ta: 'நூலக மேலாளர்',
      );
  String get newMemberFab => _pick(
        hi: 'नया मेंबर',
        en: 'New Member',
        ta: 'புதிய உறுப்பினர்',
      );
  String get newStudentFab => _pick(
        hi: 'नया स्टूडेंट',
        en: 'New Student',
        ta: 'புதிய மாணவர்',
      );
  String get memberListTitle => _pick(
        hi: 'मेंबर सूची',
        en: 'Member List',
        ta: 'உறுப்பினர் பட்டியல்',
      );
  String get studentListTitle => _pick(
        hi: 'स्टूडेंट सूची',
        en: 'Student List',
        ta: 'மாணவர் பட்டியல்',
      );
  String get searchMemberHint => _pick(
        hi: 'नाम, मोबाइल या प्लान खोजें...',
        en: 'Search name, phone or plan...',
        ta: 'பெயர், மொபைல் அல்லது திட்டம் தேடு...',
      );
  String get searchStudentHint => _pick(
        hi: 'नाम, मोबाइल या सीट नंबर खोजें...',
        en: 'Search name, phone or seat...',
        ta: 'பெயர், மொபைல் அல்லது இருக்கை தேடு...',
      );
  String get fieldSeatNumberLabel => _pick(
        hi: 'सीट नंबर',
        en: 'Seat No.',
        ta: 'இருக்கை எண்',
      );
  String get fieldSeatHint => _pick(
        hi: 'जैसे S-12',
        en: 'e.g. S-12',
        ta: 'எ.கா. S-12',
      );
  String get fieldShiftLabel => _pick(
        hi: 'शिफ्ट',
        en: 'Shift',
        ta: 'ஷிப்ட்',
      );
  String get shiftMorning => _pick(hi: 'सुबह', en: 'Morning', ta: 'காலை');
  String get shiftEvening => _pick(hi: 'शाम', en: 'Evening', ta: 'மாலை');
  String get shiftNight => _pick(hi: 'रात', en: 'Night', ta: 'இரவு');
  String get shiftFullDay => _pick(hi: 'फुल डे', en: 'Full Day', ta: 'முழு நாள்');
  String get fieldPlanDurationLabel => _pick(
        hi: 'प्लान अवधि',
        en: 'Plan Duration',
        ta: 'திட்ட காலம்',
      );
  String get plan1Month => _pick(hi: '1 महीना', en: '1 Mo', ta: '1 மாதம்');
  String get plan3Months => _pick(hi: '3 महीने', en: '3 Mo', ta: '3 மாதம்');
  String get plan6Months => _pick(hi: '6 महीने', en: '6 Mo', ta: '6 மாதம்');
  String get plan12Months => _pick(hi: '1 साल', en: '1 Year', ta: '1 ஆண்டு');
  String get presentBadge => _pick(hi: 'उपस्थित', en: 'Present', ta: 'வந்தவர்');
  String get absentBadge => _pick(hi: 'अनुपस्थित', en: 'Absent', ta: 'வராதவர்');
  String get attendanceTooltip => _pick(
        hi: 'हाज़िरी लगाएं',
        en: 'Toggle Attendance',
        ta: 'வருகைப்பதிவு மாற்று',
      );
  String get memberNameLabel => _pick(
        hi: 'मेंबर का नाम *',
        en: 'Member Name *',
        ta: 'உறுப்பினர் பெயர் *',
      );
  String get studentNameLabel => _pick(
        hi: 'स्टूडेंट का नाम *',
        en: 'Student Name *',
        ta: 'மாணவர் பெயர் *',
      );
  String get joinDateLabel => _pick(
        hi: 'जॉइनिंग तारीख',
        en: 'Join Date',
        ta: 'சேர்ந்த தேதி',
      );
  String get monthlyFeeLabel => _pick(
        hi: 'मासिक फीस (₹) *',
        en: 'Monthly Fee (₹) *',
        ta: 'மாதக் கட்டணம் (₹) *',
      );
  String get planFeeLabel => _pick(
        hi: 'प्लान फीस (₹) *',
        en: 'Plan Fee (₹) *',
        ta: 'திட்ட கட்டணம் (₹) *',
      );
  String get addMemberTitle => _pick(
        hi: 'नया मेंबर जोड़ें',
        en: 'Add New Member',
        ta: 'புதிய உறுப்பினர் சேர்',
      );
  String get editMemberTitle => _pick(
        hi: 'मेंबर अपडेट करें',
        en: 'Edit Member',
        ta: 'உறுப்பினரைத் திருத்து',
      );
  String get addStudentTitle => _pick(
        hi: 'नया स्टूडेंट जोड़ें',
        en: 'Add New Student',
        ta: 'புதிய மாணவர் சேர்',
      );
  String get editStudentTitle => _pick(
        hi: 'स्टूडेंट अपडेट करें',
        en: 'Edit Student',
        ta: 'மாணவரைத் திருத்து',
      );
  String get shiftDisplayLabel => _pick(hi: 'शिफ्ट', en: 'Shift', ta: 'ஷிப்ட்');
  String shiftLocalized(String key) {
    switch (key) {
      case 'morning':
        return shiftMorning;
      case 'evening':
        return shiftEvening;
      case 'night':
        return shiftNight;
      case 'full_day':
        return shiftFullDay;
      default:
        return '';
    }
  }

  String planLocalized(String key) {
    switch (key) {
      case '1M':
        return plan1Month;
      case '3M':
        return plan3Months;
      case '6M':
        return plan6Months;
      case '12M':
        return plan12Months;
      default:
        return '';
    }
  }

  // ==================== Settings Screen ====================
  String get settingsTitle => _pick(
        hi: 'सेटिंग्स',
        en: 'Settings',
        ta: 'அமைப்புகள்',
      );
  String get settingsTooltip => _pick(
        hi: 'सेटिंग्स खोलें',
        en: 'Open Settings',
        ta: 'அமைப்புகளைத் திற',
      );
  String get sectionBusinessProfile => _pick(
        hi: 'बिज़नेस प्रोफ़ाइल',
        en: 'Business Profile',
        ta: 'வணிகச் சுயவிவரம்',
      );
  String get activeBusinessLabel => _pick(
        hi: 'अभी चालू बिज़नेस',
        en: 'Active Business',
        ta: 'தற்போதைய வணிகம்',
      );
  String get changeBusinessBtn => _pick(
        hi: 'बिज़नेस बदलें',
        en: 'Change Business',
        ta: 'வணிகத்தை மாற்று',
      );
  String get sectionLanguage => _pick(
        hi: 'भाषा चुनें',
        en: 'Language',
        ta: 'மொழி',
      );
  String get sectionAppearance => _pick(
        hi: 'थीम (डार्क / लाइट)',
        en: 'Appearance',
        ta: 'தோற்றம் (தீம்)',
      );
  String get lightModeLabel => _pick(
        hi: 'लाइट मोड',
        en: 'Light Mode',
        ta: 'லைட் மோட்',
      );
  String get darkModeLabel => _pick(
        hi: 'डार्क मोड',
        en: 'Dark Mode',
        ta: 'டார்க் மோட்',
      );
  String get sectionAccount => _pick(
        hi: 'अकाउंट',
        en: 'Account',
        ta: 'கணக்கு',
      );

  // ==================== Mode-specific Form Buttons & Sections ====================
  String get addMemberSubmitButton => _pick(
        hi: 'मेंबर जोड़ें',
        en: 'Add Member',
        ta: 'உறுப்பினர் சேர்',
      );
  String get addStudentSubmitButton => _pick(
        hi: 'स्टूडेंट जोड़ें',
        en: 'Add Student',
        ta: 'மாணவர் சேர்',
      );
  String get sectionMemberPlanDetails => _pick(
        hi: 'मेंबर, प्लान और शिफ्ट',
        en: 'Member, Plan & Shift',
        ta: 'உறுப்பினர், திட்டம் & ஷிப்ட்',
      );
  String get sectionStudentSeatDetails => _pick(
        hi: 'स्टूडेंट, सीट और शिफ्ट',
        en: 'Student, Seat & Shift',
        ta: 'மாணவர், இருக்கை & ஷிப்ட்',
      );
  String get sectionFeeCalc => _pick(
        hi: 'फीस और भुगतान हिसाब',
        en: 'Fee & Payment Calculation',
        ta: 'கட்டணம் & செலுத்தும் கணக்கு',
      );
  String get memberAddedSnack => _pick(
        hi: 'मेंबर जुड़ गया!',
        en: 'Member added!',
        ta: 'உறுப்பினர் சேர்க்கப்பட்டார்!',
      );
  String get memberUpdatedSnack => _pick(
        hi: 'मेंबर अपडेट हो गया!',
        en: 'Member updated!',
        ta: 'உறுப்பினர் புதுப்பிக்கப்பட்டார்!',
      );
  String get studentAddedSnack => _pick(
        hi: 'स्टूडेंट जुड़ गया!',
        en: 'Student added!',
        ta: 'மாணவர் சேர்க்கப்பட்டார்!',
      );
  String get studentUpdatedSnack => _pick(
        hi: 'स्टूडेंट अपडेट हो गया!',
        en: 'Student updated!',
        ta: 'மாணவர் புதுப்பிக்கப்பட்டார்!',
      );
  String get addMemberSubtitle => _pick(
        hi: 'प्लान चुनें और मेंबर जोड़ें',
        en: 'Select plan & add gym member',
        ta: 'திட்டத்தைத் தேர்ந்து உறுப்பினரைச் சேர்க்கவும்',
      );
  String get editMemberSubtitle => _pick(
        hi: 'मेंबर की जानकारी अपडेट करें',
        en: 'Update member details',
        ta: 'உறுப்பினர் விவரங்களைப் புதுப்பிக்கவும்',
      );
  String get addStudentSubtitle => _pick(
        hi: 'सीट व शिफ्ट चुनें और स्टूडेंट जोड़ें',
        en: 'Select seat, shift & add student',
        ta: 'இருக்கை, ஷிப்ட் தேர்ந்து மாணவரைச் சேர்க்கவும்',
      );
  String get editStudentSubtitle => _pick(
        hi: 'स्टूडेंट की जानकारी अपडेट करें',
        en: 'Update student details',
        ta: 'மாணவர் விவரங்களைப் புதுப்பிக்கவும்',
      );

  // ==================== Library Custom Slots & 3-State Attendance ====================
  String get fieldSlotHoursLabel => _pick(
        hi: 'घंटे (Hours)',
        en: 'Hours / Day',
        ta: 'மணிநேரம்',
      );
  String get fieldSlotHoursHint => _pick(
        hi: 'जैसे 6',
        en: 'e.g. 6',
        ta: 'எ.கா. 6',
      );
  String get fieldSlotTimingLabel => _pick(
        hi: 'समय (Timing)',
        en: 'Slot Timing',
        ta: 'நேரம்',
      );
  String get fieldSlotTimingHint => _pick(
        hi: 'जैसे 10 PM - 4 AM',
        en: 'e.g. 10 PM - 4 AM',
        ta: 'எ.கா. 10 PM - 4 AM',
      );
  String hoursShort(String h) => _pick(
        hi: '$h घंटे',
        en: '$h hrs',
        ta: '$h மணி',
      );
  String get fullDayBadge => _pick(hi: 'फुल डे', en: 'Full Day', ta: 'முழு நாள்');
  String get halfDayBadge => _pick(hi: 'हाफ डे', en: 'Half Day', ta: 'அரை நாள்');
  String daysLoggedLabel(String d) => _pick(
        hi: '$d दिन',
        en: '$d days',
        ta: '$d நாள்',
      );

  // ==================== Civil / Labour Mode ====================
  String get businessLabourTitle => _pick(
        hi: 'सिविल / लेबर ठेकेदार',
        en: 'Civil / Labour Manager',
        ta: 'கட்டுமானம் / தொழிலாளர்',
      );
  String get businessLabourDesc => _pick(
        hi: 'मिस्त्री/लेबर, डेली रेट, फुल/हाफ हाज़िरी और एडवांस हिसाब',
        en: 'Workers, daily wage, full/half hajri & advance balance',
        ta: 'தொழிலாளர், தினசரி கூலி, வருகை & முன்பணம் கணக்கு',
      );
  String get labourManagerSubtitle => _pick(
        hi: 'लेबर मैनेजर',
        en: 'Labour Manager',
        ta: 'தொழிலாளர் மேலாளர்',
      );
  String get newLabourFab => _pick(
        hi: 'नया लेबर',
        en: 'New Worker',
        ta: 'புதிய தொழிலாளர்',
      );
  String get labourListTitle => _pick(
        hi: 'लेबर सूची',
        en: 'Workers List',
        ta: 'தொழிலாளர் பட்டியல்',
      );
  String get searchLabourHint => _pick(
        hi: 'नाम, मोबाइल या काम खोजें...',
        en: 'Search name, phone or role...',
        ta: 'பெயர், மொபைல் அல்லது பணி தேடு...',
      );
  String get addLabourTitle => _pick(
        hi: 'नया लेबर जोड़ें',
        en: 'Add New Worker',
        ta: 'புதிய தொழிலாளர் சேர்',
      );
  String get editLabourTitle => _pick(
        hi: 'लेबर अपडेट करें',
        en: 'Edit Worker',
        ta: 'தொழிலாளர் திருத்து',
      );
  String get addLabourSubtitle => _pick(
        hi: 'काम व डेली रेट डालें',
        en: 'Enter role & daily wage rate',
        ta: 'பணி & தினசரி கூலி இடவும்',
      );
  String get editLabourSubtitle => _pick(
        hi: 'लेबर की जानकारी अपडेट करें',
        en: 'Update worker details',
        ta: 'தொழிலாளர் விவரங்களைப் புதுப்பி',
      );
  String get addLabourSubmitButton => _pick(
        hi: 'लेबर जोड़ें',
        en: 'Add Worker',
        ta: 'தொழிலாளர் சேர்',
      );
  String get labourNameLabel => _pick(
        hi: 'लेबर का नाम *',
        en: 'Worker Name *',
        ta: 'தொழிலாளர் பெயர் *',
      );
  String get workerRoleLabel => _pick(
        hi: 'काम / भूमिका',
        en: 'Work / Role',
        ta: 'பணி / வகை',
      );
  String get dailyRateLabel => _pick(
        hi: 'दिहाड़ी रेट (₹/दिन) *',
        en: 'Daily Wage (₹/day) *',
        ta: 'தினசரி கூலி (₹/நாள்) *',
      );
  String get advanceGivenLabel => _pick(
        hi: 'एडवांस / खर्ची दी (₹)',
        en: 'Advance Paid (₹)',
        ta: 'முன்பணம் (₹)',
      );
  String get sectionLabourDetails => _pick(
        hi: 'लेबर व काम का विवरण',
        en: 'Worker & Role Details',
        ta: 'தொழிலாளர் & பணி விவரம்',
      );
  String get sectionWageAdvance => _pick(
        hi: 'दिहाड़ी रेट और एडवांस',
        en: 'Daily Wage & Advance',
        ta: 'தினசரி கூலி & முன்பணம்',
      );
  String get labourAddedSnack => _pick(
        hi: 'लेबर जुड़ गया!',
        en: 'Worker added!',
        ta: 'தொழிலாளர் சேர்க்கப்பட்டார்!',
      );
  String get labourUpdatedSnack => _pick(
        hi: 'लेबर अपडेट हो गया!',
        en: 'Worker updated!',
        ta: 'தொழிலாளர் புதுப்பிக்கப்பட்டார்!',
      );
  String get roleMistri => _pick(hi: 'मिस्त्री', en: 'Mistri', ta: 'மேஸ்திரி');
  String get roleHelper => _pick(hi: 'हेल्पर', en: 'Helper', ta: 'உதவியாளர்');
  String get roleElectrician => _pick(hi: 'इलेक्ट्रीशियन', en: 'Electrician', ta: 'மின்சாரம்');
  String get rolePainter => _pick(hi: 'पेंटर', en: 'Painter', ta: 'பெயிண்டர்');
  String roleLocalized(String key) {
    switch (key) {
      case 'mistri':
        return roleMistri;
      case 'helper':
        return roleHelper;
      case 'electrician':
        return roleElectrician;
      case 'painter':
        return rolePainter;
      default:
        return key;
    }
  }
  String get metricTotalAdvanceTitle => _pick(
        hi: 'कुल एडवांस दिया',
        en: 'Total Advance Given',
        ta: 'மொத்த முன்பணம்',
      );
  String get metricTotalPayableTitle => _pick(
        hi: 'कुल देना बाकी',
        en: 'Total Balance Payable',
        ta: 'மொத்த நிலுவை',
      );
  String labourSummary(double days, double earned, double adv) => _pick(
        hi: '${days.toStringAsFixed(1)} दिन • कमाई ₹${earned.toStringAsFixed(0)} • एडवांस ₹${adv.toStringAsFixed(0)}',
        en: '${days.toStringAsFixed(1)} days • Earned ₹${earned.toStringAsFixed(0)} • Adv ₹${adv.toStringAsFixed(0)}',
        ta: '${days.toStringAsFixed(1)} நாள் • சம்பளம் ₹${earned.toStringAsFixed(0)} • முன் ₹${adv.toStringAsFixed(0)}',
      );
  String perDayBadge(double rate) => _pick(
        hi: '₹${rate.toStringAsFixed(0)}/दिन',
        en: '₹${rate.toStringAsFixed(0)}/day',
        ta: '₹${rate.toStringAsFixed(0)}/நாள்',
      );

  // ==================== Mode-specific Empty States ====================
  String get noMembersAdded => _pick(
        hi: 'अभी कोई मेंबर नहीं जुड़ा',
        en: 'No members added yet',
        ta: 'இன்னும் உறுப்பினர்கள் இல்லை',
      );
  String get noStudentsAdded => _pick(
        hi: 'अभी कोई स्टूडेंट नहीं जुड़ा',
        en: 'No students added yet',
        ta: 'இன்னும் மாணவர்கள் இல்லை',
      );
  String get noLabourAdded => _pick(
        hi: 'अभी कोई लेबर नहीं जुड़ा',
        en: 'No workers added yet',
        ta: 'இன்னும் தொழிலாளர்கள் இல்லை',
      );
  String get addFirstMember => _pick(
        hi: 'पहला मेंबर जोड़ें',
        en: 'Add First Member',
        ta: 'முதல் உறுப்பினர் சேர்',
      );
  String get addFirstStudent => _pick(
        hi: 'पहला स्टूडेंट जोड़ें',
        en: 'Add First Student',
        ta: 'முதல் மாணவர் சேர்',
      );
  String get addFirstLabour => _pick(
        hi: 'पहला लेबर जोड़ें',
        en: 'Add First Worker',
        ta: 'முதல் தொழிலாளர் சேர்',
      );

  // ==================== Attendance History Calendar ====================
  String get attendanceHistoryTitle => _pick(
        hi: 'हाज़िरी रिकॉर्ड',
        en: 'Attendance History',
        ta: 'வருகைப்பதிவு வரலாறு',
      );
  String get presentDaysLabel => _pick(hi: 'उपस्थित', en: 'Present', ta: 'வந்த நாள்');
  String get absentDaysLabel => _pick(hi: 'अनुपस्थित', en: 'Absent', ta: 'வராத நாள்');
  String get halfDaysLabel => _pick(hi: 'हाफ डे', en: 'Half Day', ta: 'அரை நாள்');
  String get confirmAttendanceChangeTitle => _pick(
        hi: 'हाज़िरी बदलें?',
        en: 'Change Attendance?',
        ta: 'வருகைப்பதிவை மாற்றவா?',
      );
  String confirmAttendanceChangeDesc(String date, String from, String to) =>
      _pick(
        hi: 'क्या आप $date की हाज़िरी "$from" से बदलकर "$to" करना चाहते हैं?',
        en: 'Do you want to change attendance for $date from "$from" to "$to"?',
        ta: '$date அன்றைய வருகையை "$from" என்பதிலிருந்து "$to" ஆக மாற்றவா?',
      );
  String get confirmButton => _pick(hi: 'हाँ, बदलें', en: 'Yes, Change', ta: 'ஆம், மாற்று');
  String get tapDateToEditHint => _pick(
        hi: 'किसी भी तारीख पर टैप करके हाज़िरी बदलें',
        en: 'Tap any date to update attendance',
        ta: 'தேதியைத் தட்டி வருகையை மாற்றவும்',
      );

  // ==================== Mode-specific Filters ====================
  String filterPresent(int n) => _pick(hi: 'उपस्थित ($n)', en: 'Present ($n)', ta: 'வந்தவர் ($n)');
  String filterAbsent(int n) => _pick(hi: 'अनुपस्थित ($n)', en: 'Absent ($n)', ta: 'வராதவர் ($n)');
  String filterFullDay(int n) => _pick(hi: 'फुल डे ($n)', en: 'Full Day ($n)', ta: 'முழு நாள் ($n)');
  String filterHalfDay(int n) => _pick(hi: 'हाफ डे ($n)', en: 'Half Day ($n)', ta: 'அரை நாள் ($n)');
  String filterPendingFee(int n) => _pick(hi: 'फीस बाकी ($n)', en: 'Fee Due ($n)', ta: 'கட்டணம் பாக்கி ($n)');
  String filterExpiring(int n) => _pick(hi: 'खत्म होने वाला ($n)', en: 'Expiring ($n)', ta: 'காலாவதி ($n)');

  // ==================== Hotel / Lodge Mode ====================
  String get businessHotelTitle => _pick(
        hi: 'होटल / लॉज बुकिंग',
        en: 'Hotel / Lodge Booking',
        ta: 'ஹோட்டல் / லாட்ஜ் முன்பதிவு',
      );
  String get businessHotelDesc => _pick(
        hi: 'चेक-इन/आउट, प्रति रात रेट, गेस्ट ID, एडवांस व बिल',
        en: 'Check-in/out, per-night rate, guest ID, advance & bill',
        ta: 'செக்-இன்/அவுட், இரவு கட்டணம், விருந்தினர் ID & பில்',
      );
  String get hotelManagerSubtitle => _pick(
        hi: 'होटल मैनेजर',
        en: 'Hotel Manager',
        ta: 'ஹோட்டல் மேலாளர்',
      );
  String get newBookingFab => _pick(
        hi: 'नई बुकिंग',
        en: 'New Booking',
        ta: 'புதிய முன்பதிவு',
      );
  String get bookingsListTitle => _pick(
        hi: 'बुकिंग सूची',
        en: 'Bookings List',
        ta: 'முன்பதிவு பட்டியல்',
      );
  String get searchHotelHint => _pick(
        hi: 'गेस्ट नाम, मोबाइल या रूम खोजें...',
        en: 'Search guest, phone or room...',
        ta: 'விருந்தினர், மொபைல் அல்லது அறை தேடு...',
      );
  String get noBookingsAdded => _pick(
        hi: 'अभी कोई बुकिंग नहीं है',
        en: 'No bookings added yet',
        ta: 'இன்னும் முன்பதிவுகள் இல்லை',
      );
  String get addFirstBooking => _pick(
        hi: 'पहली बुकिंग जोड़ें',
        en: 'Add First Booking',
        ta: 'முதல் முன்பதிவு சேர்',
      );
  String get addBookingTitle => _pick(
        hi: 'नई बुकिंग जोड़ें',
        en: 'Add New Booking',
        ta: 'புதிய முன்பதிவு சேர்',
      );
  String get editBookingTitle => _pick(
        hi: 'बुकिंग अपडेट करें',
        en: 'Edit Booking',
        ta: 'முன்பதிவு திருத்து',
      );
  String get addBookingSubtitle => _pick(
        hi: 'गेस्ट, रूम व चेक-इन/आउट तारीख भरें',
        en: 'Enter guest, room & stay dates',
        ta: 'விருந்தினர், அறை & தேதி இடவும்',
      );
  String get editBookingSubtitle => _pick(
        hi: 'बुकिंग विवरण अपडेट करें',
        en: 'Update booking details',
        ta: 'முன்பதிவு விவரங்களைப் புதுப்பி',
      );
  String get addBookingSubmitButton => _pick(
        hi: 'बुकिंग सेव करें',
        en: 'Save Booking',
        ta: 'முன்பதிவு சேமி',
      );
  String get guestNameLabel => _pick(
        hi: 'गेस्ट का नाम *',
        en: 'Guest Name *',
        ta: 'விருந்தினர் பெயர் *',
      );
  String get sectionBookingDetails => _pick(
        hi: 'गेस्ट, रूम और ID विवरण',
        en: 'Guest, Room & ID Details',
        ta: 'விருந்தினர், அறை & ID விவரம்',
      );
  String get sectionStayBilling => _pick(
        hi: 'प्रति रात रेट, एक्स्ट्रा व पेमेंट',
        en: 'Nightly Rate, Extras & Payment',
        ta: 'இரவு கட்டணம், கூடுதல் & செலுத்தல்',
      );
  String get checkInDateLabel => _pick(
        hi: 'चेक-इन तारीख',
        en: 'Check-In Date',
        ta: 'செக்-இன் தேதி',
      );
  String get checkOutDateLabel => _pick(
        hi: 'चेक-आउट तारीख',
        en: 'Check-Out Date',
        ta: 'செக்-அவுட் தேதி',
      );
  String get roomRatePerNightLabel => _pick(
        hi: 'रेट / रात (₹) *',
        en: 'Rate / Night (₹) *',
        ta: 'கட்டணம் / இரவு (₹) *',
      );
  String get extraChargesLabel => _pick(
        hi: 'एक्स्ट्रा चार्ज (₹)',
        en: 'Extra Charges (₹)',
        ta: 'கூடுதல் கட்டணம் (₹)',
      );
  String get guestCountLabel => _pick(
        hi: 'गेस्ट संख्या',
        en: 'Guests',
        ta: 'விருந்தினர்',
      );
  String get idProofLabel => _pick(
        hi: 'ID प्रूफ (आधार/PAN)',
        en: 'ID Proof (Optional)',
        ta: 'அடையாள எண் (விருப்பம்)',
      );
  String get idProofHint => _pick(
        hi: 'जैसे 1234-5678-9012',
        en: 'e.g. Aadhaar / PAN No.',
        ta: 'எ.கா. ஆதார் / PAN',
      );
  String get bookingStatusLabel => _pick(
        hi: 'बुकिंग स्टेटस',
        en: 'Booking Status',
        ta: 'முன்பதிவு நிலை',
      );
  String get statusBooked => _pick(hi: 'बुक्ड', en: 'Booked', ta: 'முன்பதிவு');
  String get statusCheckedIn => _pick(hi: 'चेक-इन', en: 'Checked In', ta: 'வந்தவர்');
  String get statusCheckedOut => _pick(hi: 'चेक-आउट', en: 'Checked Out', ta: 'சென்றவர்');
  String get bookingAddedSnack => _pick(
        hi: 'बुकिंग सेव हो गई!',
        en: 'Booking saved!',
        ta: 'முன்பதிவு சேமிக்கப்பட்டது!',
      );
  String get bookingUpdatedSnack => _pick(
        hi: 'बुकिंग अपडेट हो गई!',
        en: 'Booking updated!',
        ta: 'முன்பதிவு புதுப்பிக்கப்பட்டது!',
      );
  String nightsBadge(int n) => _pick(
        hi: '$n रात',
        en: n == 1 ? '1 Night' : '$n Nights',
        ta: '$n இரவு',
      );
  String guestsBadge(int n) => _pick(
        hi: '$n गेस्ट',
        en: n == 1 ? '1 Guest' : '$n Guests',
        ta: '$n பேர்',
      );
  String hotelSummary(int nights, double total, double paid) => _pick(
        hi: '$nights रात • बिल ₹${total.toStringAsFixed(0)} • जमा ₹${paid.toStringAsFixed(0)}',
        en: '${nights}N • Bill ₹${total.toStringAsFixed(0)} • Paid ₹${paid.toStringAsFixed(0)}',
        ta: '$nights இரவு • பில் ₹${total.toStringAsFixed(0)} • வரவு ₹${paid.toStringAsFixed(0)}',
      );
  String get metricHotelAdvanceTitle => _pick(
        hi: 'कुल प्राप्त राशि',
        en: 'Total Received',
        ta: 'மொத்த வரவு',
      );
  String get metricHotelDueTitle => _pick(
        hi: 'कुल बिल बाकी',
        en: 'Total Bill Due',
        ta: 'மொத்த நிலுவை',
      );
  String filterBooked(int n) => _pick(hi: 'बुक्ड ($n)', en: 'Booked ($n)', ta: 'முன்பதிவு ($n)');
  String filterCheckedIn(int n) => _pick(hi: 'चेक-इन ($n)', en: 'Checked In ($n)', ta: 'வந்தவர் ($n)');
  String get checkOutBtn => _pick(hi: 'आउट', en: 'Out', ta: 'அவுட்');
  String get checkInBtn => _pick(hi: 'इन', en: 'In', ta: 'இன்');
  String bookingStatusLocalized(String status) {
    switch (status) {
      case 'booked':
        return statusBooked;
      case 'checked_out':
        return statusCheckedOut;
      default:
        return statusCheckedIn;
    }
  }
}
