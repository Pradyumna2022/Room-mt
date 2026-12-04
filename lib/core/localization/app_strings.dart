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
        hi: 'किरायेदार और किराये का स्मार्ट रजिस्टर',
        en: 'Smart Register for Tenants & Rent',
        ta: 'வாடகை & அறைகளின் ஸ்மார்ட் பதிவேடு',
      );
  String get splashPillRooms => _pick(
        hi: 'कमरे व किरायेदार',
        en: 'Rooms & Tenants',
        ta: 'அறை & வாடகையாளர்',
      );
  String get splashPillPaidDue => _pick(
        hi: 'जमा व बाकी',
        en: 'Paid & Due',
        ta: 'செலுத்திய & நிலுவை',
      );
  String get splashPillAlert => _pick(
        hi: '2-दिन अलर्ट',
        en: '2-Day Alert',
        ta: '2-நாள் எச்சரிக்கை',
      );
  String get splashOpening => _pick(
        hi: 'आपका रजिस्टर खुल रहा है',
        en: 'Opening Your Register',
        ta: 'உங்கள் பதிவேடு திறக்கிறது',
      );

  // ==================== Login Screen ====================
  String get smartRoomManagement => _pick(
        hi: 'स्मार्ट रूम मैनेजमेंट',
        en: 'Smart Room Management',
        ta: 'ஸ்மார்ட் அறை மேலாண்மை',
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
        hi: 'आपका RoomP रजिस्टर तैयार है',
        en: 'Your RoomP register is ready',
        ta: 'உங்கள் RoomP பதிவேடு தயாராக உள்ளது',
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
        hi: 'आपके बिना RoomP अकेला पड़ जाएगा... क्या आप सच में लॉगआउट करना चाहते हैं?',
        en: 'RoomP will miss you... Are you sure you want to logout?',
        ta: 'நீங்கள் இல்லாமல் RoomP தனிமையில் இருக்கும்... நிச்சயம் வெளியேற வேண்டுமா?',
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
}
