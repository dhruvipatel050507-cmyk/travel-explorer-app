// lib/screens/home_screen.dart

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/destination.dart';
import '../models/hotel.dart';
import '../models/tour_package.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_constants.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final String _heroImageUrl =
      'https://images.unsplash.com/photo-1540541338287-41700207dee6?auto=format&fit=crop&w=2000&q=85';
  List<Destination> _destinations = [];
  List<Hotel> _hotels = [];
  List<TourPackage> _packages = [];

  bool _isLoading = true;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    _loadHomeData();
  }

  // ============================================================
  // LOAD API DATA
  // ============================================================

  Future<void> _loadHomeData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    try {
      final results = await Future.wait([
        ApiService.getDestinations(),
        ApiService.getHotels(),
        ApiService.getTourPackages(),
      ]);

      if (!mounted) return;

      setState(() {
        _destinations = results[0] as List<Destination>;
        _hotels = results[1] as List<Hotel>;
        _packages = results[2] as List<TourPackage>;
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

  Future<void> _refreshHome() async {
    await _loadHomeData();
  }

  // ============================================================
  // NAVIGATION
  // ============================================================

  void _openDestination(Destination destination) {
    Navigator.pushNamed(
      context,
      AppConstants.destinationDetailRoute,
      arguments: destination,
    );
  }

  void _openHotel(Hotel hotel) {
    Navigator.pushNamed(
      context,
      AppConstants.hotelDetailRoute,
      arguments: hotel,
    );
  }

  void _openPackage(TourPackage package) {
    Navigator.pushNamed(
      context,
      AppConstants.packageDetailRoute,
      arguments: package,
    );
  }

  void _openExplore() {
    Navigator.pushNamed(
      context,
      AppConstants.exploreRoute,
    );
  }

  // ============================================================
  // IMAGE HELPER
  // ============================================================

  Widget _networkImage(
      String image, {
        double? height,
        double? width,
        BoxFit fit = BoxFit.cover,
        BorderRadius? borderRadius,
      }) {
    final imagePath = image.trim();

    final bool isNetworkImage =
        imagePath.startsWith('http://') ||
            imagePath.startsWith('https://');

    Widget imageWidget;

    if (isNetworkImage) {
      imageWidget = Image.network(
        imagePath,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (
            BuildContext context,
            Object error,
            StackTrace? stackTrace,
            ) {
          return _imageFallback(
            height: height,
            width: width,
          );
        },
        loadingBuilder: (
            BuildContext context,
            Widget child,
            ImageChunkEvent? loadingProgress,
            ) {
          if (loadingProgress == null) {
            return child;
          }

          return Container(
            height: height,
            width: width,
            color: AppTheme.cream,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppTheme.gold,
                strokeWidth: 2,
              ),
            ),
          );
        },
      );
    } else {
      imageWidget = Image.asset(
        imagePath.isEmpty
            ? 'assets/images/hero_home.png'
            : imagePath,
        height: height,
        width: width,
        fit: fit,
        errorBuilder: (
            BuildContext context,
            Object error,
            StackTrace? stackTrace,
            ) {
          return _imageFallback(
            height: height,
            width: width,
          );
        },
      );
    }

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius,
        child: imageWidget,
      );
    }

    return imageWidget;
  }

  Widget _imageFallback({
    double? height,
    double? width,
  }) {
    return Container(
      height: height,
      width: width,
      color: AppTheme.cream,
      child: const Center(
        child: Icon(
          Icons.image_not_supported_outlined,
          color: AppTheme.navy,
          size: 38,
        ),
      ),
    );
  }

  // ============================================================
  // HERO
  // ============================================================

  // ============================================================
// HERO
// ============================================================

  Widget _buildHero(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Container(
      margin: EdgeInsets.fromLTRB(
        isMobile ? 14 : 28,
        14,
        isMobile ? 14 : 28,
        25,
      ),
      height: isMobile ? 430 : 470,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(
          isMobile ? 22 : 28,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.14),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(
          isMobile ? 22 : 28,
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [

            // ==================================================
            // HERO IMAGE
            // ==================================================

            Image.network(
              _heroImageUrl,
              fit: BoxFit.cover,
              alignment: Alignment.center,
              loadingBuilder: (
                  BuildContext context,
                  Widget child,
                  ImageChunkEvent? loadingProgress,
                  ) {
                if (loadingProgress == null) {
                  return child;
                }

                return Container(
                  color: AppTheme.navy,
                  child: const Center(
                    child: CircularProgressIndicator(
                      color: AppTheme.gold,
                      strokeWidth: 2,
                    ),
                  ),
                );
              },
              errorBuilder: (
                  BuildContext context,
                  Object error,
                  StackTrace? stackTrace,
                  ) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        AppTheme.navy,
                        AppTheme.gold,
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.image_not_supported_outlined,
                      color: AppTheme.white,
                      size: 42,
                    ),
                  ),
                );
              },
            ),

            // ==================================================
            // IMAGE OVERLAY
            // ==================================================

            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: [
                    AppTheme.navy.withOpacity(0.88),
                    AppTheme.navy.withOpacity(0.62),
                    AppTheme.navy.withOpacity(0.18),
                    Colors.transparent,
                  ],
                  stops: const [
                    0.0,
                    0.38,
                    0.70,
                    1.0,
                  ],
                ),
              ),
            ),

            // Bottom readability overlay
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.bottomCenter,
                  end: Alignment.topCenter,
                  colors: [
                    AppTheme.navy.withOpacity(0.48),
                    Colors.transparent,
                  ],
                ),
              ),
            ),

            // ==================================================
            // SMALL TOP BADGE
            // ==================================================

            Positioned(
              top: isMobile ? 18 : 25,
              left: isMobile ? 18 : 30,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.white.withOpacity(0.94),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.public_rounded,
                      size: 14,
                      color: AppTheme.navy,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'TRAVEL EXPLORER',
                      style: GoogleFonts.manrope(
                        fontSize: 8,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.navy,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // ==================================================
            // HERO CONTENT
            // ==================================================

            Positioned(
              left: isMobile ? 20 : 38,
              bottom: isMobile ? 24 : 30,
              right: isMobile ? 20 : 45,
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 570,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Text(
                      'EXPLORE • STAY • EXPERIENCE',
                      style: GoogleFonts.manrope(
                        fontSize: isMobile ? 8 : 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.8,
                        color: AppTheme.softGold,
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      'Your next journey\nstarts here.',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: isMobile ? 31 : 46,
                        height: 1.04,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.white,
                      ),
                    ),

                    const SizedBox(height: 9),

                    Text(
                      'Discover beautiful destinations, stays and '
                          'experiences made for your next escape.',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: isMobile ? 10.5 : 12,
                        height: 1.45,
                        color: AppTheme.white.withOpacity(0.86),
                      ),
                    ),

                    const SizedBox(height: 15),

                    Row(
                      children: [

                        // Explore button
                        SizedBox(
                          height: 43,
                          child: ElevatedButton.icon(
                            onPressed: _openExplore,
                            icon: const Icon(
                              Icons.explore_outlined,
                              size: 17,
                            ),
                            label: Text(
                              'Explore Now',
                              style: GoogleFonts.manrope(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.white,
                              foregroundColor: AppTheme.navy,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 15,
                              ),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(width: 9),

                        // Secondary label
                        Container(
                          height: 43,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 13,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.white.withOpacity(0.10),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppTheme.white.withOpacity(0.22),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.flight_takeoff_rounded,
                                color: AppTheme.white,
                                size: 15,
                              ),
                              const SizedBox(width: 7),
                              Text(
                                'Find your escape',
                                style: GoogleFonts.manrope(
                                  color: AppTheme.white,
                                  fontSize: 9.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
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
  // SEARCH
  // ============================================================

  Widget _buildSearchCard(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Container(
      margin: EdgeInsets.fromLTRB(
        isMobile ? 16 : 70,
        0,
        isMobile ? 16 : 70,
        45,
      ),
      padding: EdgeInsets.all(
        isMobile ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.065),
            blurRadius: 25,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Material(
        color: AppTheme.ivory,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: _openExplore,
          borderRadius: BorderRadius.circular(16),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: isMobile ? 11 : 15,
              vertical: isMobile ? 11 : 13,
            ),
            child: Row(
              children: [
                Container(
                  width: 45,
                  height: 45,
                  decoration: const BoxDecoration(
                    color: AppTheme.tealSoft,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Where do you want to go?',
                        style: GoogleFonts.manrope(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Search destinations, hotels & packages',
                        style: GoogleFonts.manrope(
                          fontSize: 9.5,
                          color: AppTheme.grey,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppTheme.navy,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    color: AppTheme.white,
                    size: 18,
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
  // SECTION HEADER
  // ============================================================

  Widget _sectionHeader({
    required String eyebrow,
    required String title,
    required String subtitle,
    VoidCallback? onViewAll,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(
        24,
        0,
        24,
        20,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 24,
                      height: 2,
                      decoration: BoxDecoration(
                        color: AppTheme.gold,
                        borderRadius:
                        BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      eyebrow.toUpperCase(),
                      style: GoogleFonts.manrope(
                        fontSize: 8.5,
                        fontWeight: FontWeight.w900,
                        color: AppTheme.gold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Text(
                  title,
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 27,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),
          ),
          if (onViewAll != null)
            Material(
              color: AppTheme.tealSoft,
              borderRadius: BorderRadius.circular(12),
              child: InkWell(
                onTap: onViewAll,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 13,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Text(
                        'View All',
                        style: GoogleFonts.manrope(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.navy,
                        ),
                      ),
                      const SizedBox(width: 5),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 15,
                        color: AppTheme.navy,
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  // ============================================================
  // DESTINATION CARD
  // ============================================================

  Widget _buildDestinationCard(
      Destination destination,
      ) {
    return GestureDetector(
      onTap: () => _openDestination(destination),
      child: Container(
        width: 235,
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withOpacity(0.055),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 158,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _networkImage(
                      destination.image,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _ratingBadge(
                      destination.rating,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                15,
                13,
                15,
                15,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    destination.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AppTheme.gold,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          destination.country,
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
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Text(
                        destination.category.isEmpty
                            ? 'Destination'
                            : destination.category,
                        style: GoogleFonts.manrope(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: AppTheme.gold,
                        ),
                      ),
                      const Spacer(),
                      const Icon(
                        Icons.arrow_forward_rounded,
                        size: 17,
                        color: AppTheme.navy,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // HOTEL CARD
  // ============================================================

  Widget _buildHotelCard(Hotel hotel) {
    return GestureDetector(
      onTap: () => _openHotel(hotel),
      child: Container(
        width: 290,
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withOpacity(0.055),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 168,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _networkImage(
                      hotel.image,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 12,
                    right: 12,
                    child: _ratingBadge(
                      hotel.rating,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    hotel.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 15,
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
                  const SizedBox(height: 13),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'From ${hotel.currency.isEmpty ? '₹' : hotel.currency}${hotel.pricePerNight.toStringAsFixed(0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.navy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.tealSoft,
                          borderRadius:
                          BorderRadius.circular(10),
                        ),
                        child: Text(
                          'View Hotel',
                          style: GoogleFonts.manrope(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            color: AppTheme.navy,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // PACKAGE CARD
  // ============================================================

  Widget _buildPackageCard(
      TourPackage package,
      ) {
    return GestureDetector(
      onTap: () => _openPackage(package),
      child: Container(
        width: 355,
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(21),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
          boxShadow: [
            BoxShadow(
              color: AppTheme.navy.withOpacity(0.055),
              blurRadius: 16,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 195,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: _networkImage(
                      package.image,
                      fit: BoxFit.cover,
                    ),
                  ),
                  Positioned(
                    top: 13,
                    left: 13,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: AppTheme.navy,
                        borderRadius:
                        BorderRadius.circular(10),
                      ),
                      child: Text(
                        package.category.isEmpty
                            ? 'Travel'
                            : package.category,
                        style: GoogleFonts.manrope(
                          color: AppTheme.white,
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 13,
                    right: 13,
                    child: _ratingBadge(
                      package.rating,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                18,
                16,
                18,
                17,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    package.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 20,
                      height: 1.12,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: AppTheme.gold,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          package.destination,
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
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.schedule_outlined,
                        size: 16,
                        color: AppTheme.gold,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          package.duration,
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
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          '₹${package.price.toStringAsFixed(0)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.playfairDisplay(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.navy,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Material(
                        color: AppTheme.navy,
                        borderRadius:
                        BorderRadius.circular(12),
                        child: InkWell(
                          onTap: () =>
                              _openPackage(package),
                          borderRadius:
                          BorderRadius.circular(12),
                          child: Padding(
                            padding:
                            const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  'Explore',
                                  style:
                                  GoogleFonts.manrope(
                                    fontSize: 10,
                                    fontWeight:
                                    FontWeight.w800,
                                    color:
                                    AppTheme.white,
                                  ),
                                ),
                                const SizedBox(width: 5),
                                const Icon(
                                  Icons.arrow_forward_rounded,
                                  size: 14,
                                  color: AppTheme.white,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // RATING BADGE
  // ============================================================

  Widget _ratingBadge(double rating) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.94),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.star_rounded,
            size: 14,
            color: AppTheme.gold,
          ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: GoogleFonts.manrope(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppTheme.navy,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // HORIZONTAL LIST
  // ============================================================

  Widget _horizontalList({
    required List<Widget> children,
    required double height,
  }) {
    return SizedBox(
      height: height,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(
          horizontal: 24,
        ),
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        itemCount: children.length,
        separatorBuilder: (_, __) =>
        const SizedBox(width: 16),
        itemBuilder: (_, index) {
          return children[index];
        },
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState({
    required String title,
    required String message,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
        ),
        child: Column(
          children: [
            Container(
              width: 58,
              height: 58,
              decoration: const BoxDecoration(
                color: AppTheme.tealSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.explore_outlined,
                size: 28,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              title,
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 11,
                height: 1.5,
                color: AppTheme.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // ERROR STATE
  // ============================================================

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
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
              width: 62,
              height: 62,
              decoration: const BoxDecoration(
                color: AppTheme.softGold,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.cloud_off_rounded,
                size: 29,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Unable to load travel data',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: AppTheme.navy,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _errorMessage.isEmpty
                  ? 'Please try again.'
                  : _errorMessage,
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                fontSize: 11,
                height: 1.5,
                color: AppTheme.grey,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadHomeData,
              icon: const Icon(
                Icons.refresh_rounded,
                size: 18,
              ),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LOADING STATE
  // ============================================================

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
      ),
      child: Column(
        children: [
          Container(
            height: 190,
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: AppTheme.lightGrey,
              ),
            ),
            child: const Center(
              child: CircularProgressIndicator(
                color: AppTheme.gold,
                strokeWidth: 2.5,
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Discovering beautiful places...',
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

  // ============================================================
  // WHY TRAVEL EXPLORER
  // ============================================================

  Widget _buildWhyTravel(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Container(
      margin: EdgeInsets.symmetric(
        horizontal: isMobile ? 16 : 28,
      ),
      padding: EdgeInsets.all(
        isMobile ? 22 : 30,
      ),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(26),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 24,
                height: 2,
                decoration: BoxDecoration(
                  color: AppTheme.gold,
                  borderRadius:
                  BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: 9),
              Text(
                'THE TRAVEL EXPLORER DIFFERENCE',
                style: GoogleFonts.manrope(
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.3,
                  color: AppTheme.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Travel better.\nRemember more.',
            style: GoogleFonts.playfairDisplay(
              fontSize: isMobile ? 27 : 34,
              height: 1.08,
              fontWeight: FontWeight.w700,
              color: AppTheme.white,
            ),
          ),
          const SizedBox(height: 9),
          Text(
            'Everything you need to discover, plan and enjoy '
                'your next journey — all in one place.',
            style: GoogleFonts.manrope(
              fontSize: 11,
              height: 1.55,
              color: AppTheme.white.withOpacity(0.68),
            ),
          ),
          const SizedBox(height: 25),
          if (isMobile)
            Column(
              children: [
                _featureCard(
                  Icons.public_rounded,
                  'Explore',
                  'Beautiful destinations',
                ),
                const SizedBox(height: 12),
                _featureCard(
                  Icons.hotel_rounded,
                  'Stay',
                  'Handpicked hotels',
                ),
                const SizedBox(height: 12),
                _featureCard(
                  Icons.card_travel_rounded,
                  'Travel',
                  'Curated packages',
                ),
                const SizedBox(height: 12),
                _featureCard(
                  Icons.favorite_rounded,
                  'Save',
                  'Your favourite places',
                ),
              ],
            )
          else
            Row(
              children: [
                Expanded(
                  child: _featureCard(
                    Icons.public_rounded,
                    'Explore',
                    'Beautiful destinations',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _featureCard(
                    Icons.hotel_rounded,
                    'Stay',
                    'Handpicked hotels',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _featureCard(
                    Icons.card_travel_rounded,
                    'Travel',
                    'Curated packages',
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: _featureCard(
                    Icons.favorite_rounded,
                    'Save',
                    'Your favourite places',
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _featureCard(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.055),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.white.withOpacity(0.08),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.gold.withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              icon,
              size: 19,
              color: AppTheme.gold,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.white,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    height: 1.3,
                    color: AppTheme.white.withOpacity(0.58),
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
  // FINAL CTA
  // ============================================================

  Widget _buildFinalCta(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 700;

    return Container(
      margin: EdgeInsets.fromLTRB(
        isMobile ? 16 : 28,
        0,
        isMobile ? 16 : 28,
        0,
      ),
      padding: EdgeInsets.all(
        isMobile ? 22 : 28,
      ),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: isMobile
          ? Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _ctaContent(),
          const SizedBox(height: 18),
          _ctaButton(),
        ],
      )
          : Row(
        children: [
          Expanded(
            child: _ctaContent(),
          ),
          const SizedBox(width: 25),
          _ctaButton(),
        ],
      ),
    );
  }

  Widget _ctaContent() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          'Your next story starts here.',
          style: GoogleFonts.playfairDisplay(
            fontSize: 25,
            fontWeight: FontWeight.w700,
            color: AppTheme.navy,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Find a destination, choose your stay and '
              'start planning something unforgettable.',
          style: GoogleFonts.manrope(
            fontSize: 11,
            height: 1.5,
            color: AppTheme.grey,
          ),
        ),
      ],
    );
  }

  Widget _ctaButton() {
    return SizedBox(
      height: 48,
      child: ElevatedButton.icon(
        onPressed: _openExplore,
        icon: const Icon(
          Icons.arrow_forward_rounded,
          size: 17,
        ),
        label: const Text('Start Exploring'),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: Column(
        children: [
          const AppHeader(
            currentPage: 'Home',
            showActions: true,
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppTheme.gold,
              onRefresh: _refreshHome,
              child: SingleChildScrollView(
                physics:
                const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    // HERO
                    _buildHero(context),

                    // SEARCH
                    _buildSearchCard(context),

                    // API CONTENT
                    if (_isLoading)
                      _buildLoadingState()
                    else if (_errorMessage.isNotEmpty)
                      _buildErrorState()
                    else ...[
                        // DESTINATIONS
                        _sectionHeader(
                          eyebrow: 'Discover',
                          title: 'Popular Destinations',
                          subtitle:
                          'Places worth adding to your journey',
                          onViewAll: () {
                            Navigator.pushNamed(
                              context,
                              AppConstants.destinationsRoute,
                            );
                          },
                        ),
                        if (_destinations.isEmpty)
                          _buildEmptyState(
                            title: 'No destinations found',
                            message:
                            'Destinations will appear here once they are added.',
                          )
                        else
                          _horizontalList(
                            height: 292,
                            children: _destinations
                                .take(6)
                                .map(_buildDestinationCard)
                                .toList(),
                          ),

                        const SizedBox(height: 45),

                        // HOTELS
                        _sectionHeader(
                          eyebrow: 'Stay',
                          title: 'Featured Stays',
                          subtitle:
                          'Comfortable places for memorable nights',
                          onViewAll: () {
                            Navigator.pushNamed(
                              context,
                              AppConstants.hotelsRoute,
                            );
                          },
                        ),
                        if (_hotels.isEmpty)
                          _buildEmptyState(
                            title: 'No hotels found',
                            message:
                            'Hotels will appear here once they are added.',
                          )
                        else
                          _horizontalList(
                            height: 305,
                            children: _hotels
                                .take(6)
                                .map(_buildHotelCard)
                                .toList(),
                          ),

                        const SizedBox(height: 45),

                        // PACKAGES
                        _sectionHeader(
                          eyebrow: 'Journeys',
                          title: 'Handpicked Packages',
                          subtitle:
                          'Curated experiences for every kind of traveller',
                          onViewAll: () {
                            Navigator.pushNamed(
                              context,
                              AppConstants.packagesRoute,
                            );
                          },
                        ),
                        if (_packages.isEmpty)
                          _buildEmptyState(
                            title: 'No packages found',
                            message:
                            'Tour packages will appear here once they are added.',
                          )
                        else
                          _horizontalList(
                            height: 355,
                            children: _packages
                                .take(6)
                                .map(_buildPackageCard)
                                .toList(),
                          ),

                        const SizedBox(height: 52),

                        // WHY TRAVEL EXPLORER
                        _buildWhyTravel(context),

                        const SizedBox(height: 25),

                        // FINAL CTA
                        _buildFinalCta(context),

                        const SizedBox(height: 50),
                      ],

                    // FOOTER
                    const AppFooter(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}