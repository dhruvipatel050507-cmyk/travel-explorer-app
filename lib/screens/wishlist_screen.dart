// lib/screens/wishlist_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/destination.dart';
import '../models/hotel.dart';
import '../models/tour_package.dart';
import '../models/wishlist.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_session.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  // ===========================================================================
  // API / DATA
  // ===========================================================================

  List<Wishlist> _wishlist = [];

  List<Destination> _destinations = [];
  List<Hotel> _hotels = [];
  List<TourPackage> _packages = [];

  String _selectedCategory = 'All';

  bool _isLoading = true;
  String? _errorMessage;

  static const String _heroImageUrl =
      'https://images.unsplash.com/photo-1500530855697-b586d89ba3ee'
      '?auto=format&fit=crop&w=2200&q=85';

  final GlobalKey _savedItemsKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadWishlist();
  }

  // ===========================================================================
  // API LOGIC - KEPT
  // ===========================================================================

  Future<void> _loadWishlist() async {
    if (!AppSession.isLoggedIn || AppSession.userId.isEmpty) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Please sign in to view your wishlist.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait([
        ApiService.getWishlist(AppSession.userId),
        ApiService.getDestinations(),
        ApiService.getHotels(),
        ApiService.getTourPackages(),
      ]);

      final wishlistData = results[0] as List<Wishlist>;
      final destinationData = results[1] as List<Destination>;
      final hotelData = results[2] as List<Hotel>;
      final packageData = results[3] as List<TourPackage>;

      if (!mounted) return;

      setState(() {
        _wishlist = wishlistData;
        _destinations = destinationData;
        _hotels = hotelData;
        _packages = packageData;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = _cleanErrorMessage(e);
      });
    }
  }

  String _cleanErrorMessage(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }

    return message;
  }

  String _normalizeType(String type) {
    return type
        .trim()
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll('-', '')
        .replaceAll(' ', '');
  }

  bool _isDestination(Wishlist item) {
    final type = _normalizeType(item.itemType);

    return type == 'destination' || type == 'destinations';
  }

  bool _isHotel(Wishlist item) {
    final type = _normalizeType(item.itemType);

    return type == 'hotel' || type == 'hotels';
  }

  bool _isPackage(Wishlist item) {
    final type = _normalizeType(item.itemType);

    return type == 'package' ||
        type == 'packages' ||
        type == 'tourpackage' ||
        type == 'tourpackages';
  }

  Destination? _findDestination(Wishlist wishlist) {
    try {
      return _destinations.firstWhere(
            (destination) =>
        destination.id.toString() == wishlist.itemId.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  Hotel? _findHotel(Wishlist wishlist) {
    try {
      return _hotels.firstWhere(
            (hotel) => hotel.id.toString() == wishlist.itemId.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  TourPackage? _findPackage(Wishlist wishlist) {
    try {
      return _packages.firstWhere(
            (package) => package.id.toString() == wishlist.itemId.toString(),
      );
    } catch (_) {
      return null;
    }
  }

  List<Wishlist> get _filteredWishlist {
    if (_selectedCategory == 'All') {
      return _wishlist;
    }

    if (_selectedCategory == 'Destinations') {
      return _wishlist.where(_isDestination).toList();
    }

    if (_selectedCategory == 'Hotels') {
      return _wishlist.where(_isHotel).toList();
    }

    if (_selectedCategory == 'Packages') {
      return _wishlist.where(_isPackage).toList();
    }

    return _wishlist;
  }

  List<Wishlist> get _savedDestinations {
    return _filteredWishlist
        .where(_isDestination)
        .where((item) => _findDestination(item) != null)
        .toList();
  }

  List<Wishlist> get _savedHotels {
    return _filteredWishlist
        .where(_isHotel)
        .where((item) => _findHotel(item) != null)
        .toList();
  }

  List<Wishlist> get _savedPackages {
    return _filteredWishlist
        .where(_isPackage)
        .where((item) => _findPackage(item) != null)
        .toList();
  }

  Future<void> _removeWishlist(Wishlist wishlist) async {
    if (wishlist.id.isEmpty) {
      return;
    }

    try {
      await ApiService.deleteRecord(
        'Wishlist',
        wishlist.id,
      );

      if (!mounted) return;

      setState(() {
        _wishlist.removeWhere(
              (item) => item.id == wishlist.id,
        );
      });

      _showMessage('Removed from wishlist.');
    } catch (e) {
      if (!mounted) return;

      _showMessage(
        _cleanErrorMessage(e),
        isError: true,
      );
    }
  }

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          backgroundColor:
          isError ? AppTheme.errorColor : AppTheme.navy,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // ===========================================================================
  // NAVIGATION
  // ===========================================================================

  void _openDestination(Destination destination) {
    Navigator.pushNamed(
      context,
      '/destination-detail',
      arguments: destination,
    );
  }

  void _openHotel(Hotel hotel) {
    Navigator.pushNamed(
      context,
      '/hotel-detail',
      arguments: hotel,
    );
  }

  void _openPackage(TourPackage package) {
    Navigator.pushNamed(
      context,
      '/package-detail',
      arguments: package,
    );
  }

  void _scrollToSavedItems() {
    final target = _savedItemsKey.currentContext;

    if (target != null) {
      Scrollable.ensureVisible(
        target,
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeInOutCubic,
        alignment: 0.08,
      );
    }
  }

  // ===========================================================================
  // BUILD
  // ===========================================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final isDesktop = width >= 1100;
    final isTablet = width >= 700 && width < 1100;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: AppHeader(
              currentPage: 'Wishlist',
            ),
          ),

          SliverToBoxAdapter(
            child: _buildHero(
              isDesktop,
              isTablet,
            ),
          ),

          SliverToBoxAdapter(
            child: KeyedSubtree(
              key: _savedItemsKey,
              child: _buildCategoryFilter(isDesktop),
            ),
          ),

          if (_isLoading)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildLoadingState(),
            )
          else if (_errorMessage != null)
            SliverFillRemaining(
              hasScrollBody: false,
              child: _buildErrorState(),
            )
          else if (_wishlist.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: _buildEmptyState(),
              )
            else
              ..._buildWishlistContent(
                isDesktop,
                isTablet,
              ),

          const SliverToBoxAdapter(
            child: AppFooter(),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // HERO
  // ===========================================================================

  Widget _buildHero(
      bool isDesktop,
      bool isTablet,
      ) {
    final heroHeight = isDesktop
        ? 500.0
        : isTablet
        ? 455.0
        : 540.0;

    return SizedBox(
      height: heroHeight,
      width: double.infinity,
      child: Stack(
        fit: StackFit.expand,
        children: [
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
              );
            },
          ),

          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xDD071E24),
                  Color(0xA8071E24),
                  Color(0x42071E24),
                  Color(0x18071E24),
                ],
                stops: [
                  0.0,
                  0.42,
                  0.72,
                  1.0,
                ],
              ),
            ),
          ),

          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x25000000),
                  Color(0x05000000),
                  Color(0x80000000),
                ],
                stops: [
                  0.0,
                  0.45,
                  1.0,
                ],
              ),
            ),
          ),

          Positioned(
            left: isDesktop ? 70 : 26,
            right: isDesktop ? 70 : 26,
            bottom: isDesktop ? 65 : 42,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 760,
              ),
              child: _heroText(
                isDesktop,
              ),
            ),
          ),

          if (isDesktop)
            Positioned(
              right: 70,
              bottom: 64,
              child: _heroCollectionCard(),
            ),
        ],
      ),
    );
  }

  Widget _heroText(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 13,
            vertical: 7,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.13),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(
              color: Colors.white.withOpacity(0.20),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.favorite_rounded,
                color: AppTheme.softGold,
                size: 14,
              ),
              const SizedBox(width: 7),
              Text(
                'YOUR SAVED TRAVELS',
                style: GoogleFonts.manrope(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        Text(
          'Places worth\nremembering.',
          style: GoogleFonts.playfairDisplay(
            color: Colors.white,
            fontSize: isDesktop ? 54 : 40,
            height: 1.02,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 15),
        Text(
          'Keep the places, stays and experiences you love '
              'close until you are ready to make them part of your journey.',
          style: GoogleFonts.manrope(
            color: Colors.white.withOpacity(0.78),
            fontSize: 13,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 25),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _heroButton(
              label: 'EXPLORE MORE',
              icon: Icons.explore_outlined,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/destinations',
                );
              },
              filled: true,
            ),
            _heroButton(
              label: 'MY TRIPS',
              icon: Icons.luggage_outlined,
              onTap: () {
                Navigator.pushNamed(
                  context,
                  '/trips',
                );
              },
              filled: false,
            ),
          ],
        ),
      ],
    );
  }

  Widget _heroButton({
    required String label,
    required IconData icon,
    required VoidCallback onTap,
    required bool filled,
  }) {
    return ElevatedButton.icon(
      onPressed: onTap,
      style: ElevatedButton.styleFrom(
        backgroundColor:
        filled ? Colors.white : Colors.white.withOpacity(0.10),
        foregroundColor:
        filled ? AppTheme.navy : Colors.white,
        elevation: 0,
        side: filled
            ? BorderSide.none
            : BorderSide(
          color: Colors.white.withOpacity(0.28),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 17,
          vertical: 13,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      icon: Icon(
        icon,
        size: 16,
      ),
      label: Text(
        label,
        style: GoogleFonts.manrope(
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 0.9,
        ),
      ),
    );
  }

  Widget _heroCollectionCard() {
    return Container(
      width: 245,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: AppTheme.navy.withOpacity(0.94),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: Colors.white.withOpacity(0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.20),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR COLLECTION',
            style: GoogleFonts.manrope(
              color: AppTheme.softGold,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '${_wishlist.length}',
            style: GoogleFonts.playfairDisplay(
              color: Colors.white,
              fontSize: 42,
              fontWeight: FontWeight.w600,
            ),
          ),
          Text(
            _wishlist.length == 1
                ? 'saved experience'
                : 'saved experiences',
            style: GoogleFonts.manrope(
              color: Colors.white.withOpacity(0.65),
              fontSize: 10,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            height: 1,
            color: Colors.white.withOpacity(0.12),
          ),
          const SizedBox(height: 15),
          Row(
            children: [
              _heroStat(
                Icons.location_on_outlined,
                _wishlist.where(_isDestination).length.toString(),
                'Places',
              ),
              const SizedBox(width: 18),
              _heroStat(
                Icons.hotel_outlined,
                _wishlist.where(_isHotel).length.toString(),
                'Hotels',
              ),
              const SizedBox(width: 18),
              _heroStat(
                Icons.card_travel_outlined,
                _wishlist.where(_isPackage).length.toString(),
                'Packages',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _heroStat(
      IconData icon,
      String value,
      String label,
      ) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppTheme.softGold,
            size: 16,
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: GoogleFonts.manrope(
              color: Colors.white,
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          Text(
            label,
            style: GoogleFonts.manrope(
              color: Colors.white.withOpacity(0.50),
              fontSize: 8,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CATEGORY FILTER
  // ===========================================================================

  Widget _buildCategoryFilter(bool isDesktop) {
    final categories = [
      {
        'title': 'All',
        'icon': Icons.grid_view_rounded,
        'count': _wishlist.length,
      },
      {
        'title': 'Destinations',
        'icon': Icons.location_on_outlined,
        'count': _wishlist.where(_isDestination).length,
      },
      {
        'title': 'Hotels',
        'icon': Icons.hotel_outlined,
        'count': _wishlist.where(_isHotel).length,
      },
      {
        'title': 'Packages',
        'icon': Icons.card_travel_outlined,
        'count': _wishlist.where(_isPackage).length,
      },
    ];

    return Container(
      color: AppTheme.ivory,
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 24,
        45,
        isDesktop ? 70 : 24,
        25,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR SAVED COLLECTION',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 9,
              fontWeight: FontWeight.w900,
              letterSpacing: 1.7,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Everything you want to explore next.',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: isDesktop ? 28 : 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: categories.map((category) {
              final title = category['title'] as String;
              final icon = category['icon'] as IconData;
              final count = category['count'] as int;

              final selected = _selectedCategory == title;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedCategory = title;
                  });

                  Future.delayed(
                    const Duration(milliseconds: 50),
                    _scrollToSavedItems,
                  );
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? AppTheme.navy
                        : AppTheme.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: selected
                          ? AppTheme.navy
                          : AppTheme.lightGrey,
                    ),
                    boxShadow: selected
                        ? [
                      BoxShadow(
                        color:
                        AppTheme.navy.withOpacity(0.12),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ]
                        : null,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        icon,
                        size: 15,
                        color: selected
                            ? AppTheme.softGold
                            : AppTheme.grey,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        title,
                        style: GoogleFonts.manrope(
                          color: selected
                              ? Colors.white
                              : AppTheme.charcoal,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? Colors.white.withOpacity(0.12)
                              : AppTheme.surfaceSoft,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '$count',
                          style: GoogleFonts.manrope(
                            color: selected
                                ? AppTheme.softGold
                                : AppTheme.grey,
                            fontSize: 8,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // CONTENT
  // ===========================================================================

  List<Widget> _buildWishlistContent(
      bool isDesktop,
      bool isTablet,
      ) {
    final sections = <Widget>[];

    if (_selectedCategory == 'All' ||
        _selectedCategory == 'Destinations') {
      if (_savedDestinations.isNotEmpty) {
        sections.add(
          _buildDestinationSection(
            isDesktop,
            isTablet,
          ),
        );
      }
    }

    if (_selectedCategory == 'All' ||
        _selectedCategory == 'Hotels') {
      if (_savedHotels.isNotEmpty) {
        sections.add(
          _buildHotelSection(
            isDesktop,
            isTablet,
          ),
        );
      }
    }

    if (_selectedCategory == 'All' ||
        _selectedCategory == 'Packages') {
      if (_savedPackages.isNotEmpty) {
        sections.add(
          _buildPackageSection(
            isDesktop,
            isTablet,
          ),
        );
      }
    }

    if (sections.isEmpty) {
      sections.add(
        SliverToBoxAdapter(
          child: _buildFilteredEmptyState(),
        ),
      );
    }

    return sections;
  }

  // ===========================================================================
  // DESTINATIONS
  // ===========================================================================

  Widget _buildDestinationSection(
      bool isDesktop,
      bool isTablet,
      ) {
    return SliverToBoxAdapter(
      child: _sectionContainer(
        eyebrow: 'DESTINATIONS',
        title: 'Places you want to discover',
        count: '${_savedDestinations.length} saved',
        child: _responsiveGrid(
          count: _savedDestinations.length,
          isDesktop: isDesktop,
          isTablet: isTablet,
          builder: (index) {
            final wishlist = _savedDestinations[index];
            final destination = _findDestination(wishlist);

            if (destination == null) {
              return const SizedBox();
            }

            return _DestinationCard(
              destination: destination,
              onTap: () => _openDestination(destination),
              onRemove: () => _removeWishlist(wishlist),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // HOTELS
  // ===========================================================================

  Widget _buildHotelSection(
      bool isDesktop,
      bool isTablet,
      ) {
    return SliverToBoxAdapter(
      child: _sectionContainer(
        eyebrow: 'HOTELS & STAYS',
        title: 'Stays worth coming back to',
        count: '${_savedHotels.length} saved',
        child: _responsiveGrid(
          count: _savedHotels.length,
          isDesktop: isDesktop,
          isTablet: isTablet,
          builder: (index) {
            final wishlist = _savedHotels[index];
            final hotel = _findHotel(wishlist);

            if (hotel == null) {
              return const SizedBox();
            }

            return _HotelCard(
              hotel: hotel,
              onTap: () => _openHotel(hotel),
              onRemove: () => _removeWishlist(wishlist),
            );
          },
        ),
      ),
    );
  }

  // ===========================================================================
  // PACKAGES
  // ===========================================================================

  Widget _buildPackageSection(
      bool isDesktop,
      bool isTablet,
      ) {
    return SliverToBoxAdapter(
      child: _sectionContainer(
        eyebrow: 'TOUR PACKAGES',
        title: 'Journeys made for you',
        count: '${_savedPackages.length} saved',
        child: _responsiveGrid(
          count: _savedPackages.length,
          isDesktop: isDesktop,
          isTablet: isTablet,
          builder: (index) {
            final wishlist = _savedPackages[index];
            final package = _findPackage(wishlist);

            if (package == null) {
              return const SizedBox();
            }

            return _PackageCard(
              package: package,
              onTap: () => _openPackage(package),
              onRemove: () => _removeWishlist(wishlist),
            );
          },
        ),
      ),
    );
  }

  Widget _sectionContainer({
    required String eyebrow,
    required String title,
    required String count,
    required Widget child,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        15,
        24,
        45,
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontal =
          constraints.maxWidth > 1000 ? 46.0 : 0.0;

          return Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontal,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Text(
                            eyebrow,
                            style: GoogleFonts.manrope(
                              color: AppTheme.gold,
                              fontSize: 9,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.7,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            title,
                            style: GoogleFonts.playfairDisplay(
                              color: AppTheme.charcoal,
                              fontSize: 26,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      count,
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                child,
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _responsiveGrid({
    required int count,
    required bool isDesktop,
    required bool isTablet,
    required Widget Function(int index) builder,
  }) {
    final columns = isDesktop
        ? 3
        : isTablet
        ? 2
        : 1;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: count,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
        childAspectRatio: isDesktop
            ? 1.30
            : isTablet
            ? 1.25
            : 1.08,
      ),
      itemBuilder: (context, index) {
        return builder(index);
      },
    );
  }

  // ===========================================================================
  // LOADING
  // ===========================================================================

  Widget _buildLoadingState() {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppTheme.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 20,
                ),
              ],
            ),
            child: const Padding(
              padding: EdgeInsets.all(21),
              child: CircularProgressIndicator(
                strokeWidth: 2.2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.gold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Loading your collection...',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  // ===========================================================================
  // ERROR
  // ===========================================================================

  Widget _buildErrorState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 500,
          ),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  color: AppTheme.errorColor.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_rounded,
                  color: AppTheme.errorColor,
                  size: 32,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'We could not load your wishlist',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: _loadWishlist,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 17,
                ),
                label: Text(
                  'TRY AGAIN',
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // EMPTY
  // ===========================================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 560,
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: 30,
            vertical: 38,
          ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(26),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.035),
                blurRadius: 24,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 92,
                height: 92,
                decoration: BoxDecoration(
                  color: AppTheme.softGold.withOpacity(0.25),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.favorite_border_rounded,
                  color: AppTheme.gold,
                  size: 42,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Your wishlist is waiting.',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                'Save destinations, beautiful hotels and '
                    'travel packages while you explore.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 12,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 25),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/destinations',
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(
                  Icons.explore_outlined,
                  size: 17,
                ),
                label: Text(
                  'START EXPLORING',
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ===========================================================================
  // FILTER EMPTY
  // ===========================================================================

  Widget _buildFilteredEmptyState() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        10,
        24,
        70,
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 520,
          ),
          padding: const EdgeInsets.all(32),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.favorite_border_rounded,
                color: AppTheme.gold,
                size: 40,
              ),
              const SizedBox(height: 16),
              Text(
                'Nothing saved here yet',
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 25,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try another category or continue exploring.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// DESTINATION CARD
// =============================================================================

class _DestinationCard extends StatefulWidget {
  final Destination destination;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _DestinationCard({
    required this.destination,
    required this.onTap,
    required this.onRemove,
  });

  @override
  State<_DestinationCard> createState() =>
      _DestinationCardState();
}

class _DestinationCardState extends State<_DestinationCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return _WishlistImageCard(
      imageUrl: widget.destination.image,
      onTap: widget.onTap,
      onRemove: widget.onRemove,
      child: Positioned(
        left: 17,
        right: 17,
        bottom: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _glassLabel(widget.destination.category),
            const SizedBox(height: 8),
            Text(
              widget.destination.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppTheme.softGold,
                  size: 12,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    widget.destination.country,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: Colors.white.withOpacity(0.76),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                const Icon(
                  Icons.star_rounded,
                  color: AppTheme.softGold,
                  size: 13,
                ),
                const SizedBox(width: 3),
                Text(
                  widget.destination.rating.toString(),
                  style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// HOTEL CARD
// =============================================================================

class _HotelCard extends StatefulWidget {
  final Hotel hotel;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _HotelCard({
    required this.hotel,
    required this.onTap,
    required this.onRemove,
  });

  @override
  State<_HotelCard> createState() => _HotelCardState();
}

class _HotelCardState extends State<_HotelCard> {
  @override
  Widget build(BuildContext context) {
    return _WishlistImageCard(
      imageUrl: widget.hotel.image,
      onTap: widget.onTap,
      onRemove: widget.onRemove,
      child: Positioned(
        left: 17,
        right: 17,
        bottom: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.hotel.hotelType,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                color: AppTheme.softGold,
                fontSize: 8,
                fontWeight: FontWeight.w900,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.hotel.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: 21,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppTheme.softGold,
                  size: 12,
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    widget.hotel.location,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: Colors.white.withOpacity(0.76),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                const Icon(
                  Icons.star_rounded,
                  color: AppTheme.softGold,
                  size: 13,
                ),
                const SizedBox(width: 2),
                Text(
                  widget.hotel.rating.toString(),
                  style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Row(
              children: [
                Text(
                  '₹${widget.hotel.pricePerNight.toStringAsFixed(0)}',
                  style: GoogleFonts.manrope(
                    color: AppTheme.softGold,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                Text(
                  ' / night',
                  style: GoogleFonts.manrope(
                    color: Colors.white.withOpacity(0.65),
                    fontSize: 9,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// PACKAGE CARD
// =============================================================================

class _PackageCard extends StatefulWidget {
  final TourPackage package;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const _PackageCard({
    required this.package,
    required this.onTap,
    required this.onRemove,
  });

  @override
  State<_PackageCard> createState() =>
      _PackageCardState();
}

class _PackageCardState extends State<_PackageCard> {
  @override
  Widget build(BuildContext context) {
    return _WishlistImageCard(
      imageUrl: widget.package.image,
      onTap: widget.onTap,
      onRemove: widget.onRemove,
      child: Positioned(
        left: 17,
        right: 17,
        bottom: 16,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _glassLabel(widget.package.duration),
            const SizedBox(height: 8),
            Text(
              widget.package.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Row(
              children: [
                const Icon(
                  Icons.location_on_rounded,
                  color: AppTheme.softGold,
                  size: 12,
                ),
                const SizedBox(width: 3),
                Expanded(
                  child: Text(
                    widget.package.destination,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: Colors.white.withOpacity(0.76),
                      fontSize: 9.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 7),
                const Icon(
                  Icons.star_rounded,
                  color: AppTheme.softGold,
                  size: 13,
                ),
                const SizedBox(width: 2),
                Text(
                  widget.package.rating.toString(),
                  style: GoogleFonts.manrope(
                    color: Colors.white,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 7),
            Text(
              '₹${widget.package.price.toStringAsFixed(0)}',
              style: GoogleFonts.manrope(
                color: AppTheme.softGold,
                fontSize: 12,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// =============================================================================
// SHARED WISHLIST IMAGE CARD
// ===========================================================================

class _WishlistImageCard extends StatefulWidget {
  final String imageUrl;
  final VoidCallback onTap;
  final VoidCallback onRemove;
  final Widget child;

  const _WishlistImageCard({
    required this.imageUrl,
    required this.onTap,
    required this.onRemove,
    required this.child,
  });

  @override
  State<_WishlistImageCard> createState() =>
      _WishlistImageCardState();
}

class _WishlistImageCardState extends State<_WishlistImageCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      onEnter: (_) {
        setState(() {
          _hovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _hovered = false;
        });
      },
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          transform: Matrix4.translationValues(
            0,
            _hovered ? -5 : 0,
            0,
          ),
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  _hovered ? 0.12 : 0.045,
                ),
                blurRadius: _hovered ? 25 : 16,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          child: Stack(
            fit: StackFit.expand,
            children: [
              _networkImage(widget.imageUrl),
              _imageGradient(),
              Positioned(
                top: 12,
                right: 12,
                child: _removeButton(
                  widget.onRemove,
                ),
              ),
              widget.child,
            ],
          ),
        ),
      ),
    );
  }
}

// =============================================================================
// SMALL UI HELPERS
// =============================================================================

Widget _glassLabel(String text) {
  return Container(
    padding: const EdgeInsets.symmetric(
      horizontal: 9,
      vertical: 5,
    ),
    decoration: BoxDecoration(
      color: Colors.white.withOpacity(0.15),
      borderRadius: BorderRadius.circular(20),
      border: Border.all(
        color: Colors.white.withOpacity(0.22),
      ),
    ),
    child: Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: GoogleFonts.manrope(
        color: Colors.white,
        fontSize: 8,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

Widget _networkImage(String url) {
  if (url.trim().isEmpty) {
    return _imageFallback();
  }

  return Image.network(
    url,
    fit: BoxFit.cover,
    errorBuilder: (
        context,
        error,
        stackTrace,
        ) {
      return _imageFallback();
    },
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
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              AppTheme.softGold,
            ),
          ),
        ),
      );
    },
  );
}

Widget _imageFallback() {
  return Container(
    color: AppTheme.navy,
    child: const Center(
      child: Icon(
        Icons.image_not_supported_outlined,
        color: Colors.white54,
        size: 32,
      ),
    ),
  );
}

Widget _imageGradient() {
  return Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [
          0.05,
          0.45,
          1.0,
        ],
        colors: [
          Color(0x18000000),
          Color(0x38000000),
          Color(0xE0000000),
        ],
      ),
    ),
  );
}

Widget _removeButton(
    VoidCallback onPressed,
    ) {
  return Material(
    color: Colors.black.withOpacity(0.38),
    shape: const CircleBorder(),
    child: InkWell(
      onTap: onPressed,
      customBorder: const CircleBorder(),
      child: const Padding(
        padding: EdgeInsets.all(9),
        child: Icon(
          Icons.favorite_rounded,
          color: Colors.white,
          size: 17,
        ),
      ),
    ),
  );
}