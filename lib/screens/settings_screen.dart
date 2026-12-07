
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../utils/app_session.dart';
import '../utils/app_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _notifications = true;
  bool _bookingUpdates = true;
  bool _offers = true;
  bool _darkMode = false;
  bool _locationServices = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;
          final isDesktop = width >= 1100;
          final isTablet = width >= 700 && width < 1100;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: AppHeader(currentPage: 'Settings'),
              ),
              SliverToBoxAdapter(
                child: _buildHero(isDesktop, isTablet),
              ),
              SliverToBoxAdapter(
                child: _buildSettingsContent(
                  isDesktop,
                  isTablet,
                  width,
                ),
              ),
              const SliverToBoxAdapter(
                child: SizedBox(height: 35),
              ),
              const SliverToBoxAdapter(
                child: AppFooter(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHero(bool isDesktop, bool isTablet) {
    final horizontal = isDesktop ? 70.0 : isTablet ? 38.0 : 20.0;

    return Container(
      width: double.infinity,
      color: AppTheme.navy,
      padding: EdgeInsets.fromLTRB(
        horizontal,
        isDesktop ? 60 : 45,
        horizontal,
        isDesktop ? 65 : 50,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.white.withOpacity(0.07),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: AppTheme.softGold.withOpacity(0.25),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.tune_rounded,
                            color: AppTheme.softGold,
                            size: 15,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'PERSONALISE YOUR JOURNEY',
                            style: GoogleFonts.manrope(
                              color: AppTheme.softGold,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.8,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'Settings',
                      style: GoogleFonts.playfairDisplay(
                        color: AppTheme.white,
                        fontSize: isDesktop ? 56 : isTablet ? 48 : 40,
                        fontWeight: FontWeight.w600,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 720),
                      child: Text(
                        'Shape your Travel Explorer experience around the way you discover, plan and enjoy your journeys.',
                        style: GoogleFonts.manrope(
                          color: AppTheme.white.withOpacity(0.75),
                          fontSize: 13,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isDesktop) ...[
                const SizedBox(width: 40),
                _buildHeroIcon(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroIcon() {
    return Container(
      width: 170,
      height: 170,
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.05),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.softGold.withOpacity(0.28),
        ),
      ),
      child: Center(
        child: Container(
          width: 105,
          height: 105,
          decoration: const BoxDecoration(
            color: AppTheme.cream,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.settings_outlined,
            color: AppTheme.navy,
            size: 43,
          ),
        ),
      ),
    );
  }

  Widget _buildSettingsContent(
      bool isDesktop,
      bool isTablet,
      double width,
      ) {
    final horizontal = isDesktop ? 70.0 : isTablet ? 38.0 : 20.0;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            isDesktop ? 45 : 30,
            horizontal,
            0,
          ),
          child: isDesktop
              ? _buildDesktopLayout()
              : _buildMobileLayout(),
        ),
      ),
    );
  }

  Widget _buildDesktopLayout() {
    return Column(
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildGeneralSection()),
            const SizedBox(width: 24),
            Expanded(child: _buildNotificationSection()),
          ],
        ),
        const SizedBox(height: 24),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: _buildPrivacySection()),
            const SizedBox(width: 24),
            Expanded(child: _buildSecuritySection()),
          ],
        ),
        const SizedBox(height: 24),
        _buildDangerSection(),
      ],
    );
  }

  Widget _buildMobileLayout() {
    return Column(
      children: [
        _buildGeneralSection(),
        const SizedBox(height: 28),
        _buildNotificationSection(),
        const SizedBox(height: 28),
        _buildPrivacySection(),
        const SizedBox(height: 28),
        _buildSecuritySection(),
        const SizedBox(height: 28),
        _buildDangerSection(),
      ],
    );
  }

  Widget _buildGeneralSection() {
    return _SettingsGroup(
      eyebrow: 'GENERAL',
      title: 'App preferences',
      icon: Icons.tune_rounded,
      children: [
        _SettingsTile(
          icon: Icons.language_outlined,
          title: 'Language',
          subtitle: 'Choose your preferred language',
          trailing: _buildValueLabel(
            AppPreferences.instance.language,
          ),
          onTap: _showLanguageDialog,
        ),
        const _SettingsDivider(),
        _SettingsTile(
          icon: Icons.palette_outlined,
          title: 'Appearance',
          subtitle: 'Choose how Travel Explorer looks',
          trailing: _buildValueLabel(_darkMode ? 'Dark' : 'Light'),
          onTap: _showAppearanceDialog,
        ),
        const _SettingsDivider(),
        _SettingsTile(
          icon: Icons.currency_exchange_rounded,
          title: 'Currency',
          subtitle: 'Display travel prices in your currency',
          trailing: _buildValueLabel(
            AppPreferences.instance.currency,
          ),
          onTap: _showCurrencyDialog,
        ),
      ],
    );
  }
  Widget _buildNotificationSection() {
    return _SettingsGroup(
      eyebrow: 'NOTIFICATIONS',
      title: 'Stay in the loop',
      icon: Icons.notifications_none_rounded,
      children: [
        _SettingsTile(
          icon: Icons.notifications_none_rounded,
          title: 'Push notifications',
          subtitle: 'Receive important travel updates',
          trailing: _buildSwitch(_notifications, (value) {
            setState(() => _notifications = value);
          }),
        ),
        const _SettingsDivider(),
        _SettingsTile(
          icon: Icons.confirmation_number_outlined,
          title: 'Booking updates',
          subtitle: 'Get updates about your reservations',
          trailing: _buildSwitch(_bookingUpdates, (value) {
            setState(() => _bookingUpdates = value);
          }),
        ),
        const _SettingsDivider(),
        _SettingsTile(
          icon: Icons.local_offer_outlined,
          title: 'Travel offers',
          subtitle: 'Receive special offers and promotions',
          trailing: _buildSwitch(_offers, (value) {
            setState(() => _offers = value);
          }),
        ),
      ],
    );
  }

  Widget _buildPrivacySection() {
    return _SettingsGroup(
      eyebrow: 'PRIVACY',
      title: 'Your privacy matters',
      icon: Icons.shield_outlined,
      children: [
        _SettingsTile(
          icon: Icons.location_on_outlined,
          title: 'Location services',
          subtitle: 'Use location for travel recommendations',
          trailing: _buildSwitch(_locationServices, (value) {
            setState(() => _locationServices = value);
          }),
        ),
        const _SettingsDivider(),
        _SettingsTile(
          icon: Icons.privacy_tip_outlined,
          title: 'Privacy policy',
          subtitle: 'Read how your information is handled',
          onTap: _showPrivacyPolicy,
        ),
        const _SettingsDivider(),
        _SettingsTile(
          icon: Icons.description_outlined,
          title: 'Terms & conditions',
          subtitle: 'Review the terms for using the application',
          onTap: _showTermsAndConditions,
        ),
      ],
    );
  }

  Widget _buildSecuritySection() {
    return _SettingsGroup(
      eyebrow: 'SECURITY',
      title: 'Keep your account safe',
      icon: Icons.lock_outline_rounded,
      children: [
        _SettingsTile(
          icon: Icons.lock_outline_rounded,
          title: 'Change password',
          subtitle: 'Update your account password',
          onTap: () {
            Navigator.pushNamed(context, '/forgot-password');
          },
        ),
        const _SettingsDivider(),
        _SettingsTile(
          icon: Icons.devices_outlined,
          title: 'Active sessions',
          subtitle: 'View your current sign-in status',
          onTap: _showActiveSessions,
        ),
      ],
    );
  }

  Widget _buildDangerSection() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.errorColor.withOpacity(0.18),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withOpacity(0.07),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.manage_accounts_outlined,
                  color: AppTheme.errorColor,
                  size: 20,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ACCOUNT',
                      style: GoogleFonts.manrope(
                        color: AppTheme.errorColor,
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Account actions',
                      style: GoogleFonts.playfairDisplay(
                        color: AppTheme.charcoal,
                        fontSize: 25,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _DangerButton(
            icon: Icons.logout_rounded,
            title: 'Log out',
            subtitle: 'Sign out from your Travel Explorer account',
            onTap: _showLogoutDialog,
          ),
          const SizedBox(height: 10),
          _DangerButton(
            icon: Icons.delete_outline_rounded,
            title: 'Delete account',
            subtitle: 'Permanently remove your account and data',
            onTap: _showDeleteDialog,
            destructive: true,
          ),
        ],
      ),
    );
  }

  Widget _buildValueLabel(String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        value,
        style: GoogleFonts.manrope(
          color: AppTheme.grey,
          fontSize: 9,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _buildSwitch(bool value, ValueChanged<bool> onChanged) {
    return Switch(
      value: value,
      activeThumbColor: AppTheme.gold,
      activeTrackColor: AppTheme.softGold.withOpacity(0.45),
      inactiveThumbColor: AppTheme.grey,
      inactiveTrackColor: AppTheme.lightGrey,
      onChanged: onChanged,
    );
  }

  // PRIVACY POLICY

  void _showPrivacyPolicy() {
    _showDocumentDialog(
      title: 'Privacy Policy',
      subtitle: 'How Travel Explorer handles your information',
      icon: Icons.shield_outlined,
      sections: const [
        _DocumentSection(
          title: '1. Introduction',
          body:
          'Travel Explorer is a travel discovery application that helps users explore destinations, hotels, tour packages and offers. This policy explains how information may be used while you use the app.',
        ),
        _DocumentSection(
          title: '2. Information you provide',
          body:
          'Depending on the features you use, the app may process account details such as your name, email address and phone number, along with wishlist items, booking details, reviews and other information you submit.',
        ),
        _DocumentSection(
          title: '3. How information is used',
          body:
          'Information may be used to manage your account, display travel content, process booking requests, maintain your wishlist, support account verification and improve the app experience.',
        ),
        _DocumentSection(
          title: '4. Google Sheets and API services',
          body:
          'This project uses a Google Apps Script API and Google Sheets as its data backend. Information submitted through connected features may be sent to that backend. Access controls and deployment permissions should be configured appropriately before public production use.',
        ),
        _DocumentSection(
          title: '5. Location and notifications',
          body:
          'The location-services and notification preferences currently shown in Settings are local UI preferences. They do not, by themselves, guarantee that device location is being collected or that operating-system push notifications are enabled.',
        ),
        _DocumentSection(
          title: '6. Data sharing and retention',
          body:
          'Do not submit sensitive information that is not required for travel services. Data retention, deletion and third-party sharing depend on the services connected to the deployed application and should be reviewed before public release.',
        ),
        _DocumentSection(
          title: '7. Your choices',
          body:
          'Keep your login credentials private. You can stop using the app at any time. Account-data access, export or deletion should be handled through verified backend procedures when those features are available.',
        ),
        _DocumentSection(
          title: '8. Contact and updates',
          body:
          'This policy is an informational policy for the Travel Explorer project and should be reviewed and updated before production deployment with the actual owner contact details and applicable legal requirements.',
        ),
      ],
    );
  }

  // TERMS AND CONDITIONS

  void _showTermsAndConditions() {
    _showDocumentDialog(
      title: 'Terms & Conditions',
      subtitle: 'Guidelines for using Travel Explorer',
      icon: Icons.description_outlined,
      sections: const [
        _DocumentSection(
          title: '1. Acceptable use',
          body:
          'Use Travel Explorer responsibly and provide accurate information when registering, submitting reviews or making booking requests. Do not misuse the application or attempt to access another user’s account.',
        ),
        _DocumentSection(
          title: '2. Account responsibility',
          body:
          'You are responsible for keeping your account credentials private and for activity performed through your account. Contact the application owner if you believe your account has been accessed without permission.',
        ),
        _DocumentSection(
          title: '3. Travel information',
          body:
          'Destination descriptions, hotel information, packages, images, prices and offers may be supplied by the app’s data source. Check the latest details and availability before relying on them to make travel arrangements.',
        ),
        _DocumentSection(
          title: '4. Bookings and payment',
          body:
          'A booking submitted in the app should not be treated as a confirmed reservation unless the application explicitly confirms it. Any payment screen or payment status in a demonstration build may be simulated; do not assume a real payment has been processed unless a verified payment provider confirms it.',
        ),
        _DocumentSection(
          title: '5. Cancellations and refunds',
          body:
          'Cancellation, modification and refund conditions depend on the relevant travel provider and the booking terms presented at the time of purchase. Review those terms before confirming an actual reservation.',
        ),
        _DocumentSection(
          title: '6. Reviews and user content',
          body:
          'Reviews should be honest, relevant and respectful. Do not post unlawful, abusive, misleading or confidential information. Content moderation and removal depend on the features supported by the service.',
        ),
        _DocumentSection(
          title: '7. Offers and prices',
          body:
          'Promotional offers may have eligibility rules, expiry dates and coupon conditions. An offer displayed in the app may change or become unavailable, so verify its terms before use.',
        ),
        _DocumentSection(
          title: '8. Availability and changes',
          body:
          'Features may change as the project develops. The app is provided for travel discovery and project demonstration unless a specific service is explicitly made available for real-world use.',
        ),
        _DocumentSection(
          title: '9. Terms updates',
          body:
          'These project terms should be reviewed by the application owner and adapted to the actual service, booking providers and applicable laws before public production release.',
        ),
      ],
    );
  }

  void _showDocumentDialog({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<_DocumentSection> sections,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.ivory,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 24,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 650,
              maxHeight: 680,
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 22, 14, 16),
                  child: Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.navy,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Icon(
                          icon,
                          color: AppTheme.softGold,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: GoogleFonts.playfairDisplay(
                                color: AppTheme.charcoal,
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              subtitle,
                              style: GoogleFonts.manrope(
                                color: AppTheme.grey,
                                fontSize: 10,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        tooltip: 'Close',
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppTheme.lightGrey),
                Expanded(
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(22, 18, 22, 20),
                    itemCount: sections.length,
                    separatorBuilder: (_, __) =>
                    const SizedBox(height: 19),
                    itemBuilder: (context, index) {
                      final section = sections[index];

                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.title,
                            style: GoogleFonts.manrope(
                              color: AppTheme.navy,
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            section.body,
                            style: GoogleFonts.manrope(
                              color: AppTheme.grey,
                              fontSize: 11,
                              height: 1.75,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 12, 22, 18),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.navy,
                        foregroundColor: AppTheme.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(vertical: 15),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        'I UNDERSTAND',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.2,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ACTIVE SESSIONS

  void _showActiveSessions() {
    final isLoggedIn = AppSession.isLoggedIn;
    final userId = AppSession.userId.trim();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.ivory,
          insetPadding: const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: AppTheme.navy,
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: const Icon(
                          Icons.devices_outlined,
                          color: AppTheme.softGold,
                          size: 23,
                        ),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Text(
                          'Active Sessions',
                          style: GoogleFonts.playfairDisplay(
                            color: AppTheme.charcoal,
                            fontSize: 24,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.lightGrey),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          isLoggedIn
                              ? Icons.check_circle_outline_rounded
                              : Icons.info_outline_rounded,
                          color: isLoggedIn
                              ? Colors.green.shade700
                              : AppTheme.gold,
                          size: 24,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isLoggedIn
                                    ? 'App session is signed in'
                                    : 'No active app login detected',
                                style: GoogleFonts.manrope(
                                  color: AppTheme.charcoal,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 7),
                              Text(
                                isLoggedIn
                                    ? 'The app currently considers you signed in. This is local app-session status, not a list of all devices signed in to your account.'
                                    : 'Sign in to your account to use account features.',
                                style: GoogleFonts.manrope(
                                  color: AppTheme.grey,
                                  fontSize: 11,
                                  height: 1.7,
                                ),
                              ),
                              if (isLoggedIn && userId.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Text(
                                  'Account ID',
                                  style: GoogleFonts.manrope(
                                    color: AppTheme.grey,
                                    fontSize: 10,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                SelectableText(
                                  userId,
                                  style: GoogleFonts.manrope(
                                    color: AppTheme.navy,
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Device-by-device session history and remote sign-out require session records and token revocation support from the backend. This screen does not pretend to list sessions that the server does not track.',
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 10,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(dialogContext),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.navy,
                        side: const BorderSide(color: AppTheme.navy),
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        'CLOSE',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }


  Future<void> _showLanguageDialog() async {
    await _showChoiceDialog(
      title: 'Language',
      options: const ['English', 'Hindi', 'Gujarati'],
      selected: AppPreferences.instance.language,
      onSelected: (value) async {
        await AppPreferences.instance.setLanguage(value);

        if (!mounted) return;

        setState(() {});
        _showPreferenceNotice('Language saved: $value');
      },
    );
  }

  Future<void> _showCurrencyDialog() async {
    await _showChoiceDialog(
      title: 'Currency',
      options: const ['INR ₹', 'USD \$', 'EUR €', 'GBP £'],
      selected: AppPreferences.instance.currency,
      onSelected: (value) async {
        await AppPreferences.instance.setCurrency(value);

        if (!mounted) return;

        setState(() {});
        _showPreferenceNotice('Currency saved: $value');
      },
    );
  }

  void _showAppearanceDialog() {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return _SettingsBottomSheet(
          title: 'Appearance',
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _AppearanceOption(
                icon: Icons.light_mode_outlined,
                title: 'Light',
                subtitle: 'A bright and elegant travel experience',
                selected: !_darkMode,
                onTap: () {
                  setState(() => _darkMode = false);
                  Navigator.pop(sheetContext);
                  _showPreferenceNotice(
                    'Light appearance selected. Global theme switching is not connected yet.',
                  );
                },
              ),
              const SizedBox(height: 10),
              _AppearanceOption(
                icon: Icons.dark_mode_outlined,
                title: 'Dark',
                subtitle: 'A deeper look for evening browsing',
                selected: _darkMode,
                onTap: () {
                  setState(() => _darkMode = true);
                  Navigator.pop(sheetContext);
                  _showPreferenceNotice(
                    'Dark appearance selected. Global theme switching is not connected yet.',
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showChoiceDialog({
    required String title,
    required List<String> options,
    required String selected,
    required Future<void> Function(String value) onSelected,
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _SettingsBottomSheet(
          title: title,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: options.map((option) {
              final isSelected = option == selected;

              return Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: InkWell(
                  onTap: () async {
                    Navigator.pop(sheetContext);
                    await onSelected(option);
                  },
                  borderRadius: BorderRadius.circular(15),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected
                          ? AppTheme.cream
                          : AppTheme.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.gold
                            : AppTheme.lightGrey,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            option,
                            style: GoogleFonts.manrope(
                              color: AppTheme.charcoal,
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        if (isSelected)
                          const Icon(
                            Icons.check_circle_rounded,
                            color: AppTheme.gold,
                            size: 19,
                          ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }
  void _showPreferenceNotice(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppTheme.navy,
        content: Text(
          message,
          style: GoogleFonts.manrope(
            color: AppTheme.white,
            fontSize: 11,
          ),
        ),
      ),
    );
  }

  void _showLogoutDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.ivory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            'Log out?',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to log out of Travel Explorer?',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'CANCEL',
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                      (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navy,
                foregroundColor: AppTheme.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                'LOG OUT',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteDialog() {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.ivory,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          title: Text(
            'Delete account?',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.errorColor,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Account deletion is not connected to a verified backend deletion flow yet. No account data will be deleted by this dialog.',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 12,
              height: 1.6,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: Text(
                'CLOSE',
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DocumentSection {
  final String title;
  final String body;

  const _DocumentSection({
    required this.title,
    required this.body,
  });
}

class _SettingsGroup extends StatelessWidget {
  final String eyebrow;
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SettingsGroup({
    required this.eyebrow,
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: AppTheme.softGold,
                size: 19,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    eyebrow,
                    style: GoogleFonts.manrope(
                      color: AppTheme.gold,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.6,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    title,
                    style: GoogleFonts.playfairDisplay(
                      color: AppTheme.charcoal,
                      fontSize: 25,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 15),
        Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: AppTheme.lightGrey),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(children: children),
        ),
      ],
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;

  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 17,
            vertical: 16,
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.tealSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.navy,
                  size: 19,
                ),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        color: AppTheme.charcoal,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 9.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              if (trailing != null)
                trailing!
              else
                const Icon(
                  Icons.arrow_forward_ios_rounded,
                  color: AppTheme.grey,
                  size: 13,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsDivider extends StatelessWidget {
  const _SettingsDivider();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(left: 72),
      child: Divider(
        height: 1,
        thickness: 1,
        color: AppTheme.lightGrey,
      ),
    );
  }
}

class _DangerButton extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  const _DangerButton({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppTheme.errorColor : AppTheme.navy;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(15),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: destructive
                ? AppTheme.errorColor.withOpacity(0.035)
                : AppTheme.ivory,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: destructive
                  ? AppTheme.errorColor.withOpacity(0.13)
                  : AppTheme.lightGrey,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: destructive
                      ? AppTheme.errorColor.withOpacity(0.08)
                      : AppTheme.navy.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, color: color, size: 19),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.manrope(
                        color: color,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 9.5,
                        height: 1.35,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: color.withOpacity(0.50),
                size: 13,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingsBottomSheet extends StatelessWidget {
  final String title;
  final Widget child;

  const _SettingsBottomSheet({
    required this.title,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
      decoration: const BoxDecoration(
        color: AppTheme.ivory,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      child: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 42,
              height: 4,
              decoration: BoxDecoration(
                color: AppTheme.lightGrey,
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.charcoal,
                fontSize: 27,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 18),
            child,
          ],
        ),
      ),
    );
  }
}

class _AppearanceOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool selected;
  final VoidCallback onTap;

  const _AppearanceOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(15),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: selected ? AppTheme.cream : AppTheme.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected ? AppTheme.gold : AppTheme.lightGrey,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppTheme.tealSoft,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: AppTheme.navy, size: 19),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      color: AppTheme.charcoal,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 9.5,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              const Icon(
                Icons.check_circle_rounded,
                color: AppTheme.gold,
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}
