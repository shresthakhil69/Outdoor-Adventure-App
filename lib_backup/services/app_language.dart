import 'package:flutter/material.dart';

class AppLanguage extends InheritedNotifier<ValueNotifier<String>> {
  const AppLanguage({
    super.key,
    required ValueNotifier<String> notifier,
    required super.child,
  }) : super(notifier: notifier);

  static ValueNotifier<String> of(BuildContext context) {
    final widget =
        context.dependOnInheritedWidgetOfExactType<AppLanguage>();
    return widget?.notifier ?? ValueNotifier<String>('English (US)');
  }

  static String current(BuildContext context) {
    return of(context).value;
  }

  static void setLanguage(BuildContext context, String lang) {
    of(context).value = lang;
  }

  // Master translation dictionary for all screens
  static final Map<String, Map<String, String>> _translations = {
    'English (US)': {
      // Home
      'homeWelcome': 'Namaste, Pemba! 🙏',
      'homeSubtitle': 'High-Altitude Expedition Engine Active • All saved trails synced.',
      'savedTrails': 'Saved Trails',
      'savedBadge': '3 Saved',
      'readyOffline': 'Ready Offline',

      // Login
      'loginHeader': 'Sign In to Trail Pass',
      'loginDesc': 'Access offline Himalayan topo maps, verified Sherpa routes, and TIMS permits seamlessly.',
      'emailLabel': 'Email Address',
      'emailHint': 'name@example.com',
      'passwordLabel': 'Password',
      'forgotPassword': 'Forgot password?',
      'cacheSession': 'Cache offline session for 30 days',
      'loginBtn': 'Log In to Trail Pass',
      'orContinueWith': 'OR CONTINUE WITH',
      'continueGoogle': 'Continue with Google',
      'passkeySignIn': 'Passkey & Biometric Sign-in',
      'newBackcountry': 'New to the backcountry?',
      'registerPass': 'Register Trail Pass',

      // Onboarding
      'onboardingSubtitle': 'NEPAL BACKCOUNTRY NAVIGATION',
      'onboardingDesc': 'Explore the roof of the world — sacred alpine passes, glacial ridges, and untouched high Himalayan valleys.',
      'startExpedition': 'Start Expedition',
      'alreadyHavePass': 'I already have a Trail Pass',

      // Settings
      'settingsTitle': 'Settings',
      'settingsSubtitle': 'Preferences & Expedition Account',
      'safetyTitle': 'Safety & Emergency Protocol',
      'priority': 'Priority 1',
      'emergencyContacts': 'Emergency Contacts',
      'emergencyCaption': 'Alerted on SOS dispatch & missed check-ins',
      'satellitePairing': 'Satellite Device Pairing',
      'satelliteCaption': 'ANT+ & Bluetooth telemetry bridge active',
      'overdueCheckIn': 'Overdue Check-in Window',
      'overdueCaption': 'Auto-flags safety contacts after +45 min',
      'privacyTitle': 'Privacy & Beacon Visibility',
      'liveLocation': 'Live Location Sharing',
      'liveLocationDesc': 'Share live breadcrumb trail during active expeditions',
      'profileVisibility': 'Profile & Trail Visibility',
      'profileVisibilityCap': 'Ascents and field reviews visible to vetted mountaineers',
      'hideCampGeofence': 'Hide Camp & Lodging Geofence',
      'hideCampDesc': 'Automatically conceal start/finish locations within 500m of personal lodgings',
      'telemetryTitle': 'Diagnostic Field Telemetry',
      'preferencesTitle': 'App & Regional Preferences',
      'languageTitle': 'Language & Dialect',
      'languageCap': 'English / नेपाली / Sherpa / Tibetan support',
      'unitsTitle': 'Units of Measurement',
      'datumTitle': 'Geodetic & Altitude Datum',
      'offlineStorage': 'Offline Topo Map Storage',
      'cloudSync': 'Cloud Sync & Tile Cache',
      'clearTiles': 'Clear Tiles',
      'logout': 'Log Out of Yak & Trail',
      'manageAccount': 'Manage Account & Credentials',
      'manageSubtitle': 'Password, multi-factor & rescue ID',
    },
    'Nepali (नेपाल)': {
      // Home
      'homeWelcome': 'नमस्ते, पेम्बा! 🙏',
      'homeSubtitle': 'उच्च-उचाइ पदयात्रा इन्जिन सक्रिय छ • सबै सुरक्षित गरिएका ट्रेलहरू सिङ्क गरियो।',
      'savedTrails': 'सुरक्षित गरिएका ट्रेलहरू',
      'savedBadge': '३ सुरक्षित',
      'readyOffline': 'अफलाइन तयार छ',

      // Login
      'loginHeader': 'ट्रेल पासमा साइन इन गर्नुहोस्',
      'loginDesc': 'अफलाइन हिमाली टोपो नक्सा, प्रमाणित शेर्पा मार्ग र TIMS परमिटहरू सहज रूपमा पहुँच गर्नुहोस्।',
      'emailLabel': 'इमेल ठेगाना',
      'emailHint': 'नाम@उदाहरण.कम',
      'passwordLabel': 'पासवर्ड',
      'forgotPassword': 'पासवर्ड बिर्सनुभयो?',
      'cacheSession': '३० दिनका लागि अफलाइन सत्र क्यास गर्नुहोस्',
      'loginBtn': 'ट्रेल पासमा लग इन गर्नुहोस्',
      'orContinueWith': 'वा यसबाट जारी राख्नुहोस्',
      'continueGoogle': 'गूगलबाट जारी राख्नुहोस्',
      'passkeySignIn': 'पासकुञ्जी र बायोमेट्रिक साइन-इन',
      'newBackcountry': 'पदयात्रामा नयाँ हुनुहुन्छ?',
      'registerPass': 'ट्रेल पास दर्ता गर्नुहोस्',

      // Onboarding
      'onboardingSubtitle': 'नेपाल हिमाली नेभिगेसन',
      'onboardingDesc': 'विश्वको धुरी अन्वेषण गर्नुहोस् — पवित्र हिमाली भञ्ज्याङहरू, ग्लेशियर चुचुराहरू र उच्च उपत्यकाहरू।',
      'startExpedition': 'अभियान सुरु गर्नुहोस्',
      'alreadyHavePass': 'मसँग पहिले नै ट्रेल पास छ',

      // Settings
      'settingsTitle': 'सेटिङ्हरू',
      'settingsSubtitle': 'प्राथमिकताहरू र पदयात्रा खाता',
      'safetyTitle': 'सुरक्षा र आपतकालीन प्रोटोकल',
      'priority': 'प्राथमिकता १',
      'emergencyContacts': 'आपतकालीन सम्पर्कहरू',
      'emergencyCaption': 'एसओएस प्रेषण र चेक-इनमा चेतावनी दिइन्छ',
      'satellitePairing': 'स्याटेलाइट उपकरण जोडी (Garmin inReach)',
      'satelliteCaption': 'ANT+ र ब्लुटुथ टेलिमेट्री ब्रिज सक्रिय छ',
      'overdueCheckIn': 'समयनाघेको चेक-इन विन्डो',
      'overdueCaption': '+४५ मिनेट पछि सुरक्षा सम्पर्कहरूलाई सूचित गर्छ',
      'privacyTitle': 'गोपनीयता र बीकन दृश्यता',
      'liveLocation': 'प्रत्यक्ष स्थान साझेदारी (Live Location)',
      'liveLocationDesc': 'सक्रिय पदयात्रामा प्रत्यक्ष मार्ग ट्रेल साझा गर्नुहोस्',
      'profileVisibility': 'प्रोफाइल र ट्रेल दृश्यता',
      'profileVisibilityCap': 'आरोहण र समीक्षाहरू हिमाली पर्वतारोहीहरूलाई दृश्यमान छ',
      'hideCampGeofence': 'क्याम्प र बसोबास जिओफेन्स लुकाउनुहोस्',
      'hideCampDesc': '५०० मिटर भित्रका स्थानहरू स्वतः लुकाउनुहोस्',
      'telemetryTitle': 'निदान क्षेत्र टेलिमेट्री',
      'preferencesTitle': 'एप र क्षेत्रीय प्राथमिकताहरू',
      'languageTitle': 'भाषा र बोली',
      'languageCap': 'नेपाली (नेपाल) चयन गरिएको छ',
      'unitsTitle': 'मापनका एकाइहरू',
      'datumTitle': 'जियोडेटिक र उचाइ डेटम',
      'offlineStorage': 'अफलाइन टोपो नक्सा भण्डारण',
      'cloudSync': 'क्लाउड सिङ्क र नक्सा क्यास',
      'clearTiles': 'क्यास सफा गर्नुहोस्',
      'logout': 'याक एण्ड ट्रेलबाट लग आउट गर्नुहोस्',
      'manageAccount': 'खाता र परिचयपत्र प्रबन्ध गर्नुहोस्',
      'manageSubtitle': 'पासवर्ड, दुई-कारकीय प्रमाणीकरण र उद्धार आईडी',
    },
    'Sherpa (Sharwa / ཤར་པའི་སྐད)': {
      // Home
      'homeWelcome': 'नमस्ते, पेम्बा (ཤར་པ)! 🙏',
      'homeSubtitle': 'लामा रिजेन इन्जिन सक्रिय छ • सबै म्याप र ट्रेलहरू सिङ्क छ।',
      'savedTrails': 'सुरक्षित म्याप र ट्रेलहरू (ཤར་པ)',
      'savedBadge': '३ सुरक्षित म्याप',
      'readyOffline': 'अफलाइन तयार छ',

      // Login
      'loginHeader': 'ट्रेल पास साइन इन (ཤར་པ)',
      'loginDesc': 'अफलाइन म्याप, शेर्पा बाटो र TIMS परमिट सहज पहुँच गर्नुहोस्।',
      'emailLabel': 'इमेल ठेगाना',
      'emailHint': 'name@example.com',
      'passwordLabel': 'पासवर्ड',
      'forgotPassword': 'पासवर्ड बिर्सनुभयो?',
      'cacheSession': '३० दिनको लागि सत्र क्यास गर्नुहोस्',
      'loginBtn': 'लग इन गर्नुहोस् (Log In)',
      'orContinueWith': 'वा अन्य विकल्प',
      'continueGoogle': 'Google बाट जारी राख्नुहोस्',
      'passkeySignIn': 'बायोमेट्रिक साइन-इन',
      'newBackcountry': 'हिमाली यात्रामा नयाँ हुनुहुन्छ?',
      'registerPass': 'ट्रेल पास दर्ता गर्नुहोस्',

      // Onboarding
      'onboardingSubtitle': 'नेपाल हिमाली बाटो (ཤར་པའི་སྐད)',
      'onboardingDesc': 'जोमोलाङ्मा र पवित्र हिमाली भञ्ज्याङहरू अन्वेषण गर्नुहोस्।',
      'startExpedition': 'यात्रा सुरु गर्नुहोस् (Start)',
      'alreadyHavePass': 'मसँग ट्रेल पास छ',

      // Settings
      'settingsTitle': 'सेटिङ (ཤར་པའི་སྐད)',
      'settingsSubtitle': 'ला रिजेन र टाङपो खाता',
      'safetyTitle': 'सुरक्षा र आपतकालीन व्यवस्था (སྲུང་སྐྱོབ)',
      'priority': 'प्राथमिकता १',
      'emergencyContacts': 'रोमसार आपतकालीन सम्पर्क (རོགས་རམ)',
      'emergencyCaption': 'SOS चेतावनी र चेक-इन ढिलाइमा सन्देश',
      'satellitePairing': 'स्याटेलाइट डिभाइस जोडी (Garmin inReach)',
      'satelliteCaption': 'ANT+ र ब्लुटुथ टेलिमेट्री ब्रिज सक्रिय छ',
      'overdueCheckIn': 'चेक-इन समय सीमा (Sunset Buffer)',
      'overdueCaption': '+४५ मिनेटपछि शेर्पा उद्धार टोलीलाई सन्देश',
      'privacyTitle': 'गोपनीयता र बीकन (གསང་བ)',
      'liveLocation': 'लाइभ लोकेशन सेयरिङ (Live Trail)',
      'liveLocationDesc': 'हिमाल यात्रामा साथीहरूसँग प्रत्यक्ष बाटो सेयर',
      'profileVisibility': 'हिमाली प्रोफाइल र ट्रेल दृश्यता',
      'profileVisibilityCap': 'शेर्पा पर्वतारोही र गाइडहरूका लागि दृश्यमान',
      'hideCampGeofence': 'बेस्क्याम्प र क्याम्प क्षेत्र गोप्य राख्नुहोस्',
      'hideCampDesc': '५०० मिटरको दायरा भित्रको क्याम्प लुकाउने',
      'telemetryTitle': 'हिमाली टेरेन टेलिमेट्री डाटाहरू',
      'preferencesTitle': 'रीजनल र एप प्रिफरेन्स (Preference)',
      'languageTitle': 'शेर्पा र क्षेत्रीय भाषा (ཤར་པའི་སྐད)',
      'languageCap': 'ཤར་པའི་སྐད (Sherpa Dialect) Active',
      'unitsTitle': 'उचाइ र दूरी एकाइ (Metric/Imperial)',
      'datumTitle': 'सगरमाथा सर्भे डेटम (WGS 84 / Survey Grid)',
      'offlineStorage': 'अफलाइन तोपो म्याप (Khumbu & Annapurna)',
      'cloudSync': 'क्लाउड सिंक र म्याप क्यास',
      'clearTiles': 'क्यास मेट्नुहोस्',
      'logout': 'याक एण्ड ट्रेलबाट लग आउट गर्नुहोस् (Log Out)',
      'manageAccount': 'शेर्पा प्रोफाइल र एकाउन्ट म्यानेज',
      'manageSubtitle': 'पासवर्ड, सेक्युरिटी र उद्धार आईडी',
    },
    'Tibetan (Bod Skad / བོད་སྐད)': {
      // Home
      'homeWelcome': 'བཀྲ་ཤིས་བདེ་ལེགས། པེམ་བ། 🙏',
      'homeSubtitle': 'གངས་རིའི་ལམ་རྟགས་སྒྲིག་བཟོ་ཡོད། མཉམ་སྤྱོད་ཟིན་པ།',
      'savedTrails': 'ཉར་ཚགས་བྱས་པའི་ལམ་བུ།',
      'savedBadge': '༣ ཉར་ཚགས།',
      'readyOffline': 'དྲ་མེད་ཉར་ཚགས།',

      // Login
      'loginHeader': 'ལམ་བུ་ཐོ་ཡིག་ལ་ཞུགས། (Login)',
      'loginDesc': 'དྲ་མེད་ས་ཁྲ་དང་ཤར་པའི་ལམ་བུ་སྤྱོད་པ།',
      'emailLabel': 'གློག་ཕྲིན་ཁ་བྱང་།',
      'emailHint': 'name@example.com',
      'passwordLabel': 'གསང་ཚིག',
      'forgotPassword': 'གསང་ཚིག་རྗེད་དམ།',
      'cacheSession': 'ཉིན་ ༣༠ རིང་དྲ་མེད་ཉར་ཚགས།',
      'loginBtn': 'ཐོ་ཡིག་ལ་ཞུགས།',
      'orContinueWith': 'ཡང་ན།',
      'continueGoogle': 'Google ཐོ་ཡིག་སྤྱོད་པ།',
      'passkeySignIn': 'མཛུབ་ཐེལ་ངོ་རྟགས།',
      'newBackcountry': 'ཐོ་ཡིག་གསར་བཟོ།',
      'registerPass': 'ཐོ་ཡིག་གསར་བཟོ།',

      // Onboarding
      'onboardingSubtitle': 'བལ་ཡུལ་གངས་རིའི་ལམ་བུ།',
      'onboardingDesc': 'འཛམ་གླིང་ཡང་རྩེ་གངས་རི་དང་ལམ་བུ་མཉམ་སྤྱོད།',
      'startExpedition': 'གངས་རི་འཛེགས་པ། (Start)',
      'alreadyHavePass': 'ང་ལ་ཐོ་ཡིག་ཡོད།',

      // Settings
      'settingsTitle': 'སྒྲིག་བཀོད། (Settings)',
      'settingsSubtitle': 'ཁྱད་ཆོས་དང་གངས་རིའི་ཐོ་ཡིག',
      'safetyTitle': 'ཉེན་རྟོག་དང་མྱུར་སྐྱོབ་ལམ་སྲོལ།',
      'priority': 'གཙོ་གནད། ༡',
      'emergencyContacts': 'མྱུར་སྐྱོབ་འབྲེལ་བ་པོ། (Emergency Contacts)',
      'emergencyCaption': 'SOS བརྡ་རྟགས་གཏོང་སྐབས་འབྲེལ་བ་བྱེད་པ།',
      'satellitePairing': 'གནམ་སྐར་འཕྲུལ་ཆས་སྦྲེལ་མཐུད།',
      'satelliteCaption': 'ANT+ དང་ Bluetooth སྦྲེལ་མཐུད་ཡོད།',
      'overdueCheckIn': 'དུས་ཚོད་བརྒལ་བའི་ཞིབ་བཤེར།',
      'overdueCaption': 'སྐར་མ་ ༤༥ རྗེས་སུ་རང་འགུལ་གྱིས་བརྡ་གཏོང་བ།',
      'privacyTitle': 'གསང་དོན་དང་མངོན་གསལ།',
      'liveLocation': 'གནས་ཡུལ་དངོས་མཉམ་སྤྱོད།',
      'liveLocationDesc': 'གངས་རི་འཛེགས་སྐབས་ལམ་རྟགས་མཉམ་སྤྱོད།',
      'profileVisibility': 'གངས་རི་འཛེགས་མཁན་གྱི་མངོན་གསལ།',
      'profileVisibilityCap': 'གངས་རི་འཛེགས་མཁན་ལ་མཐོང་ཐུབ།',
      'hideCampGeofence': 'སྒར་ས་གསང་བ་བྱེད་པ།',
      'hideCampDesc': 'མི་ཊར་ ༥༠༠  ནང་ཁུལ་སྒར་ས་གསང་བ་བྱེད་པ།',
      'telemetryTitle': 'ས་ཁྲའི་གཞི་གྲངས་རྒྱུད་རིམ།',
      'preferencesTitle': 'ཉེར་ spy དང་ས་ཁུལ་དགའ་མོས།',
      'languageTitle': 'སྐད་རིགས་དང་ཡུལ་སྐད། (བོད་སྐད)',
      'languageCap': 'བོད་སྐད (Tibetan) Active',
      'unitsTitle': 'འཇལ་བྱེད་ཚད་གཞི། (Metric / Imperial)',
      'datumTitle': 'ཇོ་མོ་གླང་མའི་མཐོ་ཚད་ཚད་གཞི།',
      'offlineStorage': 'དྲ་མེད་ས་ཁྲ་ཉར་ཚགས།',
      'cloudSync': 'སྤྲིན་ཚགས་མཉམ་བྱུང་།',
      'clearTiles': 'གཞི་གྲངས་གཙང་མ།',
      'logout': 'ཕྱིར་ཐོན། (Log Out)',
      'manageAccount': 'ཐོ་ཡིག་བལྟ་སྐྱོང་།',
      'manageSubtitle': 'གསང་ཚིག་དང་མྱུར་སྐྱོབ་ངོ་རྟགས།',
    },
  };

  static String tr(BuildContext context, String key) {
    final lang = current(context);
    final map = _translations[lang] ?? _translations['English (US)']!;
    return map[key] ?? _translations['English (US)']![key] ?? key;
  }
}
