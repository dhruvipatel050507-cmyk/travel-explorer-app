
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/tour_package.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/wishlist_button.dart';
import 'package_detail_screen.dart';

class PackagesScreen extends StatefulWidget {
  const PackagesScreen({super.key});

  @override
  State<PackagesScreen> createState() => _PackagesScreenState();
}

class _PackagesScreenState extends State<PackagesScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  final GlobalKey _searchSectionKey = GlobalKey();

  final String _heroImageUrl =
      'https://images.unsplash.com/photo-1501785888041-af3ef285b470?auto=format&fit=crop&w=2000&q=85';

  String _searchQuery = '';
  String _selectedCategory = 'All';

  List<TourPackage> _packages = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  // ============================================================
  // LOAD PACKAGES FROM GOOGLE SHEETS API
  // ============================================================

  Future<void> _loadPackages() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final packages = await ApiService.getTourPackages();

      if (!mounted) return;

      setState(() {
        _packages = packages;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }

  // ============================================================
  // CATEGORIES
  // ============================================================

  List<String> get _categories {
    final categories = <String>{};

    for (final package in _packages) {
      final category = package.category.trim();

      if (category.isNotEmpty) {
        categories.add(category);
      }
    }

    final sortedCategories = categories.toList()
      ..sort(
            (a, b) => a.toLowerCase().compareTo(b.toLowerCase()),
      );

    return ['All', ...sortedCategories];
  }

  // ============================================================
  // FILTER PACKAGES
  // ============================================================

  List<TourPackage> get _filteredPackages {
    final query = _searchQuery.trim().toLowerCase();
    final selectedCategory = _selectedCategory.trim().toLowerCase();

    return _packages.where((package) {
      final title = package.title.trim().toLowerCase();
      final destination = package.destination.trim().toLowerCase();
      final category = package.category.trim().toLowerCase();
      final description = package.description.trim().toLowerCase();

      final matchesSearch = query.isEmpty ||
          title.contains(query) ||
          destination.contains(query) ||
          category.contains(query) ||
          description.contains(query);

      final matchesCategory = selectedCategory == 'all' ||
          category == selectedCategory;

      return matchesSearch && matchesCategory;
    }).toList();
  }

  // ============================================================
  // OPEN PACKAGE DETAIL
  // ============================================================

  void _openPackage(TourPackage package) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PackageDetailScreen(package: package),
      ),
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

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

    final isDesktop = width >= 1000;
    final isTablet = width >= 650 && width < 1000;

    final packages = _filteredPackages;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const SliverToBoxAdapter(
            child: AppHeader(
              currentPage: 'Packages',
              showActions: false,
            ),
          ),

          SliverToBoxAdapter(
            child: _buildHero(context, isDesktop, isTablet),
          ),

          SliverToBoxAdapter(
            child: KeyedSubtree(
              key: _searchSectionKey,
              child: _buildSearchSection(isDesktop),
            ),
          ),

          SliverToBoxAdapter(
            child: _buildSectionHeading(
              isDesktop,
              _packages.length,
            ),
          ),

          // LOADING STATE
          if (_isLoading)
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: 100),
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppTheme.gold,
                    strokeWidth: 2.5,
                  ),
                ),
              ),
            )

          // ERROR STATE
          else if (_errorMessage != null)
            SliverToBoxAdapter(
              child: _buildErrorState(),
            )

          // EMPTY STATE
          else if (packages.isEmpty)
              SliverToBoxAdapter(
                child: _buildEmptyState(),
              )

            // PACKAGE GRID
            else
              SliverPadding(
                padding: EdgeInsets.symmetric(
                  horizontal: isDesktop ? 70 : 24,
                  vertical: 10,
                ),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final package = packages[index];

                      return _PackageCard(
                        package: package,
                        onTap: () => _openPackage(package),
                      );
                    },
                    childCount: packages.length,
                  ),
                  gridDelegate:
                  SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop
                        ? 3
                        : isTablet
                        ? 2
                        : 1,
                    crossAxisSpacing: 24,
                    mainAxisSpacing: 28,
                    childAspectRatio: isDesktop
                        ? 0.79
                        : isTablet
                        ? 0.77
                        : 0.82,
                  ),
                ),
              ),

          SliverToBoxAdapter(
            child: _buildBottomSection(isDesktop),
          ),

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
    final height = isDesktop
        ? 500.0
        : isTablet
        ? 470.0
        : 455.0;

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
          Image.network(
            _heroImageUrl,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return Container(
                color: AppTheme.navy,
                child: const Center(
                  child: Icon(
                    Icons.travel_explore_rounded,
                    color: AppTheme.softGold,
                    size: 60,
                  ),
                ),
              );
            },
          ),
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.centerLeft,
                end: Alignment.centerRight,
                colors: [
                  Color(0xCC07191D),
                  Color(0x8A07191D),
                  Color(0x2207191D),
                ],
                stops: [0.0, 0.55, 1.0],
              ),
            ),
          ),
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
              child: _heroContent(context, isDesktop, isTablet),
            ),
          ),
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
                      Icons.luggage_outlined,
                      color: Colors.white,
                      size: 16,
                    ),
                    const SizedBox(width: 7),
                    Text(
                      '${_packages.length} packages',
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
            Text(
              'Journeys made\nfor you.',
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
            Text(
              'Discover thoughtfully planned travel packages, '
                  'unforgettable experiences and beautiful destinations.',
              style: GoogleFonts.manrope(
                color: Colors.white.withOpacity(0.84),
                fontSize: isDesktop ? 14 : 13,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton.icon(
              onPressed: () {
                FocusScope.of(context).unfocus();

                final target = _searchSectionKey.currentContext;

                if (target != null) {
                  Scrollable.ensureVisible(
                    target,
                    duration: const Duration(milliseconds: 600),
                    curve: Curves.easeOutCubic,
                  );
                }
              },
              icon: const Icon(
                Icons.explore_outlined,
                size: 17,
              ),
              label: Text(
                'EXPLORE PACKAGES',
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
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _heroFeature(
                  Icons.auto_awesome_outlined,
                  'Curated trips',
                ),
                _heroFeature(
                  Icons.location_on_outlined,
                  'Beautiful places',
                ),
                _heroFeature(
                  Icons.star_outline_rounded,
                  'Top experiences',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroFeature(IconData icon, String text) {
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
  // SEARCH AND CATEGORY FILTERS
  // ============================================================

  Widget _buildSearchSection(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 24,
        32,
        isDesktop ? 70 : 24,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 3,
            ),
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.lightGrey,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.035),
                  blurRadius: 22,
                  offset: const Offset(0, 8),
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
                color: AppTheme.charcoal,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                icon: Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppTheme.tealSoft,
                    borderRadius: BorderRadius.circular(11),
                  ),
                  child: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.navy,
                    size: 20,
                  ),
                ),
                hintText:
                'Search packages, destinations or experiences...',
                hintStyle: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 13,
                ),
                border: InputBorder.none,
                suffixIcon: _searchQuery.isNotEmpty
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
          const SizedBox(height: 18),
          Text(
            'Explore by category',
            style: GoogleFonts.manrope(
              color: AppTheme.charcoal,
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories.map((category) {
                final selected =
                    _selectedCategory.toLowerCase() ==
                        category.toLowerCase();

                return Padding(
                  padding: const EdgeInsets.only(right: 9),
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        _selectedCategory = category;
                      });
                    },
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 10,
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
                        boxShadow: selected
                            ? [
                          BoxShadow(
                            color: AppTheme.navy.withOpacity(0.12),
                            blurRadius: 12,
                            offset: const Offset(0, 5),
                          ),
                        ]
                            : null,
                      ),
                      child: Text(
                        category,
                        style: GoogleFonts.manrope(
                          color: selected
                              ? AppTheme.white
                              : AppTheme.charcoal,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION HEADING
  // ============================================================

  Widget _buildSectionHeading(
      bool isDesktop,
      int packageCount,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 24,
        42,
        isDesktop ? 70 : 24,
        18,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'FIND YOUR ESCAPE',
                  style: GoogleFonts.manrope(
                    color: AppTheme.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Journeys worth taking.',
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.charcoal,
                    fontSize: isDesktop ? 36 : 29,
                    fontWeight: FontWeight.w600,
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
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: AppTheme.lightGrey,
                ),
              ),
              child: Text(
                '$packageCount packages',
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
        ],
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
        vertical: 45,
      ),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(
          horizontal: 25,
          vertical: 40,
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
            const Icon(
              Icons.cloud_off_rounded,
              color: AppTheme.gold,
              size: 48,
            ),
            const SizedBox(height: 18),
            Text(
              'Unable to load packages',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.charcoal,
                fontSize: 27,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Please check your internet connection and try again.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: _loadPackages,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(
                'TRY AGAIN',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navy,
                foregroundColor: AppTheme.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 14,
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
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 70,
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
              width: 72,
              height: 72,
              decoration: const BoxDecoration(
                color: AppTheme.tealSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.luggage_outlined,
                color: AppTheme.navy,
                size: 34,
              ),
            ),
            const SizedBox(height: 20),
            Text(
              _packages.isEmpty
                  ? 'No packages available'
                  : 'No packages found',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.charcoal,
                fontSize: 28,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              _packages.isEmpty
                  ? 'Packages will appear here when they are available.'
                  : 'Try another destination, keyword or category.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                _searchController.clear();

                setState(() {
                  _searchQuery = '';
                  _selectedCategory = 'All';
                });

                if (_packages.isEmpty) {
                  _loadPackages();
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navy,
                foregroundColor: AppTheme.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(
                  horizontal: 22,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Text(
                _packages.isEmpty ? 'TRY AGAIN' : 'CLEAR FILTERS',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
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

  Widget _buildBottomSection(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 24,
        65,
        isDesktop ? 70 : 24,
        55,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 60 : 28,
          vertical: isDesktop ? 48 : 38,
        ),
        decoration: BoxDecoration(
          color: AppTheme.navy,
          borderRadius: BorderRadius.circular(25),
        ),
        child: isDesktop
            ? Row(
          children: [
            Expanded(
              child: _buildBottomContent(true),
            ),
            const SizedBox(width: 40),
            _buildExploreButton(),
          ],
        )
            : Column(
          children: [
            _buildBottomContent(false),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              child: _buildExploreButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomContent(bool isDesktop) {
    return Column(
      crossAxisAlignment: isDesktop
          ? CrossAxisAlignment.start
          : CrossAxisAlignment.center,
      children: [
        Text(
          'YOUR NEXT ADVENTURE',
          textAlign: isDesktop ? TextAlign.left : TextAlign.center,
          style: GoogleFonts.manrope(
            color: AppTheme.softGold,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'The world is waiting.',
          textAlign: isDesktop ? TextAlign.left : TextAlign.center,
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.white,
            fontSize: isDesktop ? 34 : 29,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Explore destinations and find the perfect place '
              'for your next journey.',
          textAlign: isDesktop ? TextAlign.left : TextAlign.center,
          style: GoogleFonts.manrope(
            color: AppTheme.white.withOpacity(0.70),
            fontSize: 13,
            height: 1.6,
          ),
        ),
      ],
    );
  }

  Widget _buildExploreButton() {
    return ElevatedButton.icon(
      onPressed: () {
        Navigator.pushNamed(context, '/destinations');
      },
      icon: const Icon(
        Icons.explore_outlined,
        size: 18,
      ),
      label: Text(
        'Explore Destinations',
        style: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppTheme.softGold,
        foregroundColor: AppTheme.navy,
        elevation: 0,
        padding: const EdgeInsets.symmetric(
          horizontal: 23,
          vertical: 15,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(30),
        ),
      ),
    );
  }
}

// ==================================================================
// PACKAGE CARD
// ==================================================================

class _PackageCard extends StatefulWidget {
  final TourPackage package;
  final VoidCallback onTap;

  const _PackageCard({
    required this.package,
    required this.onTap,
  });

  @override
  State<_PackageCard> createState() => _PackageCardState();
}

class _PackageCardState extends State<_PackageCard> {
  bool _isHovered = false;

  // ============================================================
  // IMAGE
  // ============================================================

  Widget _buildImage() {
    final image = widget.package.image.trim();

    if (image.isEmpty) {
      return _buildImagePlaceholder();
    }

    if (image.startsWith('http://') ||
        image.startsWith('https://')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;

          return Container(
            color: AppTheme.tealSoft,
            child: const Center(
              child: CircularProgressIndicator(
                color: AppTheme.gold,
                strokeWidth: 2,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return _buildImagePlaceholder();
        },
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (context, error, stackTrace) {
        return _buildImagePlaceholder();
      },
    );
  }

  Widget _buildImagePlaceholder() {
    return Container(
      color: AppTheme.tealSoft,
      child: const Center(
        child: Icon(
          Icons.landscape_outlined,
          color: AppTheme.gold,
          size: 48,
        ),
      ),
    );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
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
          duration: const Duration(milliseconds: 220),
          transform: Matrix4.translationValues(
            0,
            _isHovered ? -6 : 0,
            0,
          ),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: _isHovered
                  ? AppTheme.softGold
                  : AppTheme.lightGrey,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  _isHovered ? 0.09 : 0.035,
                ),
                blurRadius: _isHovered ? 28 : 17,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _buildImage(),
                    Container(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Colors.black.withOpacity(0.48),
                          ],
                        ),
                      ),
                    ),

                    // CATEGORY
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.white.withOpacity(0.94),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Text(
                          widget.package.category.trim().isEmpty
                              ? 'TRAVEL'
                              : widget.package.category.toUpperCase(),
                          style: GoogleFonts.manrope(
                            color: AppTheme.navy,
                            fontSize: 8,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    ),

                    // WISHLIST
                    Positioned(
                      top: 13,
                      right: 13,
                      child: WishlistButton(
                        itemId: widget.package.id,
                        itemType: 'package',
                        size: 38,
                      ),
                    ),

                    // RATING
                    if (widget.package.rating > 0)
                      Positioned(
                        bottom: 14,
                        left: 15,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppTheme.navy.withOpacity(0.82),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppTheme.softGold,
                                size: 14,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                widget.package.rating.toStringAsFixed(1),
                                style: GoogleFonts.manrope(
                                  color: AppTheme.white,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),

              // PACKAGE CONTENT
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.package.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.playfairDisplay(
                          color: AppTheme.charcoal,
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 10),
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
                              widget.package.destination,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.manrope(
                                color: AppTheme.grey,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 7),
                      Row(
                        children: [
                          const Icon(
                            Icons.schedule_outlined,
                            color: AppTheme.grey,
                            size: 15,
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              widget.package.duration,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.manrope(
                                color: AppTheme.grey,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Container(
                        height: 1,
                        color: AppTheme.lightGrey,
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'FROM',
                                style: GoogleFonts.manrope(
                                  color: AppTheme.grey,
                                  fontSize: 8,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${widget.package.currency.trim().isEmpty ? 'INR' : widget.package.currency.trim().toUpperCase() == 'INR' ? '₹' : '${widget.package.currency} '}${widget.package.price.toStringAsFixed(0)}',
                                style: GoogleFonts.manrope(
                                  color: AppTheme.navy,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 220),
                            width: 36,
                            height: 36,
                            decoration: BoxDecoration(
                              color: _isHovered
                                  ? AppTheme.softGold
                                  : AppTheme.tealSoft,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.arrow_forward_rounded,
                              color: _isHovered
                                  ? AppTheme.navy
                                  : AppTheme.navy,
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
}
