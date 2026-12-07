import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/user.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_session.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _notificationsEnabled = true;

  bool _isLoading = true;
  String? _errorMessage;

  User? _user;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  // ===========================================================================
  // LOAD USER PROFILE
  // ===========================================================================

  Future<void> _loadProfile() async {
    if (!AppSession.isLoggedIn || AppSession.userId.trim().isEmpty) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _user = null;
        _errorMessage = null;
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final users = await ApiService.getUsers();

      User? matchedUser;

      for (final user in users) {
        if (user.id.trim() == AppSession.userId.trim()) {
          matchedUser = user;
          break;
        }
      }

      if (!mounted) return;

      setState(() {
        _user = matchedUser;
        _isLoading = false;

        if (matchedUser == null) {
          _errorMessage = 'Your profile could not be found.';
        }
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e
            .toString()
            .replaceFirst('Exception: ', '');
      });
    }
  }

  // ===========================================================================
  // USER HELPERS
  // ===========================================================================

  String get _firstName {
    final value = _user?.firstName.trim() ?? '';

    if (value.isNotEmpty) {
      return value;
    }

    return 'Traveller';
  }

  String get _lastName {
    return _user?.lastName.trim() ?? '';
  }

  String get _fullName {
    final first = _user?.firstName.trim() ?? '';
    final last = _user?.lastName.trim() ?? '';

    final combined = '$first $last'.trim();

    return combined.isEmpty ? 'Travel Explorer' : combined;
  }

  String get _email {
    final value = _user?.email.trim() ?? '';

    return value.isEmpty ? 'traveler@example.com' : value;
  }

  String get _phone {
    final value = _user?.phone.trim() ?? '';

    return value.isEmpty ? 'Not added yet' : value;
  }

  String get _city {
    final value = _user?.city.trim() ?? '';

    return value.isEmpty ? 'Not added yet' : value;
  }

  String get _country {
    final value = _user?.country.trim() ?? '';

    return value.isEmpty ? 'Not added yet' : value;
  }

  String get _location {
    final city = _user?.city.trim() ?? '';
    final country = _user?.country.trim() ?? '';

    if (city.isNotEmpty && country.isNotEmpty) {
      return '$city, $country';
    }

    if (city.isNotEmpty) {
      return city;
    }

    if (country.isNotEmpty) {
      return country;
    }

    return 'Location not added';
  }

  String get _initials {
    final first = _user?.firstName.trim() ?? '';
    final last = _user?.lastName.trim() ?? '';

    if (first.isNotEmpty && last.isNotEmpty) {
      return '${first[0]}${last[0]}'.toUpperCase();
    }

    if (first.isNotEmpty) {
      return first.substring(0, 1).toUpperCase();
    }

    return 'TE';
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: RefreshIndicator(
        color: AppTheme.gold,
        backgroundColor: AppTheme.white,
        onRefresh: _loadProfile,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final isDesktop = width >= 1100;
            final isTablet = width >= 700 && width < 1100;
            final isMobile = width < 700;

            return CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                const SliverToBoxAdapter(
                  child: AppHeader(
                    currentPage: 'Profile',
                  ),
                ),

                SliverToBoxAdapter(
                  child: _buildHero(
                    isDesktop,
                    isTablet,
                    isMobile,
                  ),
                ),

                if (_isLoading)
                  const SliverToBoxAdapter(
                    child: _ProfileLoadingState(),
                  )
                else if (_errorMessage != null)
                  SliverToBoxAdapter(
                    child: _buildErrorState(),
                  )
                else if (_user == null)
                    SliverToBoxAdapter(
                      child: _buildLoginState(),
                    )
                  else
                    SliverToBoxAdapter(
                      child: _buildContent(
                        context,
                        width,
                        isDesktop,
                        isTablet,
                        isMobile,
                      ),
                    ),

                const SliverToBoxAdapter(
                  child: SizedBox(height: 30),
                ),

                const SliverToBoxAdapter(
                  child: AppFooter(),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // HERO
  // ===========================================================================

  Widget _buildHero(
      bool isDesktop,
      bool isTablet,
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isDesktop
            ? 70
            : isTablet
            ? 38
            : 20,
        isDesktop ? 62 : 45,
        isDesktop
            ? 70
            : isTablet
            ? 38
            : 20,
        isDesktop ? 68 : 48,
      ),
      decoration: const BoxDecoration(
        color: AppTheme.navy,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1180,
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color:
                        AppTheme.white.withOpacity(0.08),
                        borderRadius:
                        BorderRadius.circular(30),
                        border: Border.all(
                          color: AppTheme.softGold
                              .withOpacity(0.28),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.person_outline_rounded,
                            color: AppTheme.softGold,
                            size: 15,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'YOUR TRAVEL SPACE',
                            style: GoogleFonts.manrope(
                              color: AppTheme.softGold,
                              fontSize: 9,
                              fontWeight:
                              FontWeight.w800,
                              letterSpacing: 1.7,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'My Account',
                      style:
                      GoogleFonts.playfairDisplay(
                        color: AppTheme.white,
                        fontSize: isDesktop
                            ? 56
                            : isTablet
                            ? 48
                            : 40,
                        fontWeight: FontWeight.w600,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 13),
                    ConstrainedBox(
                      constraints:
                      const BoxConstraints(
                        maxWidth: 650,
                      ),
                      child: Text(
                        'Everything you need for your journeys — your profile, bookings, saved places and travel preferences.',
                        style: GoogleFonts.manrope(
                          color: AppTheme.white
                              .withOpacity(0.74),
                          fontSize: isMobile ? 12 : 13,
                          height: 1.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (!isMobile) ...[
                const SizedBox(width: 35),
                _buildHeroProfileBadge(isDesktop),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroProfileBadge(bool isDesktop) {
    return Container(
      width: isDesktop ? 190 : 160,
      height: isDesktop ? 190 : 160,
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.06),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.softGold.withOpacity(0.35),
          width: 1.5,
        ),
      ),
      child: Center(
        child: Container(
          width: isDesktop ? 125 : 105,
          height: isDesktop ? 125 : 105,
          decoration: const BoxDecoration(
            color: AppTheme.cream,
            shape: BoxShape.circle,
          ),
          child: Center(
            child: Text(
              _initials,
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.navy,
                fontSize: isDesktop ? 38 : 31,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // CONTENT
  // ===========================================================================

  Widget _buildContent(
      BuildContext context,
      double width,
      bool isDesktop,
      bool isTablet,
      bool isMobile,
      ) {
    final horizontal = isDesktop
        ? 70.0
        : isTablet
        ? 38.0
        : 20.0;

    return Center(
      child: ConstrainedBox(
        constraints:
        const BoxConstraints(maxWidth: 1180),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            horizontal,
            isDesktop ? 35 : 25,
            horizontal,
            0,
          ),
          child: Column(
            children: [
              _buildProfileCard(
                context,
                isMobile,
              ),
              const SizedBox(height: 18),
              _buildQuickActions(
                context,
                isMobile,
              ),
              const SizedBox(height: 38),
              _buildAccountArea(
                context,
                isMobile,
                isTablet,
                isDesktop,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // PROFILE CARD
  // ===========================================================================

  Widget _buildProfileCard(
      BuildContext context,
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isMobile ? 20 : 27,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.05),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: isMobile
          ? Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _profileIdentity(),
          const SizedBox(height: 20),
          _buildPersonalDetails(isMobile),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: _editButton(context),
          ),
        ],
      )
          : Row(
        crossAxisAlignment:
        CrossAxisAlignment.center,
        children: [
          Expanded(
            child: _profileIdentity(),
          ),
          const SizedBox(width: 25),
          _buildPersonalDetails(false),
          const SizedBox(width: 25),
          _editButton(context),
        ],
      ),
    );
  }

  Widget _profileIdentity() {
    return Row(
      children: [
        Container(
          width: 78,
          height: 78,
          decoration: BoxDecoration(
            color: AppTheme.navy,
            shape: BoxShape.circle,
            border: Border.all(
              color: AppTheme.softGold,
              width: 2,
            ),
          ),
          child: Center(
            child: Text(
              _initials,
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.white,
                fontSize: 27,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ),
        const SizedBox(width: 17),
        Flexible(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                _fullName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                _email,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 11.5,
                ),
              ),
              const SizedBox(height: 9),
              Container(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.tealSoft,
                  borderRadius:
                  BorderRadius.circular(20),
                ),
                child: Text(
                  'TRAVEL MEMBER',
                  style: GoogleFonts.manrope(
                    color: AppTheme.navy,
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonalDetails(bool isMobile) {
    if (isMobile) {
      return Column(
        children: [
          _profileInfoRow(
            Icons.phone_outlined,
            'Phone',
            _phone,
          ),
          const SizedBox(height: 10),
          _profileInfoRow(
            Icons.location_on_outlined,
            'Location',
            _location,
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        _profileInfoRow(
          Icons.phone_outlined,
          'Phone',
          _phone,
        ),
        const SizedBox(height: 10),
        _profileInfoRow(
          Icons.location_on_outlined,
          'Location',
          _location,
        ),
      ],
    );
  }

  Widget _profileInfoRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: const BoxDecoration(
            color: AppTheme.cream,
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            color: AppTheme.navy,
            size: 16,
          ),
        ),
        const SizedBox(width: 9),
        Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Text(
              label.toUpperCase(),
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 7.5,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.9,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _editButton(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: () {
        _showEditProfileDialog(context);
      },
      icon: const Icon(
        Icons.edit_outlined,
        size: 17,
      ),
      label: Text(
        'EDIT PROFILE',
        style: GoogleFonts.manrope(
          fontSize: 10.5,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.8,
        ),
      ),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.navy,
        side: const BorderSide(
          color: AppTheme.softGold,
        ),
        padding:
        const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius:
          BorderRadius.circular(30),
        ),
      ),
    );
  }

  // ===========================================================================
  // QUICK ACTIONS
  // ===========================================================================

  Widget _buildQuickActions(
      BuildContext context,
      bool isMobile,
      ) {
    final actions = [
      _QuickAction(
        icon: Icons.flight_takeoff_rounded,
        title: 'My Trips',
        subtitle: 'Bookings & journeys',
        onTap: () {
          Navigator.pushNamed(
            context,
            '/trips',
          );
        },
      ),
      _QuickAction(
        icon: Icons.favorite_border_rounded,
        title: 'Wishlist',
        subtitle: 'Saved places',
        onTap: () {
          Navigator.pushNamed(
            context,
            '/wishlist',
          );
        },
      ),
      _QuickAction(
        icon: Icons.notifications_none_rounded,
        title: 'Notifications',
        subtitle: 'Travel updates',
        onTap: () {
          Navigator.pushNamed(
            context,
            '/notifications',
          );
        },
      ),
    ];

    return SizedBox(
      width: double.infinity,
      child: isMobile
          ? Column(
        children: [
          for (int i = 0;
          i < actions.length;
          i++) ...[
            _quickActionCard(actions[i]),
            if (i != actions.length - 1)
              const SizedBox(height: 10),
          ],
        ],
      )
          : Row(
        children: [
          for (int i = 0;
          i < actions.length;
          i++) ...[
            Expanded(
              child: _quickActionCard(
                actions[i],
              ),
            ),
            if (i != actions.length - 1)
              const SizedBox(width: 14),
          ],
        ],
      ),
    );
  }

  Widget _quickActionCard(
      _QuickAction action,
      ) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: action.onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius:
            BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 46,
                height: 46,
                decoration:
                const BoxDecoration(
                  color: AppTheme.cream,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  action.icon,
                  color: AppTheme.navy,
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      action.title,
                      style: GoogleFonts.manrope(
                        color: AppTheme.charcoal,
                        fontSize: 12,
                        fontWeight:
                        FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      action.subtitle,
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 9.5,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: AppTheme.grey,
                size: 12,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // ACCOUNT AREA
  // ===========================================================================

  Widget _buildAccountArea(
      BuildContext context,
      bool isMobile,
      bool isTablet,
      bool isDesktop,
      ) {
    final sections = [
      _AccountSection(
        eyebrow: 'YOUR JOURNEY',
        title: 'Travel',
        subtitle:
        'Keep track of the places and experiences that matter.',
        items: [
          _AccountItem(
            icon: Icons.flight_takeoff_rounded,
            title: 'My Trips',
            subtitle:
            'View your bookings and upcoming journeys',
            onTap: () {
              Navigator.pushNamed(
                context,
                '/trips',
              );
            },
          ),
          _AccountItem(
            icon: Icons.history_rounded,
            title: 'My History',
            subtitle:
            'Look back at your completed travel',
            onTap: () {
              Navigator.pushNamed(
                context,
                '/trips',
              );
            },
          ),
          _AccountItem(
            icon:
            Icons.favorite_border_rounded,
            title: 'Wishlist',
            subtitle:
            'Destinations, hotels and packages you saved',
            onTap: () {
              Navigator.pushNamed(
                context,
                '/wishlist',
              );
            },
          ),
        ],
      ),
      _AccountSection(
        eyebrow: 'PERSONALISE',
        title: 'Preferences',
        subtitle:
        'Make Travel Explorer feel more like yours.',
        items: [
          _AccountItem(
            icon:
            Icons.notifications_none_rounded,
            title: 'Notifications',
            subtitle:
            'Travel updates, reminders and offers',
            trailing: Switch.adaptive(
              value: _notificationsEnabled,
              activeTrackColor:
              AppTheme.gold,
              onChanged: (value) {
                setState(() {
                  _notificationsEnabled =
                      value;
                });
              },
            ),
            onTap: () {
              setState(() {
                _notificationsEnabled =
                !_notificationsEnabled;
              });
            },
          ),
          _AccountItem(
            icon: Icons.settings_outlined,
            title: 'Settings',
            subtitle:
            'Manage your app preferences',
            onTap: () {
              Navigator.pushNamed(
                context,
                '/settings',
              );
            },
          ),
          _AccountItem(
            icon: Icons.language_rounded,
            title: 'Language',
            subtitle: 'English (default)',
            onTap: () {
              _showInfoDialog(
                context,
                'Language',
                'English is currently selected.',
              );
            },
          ),
        ],
      ),
      _AccountSection(
        eyebrow: 'NEED A HAND?',
        title: 'Support',
        subtitle:
        'Helpful information whenever you need it.',
        items: [
          _AccountItem(
            icon: Icons.help_outline_rounded,
            title: 'Help & Support',
            subtitle:
            'Find answers to common questions',
            onTap: () {
              Navigator.pushNamed(
                context,
                '/support',
              );
            },
          ),
          _AccountItem(
            icon: Icons.mail_outline_rounded,
            title: 'Contact Us',
            subtitle:
            'Get in touch with Travel Explorer',
            onTap: () {
              Navigator.pushNamed(
                context,
                '/contact',
              );
            },
          ),
          _AccountItem(
            icon: Icons.info_outline_rounded,
            title: 'About Us',
            subtitle:
            'Learn more about Travel Explorer',
            onTap: () {
              _showInfoDialog(
                context,
                'About Travel Explorer',
                'Travel Explorer is designed to make discovering destinations, hotels, packages and travel experiences simple, inspiring and convenient.',
              );
            },
          ),
        ],
      ),
      _AccountSection(
        eyebrow: 'INFORMATION',
        title: 'Legal & Privacy',
        subtitle:
        'Important information about using our service.',
        items: [
          _AccountItem(
            icon: Icons.description_outlined,
            title: 'Terms & Conditions',
            subtitle:
            'Review the terms of using Travel Explorer',
            onTap: () {
              _showInfoDialog(
                context,
                'Terms & Conditions',
                'Terms and conditions for using Travel Explorer will be displayed here.',
              );
            },
          ),
          _AccountItem(
            icon:
            Icons.privacy_tip_outlined,
            title: 'Privacy Policy',
            subtitle:
            'Understand how your information is handled',
            onTap: () {
              _showInfoDialog(
                context,
                'Privacy Policy',
                'Our privacy policy and information practices will be displayed here.',
              );
            },
          ),
          _AccountItem(
            icon: Icons.logout_rounded,
            title: 'Logout',
            subtitle:
            'Sign out of your Travel Explorer account',
            isDanger: true,
            onTap: () {
              _showLogoutDialog(context);
            },
          ),
        ],
      ),
    ];

    if (isMobile) {
      return Column(
        children: [
          for (int i = 0;
          i < sections.length;
          i++) ...[
            _accountSectionCard(
              sections[i],
            ),
            if (i != sections.length - 1)
              const SizedBox(height: 18),
          ],
        ],
      );
    }

    return Column(
      children: [
        Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _accountSectionCard(
                sections[0],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: _accountSectionCard(
                sections[1],
              ),
            ),
          ],
        ),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _accountSectionCard(
                sections[2],
              ),
            ),
            const SizedBox(width: 18),
            Expanded(
              child: _accountSectionCard(
                sections[3],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _accountSectionCard(
      _AccountSection section,
      ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius:
        BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      padding: const EdgeInsets.fromLTRB(
        20,
        20,
        20,
        10,
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Text(
            '✦  ${section.eyebrow}',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            section.title,
            style:
            GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            section.subtitle,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 10.5,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 15),
          for (int i = 0;
          i < section.items.length;
          i++) ...[
            _accountItemTile(
              section.items[i],
            ),
            if (i != section.items.length - 1)
              const Divider(
                height: 1,
                color: AppTheme.lightGrey,
                indent: 52,
              ),
          ],
        ],
      ),
    );
  }

  Widget _accountItemTile(
      _AccountItem item,
      ) {
    final foreground = item.isDanger
        ? AppTheme.errorColor
        : AppTheme.navy;

    return InkWell(
      onTap: item.onTap,
      borderRadius:
      BorderRadius.circular(13),
      child: Padding(
        padding:
        const EdgeInsets.symmetric(
          vertical: 12,
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: item.isDanger
                    ? AppTheme.errorColor
                    .withOpacity(0.08)
                    : AppTheme.cream,
                shape: BoxShape.circle,
              ),
              child: Icon(
                item.icon,
                color: foreground,
                size: 18,
              ),
            ),
            const SizedBox(width: 11),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    maxLines: 1,
                    overflow:
                    TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: item.isDanger
                          ? AppTheme.errorColor
                          : AppTheme.charcoal,
                      fontSize: 11.5,
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    item.subtitle,
                    maxLines: 2,
                    overflow:
                    TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 9.2,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 6),
            if (item.trailing != null)
              item.trailing!
            else
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: item.isDanger
                    ? AppTheme.errorColor
                    : AppTheme.grey,
                size: 12,
              ),
          ],
        ),
      ),
    );
  }

  // ===========================================================================
  // ERROR / LOGIN
  // ===========================================================================

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 75,
      ),
      child: Column(
        children: [
          Container(
            width: 85,
            height: 85,
            decoration: const BoxDecoration(
              color: AppTheme.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.cloud_off_rounded,
              color: AppTheme.gold,
              size: 38,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Unable to load profile',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 28,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints:
            const BoxConstraints(
              maxWidth: 500,
            ),
            child: Text(
              _errorMessage ??
                  'Something went wrong while loading your profile.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 13,
                height: 1.6,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _loadProfile,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.navy,
              foregroundColor: AppTheme.white,
              elevation: 0,
              padding:
              const EdgeInsets.symmetric(
                horizontal: 25,
                vertical: 14,
              ),
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'TRY AGAIN',
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 80,
      ),
      child: Column(
        children: [
          Container(
            width: 90,
            height: 90,
            decoration: const BoxDecoration(
              color: AppTheme.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.person_outline_rounded,
              color: AppTheme.gold,
              size: 42,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Sign in to view your account',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 29,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'Your profile, bookings and saved places will appear here after you sign in.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 13,
              height: 1.6,
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/login',
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.navy,
              foregroundColor: AppTheme.white,
              elevation: 0,
              padding:
              const EdgeInsets.symmetric(
                horizontal: 27,
                vertical: 14,
              ),
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(12),
              ),
            ),
            child: Text(
              'SIGN IN',
              style: GoogleFonts.manrope(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.8,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // DIALOGS
  // ===========================================================================

  void _showEditProfileDialog(
      BuildContext context,
      ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.ivory,
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(22),
          ),
          title: Text(
            'Edit profile',
            style:
            GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Your profile information is currently being loaded from Google Sheets. Profile editing can be connected to the existing API later without changing the current API structure.',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 13,
              height: 1.55,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );
              },
              child: Text(
                'Close',
                style: GoogleFonts.manrope(
                  color: AppTheme.navy,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showInfoDialog(
      BuildContext context,
      String title,
      String message,
      ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.ivory,
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(22),
          ),
          title: Text(
            title,
            style:
            GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 23,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            message,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 13,
              height: 1.55,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );
              },
              child: Text(
                'Close',
                style: GoogleFonts.manrope(
                  color: AppTheme.navy,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showLogoutDialog(
      BuildContext context,
      ) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: AppTheme.ivory,
          shape: RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(22),
          ),
          title: Text(
            'Log out?',
            style:
            GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            'Are you sure you want to log out of Travel Explorer?',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 13,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );
              },
              child: Text(
                'Cancel',
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  dialogContext,
                );

                Navigator.pushNamedAndRemoveUntil(
                  context,
                  '/login',
                      (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor:
                AppTheme.navy,
                foregroundColor:
                AppTheme.white,
                elevation: 0,
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'Logout',
                style: GoogleFonts.manrope(
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

// ============================================================================
// LOADING
// ============================================================================

class _ProfileLoadingState
    extends StatelessWidget {
  const _ProfileLoadingState();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 90,
      ),
      child: Column(
        children: [
          Container(
            width: 65,
            height: 65,
            decoration: const BoxDecoration(
              color: AppTheme.white,
              shape: BoxShape.circle,
            ),
            child: const Padding(
              padding: EdgeInsets.all(19),
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppTheme.gold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading your account...',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// MODELS
// ============================================================================

class _QuickAction {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });
}

class _AccountSection {
  final String eyebrow;
  final String title;
  final String subtitle;
  final List<_AccountItem> items;

  const _AccountSection({
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.items,
  });
}

class _AccountItem {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final Widget? trailing;
  final bool isDanger;

  const _AccountItem({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.trailing,
    this.isDanger = false,
  });
}