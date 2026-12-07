
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/destination.dart';
import '../models/hotel.dart';
import '../models/tour_package.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final TextEditingController searchController =
  TextEditingController();

  int selectedCategory = 0;

  List<Destination> _destinations = [];
  List<Hotel> _hotels = [];
  List<TourPackage> _packages = [];

  bool _isLoading = true;
  String? _errorMessage;

  final List<String> categories = const [
    'All',
    'Destinations',
    'Hotels',
    'Packages',
  ];

  @override
  void initState() {
    super.initState();

    _loadExploreData();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;

      final argument = ModalRoute.of(context)?.settings.arguments;

      if (argument is String && argument.trim().isNotEmpty) {
        searchController.text = argument.trim();
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOAD GOOGLE SHEETS DATA
  // ============================================================

  Future<void> _loadExploreData({bool forceRefresh = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        ApiService.getDestinations(forceRefresh: forceRefresh),
        ApiService.getHotels(forceRefresh: forceRefresh),
        ApiService.getTourPackages(forceRefresh: forceRefresh),
      ]);

      if (!mounted) return;

      setState(() {
        _destinations = results[0] as List<Destination>;
        _hotels = results[1] as List<Hotel>;
        _packages = results[2] as List<TourPackage>;

        _isLoading = false;
        _errorMessage = null;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });

      debugPrint('Explore data loading error: $e');
    }
  }

  // ============================================================
  // FILTER DATA
  // ============================================================

  List<Destination> get filteredDestinations {
    final query = searchController.text.trim().toLowerCase();

    if (selectedCategory == 2 || selectedCategory == 3) {
      return [];
    }

    return _destinations.where((destination) {
      if (query.isEmpty) return true;

      return destination.name.toLowerCase().contains(query) ||
          destination.country.toLowerCase().contains(query) ||
          destination.category.toLowerCase().contains(query) ||
          destination.description.toLowerCase().contains(query);
    }).toList();
  }

  List<Hotel> get filteredHotels {
    final query = searchController.text.trim().toLowerCase();

    if (selectedCategory == 1 || selectedCategory == 3) {
      return [];
    }

    return _hotels.where((hotel) {
      if (query.isEmpty) return true;

      return hotel.name.toLowerCase().contains(query) ||
          hotel.location.toLowerCase().contains(query) ||
          hotel.description.toLowerCase().contains(query) ||
          hotel.amenities.any(
                (amenity) => amenity.toLowerCase().contains(query),
          );
    }).toList();
  }

  List<TourPackage> get filteredPackages {
    final query = searchController.text.trim().toLowerCase();

    if (selectedCategory == 1 || selectedCategory == 2) {
      return [];
    }

    return _packages.where((package) {
      if (query.isEmpty) return true;

      return package.title.toLowerCase().contains(query) ||
          package.destination.toLowerCase().contains(query) ||
          package.category.toLowerCase().contains(query) ||
          package.description.toLowerCase().contains(query);
    }).toList();
  }

  int get totalResults {
    return filteredDestinations.length +
        filteredHotels.length +
        filteredPackages.length;
  }

  void _performSearch() {
    setState(() {});
  }

  void _clearSearch() {
    searchController.clear();
    setState(() {});
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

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

  // ============================================================
  // MAIN BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: AppHeader(currentPage: 'Explore'),
              ),
              SliverToBoxAdapter(
                child: _buildHero(isDesktop),
              ),
              SliverToBoxAdapter(
                child: _buildFilters(isDesktop),
              ),
              SliverToBoxAdapter(
                child: _buildResultsHeader(isDesktop),
              ),

              if (_isLoading)
                SliverToBoxAdapter(
                  child: _buildLoadingState(),
                ),

              if (!_isLoading && _errorMessage != null)
                SliverToBoxAdapter(
                  child: _buildErrorState(),
                ),

              if (!_isLoading && _errorMessage == null) ...[
                if (selectedCategory == 0 || selectedCategory == 1)
                  SliverToBoxAdapter(
                    child: _buildDestinationResults(isDesktop),
                  ),

                if (selectedCategory == 0 || selectedCategory == 2)
                  SliverToBoxAdapter(
                    child: _buildHotelResults(isDesktop),
                  ),

                if (selectedCategory == 0 || selectedCategory == 3)
                  SliverToBoxAdapter(
                    child: _buildPackageResults(isDesktop),
                  ),

                if (totalResults == 0)
                  SliverToBoxAdapter(
                    child: _buildEmptyState(),
                  ),
              ],

              SliverToBoxAdapter(
                child: _buildBottomSection(isDesktop),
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

  // ============================================================
  // LOADING AND ERROR STATES
  // ============================================================

  static Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 90),
      child: Column(
        children: [
          const CircularProgressIndicator(
            color: AppTheme.navy,
            strokeWidth: 2.5,
          ),
          const SizedBox(height: 18),
          Text(
            'Discovering amazing places...',
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.grey,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 55,
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(30),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: AppTheme.lightGrey),
          ),
          child: Column(
            children: [
              const Icon(
                Icons.cloud_off_outlined,
                size: 45,
                color: AppTheme.gold,
              ),
              const SizedBox(height: 17),
              Text(
                'Unable to load explore data',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 24,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                _errorMessage ?? 'Something went wrong.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  height: 1.6,
                  color: AppTheme.grey,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: () => _loadExploreData(forceRefresh: true),
                icon: const Icon(Icons.refresh_rounded, size: 17),
                label: Text(
                  'Try again',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: AppTheme.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 14,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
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
  // HERO
  // ============================================================

  Widget _buildHero(bool isDesktop) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        isDesktop ? 30 : 16,
        18,
        isDesktop ? 30 : 16,
        0,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 65 : 24,
        vertical: isDesktop ? 62 : 45,
      ),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(isDesktop ? 30 : 24),
      ),
      child: Stack(
        children: [
          Positioned(
            right: isDesktop ? 20 : -25,
            top: -35,
            child: Container(
              width: isDesktop ? 210 : 140,
              height: isDesktop ? 210 : 140,
              decoration: BoxDecoration(
                color: AppTheme.gold.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: isDesktop ? 25 : -30,
            bottom: -65,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: AppTheme.softGold.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.explore_outlined,
                        size: 15,
                        color: AppTheme.softGold,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'TRAVEL EXPLORER',
                        style: GoogleFonts.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2,
                          color: AppTheme.softGold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 15),
                  Text(
                    'Explore the world,\nyour way.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isDesktop ? 58 : 42,
                      height: 1.04,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.white,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Search destinations, hotels and curated journeys '
                        'in one beautiful place.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      height: 1.7,
                      color: AppTheme.white.withOpacity(0.72),
                    ),
                  ),
                  const SizedBox(height: 28),
                  _buildSearchField(),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      constraints: const BoxConstraints(maxWidth: 780),
      padding: const EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),
          const Icon(
            Icons.search_rounded,
            color: AppTheme.gold,
            size: 22,
          ),
          const SizedBox(width: 9),
          Expanded(
            child: TextField(
              controller: searchController,
              onChanged: (_) => setState(() {}),
              onSubmitted: (_) => _performSearch(),
              textInputAction: TextInputAction.search,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.charcoal,
              ),
              decoration: InputDecoration(
                hintText: 'Search Bali, Paris, hotels, packages...',
                hintStyle: GoogleFonts.manrope(
                  fontSize: 11,
                  color: AppTheme.grey,
                ),
                border: InputBorder.none,
                isDense: true,
              ),
            ),
          ),
          if (searchController.text.isNotEmpty)
            InkWell(
              onTap: _clearSearch,
              borderRadius: BorderRadius.circular(20),
              child: const Padding(
                padding: EdgeInsets.all(8),
                child: Icon(
                  Icons.close_rounded,
                  size: 18,
                  color: AppTheme.grey,
                ),
              ),
            ),
          SizedBox(
            height: 46,
            child: ElevatedButton.icon(
              onPressed: _performSearch,
              icon: const Icon(Icons.search_rounded, size: 16),
              label: Text(
                'Search',
                style: GoogleFonts.manrope(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navy,
                foregroundColor: AppTheme.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CATEGORY FILTERS
  // ============================================================

  Widget _buildFilters(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 30,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(color: AppTheme.lightGrey),
                ),
                child: const Icon(
                  Icons.tune_rounded,
                  size: 18,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: List.generate(categories.length, (index) {
                      final selected = selectedCategory == index;

                      return Padding(
                        padding: const EdgeInsets.only(right: 9),
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              selectedCategory = index;
                            });
                          },
                          borderRadius: BorderRadius.circular(30),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 19,
                              vertical: 11,
                            ),
                            decoration: BoxDecoration(
                              color: selected
                                  ? AppTheme.navy
                                  : AppTheme.white,
                              borderRadius: BorderRadius.circular(30),
                              border: Border.all(
                                color: selected
                                    ? AppTheme.navy
                                    : AppTheme.lightGrey,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                if (selected)
                                  const Padding(
                                    padding: EdgeInsets.only(right: 6),
                                    child: Icon(
                                      Icons.check_rounded,
                                      size: 13,
                                      color: AppTheme.white,
                                    ),
                                  ),
                                Text(
                                  categories[index],
                                  style: GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w800,
                                    color: selected
                                        ? AppTheme.white
                                        : AppTheme.grey,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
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
  // RESULTS HEADER
  // ============================================================

  Widget _buildResultsHeader(bool isDesktop) {
    final query = searchController.text.trim();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 5,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Container(
            padding: const EdgeInsets.only(bottom: 18),
            decoration: const BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.lightGrey),
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'DISCOVER',
                        style: GoogleFonts.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1.7,
                          color: AppTheme.gold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        query.isEmpty
                            ? 'Explore everything'
                            : 'Results for “$query”',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 27,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 15),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cream,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    _isLoading
                        ? 'Loading...'
                        : _errorMessage != null
                        ? 'Unavailable'
                        : '$totalResults results',
                    style: GoogleFonts.manrope(
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.navy,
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
  // DESTINATION RESULTS
  // ============================================================

  Widget _buildDestinationResults(bool isDesktop) {
    final destinations = filteredDestinations.take(6).toList();

    if (destinations.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 30,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _miniHeading(
                'DESTINATIONS',
                destinations.length,
                Icons.location_on_outlined,
              ),
              const SizedBox(height: 17),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: destinations.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : 2,
                  crossAxisSpacing: isDesktop ? 18 : 12,
                  mainAxisSpacing: isDesktop ? 18 : 12,
                  childAspectRatio: isDesktop ? 0.93 : 0.68,
                ),
                itemBuilder: (context, index) {
                  return _destinationCard(destinations[index]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _destinationCard(Destination destination) {
    return InkWell(
      onTap: () => _openDestination(destination),
      borderRadius: BorderRadius.circular(21),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: AppTheme.lightGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 20,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 7,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _networkImage(
                    destination.image,
                    fallbackIcon: Icons.location_city_outlined,
                  ),
                  Positioned(
                    top: 13,
                    left: 13,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 13,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.white.withOpacity(0.92),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: AppTheme.gold,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            destination.rating.toStringAsFixed(1),
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.charcoal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      destination.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppTheme.gold,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            destination.country,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 9.5,
                              color: AppTheme.grey,
                            ),
                          ),
                        ),
                        const Icon(
                          Icons.arrow_forward_rounded,
                          size: 16,
                          color: AppTheme.navy,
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
    );
  }

  // ============================================================
  // HOTEL RESULTS
  // ============================================================

  Widget _buildHotelResults(bool isDesktop) {
    final hotels = filteredHotels.take(6).toList();

    if (hotels.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 35,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _miniHeading(
                'HOTELS',
                hotels.length,
                Icons.hotel_outlined,
              ),
              const SizedBox(height: 17),
              SizedBox(
                height: isDesktop ? 380 : 375,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  itemCount: hotels.length,
                  separatorBuilder: (_, __) =>
                  const SizedBox(width: 16),
                  itemBuilder: (context, index) {
                    return SizedBox(
                      width: isDesktop ? 345 : 285,
                      child: _hotelCard(hotels[index]),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hotelCard(Hotel hotel) {
    return InkWell(
      onTap: () => _openHotel(hotel),
      borderRadius: BorderRadius.circular(21),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: AppTheme.lightGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.035),
              blurRadius: 20,
              offset: const Offset(0, 9),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 200,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  _networkImage(
                    hotel.image,
                    fallbackIcon: Icons.hotel_outlined,
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.white.withOpacity(0.93),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            size: 13,
                            color: AppTheme.gold,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            hotel.rating.toStringAsFixed(1),
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                              color: AppTheme.charcoal,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      hotel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 19,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: AppTheme.gold,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            hotel.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 10,
                              color: AppTheme.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          '${hotel.currency} '
                              '${hotel.pricePerNight.toStringAsFixed(0)}',
                          style: GoogleFonts.manrope(
                            fontSize: 15,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.navy,
                          ),
                        ),
                        Text(
                          ' / night',
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            color: AppTheme.grey,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 32,
                          height: 32,
                          decoration: const BoxDecoration(
                            color: AppTheme.cream,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.arrow_forward_rounded,
                            size: 15,
                            color: AppTheme.navy,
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
    );
  }

  // ============================================================
  // TOUR PACKAGE RESULTS
  // ============================================================

  Widget _buildPackageResults(bool isDesktop) {
    final packages = filteredPackages.take(6).toList();

    if (packages.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 35,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _miniHeading(
                'CURATED PACKAGES',
                packages.length,
                Icons.card_travel_outlined,
              ),
              const SizedBox(height: 17),
              GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: packages.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: isDesktop ? 3 : 1,
                  crossAxisSpacing: 17,
                  mainAxisSpacing: 17,
                  childAspectRatio: isDesktop ? 1.02 : 1.48,
                ),
                itemBuilder: (context, index) {
                  return _packageCard(packages[index]);
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _packageCard(TourPackage package) {
    return InkWell(
      onTap: () => _openPackage(package),
      borderRadius: BorderRadius.circular(21),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(color: AppTheme.lightGrey),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 18,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            Expanded(
              flex: 4,
              child: SizedBox.expand(
                child: _networkImage(
                  package.image,
                  fallbackIcon: Icons.landscape_outlined,
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.all(17),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.tealSoft,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        package.category.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          fontSize: 7,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 0.8,
                          color: AppTheme.navy,
                        ),
                      ),
                    ),
                    const SizedBox(height: 11),
                    Text(
                      package.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 19,
                        height: 1.1,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 13,
                          color: AppTheme.gold,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            package.destination,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 9,
                              color: AppTheme.grey,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            '${package.currency} '
                                '${package.price.toStringAsFixed(0)}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.manrope(
                              fontSize: 15,
                              fontWeight: FontWeight.w900,
                              color: AppTheme.navy,
                            ),
                          ),
                        ),
                        const Spacer(),
                        const Icon(
                          Icons.star_rounded,
                          size: 14,
                          color: AppTheme.gold,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          package.rating.toStringAsFixed(1),
                          style: GoogleFonts.manrope(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.charcoal,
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
    );
  }

  // ============================================================
  // COMMON NETWORK IMAGE WIDGET
  // ============================================================

  Widget _networkImage(
      String imageUrl, {
        required IconData fallbackIcon,
      }) {
    final url = imageUrl.trim();

    if (url.isEmpty ||
        (!url.startsWith('https://') && !url.startsWith('http://'))) {
      return Container(
        color: AppTheme.cream,
        alignment: Alignment.center,
        child: Icon(
          fallbackIcon,
          size: 38,
          color: AppTheme.grey,
        ),
      );
    }

    return Image.network(
      url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      loadingBuilder: (context, child, loadingProgress) {
        if (loadingProgress == null) return child;

        return Container(
          color: AppTheme.cream,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(
            color: AppTheme.navy,
            strokeWidth: 2,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        debugPrint('Explore image failed: $url');
        debugPrint('Image error: $error');

        return Container(
          color: AppTheme.cream,
          alignment: Alignment.center,
          child: Icon(
            fallbackIcon,
            size: 38,
            color: AppTheme.grey,
          ),
        );
      },
    );
  }

  // ============================================================
  // SECTION HEADING
  // ============================================================

  Widget _miniHeading(String title, int count, IconData icon) {
    return Row(
      children: [
        Container(
          width: 31,
          height: 31,
          decoration: BoxDecoration(
            color: AppTheme.cream,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 16, color: AppTheme.gold),
        ),
        const SizedBox(width: 9),
        Text(
          title,
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.5,
            color: AppTheme.gold,
          ),
        ),
        const SizedBox(width: 9),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 3,
          ),
          decoration: BoxDecoration(
            color: AppTheme.cream,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$count',
            style: GoogleFonts.manrope(
              fontSize: 8,
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 55,
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 600),
          padding: const EdgeInsets.all(38),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(23),
            border: Border.all(color: AppTheme.lightGrey),
          ),
          child: Column(
            children: [
              Container(
                width: 72,
                height: 72,
                decoration: const BoxDecoration(
                  color: AppTheme.cream,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  size: 31,
                  color: AppTheme.navy,
                ),
              ),
              const SizedBox(height: 19),
              Text(
                'Nothing found yet',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: 27,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Try a different destination, hotel or package.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  height: 1.6,
                  color: AppTheme.grey,
                ),
              ),
              const SizedBox(height: 21),
              OutlinedButton.icon(
                onPressed: () {
                  _clearSearch();

                  setState(() {
                    selectedCategory = 0;
                  });
                },
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(
                  'Reset search',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.navy,
                  side: const BorderSide(color: AppTheme.navy),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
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
  // BOTTOM SECTION
  // ============================================================

  Widget _buildBottomSection(bool isDesktop) {
    return Container(
      margin: const EdgeInsets.only(top: 50, bottom: 65),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 70 : 24,
        vertical: isDesktop ? 60 : 48,
      ),
      color: AppTheme.cream,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 850),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: const BoxDecoration(
                  color: AppTheme.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.auto_awesome_rounded,
                  size: 23,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Need a little inspiration?',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: isDesktop ? 40 : 31,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.charcoal,
                ),
              ),
              const SizedBox(height: 11),
              Text(
                'Browse our destinations and discover somewhere '
                    'you have never been before.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  height: 1.6,
                  color: AppTheme.grey,
                ),
              ),
              const SizedBox(height: 23),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(context, '/destinations');
                },
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                ),
                label: Text(
                  'DISCOVER DESTINATIONS',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: AppTheme.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
