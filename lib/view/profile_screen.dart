import 'package:flutter/material.dart';
import '../services/app_language.dart';
import '../services/auth_service.dart';
import '../utils/user_identity.dart';
import '../constants/app_colors.dart';
import '../constants/app_text_styles.dart';
import '../widgets/app_bottom_nav.dart';
import '../widgets/app_top_bar.dart';
import '../widgets/icon_box.dart';
import '../widgets/pill_badge.dart';
import '../widgets/section_header.dart';
import '../widgets/settings_card.dart';
import '../widgets/settings_tile.dart';

/// Expedition User Profile Screen with Language selection and Log Out button.
class ProfileScreen extends StatefulWidget {
  /// Overridable so tests can run without Firebase.
  final AuthService? authService;
  const ProfileScreen({super.key, this.authService});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  int _navIndex = 4; // Profile tab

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
        title: Text(AppLanguage.tr(context, 'logout')),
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

  @override
  Widget build(BuildContext context) {
    final currentLang = AppLanguage.current(context);

    return Scaffold(
      appBar: const AppTopBar(),
      bottomNavigationBar: AppBottomNav(
        currentIndex: _navIndex,
        onTap: (i) {
          if (i == 0) {
            // Home is already underneath in the stack, so just go back.
            Navigator.maybePop(context);
          } else {
            setState(() => _navIndex = i);
          }
        },
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
        children: [
          _buildHeader(context),
          const SizedBox(height: 20),
          _buildAccountCard(context),
          const SizedBox(height: 20),
          _buildLanguageSection(context, currentLang),
          const SizedBox(height: 20),
          _buildPreferencesSection(context),
          const SizedBox(height: 28),
          _buildLogoutButton(context),
          const SizedBox(height: 16),
          _buildFooter(),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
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
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                AppLanguage.tr(context, 'settingsTitle'),
                style: AppTextStyles.pageTitle,
              ),
              Text(
                AppLanguage.tr(context, 'settingsSubtitle'),
                style: AppTextStyles.labelSmall,
              ),
            ],
          ),
        ),
        const PillBadge(
          text: 'v2.4.1 Online',
          background: AppColors.mint,
          textColor: AppColors.tertiaryText,
          dotColor: AppColors.secondary,
        ),
      ],
    );
  }

  Widget _buildAccountCard(BuildContext context) {
    return SettingsCard(
      insetDividers: true,
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              SizedBox(
                width: 60,
                height: 60,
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
                                size: 32, color: AppColors.outline),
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
                          child: Text(UserIdentity.current(widget.authService).name,
                              style: AppTextStyles.cardTitle),
                        ),
                        const SizedBox(width: 6),
                        const Icon(Icons.verified,
                            size: 16, color: AppColors.primary),
                      ],
                    ),
                    Text('@pemba_dorje â€¢ Solukhumbu, Nepal',
                        style: AppTextStyles.labelSmall),
                    const SizedBox(height: 2),
                    Text(UserIdentity.current(widget.authService).email,
                        style: AppTextStyles.labelSmall),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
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
          onTap: () => Navigator.pushNamed(context, '/edit-profile'),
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
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(AppLanguage.tr(context, 'manageAccount'),
                          style: AppTextStyles.linkTitle),
                      Text(AppLanguage.tr(context, 'manageSubtitle'),
                          style: AppTextStyles.labelSmall),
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

  Widget _buildLanguageSection(BuildContext context, String currentLang) {
    final languages = [
      'English (US)',
      'Nepali (à¤¨à¥‡à¤ªà¤¾à¤²)',
      'Sherpa (Sharwa / à½¤à½¢à¼‹à½”à½ à½²à¼‹à½¦à¾à½‘)',
      'Tibetan (Bod Skad / à½–à½¼à½‘à¼‹à½¦à¾à½‘)',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.translate,
          title: AppLanguage.tr(context, 'languageTitle'),
        ),
        const SizedBox(height: 8),
        SettingsCard(
          children: [
            for (final lang in languages)
              ListTile(
                title: Text(
                  lang,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
                trailing: currentLang == lang
                    ? const Icon(Icons.check_circle, color: AppColors.primary)
                    : const Icon(Icons.radio_button_unchecked,
                    color: AppColors.outline),
                onTap: () {
                  AppLanguage.setLanguage(context, lang);
                  _showSnackBar('Language updated to $lang');
                },
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildPreferencesSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SectionHeader(
          icon: Icons.tune,
          title: AppLanguage.tr(context, 'preferencesTitle'),
        ),
        const SizedBox(height: 8),
        SettingsCard(
          children: [
            SettingsTile(
              icon: Icons.route_outlined,
              iconColor: Colors.white,
              iconBackground: AppColors.primary,
              title: 'My activities',
              caption: 'Past hikes and rides',
              trailing: const Icon(Icons.chevron_right,
                  size: 22, color: AppColors.outline),
              onTap: () => Navigator.pushNamed(context, '/history'),
            ),
            SettingsTile(
              icon: Icons.luggage_outlined,
              iconColor: Colors.white,
              iconBackground: AppColors.secondary,
              title: 'My Trips',
              caption: 'Upcoming trips and itineraries',
              trailing: const Icon(Icons.chevron_right,
                  size: 22, color: AppColors.outline),
              onTap: () => Navigator.pushNamed(context, '/my-trips'),
            ),
            SettingsTile(
              icon: Icons.contact_emergency_outlined,
              iconColor: AppColors.error,
              iconBackground: AppColors.errorContainer,
              title: AppLanguage.tr(context, 'emergencyContacts'),
              caption: AppLanguage.tr(context, 'emergencyCaption'),
              trailing: const Icon(Icons.chevron_right,
                  size: 22, color: AppColors.outline),
              onTap: () => _showSnackBar('3 Active Contacts (HRA Responders)'),
            ),
            SettingsTile(
              icon: Icons.satellite_alt,
              iconColor: Colors.white,
              iconBackground: AppColors.primary,
              title: AppLanguage.tr(context, 'satellitePairing'),
              highlight: 'Garmin inReach Mini 2 (Linked)',
              highlightColor: AppColors.secondary,
              caption: AppLanguage.tr(context, 'satelliteCaption'),
              trailing: const Icon(Icons.chevron_right,
                  size: 22, color: AppColors.outline),
              onTap: () => _showSnackBar('Garmin inReach Mini 2 Connected'),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    final radius = BorderRadius.circular(16);

    return SizedBox(
      height: 52,
      child: Material(
        color: AppColors.errorContainer,
        borderRadius: radius,
        child: InkWell(
          borderRadius: radius,
          onTap: () => _showLogoutDialog(context),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.logout, size: 18, color: AppColors.error),
              const SizedBox(width: 8),
              Text(
                AppLanguage.tr(context, 'logout'),
                style: AppTextStyles.linkTitle.copyWith(color: AppColors.error),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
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
        const SizedBox(height: 4),
        Text(
          'Yak & Trail v2.4.1 (Build 8848) â€¢ High-Altitude Expedition Engine',
          textAlign: TextAlign.center,
          style: AppTextStyles.footerSmall,
        ),
      ],
    );
  }
}
