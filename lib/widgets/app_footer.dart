import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class AppFooter extends StatelessWidget {
  const AppFooter({
    super.key,
  });

  void _navigate(
      BuildContext context,
      String route,
      ) {
    Navigator.pushNamed(
      context,
      route,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppTheme.ivory,
      ),
      child: Column(
        children: [
          _buildMainFooter(context),
          _buildBottomBar(),
        ],
      ),
    );
  }

  // ============================================================
  // MAIN FOOTER
  // ============================================================

  Widget _buildMainFooter(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppTheme.white,
        border: Border(
          top: BorderSide(
            color: AppTheme.lightGrey,
            width: 1,
          ),
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1320,
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              28,
              58,
              28,
              42,
            ),
            child: Column(
              children: [
                _buildFooterTop(context),

                const SizedBox(height: 48),

                Divider(
                  color: AppTheme.lightGrey,
                  height: 1,
                ),

                const SizedBox(height: 42),

                _buildFooterLinks(context),

                const SizedBox(height: 42),

                _buildTravelCard(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FOOTER TOP
  // ============================================================

  Widget _buildFooterTop(
      BuildContext context,
      ) {
    return LayoutBuilder(
      builder: (
          context,
          constraints,
          ) {
        final isMobile =
            constraints.maxWidth < 780;

        if (isMobile) {
          return Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              _buildBrand(),
              const SizedBox(height: 30),
              _buildExploreButton(context),
            ],
          );
        }

        return Row(
          crossAxisAlignment:
          CrossAxisAlignment.center,
          children: [
            Expanded(
              child: _buildBrand(),
            ),
            const SizedBox(width: 30),
            _buildExploreButton(context),
          ],
        );
      },
    );
  }

  // ============================================================
  // BRAND
  // ============================================================

  Widget _buildBrand() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // LOGO
            Container(
              width: 50,
              height: 50,
              decoration: BoxDecoration(
                gradient:
                const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppTheme.navy,
                    AppTheme.tealDark,
                  ],
                ),
                borderRadius:
                BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x14102A2E),
                    blurRadius: 18,
                    offset: Offset(0, 7),
                  ),
                ],
              ),
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Container(
                    width: 34,
                    height: 34,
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
                    size: 24,
                  ),
                ],
              ),
            ),

            const SizedBox(width: 13),

            Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'TRAVEL',
                  style: GoogleFonts.manrope(
                    color: AppTheme.gold,
                    fontSize: 9,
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
                    fontSize: 25,
                    fontWeight: FontWeight.w600,
                    height: 0.95,
                    letterSpacing: -0.4,
                  ),
                ),
              ],
            ),
          ],
        ),

        const SizedBox(height: 16),

        ConstrainedBox(
          constraints:
          const BoxConstraints(
            maxWidth: 470,
          ),
          child: Text(
            'Discover inspiring destinations, beautiful stays '
                'and memorable journeys — thoughtfully brought '
                'together for your next adventure.',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 12,
              fontWeight: FontWeight.w400,
              height: 1.7,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EXPLORE BUTTON
  // ============================================================

  Widget _buildExploreButton(
      BuildContext context,
      ) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => _navigate(
          context,
          '/destinations',
        ),
        borderRadius:
        BorderRadius.circular(16),
        child: Container(
          padding:
          const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          decoration: BoxDecoration(
            color: AppTheme.navy,
            borderRadius:
            BorderRadius.circular(16),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14102A2E),
                blurRadius: 18,
                offset: Offset(0, 7),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: AppTheme.white
                      .withValues(alpha: 0.10),
                  borderRadius:
                  BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  color: AppTheme.softGold,
                  size: 17,
                ),
              ),

              const SizedBox(width: 10),

              Text(
                'Start exploring',
                style: GoogleFonts.manrope(
                  color: AppTheme.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(width: 10),

              const Icon(
                Icons.arrow_forward_rounded,
                color: AppTheme.white,
                size: 17,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // FOOTER LINKS
  // ============================================================

  Widget _buildFooterLinks(
      BuildContext context,
      ) {
    return LayoutBuilder(
      builder: (
          context,
          constraints,
          ) {
        final isMobile =
            constraints.maxWidth < 760;

        if (isMobile) {
          return Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              _buildExploreColumn(context),
              const SizedBox(height: 32),
              _buildAccountColumn(context),
              const SizedBox(height: 32),
              _buildCompanyColumn(context),
              const SizedBox(height: 32),
              _buildSupportColumn(context),
            ],
          );
        }

        return Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Expanded(
              child:
              _buildExploreColumn(context),
            ),
            Expanded(
              child:
              _buildAccountColumn(context),
            ),
            Expanded(
              child:
              _buildCompanyColumn(context),
            ),
            Expanded(
              child:
              _buildSupportColumn(context),
            ),
          ],
        );
      },
    );
  }

  // ============================================================
  // EXPLORE COLUMN
  // ============================================================

  Widget _buildExploreColumn(
      BuildContext context,
      ) {
    return _footerColumn(
      title: 'EXPLORE',
      children: [
        _footerLink(
          context,
          'Home',
          '/home',
        ),
        _footerLink(
          context,
          'Destinations',
          '/destinations',
        ),
        _footerLink(
          context,
          'Hotels',
          '/hotels',
        ),
        _footerLink(
          context,
          'Tour Packages',
          '/packages',
        ),
        _footerLink(
          context,
          'Offers',
          '/offers',
        ),
      ],
    );
  }

  // ============================================================
  // ACCOUNT COLUMN
  // ============================================================

  Widget _buildAccountColumn(
      BuildContext context,
      ) {
    return _footerColumn(
      title: 'MY ACCOUNT',
      children: [
        _footerLink(
          context,
          'My Profile',
          '/profile',
        ),
        _footerLink(
          context,
          'My Trips',
          '/trips',
        ),
        _footerLink(
          context,
          'Wishlist',
          '/wishlist',
        ),
        _footerLink(
          context,
          'Notifications',
          '/notifications',
        ),
        _footerLink(
          context,
          'Settings',
          '/settings',
        ),
      ],
    );
  }

  // ============================================================
  // COMPANY COLUMN
  // ============================================================

  Widget _buildCompanyColumn(
      BuildContext context,
      ) {
    return _footerColumn(
      title: 'COMPANY',
      children: [
        _footerLink(
          context,
          'About Us',
          '/home',
        ),
        _footerLink(
          context,
          'Travel Guide',
          '/destinations',
        ),
        _footerLink(
          context,
          'Contact Us',
          '/contact',
        ),
        _footerLink(
          context,
          'Support',
          '/support',
        ),
        _footerLink(
          context,
          'Settings',
          '/settings',
        ),
      ],
    );
  }

  // ============================================================
  // SUPPORT COLUMN
  // ============================================================

  Widget _buildSupportColumn(
      BuildContext context,
      ) {
    return _footerColumn(
      title: 'SUPPORT',
      children: [
        _footerLink(
          context,
          'Help Center',
          '/support',
        ),
        _footerLink(
          context,
          'FAQs',
          '/support',
        ),
        _footerLink(
          context,
          'Contact Support',
          '/contact',
        ),
        _footerLink(
          context,
          'Privacy & Settings',
          '/settings',
        ),
      ],
    );
  }

  // ============================================================
  // FOOTER COLUMN
  // ============================================================

  Widget _footerColumn({
    required String title,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 18,
              height: 2,
              decoration: BoxDecoration(
                color: AppTheme.gold,
                borderRadius:
                BorderRadius.circular(5),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.manrope(
                color: AppTheme.navy,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.6,
              ),
            ),
          ],
        ),

        const SizedBox(height: 17),

        ...children,
      ],
    );
  }

  // ============================================================
  // FOOTER LINK
  // ============================================================

  Widget _footerLink(
      BuildContext context,
      String label,
      String route,
      ) {
    return Padding(
      padding:
      const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _navigate(
            context,
            route,
          ),
          borderRadius:
          BorderRadius.circular(7),
          hoverColor: AppTheme.cream,
          child: Padding(
            padding:
            const EdgeInsets.symmetric(
              vertical: 3,
              horizontal: 2,
            ),
            child: Text(
              label,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TRAVEL INSPIRATION CARD
  // ============================================================

  Widget _buildTravelCard(
      BuildContext context,
      ) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.ivory,
            AppTheme.cream,
          ],
        ),
        borderRadius:
        BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: LayoutBuilder(
        builder: (
            context,
            constraints,
            ) {
          final isMobile =
              constraints.maxWidth < 700;

          if (isMobile) {
            return Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                _travelCardContent(),
                const SizedBox(height: 18),
                _buildSocialLinks(),
              ],
            );
          }

          return Row(
            children: [
              Expanded(
                child: _travelCardContent(),
              ),
              const SizedBox(width: 20),
              _buildSocialLinks(),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // TRAVEL CARD CONTENT
  // ============================================================

  Widget _travelCardContent() {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius:
            BorderRadius.circular(13),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
          ),
          child: const Icon(
            Icons.auto_awesome_rounded,
            color: AppTheme.gold,
            size: 20,
          ),
        ),

        const SizedBox(width: 13),

        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'Keep discovering',
                style:
                GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                ),
              ),

              const SizedBox(height: 3),

              Text(
                'Your next unforgettable destination may be closer than you think.',
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 11,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SOCIAL LINKS
  // ============================================================

  Widget _buildSocialLinks() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _socialButton(
          'Instagram',
          Icons.camera_alt_outlined,
        ),
        const SizedBox(width: 8),
        _socialButton(
          'Facebook',
          Icons.facebook_outlined,
        ),
        const SizedBox(width: 8),
        _socialButton(
          'YouTube',
          Icons.play_arrow_rounded,
        ),
      ],
    );
  }

  // ============================================================
  // SOCIAL BUTTON
  // ============================================================

  Widget _socialButton(
      String tooltip,
      IconData icon,
      ) {
    return Tooltip(
      message: tooltip,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {},
          borderRadius:
          BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius:
              BorderRadius.circular(12),
              border: Border.all(
                color: AppTheme.lightGrey,
              ),
            ),
            child: Icon(
              icon,
              color: AppTheme.navy,
              size: 17,
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM BAR
  // ============================================================

  Widget _buildBottomBar() {
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: AppTheme.navy,
      ),
      child: SafeArea(
        top: false,
        child: Center(
          child: ConstrainedBox(
            constraints:
            const BoxConstraints(
              maxWidth: 1320,
            ),
            child: Padding(
              padding:
              const EdgeInsets.fromLTRB(
                28,
                17,
                28,
                17,
              ),
              child: LayoutBuilder(
                builder: (
                    context,
                    constraints,
                    ) {
                  final isMobile =
                      constraints.maxWidth < 620;

                  if (isMobile) {
                    return Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        _copyright(),
                        const SizedBox(height: 10),
                        _bottomLinks(),
                      ],
                    );
                  }

                  return Row(
                    children: [
                      Expanded(
                        child: _copyright(),
                      ),
                      _bottomLinks(),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // COPYRIGHT
  // ============================================================

  Widget _copyright() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.explore_rounded,
          color: AppTheme.softGold,
          size: 16,
        ),
        const SizedBox(width: 7),
        Text(
          '© 2026 Travel Explorer',
          style: GoogleFonts.manrope(
            color: AppTheme.white.withValues(
              alpha: 0.72,
            ),
            fontSize: 10.5,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BOTTOM LINKS
  // ============================================================

  Widget _bottomLinks() {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Made for unforgettable journeys',
          style: GoogleFonts.manrope(
            color: AppTheme.white.withValues(
              alpha: 0.45,
            ),
            fontSize: 10,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}