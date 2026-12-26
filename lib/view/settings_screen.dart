import 'package:flutter/material.dart';

import '../services/biometric_auth_service.dart';
import '../services/app_language.dart';
import '../services/auth_service.dart';
import '../utils/user_identity.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_toggle.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/icon_box.dart';
import '../widgets/pill_badge.dart';
import '../widgets/section_header.dart';
import '../widgets/segmented_switch.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_tile.dart';
import '../widgets/small_button.dart';

class SettingsScreen extends StatefulWidget {
  /// Overridable so tests can run without Firebase.
  final AuthService? authService;
  const SettingsScreen({super.key, this.authService});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _liveLocation = true;
  bool _hideGeofence = true;
  bool _telemetry = false;
  bool _biometricEnabled = false;
  int _unitIndex = 0; // 0 = Metric, 1 = Imperial
  int _navIndex = 4; // Profile
  String get _selectedLanguage => AppLanguage.current(context);
  String _visibilityState = 'Public to Himalayan Community';
  String _selectedDatum = 'WGS 84 / Survey of Nepal Grid';
  String _checkInTime = '17:30';
  bool _tilesCleared = false;

  static const _chevron =
      Icon(Icons.chevron_right, size: 22, color: AppColors.outline);

  static final Map<String, Map<String, String>> _localizedStrings = {
    'English (US)': {
      'pageTitle': 'Settings',
      'pageSubtitle': 'Preferences & Expedition Account',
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
      'liveLocationDesc':
          'Share live breadcrumb trail during active expeditions with expedition party & safety contacts',
      'profileVisibility': 'Profile & Trail Visibility',
      'profileVisibilityCap':
          'Ascents and field reviews visible to vetted mountaineers',
      'hideCampGeofence': 'Hide Camp & Lodging Geofence',
      'hideCampDesc':
          'Automatically conceal start/finish locations within 500m of personal lodgings & basecamps',
      'telemetryTitle': 'Diagnostic Field Telemetry',
      'telemetryDesc':
          'Anonymous barometric drift & battery drain sharing for Himalayan terrain algorithm updates',
      'preferencesTitle': 'App & Regional Preferences',
      'languageTitle': 'Language & Dialect',
      'languageCap': 'English / नेपाली / Sherpa / Tibetan support',
      'unitsTitle': 'Units of Measurement',
      'datumTitle': 'Geodetic & Altitude Datum',
      'datumCaption': 'Calibrated for Sagarmatha / Everest survey 8848.86m',
      'offlineStorage': 'Offline Topo Map Storage',
      'offlineStorageCap': 'Available without cellular or satellite uplink',
      'cloudSync': 'Cloud Sync & Tile Cache',
      'clearTiles': 'Clear Tiles',
      'logout': 'Log Out of Yak & Trail',
      'manageAccount': 'Manage Account & Credentials',
      'manageSubtitle': 'Password, multi-factor & rescue ID',
    },
    'Nepali (नेपाल)': {
      'pageTitle': 'सेटिङ्हरू',
      'pageSubtitle': 'प्राथमिकताहरू र पदयात्रा खाता',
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
      'profileVisibilityCap':
          'आरोहण र क्षेत्र समीक्षाहरू हिमाली पर्वतारोहीहरूलाई दृश्यमान छ',
      'hideCampGeofence': 'क्याम्प र बसोबास जिओफेन्स लुकाउनुहोस्',
      'hideCampDesc': '५०० मिटर भित्रका स्थानहरू स्वतः लुकाउनुहोस्',
      'telemetryTitle': 'निदान क्षेत्र टेलिमेट्री',
      'telemetryDesc':
          'हिमाली भूभाग एल्गोरिथ्म अद्यावधिकहरूको लागि अज्ञात डेटा साझेदारी',
      'preferencesTitle': 'एप र क्षेत्रीय प्राथमिकताहरू',
      'languageTitle': 'भाषा र बोली',
      'languageCap': 'नेपाली (नेपाल) चयन गरिएको छ',
      'unitsTitle': 'मापनका एकाइहरू',
      'datumTitle': 'जियोडेटिक र उचाइ डेटम',
      'datumCaption': 'सगरमाथा नाप ८८४८.८६ मिटरका लागि क्यालिब्रेट गरिएको',
      'offlineStorage': 'अफलाइन टोपो नक्सा भण्डारण',
      'offlineStorageCap': 'सेलुलर वा स्याटेलाइट बिना उपलब्ध छ',
      'cloudSync': 'क्लाउड सिङ्क र नक्सा क्यास',
      'clearTiles': 'क्यास सफा गर्नुहोस्',
      'logout': 'याक एण्ड ट्रेलबाट लग आउट गर्नुहोस्',
      'manageAccount': 'खाता र परिचयपत्र प्रबन्ध गर्नुहोस्',
      'manageSubtitle': 'पासवर्ड, दुई-कारकीय प्रमाणीकरण र उद्धार आईडी',
    },
    'Sherpa (Sharwa / ཤར་པའི་སྐད)': {
      'pageTitle': 'सेटिङ (ཤར་པའི་སྐད)',
      'pageSubtitle': 'ला रिजेन र टाङपो खाता',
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
      'telemetryDesc': 'अज्ञात ब्याट्री र उचाइ टेलिमेट्री सेयरिङ',
      'preferencesTitle': 'रीजनल र एप प्रिफरेन्स (Preference)',
      'languageTitle': 'शेर्पा र क्षेत्रीय भाषा (ཤར་པའི་སྐད)',
      'languageCap': 'ཤར་པའི་སྐད (Sherpa Dialect) Active',
      'unitsTitle': 'उचाइ र दूरी एकाइ (Metric/Imperial)',
      'datumTitle': 'सगरमाथा सर्भे डेटम (WGS 84 / Survey Grid)',
      'datumCaption': 'जोमोलाङ्मा / सगरमाथा नाप ८८४८.८६m क्यालिब्रेटेड',
      'offlineStorage': 'अफलाइन तोपो म्याप (Khumbu & Annapurna)',
      'offlineStorageCap': 'नेटवर्क बिना नै प्रयोग गर्न सकिने',
      'cloudSync': 'क्लाउड सिंक र म्याप क्यास',
      'clearTiles': 'क्यास मेट्नुहोस्',
      'logout': 'याक एण्ड ट्रेलबाट लग आउट गर्नुहोस् (Log Out)',
      'manageAccount': 'शेर्पा प्रोफाइल र एकाउन्ट म्यानेज',
      'manageSubtitle': 'पासवर्ड, सेक्युरिटी र उद्धार आईडी',
    },
    'Tibetan (Bod Skad / བོད་སྐད)': {
      'pageTitle': 'སྒྲིག་བཀོད། (Settings)',
      'pageSubtitle': 'ཁྱད་ཆོས་དང་གངས་རིའི་ཐོ་ཡིག',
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
      'telemetryDesc': 'གངས་རིའི་ས་ཁྲ་སྒྲིག་བཟོའི་གཞི་གྲངས།',
      'preferencesTitle': 'ཉེར་ spy དང་ས་ཁུལ་དགའ་མོས།',
      'languageTitle': 'སྐད་རིགས་དང་ཡུལ་སྐད། (བོད་སྐད)',
      'languageCap': 'བོད་སྐད (Tibetan) Active',
      'unitsTitle': 'འཇལ་བྱེད་ཚད་གཞི། (Metric / Imperial)',
      'datumTitle': 'ཇོ་མོ་གླང་མའི་མཐོ་ཚད་ཚད་གཞི།',
      'datumCaption': 'ཇོ་མོ་གླང་མའི་མཐོ་ཚད་ ༨༨༤༨.༨༦m',
      'offlineStorage': 'དྲ་མེད་ས་ཁྲ་ཉར་ཚགས།',
      'offlineStorageCap': 'དྲ་རྒྱ་མེད་པར་སྤྱོད་ཐུབ།',
      'cloudSync': 'སྤྲིན་ཚགས་མཉམ་བྱུང་།',
      'clearTiles': 'གཞི་གྲངས་གཙང་མ།',
      'logout': 'ཕྱིར་ཐོན། (Log Out)',
      'manageAccount': 'ཐོ་ཡིག་བལྟ་སྐྱོང་།',
      'manageSubtitle': 'གསང་ཚིག་དང་མྱུར་སྐྱོབ་ངོ་རྟགས།',
    },
  };

  String _t(String key) {
    final langMap = _localizedStrings[_selectedLanguage] ??
        _localizedStrings['English (US)']!;
    return langMap[key] ?? _localizedStrings['English (US)']![key] ?? key;
  }

  void _showSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppTopBar(),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _navIndex,
        onTap: (i) => setState(() => _navIndex = i),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
        children: [
          _PageHeader(
            title: _t('pageTitle'),
            subtitle: _t('pageSubtitle'),
          ),
          const SizedBox(height: 20),
          _AccountSummaryCard(
            manageTitle: _t('manageAccount'),
            manageSubtitle: _t('manageSubtitle'),
            user: UserIdentity.current(widget.authService),
            onManageAccount: () => _showManageAccountDialog(context),
          ),
          const SizedBox(height: 20),
          _safetySection(),
          const SizedBox(height: 20),
          _privacySection(),
          const SizedBox(height: 20),
          _preferencesSection(),
          const SizedBox(height: 20),
          _CloudSyncCard(
            title: _t('cloudSync'),
            clearLabel: _t('clearTiles'),
            tilesCleared: _tilesCleared,
            onClearTiles: () {
              setState(() => _tilesCleared = true);
              _showSnackBar('${_t('cloudSync')}: Cleared 2.4 GB');
            },
          ),
          const SizedBox(height: 28),
          _LogoutButton(
            label: _t('logout'),
            onLogout: () => _showLogoutDialog(context),
          ),
          const SizedBox(height: 12),
          const _Footer(),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------- Safety
  Widget _safetySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.wb_twilight,
          iconColor: AppColors.rust,
          title: _t('safetyTitle'),
          trailing: Text(
            _t('priority'),
            style: AppTextStyles.chip.copyWith(color: AppColors.priority),
          ),
        ),
        const SizedBox(height: 8),
        SettingsCard(
          insetDividers: true,
          children: [
            SettingsTile(
              icon: Icons.contact_emergency_outlined,
              iconColor: AppColors.error,
              iconBackground: AppColors.errorContainer,
              title: _t('emergencyContacts'),
              titleExtra: const PillBadge(
                text: '3 Active',
                background: AppColors.divider,
                textColor: AppColors.onSurfaceVariant,
                padding: EdgeInsets.symmetric(horizontal: 8, vertical: 1),
              ),
              description: 'Maya Sharma, HRA Responders,…',
              descriptionStyle: AppTextStyles.body14,
              caption: _t('emergencyCaption'),
              trailing: _chevron,
              onTap: () => _showEmergencyContactsSheet(context),
            ),
            SettingsTile(
              icon: Icons.satellite_alt,
              iconColor: Colors.white,
              iconBackground: AppColors.primary,
              title: _t('satellitePairing'),
              titleExtra: Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.secondary,
                  shape: BoxShape.circle,
                ),
              ),
              highlight: 'Garmin inReach Mini 2 (Linked)',
              highlightColor: AppColors.secondary,
              caption: _t('satelliteCaption'),
              trailing: SmallButton(
                label: 'Configure',
                onPressed: () => _showSatelliteDialog(context),
              ),
            ),
            SettingsTile(
              icon: Icons.schedule,
              iconColor: AppColors.onSurface,
              title: _t('overdueCheckIn'),
              description: 'Default: $_checkInTime NPT (Teahouse Sunset Buffer)',
              caption: _t('overdueCaption'),
              trailing: SmallButton(
                label: _checkInTime,
                trailingIcon: Icons.edit,
                background: AppColors.cardTint,
                textColor: AppColors.primary,
                fontWeight: FontWeight.w600,
                onPressed: () => _pickCheckInTime(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // --------------------------------------------------------------- Privacy
  Widget _privacySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.shield,
          title: _t('privacyTitle'),
        ),
        const SizedBox(height: 8),
        SettingsCard(
          children: [
            SettingsTile(
              icon: Icons.my_location,
              title: _t('liveLocation'),
              description: _t('liveLocationDesc'),
              trailing: AppToggle(
                value: _liveLocation,
                onChanged: (v) {
                  setState(() => _liveLocation = v);
                  _showSnackBar(v
                      ? 'Live location sharing enabled'
                      : 'Live location sharing paused');
                },
              ),
              onTap: () {
                setState(() => _liveLocation = !_liveLocation);
                _showSnackBar(_liveLocation
                    ? 'Live location sharing enabled'
                    : 'Live location sharing paused');
              },
            ),
            SettingsTile(
              icon: Icons.visibility_outlined,
              title: _t('profileVisibility'),
              highlight: _visibilityState,
              caption: _t('profileVisibilityCap'),
              trailing: const Icon(Icons.unfold_more,
                  size: 20, color: AppColors.outline),
              onTap: () => _showVisibilitySheet(context),
            ),
            SettingsTile(
              icon: Icons.grid_4x4,
              title: _t('hideCampGeofence'),
              description: _t('hideCampDesc'),
              trailing: AppToggle(
                value: _hideGeofence,
                onChanged: (v) {
                  setState(() => _hideGeofence = v);
                  _showSnackBar(v
                      ? 'Lodging geofence enabled (500m buffer)'
                      : 'Lodging geofence disabled');
                },
              ),
              onTap: () {
                setState(() => _hideGeofence = !_hideGeofence);
                _showSnackBar(_hideGeofence
                    ? 'Lodging geofence enabled (500m buffer)'
                    : 'Lodging geofence disabled');
              },
            ),
            SettingsTile(
              icon: Icons.fingerprint,
              title: 'Passkey & Biometric Sign-In',
              description: 'Quickly sign in securely using Face ID, Fingerprint, or Passkey',
              trailing: AppToggle(
                value: _biometricEnabled,
                onChanged: (v) async {
                  if (v) {
                    final result = await BiometricAuthService.instance.authenticateWithDetails(
                      reason: 'Confirm biometric setup for Outdoor Adventure',
                    );
                    if (result != BiometricAuthResult.success) {
                      if (!mounted) return;
                      String msg = 'Biometric setup failed or cancelled.';
                      if (result == BiometricAuthResult.notEnrolled) {
                        msg = 'No biometrics/screen lock enrolled. Please set up a fingerprint or passcode in device settings.';
                      } else if (result == BiometricAuthResult.notAvailable) {
                        msg = 'Biometrics not available on this device.';
                      }
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                      return;
                    }
                  }
                  setState(() => _biometricEnabled = v);
                },
              ),
              onTap: () async {
                final newValue = !_biometricEnabled;
                if (newValue) {
                  final result = await BiometricAuthService.instance.authenticateWithDetails(
                    reason: 'Confirm biometric setup for Outdoor Adventure',
                  );
                  if (result != BiometricAuthResult.success) {
                    if (!mounted) return;
                    String msg = 'Biometric setup failed or cancelled.';
                    if (result == BiometricAuthResult.notEnrolled) {
                      msg = 'No biometrics/screen lock enrolled. Please set up a fingerprint or passcode in device settings.';
                    } else if (result == BiometricAuthResult.notAvailable) {
                      msg = 'Biometrics not available on this device.';
                    }
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
                    return;
                  }
                }
                setState(() => _biometricEnabled = newValue);
              },
            ),
            SettingsTile(
              icon: Icons.analytics_outlined,
              iconColor: AppColors.onSurfaceVariant,
              title: _t('telemetryTitle'),
              description: _t('telemetryDesc'),
              trailing: AppToggle(
                value: _telemetry,
                onChanged: (v) {
                  setState(() => _telemetry = v);
                  _showSnackBar(v
                      ? 'Field telemetry enabled'
                      : 'Field telemetry disabled');
                },
              ),
              onTap: () {
                setState(() => _telemetry = !_telemetry);
                _showSnackBar(_telemetry
                    ? 'Field telemetry enabled'
                    : 'Field telemetry disabled');
              },
            ),
          ],
        ),
      ],
    );
  }

  // ----------------------------------------------------------- Preferences
  Widget _preferencesSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.tune,
          title: _t('preferencesTitle'),
        ),
        const SizedBox(height: 8),
        SettingsCard(
          children: [
            SettingsTile(
              icon: Icons.translate,
              title: _t('languageTitle'),
              highlight: _selectedLanguage,
              caption: _t('languageCap'),
              trailing: _chevron,
              onTap: () => _showLanguageSheet(context),
            ),
            SettingsTile(
              icon: Icons.straighten,
              title: _t('unitsTitle'),
              description: _unitIndex == 0
                  ? 'Meters, Kilometers, Celsius (°C)'
                  : 'Feet, Miles, Fahrenheit (°F)',
              trailing: SegmentedSwitch(
                options: const ['Metric', 'Imperial'],
                selectedIndex: _unitIndex,
                onChanged: (i) {
                  setState(() => _unitIndex = i);
                  _showSnackBar(
                      'Units changed to ${i == 0 ? "Metric" : "Imperial"}');
                },
              ),
            ),
            SettingsTile(
              icon: Icons.terrain,
              title: _t('datumTitle'),
              highlight: _selectedDatum,
              highlightColor: AppColors.onSurfaceVariant,
              caption: _t('datumCaption'),
              trailing: const Icon(Icons.tune,
                  size: 20, color: AppColors.outline),
              onTap: () => _showDatumSheet(context),
            ),
            SettingsTile(
              icon: Icons.download_for_offline_outlined,
              title: _t('offlineStorage'),
              highlight: _tilesCleared
                  ? 'Cache Empty • 0.0 GB Cached'
                  : '2.4 GB Cached • Khumbu & Annapurna',
              highlightColor: AppColors.secondary,
              caption: _t('offlineStorageCap'),
              trailing: SmallButton(
                label: 'Manage',
                onPressed: () => _showOfflineStorageDialog(context),
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ----------------------------------------------------------- Dialogs & Sheets
  void _showEmergencyContactsSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Emergency Contacts', style: AppTextStyles.pageTitle),
            const SizedBox(height: 4),
            Text('Notified instantly during SOS dispatches & overdue alerts.',
                style: AppTextStyles.labelSmall),
            const SizedBox(height: 16),
            ListTile(
              leading: const CircleAvatar(child: Text('MS')),
              title: const Text('Maya Sharma'),
              subtitle: const Text('+977 980-1234567 • Primary Contact'),
              trailing: const Icon(Icons.check_circle, color: AppColors.primary),
            ),
            ListTile(
              leading: const CircleAvatar(child: Text('HR')),
              title: const Text('HRA Responders (Feriche & Pheriche)'),
              subtitle: const Text('VHF Ch 14 / Satellite Rescue Team'),
              trailing: const Icon(Icons.check_circle, color: AppColors.primary),
            ),
            ListTile(
              leading: const CircleAvatar(child: Text('NB')),
              title: const Text('Namche Basecamp Dispatch'),
              subtitle: const Text('+977 38-540102'),
              trailing: const Icon(Icons.check_circle, color: AppColors.primary),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  _showSnackBar('Add Contact feature opened');
                },
                icon: const Icon(Icons.add),
                label: const Text('Add Emergency Contact'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSatelliteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.satellite_alt, color: AppColors.primary),
            SizedBox(width: 8),
            Text('Satellite Telemetry'),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Connected Device: Garmin inReach Mini 2',
                style: TextStyle(fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('• Protocol: ANT+ & Bluetooth Low Energy\n'
                '• Signal Strength: Strong (5/5 Satellite Locks)\n'
                '• Battery Level: 84%\n'
                '• SOS Relay: Active via Iridium Network'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            onPressed: () {
              Navigator.pop(ctx);
              _showSnackBar('Re-synchronizing satellite bridge...');
            },
            child: const Text('Sync Now', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Future<void> _pickCheckInTime(BuildContext context) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: const TimeOfDay(hour: 17, minute: 30),
    );
    if (picked != null) {
      final formatted =
          '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
      setState(() => _checkInTime = formatted);
      _showSnackBar('Check-in deadline set to $formatted NPT');
    }
  }

  void _showVisibilitySheet(BuildContext context) {
    final options = [
      'Public to Himalayan Community',
      'Expedition Party & Guides Only',
      'Private (Only Me)',
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('Profile & Trail Visibility',
                style: AppTextStyles.pageTitle),
          ),
          for (final opt in options)
            ListTile(
              title: Text(opt),
              trailing: _visibilityState == opt
                  ? const Icon(Icons.check_circle, color: AppColors.primary)
                  : const Icon(Icons.radio_button_unchecked,
                      color: AppColors.outline),
              onTap: () {
                setState(() => _visibilityState = opt);
                Navigator.pop(ctx);
                _showSnackBar('Visibility updated: $opt');
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showLanguageSheet(BuildContext context) {
    final languages = [
      'English (US)',
      'Nepali (नेपाल)',
      'Sherpa (Sharwa / ཤར་པའི་སྐད)',
      'Tibetan (Bod Skad / བོད་སྐད)',
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('Select Language & Dialect',
                style: AppTextStyles.pageTitle),
          ),
          for (final lang in languages)
            ListTile(
              title: Text(lang,
                  style: const TextStyle(fontWeight: FontWeight.w600)),
              trailing: _selectedLanguage == lang
                  ? const Icon(Icons.check_circle, color: AppColors.primary)
                  : const Icon(Icons.radio_button_unchecked,
                      color: AppColors.outline),
              onTap: () {
                AppLanguage.setLanguage(context, lang);
                Navigator.pop(ctx);
                _showSnackBar('Language set to $lang');
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showDatumSheet(BuildContext context) {
    final datums = [
      'WGS 84 / Survey of Nepal Grid',
      'NAD83 / Everest 1830 Datum',
      'UTM Zone 45N (Himalayas)',
    ];
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            child: Text('Geodetic & Altitude Datum',
                style: AppTextStyles.pageTitle),
          ),
          for (final datum in datums)
            ListTile(
              title: Text(datum),
              trailing: _selectedDatum == datum
                  ? const Icon(Icons.check_circle, color: AppColors.primary)
                  : const Icon(Icons.radio_button_unchecked,
                      color: AppColors.outline),
              onTap: () {
                setState(() => _selectedDatum = datum);
                Navigator.pop(ctx);
                _showSnackBar('Datum updated: $datum');
              },
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  void _showOfflineStorageDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Offline Topo Map Storage'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(_tilesCleared
                ? 'Current Cache: 0.0 GB'
                : 'Current Cache: 2.4 GB'),
            const SizedBox(height: 8),
            const Text('• Khumbu Valley High-Res: 1.8 GB\n'
                '• Annapurna Circuit Topo: 600 MB'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              setState(() => _tilesCleared = true);
              Navigator.pop(ctx);
              _showSnackBar('Map cache cleared');
            },
            child: const Text('Clear Storage',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showManageAccountDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Expedition Account', style: AppTextStyles.pageTitle),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.person_outline),
              title: Text(UserIdentity.current(widget.authService).name),
              subtitle: Text(UserIdentity.current(widget.authService).email),
            ),
            const ListTile(
              leading: Icon(Icons.badge_outlined),
              title: Text('Himalayan Rescue ID'),
              subtitle: Text('HRA-NEP-8848-2024'),
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Trail Profile & Interests'),
              subtitle: const Text('Experience levels & activity preferences'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                Navigator.pop(ctx);
                Navigator.pushNamed(context, '/edit-profile');
              },
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  Future<void> _logOut() async {
    final navigator = Navigator.of(context);
    try {
      await (widget.authService ?? AuthService.instance).signOut();
    } catch (e) {
      debugPrint('Could not sign out: $e');
      if (mounted) _showSnackBar('Could not log out. Please try again.');
      return;
    }
    navigator.pushNamedAndRemoveUntil('/login', (route) => false);
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log Out'),
        content: const Text('Are you sure you want to log out of Yak & Trail?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () {
              Navigator.pop(ctx);
              _logOut();
            },
            child: const Text('Log Out', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// Pieces that are only used on this screen
// ===========================================================================

/// Back button + "Settings" title + version pill.
class _PageHeader extends StatelessWidget {
  const _PageHeader({required this.title, required this.subtitle});

  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(12);

    return Row(
      children: [
        Material(
          color: AppColors.surfaceContainer,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: () => Navigator.maybePop(context),
            child: const SizedBox(
              width: 40,
              height: 40,
              child: Icon(Icons.arrow_back,
                  size: 20, color: AppColors.onSurface),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.pageTitle),
              Text(subtitle, style: AppTextStyles.labelSmall),
            ],
          ),
        ),
        const SizedBox(width: 8),
        const PillBadge(
          text: 'v2.4.1 Online',
          background: AppColors.mint,
          textColor: AppColors.tertiaryText,
          dotColor: AppColors.secondary,
        ),
      ],
    );
  }
}

/// Profile photo, name, badges and "Manage Account" link.
class _AccountSummaryCard extends StatelessWidget {
  const _AccountSummaryCard({
    required this.manageTitle,
    required this.manageSubtitle,
    required this.user,
    required this.onManageAccount,
  });

  final String manageTitle;
  final String manageSubtitle;
  final UserIdentity user;
  final VoidCallback onManageAccount;

  @override
  Widget build(BuildContext context) {
    return SettingsCard(
      insetDividers: true,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 56,
                height: 56,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(16),
                        child: Image.asset(
                          'assets/images/pemba_dorje.jpg',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => Container(
                            color: AppColors.divider,
                            child: const Icon(Icons.person,
                                size: 28, color: AppColors.outline),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: Container(
                        width: 14,
                        height: 14,
                        decoration: BoxDecoration(
                          color: AppColors.secondary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(user.name,
                              style: AppTextStyles.cardTitle),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified,
                            size: 16, color: AppColors.primary),
                      ],
                    ),
                    Text(user.email,
                        style: AppTextStyles.labelSmall),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        PillBadge(
                          text: 'Alpine Pro Member',
                          background: AppColors.mint,
                          textColor: AppColors.tertiaryText,
                          radius: 6,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 2),
                          textStyle: AppTextStyles.chip.copyWith(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.25,
                          ),
                        ),
                        Text('Himalayan Certified',
                            style: AppTextStyles.captionRegular),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        InkWell(
          onTap: onManageAccount,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
            child: Row(
              children: [
                const IconBox(
                  icon: Icons.manage_accounts_outlined,
                  size: 32,
                  iconSize: 16,
                  radius: 8,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(manageTitle, style: AppTextStyles.linkTitle),
                      Text(manageSubtitle, style: AppTextStyles.labelSmall),
                    ],
                  ),
                ),
                const Icon(Icons.chevron_right,
                    size: 22, color: AppColors.outline),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// Grey card at the bottom: "Cloud Sync & Tile Cache".
class _CloudSyncCard extends StatelessWidget {
  const _CloudSyncCard({
    required this.title,
    required this.clearLabel,
    required this.tilesCleared,
    required this.onClearTiles,
  });

  final String title;
  final String clearLabel;
  final bool tilesCleared;
  final VoidCallback onClearTiles;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.cardTint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          const IconBox(
            icon: Icons.cloud_sync_outlined,
            background: AppColors.iconBgMuted,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.cardTitle),
                Text(
                    tilesCleared
                        ? 'Cache cleared • 0.0 GB queued'
                        : 'Last synced 09:42 NPT • 3 trails queued',
                    style: AppTextStyles.labelSmall),
              ],
            ),
          ),
          const SizedBox(width: 12),
          SmallButton(
            label: clearLabel.replaceAll(' ', '\n'),
            background: Colors.white,
            textColor: AppColors.primary,
            fontWeight: FontWeight.w600,
            radius: 999,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 6),
            onPressed: onClearTiles,
          ),
        ],
      ),
    );
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({
    required this.label,
    required this.onLogout,
  });

  final String label;
  final VoidCallback onLogout;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return SizedBox(
      height: 52,
      child: Material(
        color: AppColors.errorContainer,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: onLogout,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, size: 18, color: AppColors.error),
              const SizedBox(width: 8),
              Text(
                label,
                style: AppTextStyles.linkTitle.copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.health_and_safety_outlined,
                  size: 13, color: AppColors.rust),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Himalayan Rescue Association Official Partner',
                  textAlign: TextAlign.center,
                  style: AppTextStyles.footerBold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Text(
            'Yak & Trail v2.4.1 (Build 8848) • High-Altitude Expedition Engine. '
            'Crafted with care in Kathmandu & Namche Bazaar, Nepal',
            textAlign: TextAlign.center,
            style: AppTextStyles.footerSmall,
          ),
        ],
      ),
    );
  }
}
