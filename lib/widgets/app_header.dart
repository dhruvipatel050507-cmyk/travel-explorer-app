import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../utils/app_session.dart';

class AppHeader extends StatefulWidget {
  final String currentPage;
  final bool showActions;

  const AppHeader({
    super.key,
    this.currentPage = 'Home',
    this.showActions = false,
  });

  @override
  State<AppHeader> createState() => _AppHeaderState();
}

class _AppHeaderState extends State<AppHeader>
    with SingleTickerProviderStateMixin {
  bool _profileOpen = false;

  // ============================================================
  // NAVIGATION
  // ============================================================

  void _navigate(
      BuildContext context,
      String route,
      ) {
    if (ModalRoute.of(context)?.settings.name == route) {
      if (mounted) {
        setState(() {
          _profileOpen = false;
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _profileOpen = false;
      });
    }

    Navigator.pushNamedAndRemoveUntil(
      context,
      route,
          (route) => route.settings.name == '/',
    );
  }

  // ============================================================
  // PROFILE TOGGLE
  // ============================================================

  void _toggleProfile() {
    setState(() {
      _profileOpen = !_profileOpen;
    });
  }

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    if (width < 900) {
      return _buildMobileHeader(context);
    }

    return _buildDesktopHeader(context);
  }

  // ============================================================
  // DESKTOP HEADER
  // ============================================================

  Widget _buildDesktopHeader(
      BuildContext context,
      ) {
    return Material(
      color: Colors.transparent,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.white,
          border: Border(
            bottom: BorderSide(
              color: AppTheme.borderSoft,
              width: 1,
            ),
          ),
          boxShadow: const [
            BoxShadow(
              color: Color(0x06172B30),
              blurRadius: 18,
              offset: Offset(0, 5),
            ),
          ],
        ),
        child: SafeArea(
          bottom: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1440,
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 34,
                      vertical: 12,
                    ),
                    child: Row(
                      children: [
                        // LOGO
                        _buildLogo(context),

                        const SizedBox(width: 38),

                        // NAVIGATION
                        Expanded(
                          child: Row(
                            mainAxisAlignment:
                            MainAxisAlignment.center,
                            children: [
                              _navItem(
                                context,
                                label: 'Home',
                                route: '/home',
                              ),
                              _navItem(
                                context,
                                label: 'Destinations',
                                route: '/destinations',
                              ),
                              _navItem(
                                context,
                                label: 'Hotels',
                                route: '/hotels',
                              ),
                              _navItem(
                                context,
                                label: 'Tour Packages',
                                route: '/packages',
                              ),
                              _navItem(
                                context,
                                label: 'Offers',
                                route: '/offers',
                              ),
                              _navItem(
                                context,
                                label: 'Wishlist',
                                route: '/wishlist',
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 20),

                        // PROFILE
                        _profileButton(context),
                      ],
                    ),
                  ),

                  // PROFILE SLIDE DOWN
                  _profileDropdown(context),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // LOGO
  // ============================================================

  Widget _buildLogo(
      BuildContext context,
      ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigate(
          context,
          '/home',
        ),
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 3,
            vertical: 3,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              // LOGO MARK
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      AppTheme.navy,
                      AppTheme.tealDark,
                    ],
                  ),
                  borderRadius: BorderRadius.circular(15),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A173B43),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ],
                ),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: 31,
                      height: 31,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppTheme.softGold,
                          width: 1,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.explore_rounded,
                      color: AppTheme.white,
                      size: 23,
                    ),
                    Positioned(
                      top: 5,
                      right: 7,
                      child: Container(
                        width: 5,
                        height: 5,
                        decoration: const BoxDecoration(
                          color: AppTheme.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 11),

              // LOGO TEXT
              Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'TRAVEL',
                    style: GoogleFonts.manrope(
                      color: AppTheme.gold,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 2.7,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Explorer',
                    style:
                    GoogleFonts.playfairDisplay(
                      color: AppTheme.charcoal,
                      fontSize: 21,
                      fontWeight: FontWeight.w600,
                      height: 0.95,
                      letterSpacing: -0.3,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // NAV ITEM
  // ============================================================

  Widget _navItem(
      BuildContext context, {
        required String label,
        required String route,
      }) {
    final normalizedCurrent =
    widget.currentPage.toLowerCase().trim();

    final normalizedLabel =
    label.toLowerCase().trim();

    final isPackagePage =
        normalizedCurrent == 'packages' ||
            normalizedCurrent == 'tour packages';

    final isSelected =
        normalizedCurrent == normalizedLabel ||
            (label == 'Tour Packages' && isPackagePage);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 2,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigate(
            context,
            route,
          ),
          borderRadius: BorderRadius.circular(12),
          hoverColor: AppTheme.sageSoft,
          child: AnimatedContainer(
            duration: const Duration(
              milliseconds: 200,
            ),
            curve: Curves.easeOut,
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: isSelected
                  ? AppTheme.sageSoft
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: GoogleFonts.manrope(
                    color: isSelected
                        ? AppTheme.navy
                        : AppTheme.greyDark,
                    fontSize: 12.5,
                    fontWeight: isSelected
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 5),
                AnimatedContainer(
                  duration: const Duration(
                    milliseconds: 200,
                  ),
                  width: isSelected ? 18 : 0,
                  height: 2,
                  decoration: BoxDecoration(
                    color: AppTheme.gold,
                    borderRadius:
                    BorderRadius.circular(10),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PROFILE BUTTON
  // ============================================================

  Widget _profileButton(
      BuildContext context,
      ) {
    final firstName =
        AppSession.currentUser?.firstName.trim() ?? '';

    final displayName =
    firstName.isEmpty ? 'My Profile' : firstName;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: _toggleProfile,
        borderRadius: BorderRadius.circular(15),
        child: AnimatedContainer(
          duration: const Duration(
            milliseconds: 200,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: _profileOpen
                ? AppTheme.sageSoft
                : AppTheme.surfaceSoft,
            borderRadius: BorderRadius.circular(15),
            border: Border.all(
              color: _profileOpen
                  ? AppTheme.gold
                  : AppTheme.borderSoft,
              width: _profileOpen ? 1.1 : 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 35,
                height: 35,
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppTheme.navy,
                      AppTheme.tealDark,
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_outline_rounded,
                  color: AppTheme.white,
                  size: 19,
                ),
              ),

              const SizedBox(width: 9),

              Text(
                displayName,
                style: GoogleFonts.manrope(
                  color: AppTheme.charcoal,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(width: 7),

              AnimatedRotation(
                turns: _profileOpen ? 0.5 : 0,
                duration: const Duration(
                  milliseconds: 220,
                ),
                child: const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: AppTheme.grey,
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // PROFILE SLIDE-DOWN
  // ============================================================

  Widget _profileDropdown(
      BuildContext context,
      ) {
    return AnimatedSize(
      duration: const Duration(
        milliseconds: 260,
      ),
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: _profileOpen
          ? Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: AppTheme.white,
          border: Border(
            top: BorderSide(
              color: AppTheme.borderSoft,
            ),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            34,
            22,
            34,
            24,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 1160,
              ),
              child: Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  // PROFILE INTRO
                  Expanded(
                    flex: 3,
                    child: _profileWelcome(
                      context,
                    ),
                  ),

                  const SizedBox(width: 30),

                  // MENU ITEMS
                  Expanded(
                    flex: 5,
                    child: _profileMenuGrid(
                      context,
                    ),
                  ),

                  const SizedBox(width: 25),

                  // SETTINGS CARD
                  SizedBox(
                    width: 220,
                    child: _settingsCard(
                      context,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      )
          : const SizedBox.shrink(),
    );
  }

  // ============================================================
  // PROFILE WELCOME
  // ============================================================

  Widget _profileWelcome(
      BuildContext context,
      ) {
    final user = AppSession.currentUser;

    final name = user == null
        ? 'Welcome back'
        : '${user.firstName} ${user.lastName}'.trim();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.ivory,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.borderSoft,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppTheme.navy,
              borderRadius:
              BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppTheme.white,
              size: 24,
            ),
          ),

          const SizedBox(height: 17),

          Text(
            'YOUR TRAVEL SPACE',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 9.5,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.7,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 23,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            'Manage your journeys, saved places and travel preferences.',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 11.5,
              height: 1.55,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PROFILE MENU GRID
  // ============================================================

  Widget _profileMenuGrid(
      BuildContext context,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          'ACCOUNT',
          style: GoogleFonts.manrope(
            color: AppTheme.grey,
            fontSize: 9.5,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.6,
          ),
        ),

        const SizedBox(height: 12),

        Row(
          children: [
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.luggage_outlined,
                title: 'My Trips',
                subtitle: 'Upcoming journeys',
                route: '/trips',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.history_rounded,
                title: 'History',
                subtitle: 'Past travel',
                route: '/trips',
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.favorite_border_rounded,
                title: 'Wishlist',
                subtitle: 'Saved favourites',
                route: '/wishlist',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.notifications_none_rounded,
                title: 'Notifications',
                subtitle: 'Travel updates',
                route: '/notifications',
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.person_outline_rounded,
                title: 'Profile',
                subtitle: 'Personal details',
                route: '/profile',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.headset_mic_outlined,
                title: 'Support',
                subtitle: 'We are here to help',
                route: '/support',
              ),
            ),
          ],
        ),

        const SizedBox(height: 10),

        Row(
          children: [
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.mail_outline_rounded,
                title: 'Contact Us',
                subtitle: 'Get in touch',
                route: '/contact',
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _profileMenuItem(
                context,
                icon: Icons.info_outline_rounded,
                title: 'About Us',
                subtitle: 'About Travel Explorer',
                onTap: () {
                  _showAboutDialog(context);
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  // ============================================================
  // PROFILE MENU ITEM
  // ============================================================

  Widget _profileMenuItem(
      BuildContext context, {
        required IconData icon,
        required String title,
        required String subtitle,
        String? route,
        VoidCallback? onTap,
      }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap ??
                () {
              if (route != null) {
                _navigate(
                  context,
                  route,
                );
              }
            },
        borderRadius: BorderRadius.circular(14),
        hoverColor: AppTheme.sageSoft,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppTheme.surfaceSoft,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: AppTheme.borderSoft,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: AppTheme.tealSoft,
                  borderRadius:
                  BorderRadius.circular(11),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.navy,
                  size: 19,
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        color: AppTheme.charcoal,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 9.5,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SETTINGS CARD
  // ============================================================

  Widget _settingsCard(
      BuildContext context,
      ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.navy,
            AppTheme.tealDark,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A173B43),
            blurRadius: 24,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(
                alpha: 0.12,
              ),
              borderRadius:
              BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.settings_outlined,
              color: AppTheme.softGold,
              size: 20,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            'Travel Preferences',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.white,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 5),

          Text(
            'Update your preferences and account settings.',
            style: GoogleFonts.manrope(
              color: AppTheme.white.withValues(
                alpha: 0.72,
              ),
              fontSize: 10.5,
              height: 1.45,
            ),
          ),

          const SizedBox(height: 17),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => _navigate(
                context,
                '/settings',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor:
                AppTheme.gold,
                foregroundColor:
                AppTheme.white,
                minimumSize:
                const Size.fromHeight(43),
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 14,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(11),
                ),
              ),
              child: Row(
                mainAxisAlignment:
                MainAxisAlignment.center,
                children: [
                  Text(
                    'Full Settings',
                    style: GoogleFonts.manrope(
                      fontSize: 11.5,
                      fontWeight:
                      FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 7),
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ABOUT US DIALOG
  // ============================================================

  void _showAboutDialog(
      BuildContext context,
      ) {
    setState(() {
      _profileOpen = false;
    });

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: AppTheme.navy,
                  borderRadius:
                  BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.explore_rounded,
                  color: AppTheme.white,
                  size: 21,
                ),
              ),
              const SizedBox(width: 12),
              const Text('Travel Explorer'),
            ],
          ),
          content: const Text(
            'Discover destinations, hotels, travel packages and memorable experiences — all in one place.',
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext),
              child: const Text('Close'),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // MOBILE HEADER
  // ============================================================

  Widget _buildMobileHeader(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.white,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.borderSoft,
          ),
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x06172B30),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            16,
            9,
            16,
            9,
          ),
          child: Row(
            children: [
              _buildLogo(context),

              const Spacer(),

              if (widget.showActions) ...[
                _compactIconButton(
                  context,
                  icon:
                  Icons.favorite_border_rounded,
                  tooltip: 'Wishlist',
                  onTap: () => _navigate(
                    context,
                    '/wishlist',
                  ),
                ),
                const SizedBox(width: 7),
              ],

              _compactIconButton(
                context,
                icon:
                Icons.person_outline_rounded,
                tooltip: 'My Profile',
                onTap: () =>
                    _showMobileProfile(context),
              ),

              const SizedBox(width: 7),

              _compactIconButton(
                context,
                icon: Icons.menu_rounded,
                tooltip: 'Menu',
                onTap: () =>
                    _showMobileMenu(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MOBILE ICON BUTTON
  // ============================================================

  Widget _compactIconButton(
      BuildContext context, {
        required IconData icon,
        required String tooltip,
        required VoidCallback onTap,
      }) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: AppTheme.surfaceSoft,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius:
          BorderRadius.circular(12),
          child: Container(
            width: 41,
            height: 41,
            decoration: BoxDecoration(
              borderRadius:
              BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.borderSoft,
              ),
            ),
            child: Icon(
              icon,
              color: AppTheme.charcoal,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MOBILE PROFILE
  // ============================================================

  void _showMobileProfile(
      BuildContext context,
      ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.white,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (sheetContext) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              26,
            ),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                _sheetHandle(),

                const SizedBox(height: 20),

                _mobileProfileHeader(),

                const SizedBox(height: 22),

                Text(
                  'MY ACCOUNT',
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                  ),
                ),

                const SizedBox(height: 10),

                _mobileSheetItem(
                  sheetContext,
                  'My Trips',
                  Icons.luggage_outlined,
                  '/trips',
                ),

                _mobileSheetItem(
                  sheetContext,
                  'History',
                  Icons.history_rounded,
                  '/trips',
                ),

                _mobileSheetItem(
                  sheetContext,
                  'Wishlist',
                  Icons.favorite_border_rounded,
                  '/wishlist',
                ),

                _mobileSheetItem(
                  sheetContext,
                  'Notifications',
                  Icons.notifications_none_rounded,
                  '/notifications',
                ),

                _mobileSheetItem(
                  sheetContext,
                  'Settings',
                  Icons.settings_outlined,
                  '/settings',
                ),

                _mobileSheetItem(
                  sheetContext,
                  'Support',
                  Icons.headset_mic_outlined,
                  '/support',
                ),

                _mobileSheetItem(
                  sheetContext,
                  'Contact Us',
                  Icons.mail_outline_rounded,
                  '/contact',
                ),

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _navigate(
                        context,
                        '/settings',
                      );
                    },
                    icon: const Icon(
                      Icons.settings_outlined,
                      size: 18,
                    ),
                    label: const Text(
                      'Open Full Settings',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor:
                      AppTheme.navy,
                      minimumSize:
                      const Size.fromHeight(50),
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _showAboutDialog(context);
                    },
                    icon: const Icon(
                      Icons.info_outline_rounded,
                      size: 18,
                    ),
                    label: const Text(
                      'About Travel Explorer',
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

  // ============================================================
  // MOBILE PROFILE HEADER
  // ============================================================

  Widget _mobileProfileHeader() {
    final user = AppSession.currentUser;

    final name = user == null
        ? 'Welcome back'
        : '${user.firstName} ${user.lastName}'.trim();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.navy,
            AppTheme.tealDark,
          ],
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.white.withValues(
                alpha: 0.12,
              ),
              shape: BoxShape.circle,
              border: Border.all(
                color: AppTheme.softGold,
              ),
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppTheme.white,
              size: 25,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'MY PROFILE',
                  style: GoogleFonts.manrope(
                    color: AppTheme.softGold,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.6,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  name,
                  maxLines: 1,
                  overflow:
                  TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SHEET HANDLE
  // ============================================================

  Widget _sheetHandle() {
    return Center(
      child: Container(
        width: 42,
        height: 4,
        decoration: BoxDecoration(
          color: AppTheme.lightGrey,
          borderRadius:
          BorderRadius.circular(20),
        ),
      ),
    );
  }

  // ============================================================
  // MOBILE SHEET ITEM
  // ============================================================

  Widget _mobileSheetItem(
      BuildContext context,
      String label,
      IconData icon,
      String route,
      ) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 7,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: AppTheme.borderSoft,
        ),
      ),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 1,
        ),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppTheme.tealSoft,
            borderRadius:
            BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: AppTheme.navy,
            size: 19,
          ),
        ),
        title: Text(
          label,
          style: GoogleFonts.manrope(
            color: AppTheme.charcoal,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 13,
          color: AppTheme.grey,
        ),
        onTap: () {
          Navigator.pop(context);
          _navigate(
            this.context,
            route,
          );
        },
      ),
    );
  }

  // ============================================================
  // MOBILE MENU
  // ============================================================

  void _showMobileMenu(
      BuildContext context,
      ) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppTheme.white,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(28),
        ),
      ),
      builder: (sheetContext) {
        return SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              20,
              12,
              20,
              28,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _sheetHandle(),

                const SizedBox(height: 20),

                Row(
                  children: [
                    Container(
                      width: 45,
                      height: 45,
                      decoration: BoxDecoration(
                        gradient:
                        const LinearGradient(
                          colors: [
                            AppTheme.navy,
                            AppTheme.tealDark,
                          ],
                        ),
                        borderRadius:
                        BorderRadius.circular(
                          14,
                        ),
                      ),
                      child: const Icon(
                        Icons.explore_rounded,
                        color: AppTheme.white,
                        size: 23,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'TRAVEL EXPLORER',
                          style:
                          GoogleFonts.manrope(
                            fontSize: 9,
                            fontWeight:
                            FontWeight.w900,
                            color:
                            AppTheme.gold,
                            letterSpacing: 1.6,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Where will you go next?',
                          style:
                          GoogleFonts.playfairDisplay(
                            fontSize: 18,
                            fontWeight:
                            FontWeight.w600,
                            color:
                            AppTheme.charcoal,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 23),

                _mobileNavigationItem(
                  sheetContext,
                  'Home',
                  '/home',
                  Icons.home_outlined,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Destinations',
                  '/destinations',
                  Icons.travel_explore_outlined,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Hotels',
                  '/hotels',
                  Icons.hotel_outlined,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Tour Packages',
                  '/packages',
                  Icons.luggage_outlined,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Offers',
                  '/offers',
                  Icons.local_offer_outlined,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Wishlist',
                  '/wishlist',
                  Icons.favorite_border_rounded,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'My Profile',
                  '/profile',
                  Icons.person_outline_rounded,
                ),

                const SizedBox(height: 8),

                Divider(
                  color: AppTheme.borderSoft,
                ),

                const SizedBox(height: 8),

                _mobileNavigationItem(
                  sheetContext,
                  'My Trips',
                  '/trips',
                  Icons.luggage_rounded,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Notifications',
                  '/notifications',
                  Icons.notifications_none_rounded,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Settings',
                  '/settings',
                  Icons.settings_outlined,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Support',
                  '/support',
                  Icons.help_outline_rounded,
                ),

                _mobileNavigationItem(
                  sheetContext,
                  'Contact Us',
                  '/contact',
                  Icons.mail_outline_rounded,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // MOBILE NAVIGATION ITEM
  // ============================================================

  Widget _mobileNavigationItem(
      BuildContext context,
      String label,
      String route,
      IconData icon,
      ) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 6,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSoft,
        borderRadius: BorderRadius.circular(14),
      ),
      child: ListTile(
        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 1,
        ),
        leading: Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: AppTheme.tealSoft,
            borderRadius:
            BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: AppTheme.navy,
            size: 20,
          ),
        ),
        title: Text(
          label,
          style: GoogleFonts.manrope(
            color: AppTheme.charcoal,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
        trailing: const Icon(
          Icons.arrow_forward_ios_rounded,
          size: 13,
          color: AppTheme.grey,
        ),
        onTap: () {
          Navigator.pop(context);
          _navigate(
            this.context,
            route,
          );
        },
      ),
    );
  }
}