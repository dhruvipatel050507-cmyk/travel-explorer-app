import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/destination.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/wishlist_button.dart';
import 'destination_detail_screen.dart';

class DestinationsScreen extends StatefulWidget {
  const DestinationsScreen({super.key});

  @override
  State<DestinationsScreen> createState() =>
      _DestinationsScreenState();
}

class _DestinationsScreenState extends State<DestinationsScreen> {
  // ============================================================
  // HERO IMAGE
  // ============================================================

  final String _heroImageUrl =
      'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=2000&q=85';
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';

  List<Destination> _destinations = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDestinations();
  }

  // ============================================================
  // LOAD DESTINATIONS
  // ============================================================

  Future<void> _loadDestinations() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // API LOGIC UNCHANGED
      final destinations = await ApiService.getDestinations();

      if (!mounted) return;

      setState(() {
        _destinations = destinations;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  // ============================================================
  // SEARCH FILTER
  // ============================================================

  List<Destination> get _filteredDestinations {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) {
      return _destinations;
    }

    return _destinations.where((destination) {
      return destination.name.toLowerCase().contains(query) ||
          destination.country.toLowerCase().contains(query) ||
          destination.category.toLowerCase().contains(query);
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final isMobile = width < 700;
    final isTablet = width >= 700 && width < 1100;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          // =====================================================
          // HEADER
          // =====================================================

          const SliverToBoxAdapter(
            child: AppHeader(
              currentPage: 'Destinations',
              showActions: false,
            ),
          ),

          // =====================================================
          // HERO
          // =====================================================

          SliverToBoxAdapter(
            child: _buildHero(
              context,
              isMobile,
              isTablet,
            ),
          ),

          // =====================================================
          // SEARCH / INTRO
          // =====================================================

          SliverToBoxAdapter(
            child: _buildSearchSection(
              isMobile,
              isTablet,
            ),
          ),

          // =====================================================
          // DESTINATION CONTENT
          // =====================================================

          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              isMobile
                  ? 20
                  : isTablet
                  ? 38
                  : 60,
              30,
              isMobile
                  ? 20
                  : isTablet
                  ? 38
                  : 60,
              65,
            ),
            sliver: _buildDestinationContent(
              isMobile,
              isTablet,
            ),
          ),

          // =====================================================
          // CTA
          // =====================================================

          SliverToBoxAdapter(
            child: _buildBottomCta(
              context,
              isMobile,
              isTablet,
            ),
          ),

          // =====================================================
          // FOOTER
          // =====================================================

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
      bool isMobile,
      bool isTablet,
      ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 1360,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile
                ? 16
                : isTablet
                ? 28
                : 40,
            isMobile ? 16 : 22,
            isMobile
                ? 16
                : isTablet
                ? 28
                : 40,
            isMobile ? 18 : 28,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              isMobile ? 22 : 28,
            ),
            child: SizedBox(
              height: isMobile
                  ? 470
                  : isTablet
                  ? 480
                  : 500,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  // ==================================================
                  // HERO IMAGE
                  // ==================================================

                  Image.network(
                    _heroImageUrl,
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
                        color: AppTheme.navy,
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: AppTheme.softGold,
                            strokeWidth: 2,
                          ),
                        ),
                      );
                    },
                    errorBuilder: (
                        context,
                        error,
                        stackTrace,
                        ) {
                      return Container(
                        color: AppTheme.navy,
                        child: const Center(
                          child: Icon(
                            Icons.landscape_rounded,
                            color: AppTheme.softGold,
                            size: 55,
                          ),
                        ),
                      );
                    },
                  ),

                  // ==================================================
                  // LEFT DARK OVERLAY
                  // ==================================================

                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          AppTheme.navy.withOpacity(0.90),
                          AppTheme.navy.withOpacity(0.55),
                          Colors.transparent,
                        ],
                        stops: const [
                          0.0,
                          0.52,
                          1.0,
                        ],
                      ),
                    ),
                  ),

                  // ==================================================
                  // BOTTOM CINEMATIC OVERLAY
                  // ==================================================

                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.bottomCenter,
                        end: Alignment.topCenter,
                        colors: [
                          Colors.black.withOpacity(0.48),
                          Colors.transparent,
                        ],
                      ),
                    ),
                  ),

                  // ==================================================
                  // HERO CONTENT
                  // ==================================================

                  Padding(
                    padding: EdgeInsets.all(
                      isMobile
                          ? 28
                          : isTablet
                          ? 42
                          : 58,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isMobile
                              ? 350
                              : isTablet
                              ? 560
                              : 650,
                        ),
                        child: _heroContent(isMobile),
                      ),
                    ),
                  ),

                  // ==================================================
                  // DESTINATION COUNT
                  // ==================================================

                  if (!isMobile)
                    Positioned(
                      top: 28,
                      right: 28,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 11,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.28),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          children: [
                            Text(
                              _destinations.length
                                  .toString()
                                  .padLeft(2, '0'),
                              style:
                              GoogleFonts.playfairDisplay(
                                fontSize: 25,
                                fontWeight: FontWeight.w600,
                                color: AppTheme.white,
                              ),
                            ),
                            Text(
                              'DESTINATIONS',
                              style: GoogleFonts.manrope(
                                fontSize: 8,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 1.5,
                                color:
                                Colors.white.withOpacity(0.75),
                              ),
                            ),
                          ],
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
  }

  // ============================================================
  // HERO CONTENT
  // ============================================================

  Widget _heroContent(bool isMobile) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // ==========================================================
        // BRAND BADGE
        // ==========================================================

        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.12),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withOpacity(0.30),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.explore_rounded,
                size: 14,
                color: AppTheme.softGold,
              ),
              const SizedBox(width: 7),
              Text(
                'TRAVEL EXPLORER',
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.8,
                  color: AppTheme.white,
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 22),

        // ==========================================================
        // EYEBROW
        // ==========================================================

        Text(
          'EXPLORE • DREAM • DISCOVER',
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w800,
            letterSpacing: 2.1,
            color: AppTheme.softGold,
          ),
        ),

        const SizedBox(height: 12),

        // ==========================================================
        // TITLE
        // ==========================================================

        Text(
          'Places worth\ntravelling for.',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 42 : 58,
            height: 1.02,
            fontWeight: FontWeight.w600,
            color: AppTheme.white,
          ),
        ),

        const SizedBox(height: 16),

        // ==========================================================
        // DESCRIPTION
        // ==========================================================

        Text(
          'Discover inspiring destinations, unique cultures '
              'and unforgettable escapes around the world.',
          style: GoogleFonts.manrope(
            fontSize: isMobile ? 13 : 14,
            height: 1.7,
            color: Colors.white.withOpacity(0.82),
          ),
        ),

        const SizedBox(height: 25),

        // ==========================================================
        // BUTTON
        // ==========================================================

        ElevatedButton.icon(
          onPressed: () {
            _searchController.clear();

            setState(() {
              _searchQuery = '';
            });
          },
          icon: const Icon(
            Icons.search_rounded,
            size: 17,
          ),
          label: Text(
            'EXPLORE DESTINATIONS',
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.05,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppTheme.gold,
            foregroundColor: AppTheme.white,
            elevation: 0,
            padding: const EdgeInsets.symmetric(
              horizontal: 21,
              vertical: 15,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(11),
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SEARCH SECTION
  // ============================================================

  Widget _buildSearchSection(
      bool isMobile,
      bool isTablet,
      ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 1240,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile
                ? 20
                : isTablet
                ? 38
                : 60,
            isMobile ? 42 : 58,
            isMobile
                ? 20
                : isTablet
                ? 38
                : 60,
            0,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment:
                CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment:
                      CrossAxisAlignment.start,
                      children: [
                        Text(
                          'CURATED DESTINATIONS',
                          style: GoogleFonts.manrope(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 2.2,
                            color: AppTheme.gold,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Where will you go next?',
                          style:
                          GoogleFonts.playfairDisplay(
                            fontSize:
                            isMobile ? 30 : 39,
                            height: 1.1,
                            fontWeight:
                            FontWeight.w600,
                            color: AppTheme.charcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!isMobile)
                    Container(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 11,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.white,
                        borderRadius:
                        BorderRadius.circular(14),
                        border: Border.all(
                          color: AppTheme.lightGrey,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.end,
                        children: [
                          Text(
                            _filteredDestinations.length
                                .toString()
                                .padLeft(2, '0'),
                            style: GoogleFonts
                                .playfairDisplay(
                              fontSize: 25,
                              fontWeight:
                              FontWeight.w600,
                              color: AppTheme.navy,
                            ),
                          ),
                          Text(
                            'PLACES',
                            style:
                            GoogleFonts.manrope(
                              fontSize: 8,
                              fontWeight:
                              FontWeight.w800,
                              letterSpacing: 1.5,
                              color: AppTheme.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              Text(
                'Search destinations by name, country or travel style.',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: AppTheme.grey,
                ),
              ),

              const SizedBox(height: 23),

              Container(
                height: isMobile ? 58 : 62,
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius:
                  BorderRadius.circular(16),
                  border: Border.all(
                    color: AppTheme.lightGrey,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color:
                      Colors.black.withOpacity(0.035),
                      blurRadius: 22,
                      offset:
                      const Offset(0, 8),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  style: GoogleFonts.manrope(
                    fontSize: 13,
                    color: AppTheme.charcoal,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText:
                    'Search destinations, countries or categories...',
                    hintStyle:
                    GoogleFonts.manrope(
                      fontSize: 12,
                      color: AppTheme.grey,
                      fontWeight:
                      FontWeight.w400,
                    ),
                    prefixIcon: Container(
                      margin:
                      const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppTheme.tealSoft,
                        borderRadius:
                        BorderRadius.circular(11),
                      ),
                      child: const Icon(
                        Icons.search_rounded,
                        color: AppTheme.navy,
                        size: 20,
                      ),
                    ),
                    suffixIcon:
                    _searchQuery.isNotEmpty
                        ? IconButton(
                      onPressed: () {
                        _searchController
                            .clear();

                        setState(() {
                          _searchQuery =
                          '';
                        });
                      },
                      icon: const Icon(
                        Icons.close_rounded,
                        color:
                        AppTheme.grey,
                        size: 19,
                      ),
                    )
                        : null,
                    border: InputBorder.none,
                    contentPadding:
                    const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 19,
                    ),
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
  // DESTINATION CONTENT
  // ============================================================

  Widget _buildDestinationContent(
      bool isMobile,
      bool isTablet,
      ) {
    if (_isLoading) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: 100,
          ),
          child: Center(
            child: CircularProgressIndicator(
              color: AppTheme.gold,
              strokeWidth: 2.5,
            ),
          ),
        ),
      );
    }

    if (_errorMessage != null) {
      return SliverToBoxAdapter(
        child: _buildErrorState(),
      );
    }

    if (_filteredDestinations.isEmpty) {
      return SliverToBoxAdapter(
        child: _buildEmptyState(),
      );
    }

    return SliverGrid(
      delegate: SliverChildBuilderDelegate(
            (context, index) {
          final destination =
          _filteredDestinations[index];

          return _DestinationCard(
            destination: destination,
            onTap: () {
              _openDestination(destination);
            },
          );
        },
        childCount:
        _filteredDestinations.length,
      ),
      gridDelegate:
      SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isMobile
            ? 1
            : isTablet
            ? 2
            : 3,
        crossAxisSpacing:
        isMobile ? 0 : 22,
        mainAxisSpacing:
        isMobile ? 22 : 25,
        childAspectRatio: isMobile
            ? 0.68
            : isTablet
            ? 0.82
            : 0.80,
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(
          maxWidth: 480,
        ),
        padding: const EdgeInsets.all(30),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius:
          BorderRadius.circular(22),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
          boxShadow: AppTheme.cardShadow,
        ),
        child: Column(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration:
              const BoxDecoration(
                color: AppTheme.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                color: AppTheme.gold,
                size: 31,
              ),
            ),

            const SizedBox(height: 18),

            Text(
              'Unable to load destinations',
              textAlign: TextAlign.center,
              style:
              GoogleFonts.playfairDisplay(
                fontSize: 26,
                fontWeight:
                FontWeight.w600,
                color: AppTheme.charcoal,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              'Please check your internet connection '
                  'and try again.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 12.5,
                height: 1.6,
                color: AppTheme.grey,
              ),
            ),

            const SizedBox(height: 22),

            ElevatedButton.icon(
              onPressed: _loadDestinations,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 17,
              ),
              label: Text(
                'TRY AGAIN',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight:
                  FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                AppTheme.navy,
                foregroundColor:
                AppTheme.white,
                elevation: 0,
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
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
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: 75,
        ),
        child: Column(
          children: [
            Container(
              width: 74,
              height: 74,
              decoration:
              const BoxDecoration(
                color: AppTheme.cream,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.travel_explore_rounded,
                size: 32,
                color: AppTheme.gold,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              'No destination found',
              style:
              GoogleFonts.playfairDisplay(
                fontSize: 28,
                fontWeight:
                FontWeight.w600,
                color: AppTheme.charcoal,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              'Try another destination, country or category.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 13,
              ),
            ),

            const SizedBox(height: 20),

            OutlinedButton(
              onPressed: () {
                _searchController.clear();

                setState(() {
                  _searchQuery = '';
                });
              },
              style:
              OutlinedButton.styleFrom(
                foregroundColor:
                AppTheme.navy,
                side: const BorderSide(
                  color: AppTheme.lightGrey,
                ),
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(11),
                ),
              ),
              child: Text(
                'CLEAR SEARCH',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight:
                  FontWeight.w800,
                  letterSpacing: 1,
                ),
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

  Widget _buildBottomCta(
      BuildContext context,
      bool isMobile,
      bool isTablet,
      ) {
    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: 1240,
        ),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            isMobile
                ? 20
                : isTablet
                ? 38
                : 60,
            0,
            isMobile
                ? 20
                : isTablet
                ? 38
                : 60,
            65,
          ),
          child: Container(
            width: double.infinity,
            padding: EdgeInsets.all(
              isMobile ? 28 : 42,
            ),
            decoration: BoxDecoration(
              color: AppTheme.navy,
              borderRadius:
              BorderRadius.circular(24),
            ),
            child: isMobile
                ? Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                _ctaContent(isMobile),
                const SizedBox(height: 25),
                _exploreButton(context),
              ],
            )
                : Row(
              children: [
                Expanded(
                  child:
                  _ctaContent(
                    isMobile,
                  ),
                ),
                const SizedBox(width: 35),
                _exploreButton(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _ctaContent(bool isMobile) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          'MAKE YOUR NEXT\nJOURNEY UNFORGETTABLE.',
          style: GoogleFonts.playfairDisplay(
            fontSize: isMobile ? 27 : 35,
            height: 1.12,
            fontWeight: FontWeight.w600,
            color: AppTheme.white,
          ),
        ),

        const SizedBox(height: 13),

        Text(
          'Discover new places and start planning '
              'your next unforgettable escape.',
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            height: 1.6,
            color:
            AppTheme.white.withOpacity(0.68),
          ),
        ),
      ],
    );
  }

  Widget _exploreButton(
      BuildContext context,
      ) {
    return SizedBox(
      height: 50,
      child: ElevatedButton.icon(
        onPressed: () {
          Navigator.pushNamed(
            context,
            '/packages',
          );
        },
        icon: const Icon(
          Icons.arrow_forward_rounded,
          size: 17,
        ),
        label: Text(
          'EXPLORE EXPERIENCES',
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.1,
          ),
        ),
        style:
        ElevatedButton.styleFrom(
          backgroundColor: AppTheme.gold,
          foregroundColor: AppTheme.white,
          elevation: 0,
          padding:
          const EdgeInsets.symmetric(
            horizontal: 22,
          ),
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(11),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // OPEN DESTINATION
  // ============================================================

  void _openDestination(
      Destination destination,
      ) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) =>
            DestinationDetailScreen(
              destination: destination,
            ),
      ),
    );
  }
}

// ==================================================================
// DESTINATION CARD
// ==================================================================

class _DestinationCard extends StatefulWidget {
  final Destination destination;
  final VoidCallback onTap;

  const _DestinationCard({
    required this.destination,
    required this.onTap,
  });

  @override
  State<_DestinationCard> createState() =>
      _DestinationCardState();
}

class _DestinationCardState
    extends State<_DestinationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final destination = widget.destination;

    return MouseRegion(
      cursor: SystemMouseCursors.click,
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
          transform:
          Matrix4.translationValues(
            0,
            _isHovered ? -5 : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius:
            BorderRadius.circular(22),
            border: Border.all(
              color: _isHovered
                  ? AppTheme.softGold
                  : AppTheme.lightGrey,
            ),
            boxShadow: [
              BoxShadow(
                color:
                Colors.black.withOpacity(
                  _isHovered ? 0.09 : 0.035,
                ),
                blurRadius:
                _isHovered ? 28 : 18,
                offset: Offset(
                  0,
                  _isHovered ? 13 : 7,
                ),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius:
            BorderRadius.circular(22),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                // =================================================
                // IMAGE
                // =================================================

                Expanded(
                  flex: 7,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      _buildDestinationImage(
                        destination.image,
                      ),

                      // IMAGE GRADIENT
                      AnimatedContainer(
                        duration:
                        const Duration(
                          milliseconds: 220,
                        ),
                        decoration:
                        BoxDecoration(
                          gradient:
                          LinearGradient(
                            begin: Alignment
                                .topCenter,
                            end: Alignment
                                .bottomCenter,
                            colors: [
                              Colors.black
                                  .withOpacity(
                                _isHovered
                                    ? 0.10
                                    : 0.025,
                              ),
                              Colors.black
                                  .withOpacity(
                                0.70,
                              ),
                            ],
                          ),
                        ),
                      ),

                      // COUNTRY
                      Positioned(
                        top: 15,
                        left: 15,
                        child: Container(
                          padding:
                          const EdgeInsets
                              .symmetric(
                            horizontal: 10,
                            vertical: 7,
                          ),
                          decoration:
                          BoxDecoration(
                            color: AppTheme.white
                                .withOpacity(
                              0.94,
                            ),
                            borderRadius:
                            BorderRadius
                                .circular(
                              30,
                            ),
                          ),
                          child: Text(
                            destination.country
                                .isNotEmpty
                                ? destination
                                .country
                                .toUpperCase()
                                : 'DESTINATION',
                            style:
                            GoogleFonts
                                .manrope(
                              fontSize: 8,
                              fontWeight:
                              FontWeight.w800,
                              letterSpacing: 1,
                              color: AppTheme
                                  .charcoal,
                            ),
                          ),
                        ),
                      ),

                      // RATING
                      if (destination.rating > 0)
                        Positioned(
                          top: 15,
                          right: 15,
                          child: Container(
                            padding:
                            const EdgeInsets
                                .symmetric(
                              horizontal: 9,
                              vertical: 7,
                            ),
                            decoration:
                            BoxDecoration(
                              color: AppTheme.navy
                                  .withOpacity(
                                0.88,
                              ),
                              borderRadius:
                              BorderRadius
                                  .circular(
                                30,
                              ),
                            ),
                            child: Row(
                              mainAxisSize:
                              MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star_rounded,
                                  color:
                                  AppTheme
                                      .softGold,
                                  size: 13,
                                ),
                                const SizedBox(
                                  width: 4,
                                ),
                                Text(
                                  destination
                                      .rating
                                      .toStringAsFixed(
                                    1,
                                  ),
                                  style:
                                  GoogleFonts
                                      .manrope(
                                    color:
                                    AppTheme
                                        .white,
                                    fontSize: 9,
                                    fontWeight:
                                    FontWeight
                                        .w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),

                      // WISHLIST
                      Positioned(
                        top: 60,
                        right: 15,
                        child: WishlistButton(
                          itemId: destination.id,
                          itemType: 'DESTINATION',
                          size: 19,
                        ),
                      ),

                      // BOTTOM CONTENT
                      Positioned(
                        left: 18,
                        right: 18,
                        bottom: 16,
                        child: Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment
                                    .start,
                                children: [
                                  if (destination
                                      .category
                                      .trim()
                                      .isNotEmpty)
                                    Padding(
                                      padding:
                                      const EdgeInsets
                                          .only(
                                        bottom: 5,
                                      ),
                                      child: Text(
                                        destination
                                            .category
                                            .toUpperCase(),
                                        style:
                                        GoogleFonts
                                            .manrope(
                                          fontSize: 8,
                                          fontWeight:
                                          FontWeight
                                              .w800,
                                          letterSpacing:
                                          1.3,
                                          color:
                                          AppTheme
                                              .softGold,
                                        ),
                                      ),
                                    ),
                                  Text(
                                    destination.name
                                        .isNotEmpty
                                        ? destination
                                        .name
                                        : 'Destination',
                                    maxLines: 2,
                                    overflow:
                                    TextOverflow
                                        .ellipsis,
                                    style: GoogleFonts
                                        .playfairDisplay(
                                      fontSize: 24,
                                      height: 1.04,
                                      fontWeight:
                                      FontWeight.w600,
                                      color:
                                      AppTheme
                                          .white,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(
                              width: 10,
                            ),

                            AnimatedContainer(
                              duration:
                              const Duration(
                                milliseconds: 220,
                              ),
                              width: 42,
                              height: 42,
                              decoration:
                              BoxDecoration(
                                color: _isHovered
                                    ? AppTheme
                                    .softGold
                                    : AppTheme.gold,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons
                                    .arrow_forward_rounded,
                                size: 18,
                                color:
                                AppTheme.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // =================================================
                // DESCRIPTION
                // =================================================

                Expanded(
                  flex: 3,
                  child: Padding(
                    padding:
                    const EdgeInsets.fromLTRB(
                      19,
                      15,
                      19,
                      16,
                    ),
                    child: Text(
                      destination.description
                          .trim()
                          .isNotEmpty
                          ? destination.description
                          : 'Discover beautiful places, '
                          'local culture and unforgettable '
                          'travel experiences.',
                      maxLines: 3,
                      overflow:
                      TextOverflow.ellipsis,
                      style:
                      GoogleFonts.manrope(
                        fontSize: 11.5,
                        height: 1.55,
                        color: AppTheme.grey,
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
  // DESTINATION IMAGE
  // ============================================================

  Widget _buildDestinationImage(
      String imageUrl,
      ) {
    final image = imageUrl.trim();

    if (image.isEmpty) {
      return Container(
        color: AppTheme.cream,
        child: const Center(
          child: Icon(
            Icons.image_not_supported_outlined,
            color: AppTheme.grey,
            size: 38,
          ),
        ),
      );
    }

    return Image.network(
      image,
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
              color: AppTheme.gold,
              strokeWidth: 2,
            ),
          ),
        );
      },
      errorBuilder: (
          context,
          error,
          stackTrace,
          ) {
        return Container(
          color: AppTheme.cream,
          child: const Center(
            child: Icon(
              Icons.broken_image_outlined,
              color: AppTheme.grey,
              size: 38,
            ),
          ),
        );
      },
    );
  }
}