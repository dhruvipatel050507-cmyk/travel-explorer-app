
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/booking.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_session.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class TripsScreen extends StatefulWidget {
  const TripsScreen({super.key});

  @override
  State<TripsScreen> createState() => _TripsScreenState();
}

class _TripsScreenState extends State<TripsScreen> {
  int _selectedTab = 0;

  bool _isLoading = true;
  String? _errorMessage;

  List<Booking> _bookings = [];

  @override
  void initState() {
    super.initState();
    _loadBookings();
  }

  // ============================================================
  // API - BOOKINGS
  // ============================================================

  Future<void> _loadBookings() async {
    if (!AppSession.isLoggedIn || AppSession.userId.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _bookings = [];
        _errorMessage = null;
      });

      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final bookings = await ApiService.getBookings(
        AppSession.userId,
      );

      if (!mounted) return;

      setState(() {
        _bookings = bookings;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  // ============================================================
  // DATE HELPERS
  // ============================================================

  DateTime? _parseDate(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    final text = value.trim();
    final isoDate = DateTime.tryParse(text);

    if (isoDate != null) {
      return isoDate;
    }

    final parts = text.split(RegExp(r'[/\-.]'));

    if (parts.length == 3) {
      final first = int.tryParse(parts[0]);
      final second = int.tryParse(parts[1]);
      final third = int.tryParse(parts[2]);

      if (first != null && second != null && third != null) {
        if (first > 31) {
          return DateTime(first, second, third);
        }

        if (third > 31) {
          return DateTime(third, second, first);
        }
      }
    }

    return null;
  }

  bool _isUpcoming(Booking booking) {
    final startDate = _parseDate(booking.startDate);

    if (startDate == null) {
      return true;
    }

    final today = DateTime.now();
    final todayOnly = DateTime(
      today.year,
      today.month,
      today.day,
    );

    return !startDate.isBefore(todayOnly);
  }

  List<Booking> get _upcomingBookings {
    final list = _bookings.where(_isUpcoming).toList();

    list.sort((a, b) {
      final dateA = _parseDate(a.startDate);
      final dateB = _parseDate(b.startDate);

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return dateA.compareTo(dateB);
    });

    return list;
  }

  List<Booking> get _pastBookings {
    final list = _bookings
        .where((booking) => !_isUpcoming(booking))
        .toList();

    list.sort((a, b) {
      final dateA = _parseDate(a.startDate);
      final dateB = _parseDate(b.startDate);

      if (dateA == null && dateB == null) return 0;
      if (dateA == null) return 1;
      if (dateB == null) return -1;

      return dateB.compareTo(dateA);
    });

    return list;
  }

  List<Booking> get _visibleBookings {
    return _selectedTab == 0
        ? _upcomingBookings
        : _pastBookings;
  }

  // ============================================================
  // DATE DISPLAY
  // ============================================================

  String _formatDate(String value) {
    final date = _parseDate(value);

    if (date == null) {
      return value.isEmpty ? '—' : value;
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _formatDateRange(Booking booking) {
    final start = _formatDate(booking.startDate);
    final end = _formatDate(booking.endDate);

    if (booking.endDate.trim().isEmpty) {
      return start;
    }

    return '$start — $end';
  }

  String _calculateDuration(Booking booking) {
    final start = _parseDate(booking.startDate);
    final end = _parseDate(booking.endDate);

    if (start == null || end == null) {
      return '—';
    }

    final difference = end.difference(start).inDays;

    if (difference <= 0) {
      return '1 Day';
    }

    return '$difference ${difference == 1 ? 'Day' : 'Days'}';
  }

  // ============================================================
  // STATUS
  // ============================================================

  String _displayStatus(Booking booking) {
    final status = booking.status.trim();

    if (status.isEmpty) {
      return _selectedTab == 0 ? 'Upcoming' : 'Completed';
    }

    return status;
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.maxWidth;

          final isDesktop = width >= 1100;
          final isTablet = width >= 700;

          return RefreshIndicator(
            color: AppTheme.gold,
            backgroundColor: AppTheme.white,
            onRefresh: _loadBookings,
            child: CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                const SliverToBoxAdapter(
                  child: AppHeader(),
                ),

                SliverToBoxAdapter(
                  child: _buildHero(isDesktop, isTablet),
                ),

                SliverToBoxAdapter(
                  child: _buildPageIntro(isDesktop, isTablet),
                ),

                SliverToBoxAdapter(
                  child: _buildTabs(isDesktop, isTablet),
                ),

                if (_isLoading)
                  const SliverToBoxAdapter(
                    child: _LoadingState(),
                  )
                else if (_errorMessage != null)
                  SliverToBoxAdapter(
                    child: _buildErrorState(),
                  )
                else if (!AppSession.isLoggedIn)
                    SliverToBoxAdapter(
                      child: _buildLoginState(),
                    )
                  else if (_visibleBookings.isEmpty)
                      SliverToBoxAdapter(
                        child: _buildEmptyState(),
                      )
                    else
                      SliverPadding(
                        padding: EdgeInsets.fromLTRB(
                          isDesktop
                              ? 72
                              : isTablet
                              ? 42
                              : 20,
                          28,
                          isDesktop
                              ? 72
                              : isTablet
                              ? 42
                              : 20,
                          30,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildBuilderDelegate(
                                (context, index) {
                              final booking = _visibleBookings[index];

                              return Padding(
                                padding: const EdgeInsets.only(
                                  bottom: 22,
                                ),
                                child: _TripCard(
                                  booking: booking,
                                  onView: () {
                                    _showTripDetails(
                                      context,
                                      booking,
                                    );
                                  },
                                ),
                              );
                            },
                            childCount: _visibleBookings.length,
                          ),
                        ),
                      ),

                SliverToBoxAdapter(
                  child: _buildTravelPrompt(isDesktop, isTablet),
                ),

                const SliverToBoxAdapter(
                  child: AppFooter(),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // HERO
  // ============================================================

  Widget _buildHero(bool isDesktop, bool isTablet) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isDesktop
            ? 72
            : isTablet
            ? 42
            : 20,
        isDesktop
            ? 64
            : isTablet
            ? 52
            : 40,
        isDesktop
            ? 72
            : isTablet
            ? 42
            : 20,
        isDesktop
            ? 62
            : isTablet
            ? 48
            : 40,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.navy,
            AppTheme.tealDark,
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.white.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(
                          color: AppTheme.white.withOpacity(0.14),
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.flight_takeoff_rounded,
                            color: AppTheme.softGold,
                            size: 14,
                          ),
                          const SizedBox(width: 7),
                          Text(
                            'YOUR TRAVEL SPACE',
                            style: GoogleFonts.manrope(
                              color: AppTheme.softGold,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'My Trips',
                      style: GoogleFonts.playfairDisplay(
                        color: AppTheme.white,
                        fontSize: isDesktop
                            ? 54
                            : isTablet
                            ? 46
                            : 38,
                        fontWeight: FontWeight.w600,
                        height: 1.05,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ConstrainedBox(
                      constraints: const BoxConstraints(
                        maxWidth: 570,
                      ),
                      child: Text(
                        'Keep every journey, booking and travel memory organised in one beautiful place.',
                        style: GoogleFonts.manrope(
                          color: AppTheme.white.withOpacity(0.74),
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
                _buildHeroStat(),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStat() {
    return Container(
      width: 205,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.08),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.white.withOpacity(0.12),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.softGold.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.luggage_outlined,
              color: AppTheme.softGold,
              size: 22,
            ),
          ),
          const SizedBox(height: 17),
          Text(
            '${_bookings.length}',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.white,
              fontSize: 32,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            'TOTAL BOOKINGS',
            style: GoogleFonts.manrope(
              color: AppTheme.white.withOpacity(0.60),
              fontSize: 8,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PAGE INTRO
  // ============================================================

  Widget _buildPageIntro(bool isDesktop, bool isTablet) {
    return Container(
      color: AppTheme.white,
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isDesktop
              ? 72
              : isTablet
              ? 42
              : 20,
          18,
          isDesktop
              ? 72
              : isTablet
              ? 42
              : 20,
          18,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Row(
              children: [
                InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppTheme.ivory,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: AppTheme.lightGrey,
                      ),
                    ),
                    child: const Icon(
                      Icons.arrow_back_rounded,
                      size: 19,
                      color: AppTheme.charcoal,
                    ),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TRAVEL EXPLORER',
                        style: GoogleFonts.manrope(
                          fontSize: 8,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.8,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Your journeys',
                        style: GoogleFonts.manrope(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
                if (isDesktop)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.tealSoft,
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.verified_outlined,
                          size: 15,
                          color: AppTheme.navy,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'BOOKINGS & HISTORY',
                          style: GoogleFonts.manrope(
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            color: AppTheme.navy,
                          ),
                        ),
                      ],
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
  // TABS
  // ============================================================

  Widget _buildTabs(bool isDesktop, bool isTablet) {
    final horizontalPadding = isDesktop
        ? 72.0
        : isTablet
        ? 42.0
        : 20.0;

    return Container(
      color: AppTheme.ivory,
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        28,
        horizontalPadding,
        2,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              _TripTab(
                title: 'Upcoming trips (${_upcomingBookings.length})',
                icon: Icons.flight_takeoff_rounded,
                selected: _selectedTab == 0,
                onTap: () {
                  setState(() {
                    _selectedTab = 0;
                  });
                },
              ),
              _TripTab(
                title: 'Past trips (${_pastBookings.length})',
                icon: Icons.history_rounded,
                selected: _selectedTab == 1,
                onTap: () {
                  setState(() {
                    _selectedTab = 1;
                  });
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildErrorState() {
    return _CenteredState(
      icon: Icons.cloud_off_rounded,
      title: 'Unable to load trips',
      message: _errorMessage ?? 'Something went wrong.',
      buttonText: 'TRY AGAIN',
      onPressed: _loadBookings,
    );
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Widget _buildLoginState() {
    return _CenteredState(
      icon: Icons.person_outline_rounded,
      title: 'Sign in to see your trips',
      message:
      'Your bookings and travel history will appear here after you sign in.',
      buttonText: 'SIGN IN',
      onPressed: () {
        Navigator.pushNamed(context, '/login');
      },
    );
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _buildEmptyState() {
    return _CenteredState(
      icon: _selectedTab == 0
          ? Icons.luggage_outlined
          : Icons.history_rounded,
      title: _selectedTab == 0
          ? 'No upcoming trips'
          : 'No past trips',
      message: _selectedTab == 0
          ? 'Your next adventure will appear here once you make a booking.'
          : 'Your completed journeys will appear here.',
      buttonText: _selectedTab == 0 ? 'EXPLORE PACKAGES' : null,
      onPressed: _selectedTab == 0
          ? () {
        Navigator.pushNamed(context, '/packages');
      }
          : null,
    );
  }

  // ============================================================
  // TRAVEL CTA
  // ============================================================

  Widget _buildTravelPrompt(bool isDesktop, bool isTablet) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop
            ? 80
            : isTablet
            ? 28
            : 18,
        vertical: isDesktop ? 58 : 36,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1180),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(
              horizontal: isDesktop
                  ? 80
                  : isTablet
                  ? 28
                  : 18,
              vertical: isDesktop ? 58 : 36,
            ),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppTheme.navy,
                  AppTheme.tealDark,
                ],
              ),
              borderRadius: BorderRadius.circular(28),
            ),
            child: Column(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppTheme.softGold.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.explore_outlined,
                    color: AppTheme.softGold,
                    size: 23,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'THE NEXT JOURNEY',
                  style: GoogleFonts.manrope(
                    color: AppTheme.softGold,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  'Still deciding\nwhere to go?',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.white,
                    fontSize: isDesktop ? 40 : 30,
                    fontWeight: FontWeight.w600,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 14),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 560),
                  child: Text(
                    'Discover destinations, beautiful stays and experiences worth adding to your story.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      color: AppTheme.white.withOpacity(0.68),
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/destinations');
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.softGold,
                      foregroundColor: AppTheme.navy,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 18,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'EXPLORE DESTINATIONS',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(width: 9),
                          const Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                          ),
                        ],
                      ),
                    ),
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
  // TRIP DETAILS
  // ============================================================

  void _showTripDetails(BuildContext context, Booking booking) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          decoration: const BoxDecoration(
            color: AppTheme.ivory,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(30),
            ),
          ),
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 30),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 650),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 42,
                          height: 4,
                          decoration: BoxDecoration(
                            color: AppTheme.lightGrey,
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                      const SizedBox(height: 25),

                      // TRIP HEADER

                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  booking.itemName.isEmpty
                                      ? 'Your Trip'
                                      : booking.itemName,
                                  style: GoogleFonts.playfairDisplay(
                                    color: AppTheme.charcoal,
                                    fontSize: 28,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  booking.location.isEmpty
                                      ? 'Travel Experience'
                                      : booking.location,
                                  style: GoogleFonts.manrope(
                                    color: AppTheme.grey,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 12),
                          _StatusPill(
                            status: _displayStatus(booking),
                          ),
                        ],
                      ),

                      const SizedBox(height: 25),

                      // BOOKING INFORMATION

                      _buildDetailsSection(
                        title: 'BOOKING INFORMATION',
                        icon: Icons.luggage_outlined,
                        children: [
                          _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Travel dates',
                            value: _formatDateRange(booking),
                          ),
                          _DetailRow(
                            icon: Icons.schedule_outlined,
                            label: 'Duration',
                            value: _calculateDuration(booking),
                          ),
                          _DetailRow(
                            icon: Icons.confirmation_number_outlined,
                            label: 'Booking reference',
                            value: booking.bookingReference.isEmpty
                                ? booking.id
                                : booking.bookingReference,
                          ),
                          _DetailRow(
                            icon: Icons.people_outline_rounded,
                            label: 'Guests',
                            value: '${booking.guests}',
                          ),
                          _DetailRow(
                            icon: Icons.payments_outlined,
                            label: 'Trip value',
                            value: _formatPrice(booking.totalPrice),
                          ),
                          _DetailRow(
                            icon: Icons.account_balance_wallet_outlined,
                            label: 'Payment',
                            value: booking.paymentStatus.isEmpty
                                ? 'Pending'
                                : booking.paymentStatus,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // TRAVELLER INFORMATION

                      _buildDetailsSection(
                        title: 'TRAVELLER INFORMATION',
                        icon: Icons.person_outline_rounded,
                        children: [
                          _DetailRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Full name',
                            value: booking.travellerName,
                          ),
                          _DetailRow(
                            icon: Icons.email_outlined,
                            label: 'Email',
                            value: booking.travellerEmail,
                          ),
                          _DetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Phone',
                            value: booking.travellerPhone,
                          ),
                          _DetailRow(
                            icon: Icons.cake_outlined,
                            label: 'Date of birth',
                            value: _formatDate(booking.dateOfBirth),
                          ),
                          _DetailRow(
                            icon: Icons.wc_outlined,
                            label: 'Gender',
                            value: booking.gender,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // ADDRESS INFORMATION

                      _buildDetailsSection(
                        title: 'ADDRESS INFORMATION',
                        icon: Icons.location_on_outlined,
                        children: [
                          _DetailRow(
                            icon: Icons.home_outlined,
                            label: 'Address',
                            value: booking.address,
                          ),
                          _DetailRow(
                            icon: Icons.location_city_outlined,
                            label: 'City',
                            value: booking.city,
                          ),
                          _DetailRow(
                            icon: Icons.map_outlined,
                            label: 'State',
                            value: booking.state,
                          ),
                          _DetailRow(
                            icon: Icons.public_outlined,
                            label: 'Country',
                            value: booking.country,
                          ),
                          _DetailRow(
                            icon: Icons.markunread_mailbox_outlined,
                            label: 'Pincode',
                            value: booking.pincode,
                          ),
                        ],
                      ),

                      const SizedBox(height: 24),

                      // EMERGENCY CONTACT

                      _buildDetailsSection(
                        title: 'EMERGENCY CONTACT',
                        icon: Icons.contact_phone_outlined,
                        children: [
                          _DetailRow(
                            icon: Icons.person_outline_rounded,
                            label: 'Contact name',
                            value: booking.emergencyContactName,
                          ),
                          _DetailRow(
                            icon: Icons.phone_outlined,
                            label: 'Contact phone',
                            value: booking.emergencyContactPhone,
                          ),
                        ],
                      ),

                      // SPECIAL REQUEST

                      if (booking.specialRequest.trim().isNotEmpty) ...[
                        const SizedBox(height: 24),
                        _buildDetailsSection(
                          title: 'SPECIAL REQUEST',
                          icon: Icons.edit_note_rounded,
                          children: [
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(15),
                              decoration: BoxDecoration(
                                color: AppTheme.white,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: AppTheme.lightGrey,
                                ),
                              ),
                              child: Text(
                                booking.specialRequest,
                                style: GoogleFonts.manrope(
                                  color: AppTheme.charcoal,
                                  fontSize: 11,
                                  height: 1.6,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      const SizedBox(height: 25),

                      // SUPPORT

                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          onPressed: () {
                            Navigator.pop(sheetContext);
                            Navigator.pushNamed(context, '/support');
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
                            'GET TRIP SUPPORT',
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ============================================================
  // DETAILS SECTION
  // ============================================================

  Widget _buildDetailsSection({
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: AppTheme.cream,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.gold,
                  size: 17,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.manrope(
                    color: AppTheme.navy,
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          const Divider(
            color: AppTheme.lightGrey,
            height: 1,
          ),
          const SizedBox(height: 10),
          ...children.map(
                (child) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: child,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PRICE
  // ============================================================

  String _formatPrice(double price) {
    if (price <= 0) {
      return '₹0';
    }

    final rounded = price.round();

    final formatted = rounded.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
    );

    return '₹$formatted';
  }
}

// ================================================================
// LOADING STATE
// ================================================================

class _LoadingState extends StatelessWidget {
  const _LoadingState();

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
            width: 62,
            height: 62,
            decoration: BoxDecoration(
              color: AppTheme.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: const Padding(
              padding: EdgeInsets.all(18),
              child: CircularProgressIndicator(
                strokeWidth: 2.5,
                color: AppTheme.gold,
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            'Loading your journeys...',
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

// ================================================================
// CENTERED STATE
// ================================================================

class _CenteredState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  final String? buttonText;
  final VoidCallback? onPressed;

  const _CenteredState({
    required this.icon,
    required this.title,
    required this.message,
    this.buttonText,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 78,
      ),
      child: Column(
        children: [
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: AppTheme.cream,
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              color: AppTheme.gold,
              size: 38,
            ),
          ),
          const SizedBox(height: 23),
          Text(
            title,
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 29,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 13,
                height: 1.7,
              ),
            ),
          ),
          if (buttonText != null && onPressed != null) ...[
            const SizedBox(height: 25),
            SizedBox(
              height: 48,
              child: ElevatedButton(
                onPressed: onPressed,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: AppTheme.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 28,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  buttonText!,
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

// ================================================================
// TRIP CARD
// ================================================================

class _TripCard extends StatefulWidget {
  final Booking booking;
  final VoidCallback onView;

  const _TripCard({
    required this.booking,
    required this.onView,
  });

  @override
  State<_TripCard> createState() => _TripCardState();
}

class _TripCardState extends State<_TripCard> {
  bool _isHovered = false;

  bool get _isUpcoming {
    final status = widget.booking.status.toLowerCase();

    return status.contains('upcoming') ||
        status.contains('confirmed') ||
        status.contains('pending');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onView,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          transform: Matrix4.identity()
            ..translate(
              0.0,
              _isHovered ? -4.0 : 0.0,
            ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  _isHovered ? 0.08 : 0.035,
                ),
                blurRadius: _isHovered ? 28 : 18,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: isDesktop
              ? Row(
            children: [
              _buildImage(width: 320),
              Expanded(
                child: _buildInfo(),
              ),
            ],
          )
              : Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImage(width: double.infinity),
              _buildInfo(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // IMAGE
  // ============================================================

  Widget _buildImage({required double width}) {
    final image = widget.booking.image.trim();

    return SizedBox(
      width: width,
      height: 245,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (image.isNotEmpty)
            Image.network(
              image,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return _fallbackImage();
              },
              loadingBuilder: (
                  context,
                  child,
                  loadingProgress,
                  ) {
                if (loadingProgress == null) {
                  return child;
                }

                return _fallbackImage(showLoader: true);
              },
            )
          else
            _fallbackImage(),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.05),
                  Colors.black.withOpacity(0.68),
                ],
              ),
            ),
          ),

          Positioned(
            top: 16,
            left: 16,
            child: _StatusPill(
              status: widget.booking.status.isEmpty
                  ? (_isUpcoming ? 'Upcoming' : 'Completed')
                  : widget.booking.status,
            ),
          ),

          Positioned(
            left: 18,
            right: 18,
            bottom: 17,
            child: Row(
              children: [
                const Icon(
                  Icons.location_on_outlined,
                  color: AppTheme.softGold,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    widget.booking.location.isEmpty
                        ? 'Travel Experience'
                        : widget.booking.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: AppTheme.white,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _fallbackImage({bool showLoader = false}) {
    return Container(
      color: AppTheme.navy,
      child: Center(
        child: showLoader
            ? const SizedBox(
          width: 25,
          height: 25,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppTheme.softGold,
          ),
        )
            : const Icon(
          Icons.landscape_rounded,
          color: AppTheme.softGold,
          size: 42,
        ),
      ),
    );
  }

  // ============================================================
  // INFO
  // ============================================================

  Widget _buildInfo() {
    final booking = widget.booking;

    final bookingId = booking.bookingReference.isNotEmpty
        ? booking.bookingReference
        : booking.id;

    return Padding(
      padding: const EdgeInsets.all(27),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Text(
                  booking.itemName.isEmpty
                      ? 'Your Trip'
                      : booking.itemName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.charcoal,
                    fontSize: 28,
                    fontWeight: FontWeight.w600,
                    height: 1.12,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: AppTheme.cream,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  color: AppTheme.gold,
                  size: 19,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppTheme.gold,
                size: 16,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  booking.location.isEmpty
                      ? 'Travel Experience'
                      : booking.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          Wrap(
            spacing: 18,
            runSpacing: 13,
            children: [
              _SmallInfo(
                icon: Icons.calendar_today_outlined,
                text: _formatCardDate(
                  booking.startDate,
                  booking.endDate,
                ),
              ),
              _SmallInfo(
                icon: Icons.schedule_outlined,
                text: _calculateCardDuration(
                  booking.startDate,
                  booking.endDate,
                ),
              ),
              _SmallInfo(
                icon: Icons.confirmation_number_outlined,
                text: bookingId,
              ),
            ],
          ),

          const SizedBox(height: 22),

          const Divider(
            color: AppTheme.lightGrey,
            height: 1,
          ),

          const SizedBox(height: 17),

          Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TRIP VALUE',
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 8,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    _formatCardPrice(booking.totalPrice),
                    style: GoogleFonts.manrope(
                      color: AppTheme.navy,
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              Text(
                'VIEW DETAILS',
                style: GoogleFonts.manrope(
                  color: AppTheme.navy,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.8,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String _formatCardDate(String start, String end) {
    final startDate = _parseLocalDate(start);
    final endDate = _parseLocalDate(end);

    if (startDate == null) {
      return start.isEmpty ? 'Travel date' : start;
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    final startText =
        '${startDate.day} ${months[startDate.month - 1]}';

    if (endDate == null) {
      return startText;
    }

    final endText =
        '${endDate.day} ${months[endDate.month - 1]}';

    return '$startText — $endText';
  }

  String _calculateCardDuration(String start, String end) {
    final startDate = _parseLocalDate(start);
    final endDate = _parseLocalDate(end);

    if (startDate == null || endDate == null) {
      return '—';
    }

    final days = endDate.difference(startDate).inDays;

    if (days <= 0) {
      return '1 Day';
    }

    return '$days Days';
  }

  DateTime? _parseLocalDate(String value) {
    if (value.trim().isEmpty) {
      return null;
    }

    final text = value.trim();
    final iso = DateTime.tryParse(text);

    if (iso != null) {
      return iso;
    }

    final parts = text.split(RegExp(r'[/\-.]'));

    if (parts.length == 3) {
      final first = int.tryParse(parts[0]);
      final second = int.tryParse(parts[1]);
      final third = int.tryParse(parts[2]);

      if (first != null && second != null && third != null) {
        if (first > 31) {
          return DateTime(first, second, third);
        }

        if (third > 31) {
          return DateTime(third, second, first);
        }
      }
    }

    return null;
  }

  String _formatCardPrice(double price) {
    final rounded = price.round();

    final formatted = rounded.toString().replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (match) => '${match[1]},',
    );

    return '₹$formatted';
  }
}

// ================================================================
// TRIP TAB
// ================================================================

class _TripTab extends StatelessWidget {
  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  const _TripTab({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        padding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 13,
        ),
        decoration: BoxDecoration(
          color: selected ? AppTheme.navy : AppTheme.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? AppTheme.navy : AppTheme.lightGrey,
          ),
          boxShadow: selected
              ? [
            BoxShadow(
              color: AppTheme.navy.withOpacity(0.10),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ]
              : null,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 17,
              color: selected ? AppTheme.white : AppTheme.grey,
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: GoogleFonts.manrope(
                color: selected
                    ? AppTheme.white
                    : AppTheme.charcoal,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ================================================================
// STATUS PILL
// ================================================================

class _StatusPill extends StatelessWidget {
  final String status;

  const _StatusPill({
    required this.status,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = status.trim().toLowerCase();

    final isUpcoming = normalized.contains('upcoming') ||
        normalized.contains('confirmed') ||
        normalized.contains('pending');

    final isCancelled = normalized.contains('cancel');

    Color backgroundColor;
    Color textColor;

    if (isUpcoming) {
      backgroundColor = AppTheme.successColor;
      textColor = AppTheme.white;
    } else if (isCancelled) {
      backgroundColor = AppTheme.errorColor.withOpacity(0.12);
      textColor = AppTheme.errorColor;
    } else {
      backgroundColor = AppTheme.white.withOpacity(0.92);
      textColor = AppTheme.grey;
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Text(
        status.isEmpty ? 'BOOKING' : status.toUpperCase(),
        style: GoogleFonts.manrope(
          color: textColor,
          fontSize: 8,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.8,
        ),
      ),
    );
  }
}

// ================================================================
// SMALL INFO
// ================================================================

class _SmallInfo extends StatelessWidget {
  final IconData icon;
  final String text;

  const _SmallInfo({
    required this.icon,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: AppTheme.gold,
          size: 15,
        ),
        const SizedBox(width: 5),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 10,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

// ================================================================
// DETAIL ROW
// ================================================================

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: AppTheme.cream,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: AppTheme.gold,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 11,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value.isEmpty ? '—' : value,
              textAlign: TextAlign.right,
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
