import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/hotel.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/wishlist_button.dart';
import 'hotel_detail_screen.dart';

class HotelsScreen extends StatefulWidget {
  const HotelsScreen({super.key});

  @override
  State<HotelsScreen> createState() => _HotelsScreenState();
}

class _HotelsScreenState extends State<HotelsScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  List<Hotel> _hotels = [];

  String _searchQuery = '';
  String _selectedFilter = 'All';

  bool _isLoading = true;
  String? _errorMessage;

  final List<String> _filters = const [
    'All',
    'Luxury',
    'Beach',
    'City',
    'Resort',
  ];

  // ============================================================
  // HERO IMAGE
  // ============================================================

  final String _heroImageUrl =
      'https://images.unsplash.com/photo-1564501049412-61c2a3083791?auto=format&fit=crop&w=2000&q=85';
  final GlobalKey _searchSectionKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadHotels();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD HOTELS
  // ============================================================

  Future<void> _loadHotels() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final hotels = await ApiService.getHotels();

      if (!mounted) return;

      setState(() {
        _hotels = hotels;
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
  // FILTER
  // ============================================================

  List<Hotel> get _filteredHotels {
    final query = _searchQuery.toLowerCase().trim();

    return _hotels.where((hotel) {
      final matchesSearch =
          query.isEmpty ||
              hotel.name.toLowerCase().contains(query) ||
              hotel.location.toLowerCase().contains(query) ||
              hotel.description.toLowerCase().contains(query) ||
              hotel.amenities.any(
                    (amenity) =>
                    amenity.toLowerCase().contains(query),
              );

      if (!matchesSearch) {
        return false;
      }

      if (_selectedFilter == 'All') {
        return true;
      }

      final filter = _selectedFilter.toLowerCase();

      final hotelText = [
        hotel.name,
        hotel.location,
        hotel.description,
        hotel.hotelType,
        hotel.roomType,
        ...hotel.amenities,
      ].join(' ').toLowerCase();

      return hotelText.contains(filter);
    }).toList();
  }

  // ============================================================
  // OPEN DETAIL
  // ============================================================

  void _openHotel(Hotel hotel) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => HotelDetailScreen(
          hotel: hotel,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final isDesktop = width >= 1050;
    final isTablet = width >= 650 && width < 1050;

    final horizontalPadding = isDesktop
        ? 70.0
        : isTablet
        ? 40.0
        : 22.0;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // ======================================================
          // HEADER
          // ======================================================

          const SliverToBoxAdapter(
            child: AppHeader(
              currentPage: 'Hotels',
              showActions: false,
            ),
          ),

          // ======================================================
          // HERO
          // ======================================================

          SliverToBoxAdapter(
            child: _buildHero(
              context,
              isDesktop,
              isTablet,
            ),
          ),

          // ======================================================
          // SEARCH
          // ======================================================

          SliverToBoxAdapter(
            child: KeyedSubtree(
              key: _searchSectionKey,
              child: _buildSearchArea(
                isDesktop,
                isTablet,
                horizontalPadding,
              ),
            ),
          ),

          // ======================================================
          // CONTENT
          // ======================================================

          if (_isLoading)
            SliverToBoxAdapter(
              child: _buildLoadingState(),
            )
          else if (_errorMessage != null)
            SliverToBoxAdapter(
              child: _buildErrorState(),
            )
          else ...[
              SliverToBoxAdapter(
                child: _buildSectionHeader(
                  isDesktop,
                  isTablet,
                  horizontalPadding,
                ),
              ),

              if (_filteredHotels.isEmpty)
                SliverToBoxAdapter(
                  child: _buildEmptyState(),
                )
              else
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(
                    horizontalPadding,
                    0,
                    horizontalPadding,
                    20,
                  ),
                  sliver: SliverGrid(
                    delegate: SliverChildBuilderDelegate(
                          (context, index) {
                        final hotel = _filteredHotels[index];

                        return _HotelCard(
                          hotel: hotel,
                          onTap: () {
                            _openHotel(hotel);
                          },
                        );
                      },
                      childCount: _filteredHotels.length,
                    ),
                    gridDelegate:
                    SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: isDesktop
                          ? 3
                          : isTablet
                          ? 2
                          : 1,
                      crossAxisSpacing:
                      isTablet || isDesktop ? 24 : 0,
                      mainAxisSpacing: 28,
                      childAspectRatio: isDesktop
                          ? 0.86
                          : isTablet
                          ? 0.82
                          : 0.78,
                    ),
                  ),
                ),

              SliverToBoxAdapter(
                child: _buildBottomSection(
                  isDesktop,
                  horizontalPadding,
                ),
              ),
            ],

          // ======================================================
          // FOOTER
          // ======================================================

          const SliverToBoxAdapter(
            child: AppFooter(),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HERO
  // ============================================================

  Widget _buildHero(
      BuildContext context,
      bool isDesktop,
      bool isTablet,
      ) {
    final screenWidth = MediaQuery.sizeOf(context).width;

    final height = isDesktop
        ? 500.0
        : isTablet
        ? 470.0
        : screenWidth < 380
        ? 560.0
        : 530.0;

    return Container(
      height: height,
      margin: EdgeInsets.fromLTRB(
        isDesktop ? 28 : 14,
        14,
        isDesktop ? 28 : 14,
        0,
      ),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // ======================================================
          // HERO IMAGE
          // ======================================================

          Image.network(
            _heroImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (
                context,
                error,
                stackTrace,
                ) {
              return Container(
                color: AppTheme.navy,
                child: const Center(
                  child: Icon(
                    Icons.hotel_rounded,
                    color: AppTheme.softGold,
                    size: 60,
                  ),
                ),
              );
            },
          ),

          // ======================================================
          // DARK CINEMATIC OVERLAY
          // ======================================================

          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xCC07191D),
                  Color(0x8F07191D),
                  Color(0x2407191D),
                ],
                stops: [
                  0.0,
                  0.55,
                  1.0,
                ],
              ),
            ),
          ),

          // ======================================================
          // BOTTOM SOFT GRADIENT
          // ======================================================

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    Colors.black.withOpacity(0.38),
                    Colors.transparent,
                  ],
                ),
              ),
            ),
          ),

          // ======================================================
          // CONTENT
          // ======================================================

          Positioned.fill(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop
                    ? 60
                    : isTablet
                    ? 42
                    : 25,
                vertical: 35,
              ),
              child: _heroContent(
                context,
                isDesktop,
                isTablet,
              ),
            ),
          ),

          // ======================================================
          // HOTEL COUNT
          // ======================================================

          if (isDesktop)
            Positioned(
              right: 35,
              top: 30,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(
                    color: Colors.white.withOpacity(0.25),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.hotel_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${_hotels.length} stays',
                      style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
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
  // HERO CONTENT
  // ============================================================

  Widget _heroContent(
      BuildContext context,
      bool isDesktop,
      bool isTablet,
      ) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isDesktop
              ? 680
              : isTablet
              ? 610
              : 470,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // EYEBROW
            Row(
              children: [
                Container(
                  width: 34,
                  height: 2,
                  color: AppTheme.softGold,
                ),
                const SizedBox(width: 10),
                Text(
                  'TRAVEL EXPLORER',
                  style: GoogleFonts.manrope(
                    color: AppTheme.softGold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.4,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 17),

            // TITLE
            Text(
              'Stay somewhere\nworth remembering.',
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: isDesktop
                    ? 58
                    : isTablet
                    ? 49
                    : 40,
                fontWeight: FontWeight.w600,
                height: 1.04,
              ),
            ),

            const SizedBox(height: 17),

            // DESCRIPTION
            Text(
              'Discover beautiful hotels, elegant resorts and unforgettable stays for your next escape.',
              style: GoogleFonts.manrope(
                color: Colors.white.withOpacity(0.84),
                fontSize: isDesktop ? 14 : 13,
                height: 1.7,
                fontWeight: FontWeight.w400,
              ),
            ),

            const SizedBox(height: 25),

            // BUTTON
            ElevatedButton.icon(
              onPressed: () {
                FocusScope.of(context).unfocus();

                final target =
                    _searchSectionKey.currentContext;

                if (target != null) {
                  Scrollable.ensureVisible(
                    target,
                    duration:
                    const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
              icon: const Icon(
                Icons.search_rounded,
                size: 17,
              ),
              label: Text(
                'FIND YOUR STAY',
                style: GoogleFonts.manrope(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppTheme.navy,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 21,
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(12),
                ),
              ),
            ),

            const SizedBox(height: 20),

            // SMALL FEATURES
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _heroFeature(
                  Icons.verified_outlined,
                  'Curated stays',
                ),
                _heroFeature(
                  Icons.location_on_outlined,
                  'Great locations',
                ),
                _heroFeature(
                  Icons.star_outline_rounded,
                  'Top rated',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroFeature(
      IconData icon,
      String text,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.white.withOpacity(0.20),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: AppTheme.softGold,
            size: 14,
          ),
          const SizedBox(width: 5),
          Text(
            text,
            style: GoogleFonts.manrope(
              color: Colors.white.withOpacity(0.90),
              fontSize: 9.5,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SEARCH AREA
  // ============================================================

  Widget _buildSearchArea(
      bool isDesktop,
      bool isTablet,
      double horizontalPadding,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        30,
        horizontalPadding,
        0,
      ),
      child: Container(
        padding: EdgeInsets.all(
          isDesktop ? 20 : 16,
        ),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withOpacity(0.035),
              blurRadius: 25,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Text(
              'FIND YOUR STAY',
              style: GoogleFonts.manrope(
                color: AppTheme.gold,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.8,
              ),
            ),
            const SizedBox(height: 10),
            Container(
              height: 56,
              decoration: BoxDecoration(
                color: AppTheme.surfaceSoft,
                borderRadius:
                BorderRadius.circular(14),
                border: Border.all(
                  color: AppTheme.lightGrey,
                ),
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() {
                    _searchQuery = value;
                  });
                },
                style: GoogleFonts.manrope(
                  color: AppTheme.charcoal,
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                decoration: InputDecoration(
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.gold,
                    size: 22,
                  ),
                  hintText:
                  'Search hotels, cities or destinations...',
                  hintStyle: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 13,
                  ),
                  border: InputBorder.none,
                  contentPadding:
                  const EdgeInsets.symmetric(
                    vertical: 17,
                  ),
                  suffixIcon:
                  _searchQuery.isNotEmpty
                      ? IconButton(
                    onPressed: () {
                      _searchController.clear();

                      setState(() {
                        _searchQuery = '';
                      });
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: AppTheme.grey,
                      size: 19,
                    ),
                  )
                      : null,
                ),
              ),
            ),
            const SizedBox(height: 15),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: _filters.map((filter) {
                  final selected =
                      _selectedFilter == filter;

                  return Padding(
                    padding:
                    const EdgeInsets.only(right: 9),
                    child: InkWell(
                      borderRadius:
                      BorderRadius.circular(30),
                      onTap: () {
                        setState(() {
                          _selectedFilter = filter;
                        });
                      },
                      child: AnimatedContainer(
                        duration:
                        const Duration(milliseconds: 200),
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 17,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppTheme.navy
                              : AppTheme.white,
                          borderRadius:
                          BorderRadius.circular(30),
                          border: Border.all(
                            color: selected
                                ? AppTheme.navy
                                : AppTheme.lightGrey,
                          ),
                        ),
                        child: Row(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [
                            if (selected)
                              const Padding(
                                padding:
                                EdgeInsets.only(right: 6),
                                child: Icon(
                                  Icons.check_rounded,
                                  color: Colors.white,
                                  size: 14,
                                ),
                              ),
                            Text(
                              filter,
                              style:
                              GoogleFonts.manrope(
                                color: selected
                                    ? Colors.white
                                    : AppTheme.charcoal,
                                fontSize: 11.5,
                                fontWeight:
                                FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // SECTION HEADER
  // ============================================================

  Widget _buildSectionHeader(
      bool isDesktop,
      bool isTablet,
      double horizontalPadding,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        48,
        horizontalPadding,
        22,
      ),
      child: Row(
        crossAxisAlignment:
        CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  'CURATED STAYS',
                  style: GoogleFonts.manrope(
                    color: AppTheme.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  'Places worth staying for.',
                  style:
                  GoogleFonts.playfairDisplay(
                    color: AppTheme.charcoal,
                    fontSize: isDesktop
                        ? 39
                        : isTablet
                        ? 34
                        : 29,
                    fontWeight: FontWeight.w600,
                    height: 1.12,
                  ),
                ),
              ],
            ),
          ),
          if (isDesktop)
            Container(
              padding:
              const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: AppTheme.tealSoft,
                borderRadius:
                BorderRadius.circular(30),
              ),
              child: Text(
                '${_filteredHotels.length} stays',
                style: GoogleFonts.manrope(
                  color: AppTheme.navy,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // LOADING
  // ============================================================

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 100,
      ),
      child: Column(
        children: [
          const SizedBox(
            width: 42,
            height: 42,
            child: CircularProgressIndicator(
              strokeWidth: 3,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(height: 22),
          Text(
            'Finding beautiful stays...',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Loading hotels from Travel Explorer.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // ERROR
  // ============================================================

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 22,
        vertical: 75,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 55,
        ),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: AppTheme.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: AppTheme.gold,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'Unable to load hotels',
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.charcoal,
                fontSize: 29,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              _errorMessage ??
                  'Something went wrong while loading hotel data.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _loadHotels,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
              ),
              label: Text(
                'TRY AGAIN',
                style: GoogleFonts.manrope(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navy,
                foregroundColor: Colors.white,
                elevation: 0,
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 15,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(11),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY
  // ============================================================

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 80,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 55,
        ),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: const BoxDecoration(
                color: AppTheme.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.hotel_outlined,
                color: AppTheme.gold,
                size: 34,
              ),
            ),
            const SizedBox(height: 18),
            Text(
              'No stays found',
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.charcoal,
                fontSize: 29,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Try another hotel, city or filter.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // BOTTOM CTA
  // ============================================================

  Widget _buildBottomSection(
      bool isDesktop,
      double horizontalPadding,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        horizontalPadding,
        70,
        horizontalPadding,
        55,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 70 : 25,
          vertical: 48,
        ),
        decoration: BoxDecoration(
          color: AppTheme.navy,
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          children: [
            Text(
              'TRAVEL WELL',
              style: GoogleFonts.manrope(
                color: AppTheme.softGold,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              'A beautiful stay makes\nan unforgettable journey.',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: isDesktop ? 38 : 29,
                fontWeight: FontWeight.w600,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 17),
            ConstrainedBox(
              constraints:
              const BoxConstraints(
                maxWidth: 600,
              ),
              child: Text(
                'Discover comfortable stays and make your next destination feel like home.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color:
                  Colors.white.withOpacity(0.72),
                  fontSize: 13.5,
                  height: 1.7,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =================================================================
// HOTEL CARD
// =================================================================

class _HotelCard extends StatefulWidget {
  final Hotel hotel;
  final VoidCallback onTap;

  const _HotelCard({
    required this.hotel,
    required this.onTap,
  });

  @override
  State<_HotelCard> createState() =>
      _HotelCardState();
}

class _HotelCardState extends State<_HotelCard> {
  bool _isHovered = false;

  String _priceText() {
    final currency = widget.hotel.currency.trim();

    final currencyText =
    currency.isEmpty ? '₹' : currency;

    return '$currencyText${widget.hotel.pricePerNight.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final imageUrl =
    widget.hotel.image.trim();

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
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration:
          const Duration(milliseconds: 220),
          transform: Matrix4.identity()
            ..translate(
              0.0,
              _isHovered ? -5.0 : 0.0,
            ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius:
            BorderRadius.circular(22),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
            boxShadow: [
              BoxShadow(
                color: AppTheme.navy.withOpacity(
                  _isHovered ? 0.10 : 0.045,
                ),
                blurRadius:
                _isHovered ? 30 : 18,
                offset: const Offset(0, 11),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              // ==================================================
              // IMAGE
              // ==================================================

              Expanded(
                flex: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildHotelImage(imageUrl),

                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Color(0x99000000),
                          ],
                        ),
                      ),
                    ),

                    // RATING
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding:
                        const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white
                              .withOpacity(0.94),
                          borderRadius:
                          BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize:
                          MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppTheme.gold,
                              size: 15,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              widget.hotel.rating
                                  .toStringAsFixed(1),
                              style:
                              GoogleFonts.manrope(
                                color:
                                AppTheme.charcoal,
                                fontSize: 11,
                                fontWeight:
                                FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    // HOTEL TYPE
                    if (widget.hotel.hotelType
                        .trim()
                        .isNotEmpty)
                      Positioned(
                        left: 14,
                        bottom: 14,
                        child: Container(
                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.navy
                                .withOpacity(0.88),
                            borderRadius:
                            BorderRadius.circular(20),
                          ),
                          child: Text(
                            widget.hotel.hotelType,
                            maxLines: 1,
                            overflow:
                            TextOverflow.ellipsis,
                            style:
                            GoogleFonts.manrope(
                              color: Colors.white,
                              fontSize: 9.5,
                              fontWeight:
                              FontWeight.w800,
                              letterSpacing: 0.6,
                            ),
                          ),
                        ),
                      ),

                    // WISHLIST
                    Positioned(
                      top: 14,
                      right: 14,
                      child: WishlistButton(
                        itemId: widget.hotel.id,
                        itemType: 'hotel',
                        size: 38,
                      ),
                    ),
                  ],
                ),
              ),

              // ==================================================
              // INFORMATION
              // ==================================================

              Expanded(
                flex: 4,
                child: Padding(
                  padding:
                  const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.hotel.name,
                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,
                        style:
                        GoogleFonts.playfairDisplay(
                          color:
                          AppTheme.charcoal,
                          fontSize: 21,
                          fontWeight:
                          FontWeight.w600,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          const Icon(
                            Icons
                                .location_on_outlined,
                            color: AppTheme.gold,
                            size: 16,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              widget.hotel.location,
                              maxLines: 1,
                              overflow:
                              TextOverflow.ellipsis,
                              style:
                              GoogleFonts.manrope(
                                color:
                                AppTheme.grey,
                                fontSize: 11.5,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 7),

                      if (widget.hotel.roomType
                          .trim()
                          .isNotEmpty)
                        Row(
                          children: [
                            const Icon(
                              Icons.bed_outlined,
                              color: AppTheme.gold,
                              size: 15,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                widget.hotel.roomType,
                                maxLines: 1,
                                overflow:
                                TextOverflow.ellipsis,
                                style:
                                GoogleFonts.manrope(
                                  color:
                                  AppTheme.grey,
                                  fontSize: 11,
                                  fontWeight:
                                  FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ),

                      const Spacer(),

                      Row(
                        children: [
                          Text(
                            _priceText(),
                            style:
                            GoogleFonts.manrope(
                              color: AppTheme.navy,
                              fontSize: 17,
                              fontWeight:
                              FontWeight.w800,
                            ),
                          ),
                          Text(
                            ' / night',
                            style:
                            GoogleFonts.manrope(
                              color: AppTheme.grey,
                              fontSize: 10.5,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            width: 34,
                            height: 34,
                            decoration:
                            BoxDecoration(
                              color: AppTheme.cream,
                              borderRadius:
                              BorderRadius.circular(
                                10,
                              ),
                            ),
                            child: const Icon(
                              Icons
                                  .arrow_forward_rounded,
                              color: AppTheme.gold,
                              size: 18,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // IMAGE
  // ============================================================

  Widget _buildHotelImage(
      String imageUrl,
      ) {
    if (imageUrl.isEmpty) {
      return _imageFallback();
    }

    final isNetworkImage =
        imageUrl.startsWith('http://') ||
            imageUrl.startsWith('https://');

    if (!isNetworkImage) {
      return Image.asset(
        imageUrl,
        fit: BoxFit.cover,
        errorBuilder:
            (context, error, stackTrace) {
          return _imageFallback();
        },
      );
    }

    return Image.network(
      imageUrl,
      fit: BoxFit.cover,
      loadingBuilder: (
          context,
          child,
          loadingProgress,
          ) {
        if (loadingProgress == null) {
          return child;
        }

        return Container(
          color: AppTheme.cream,
          child: const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2.5,
              color: AppTheme.gold,
            ),
          ),
        );
      },
      errorBuilder:
          (context, error, stackTrace) {
        return _imageFallback();
      },
    );
  }

  // ============================================================
  // FALLBACK
  // ============================================================

  Widget _imageFallback() {
    return Container(
      color: AppTheme.navy,
      child: const Center(
        child: Icon(
          Icons.hotel_rounded,
          color: AppTheme.softGold,
          size: 48,
        ),
      ),
    );
  }
}