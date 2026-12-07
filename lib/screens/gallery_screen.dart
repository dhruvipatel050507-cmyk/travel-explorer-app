import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class GalleryScreen extends StatefulWidget {
  const GalleryScreen({super.key});

  @override
  State<GalleryScreen> createState() => _GalleryScreenState();
}

class _GalleryScreenState extends State<GalleryScreen> {
  final List<_GalleryItem> _items = const [
    _GalleryItem(
      image: 'assets/images/bali.jpg',
      title: 'Bali',
      location: 'Indonesia',
      category: 'Beach',
    ),
    _GalleryItem(
      image: 'assets/images/santorini.jpg',
      title: 'Santorini',
      location: 'Greece',
      category: 'Coastal',
    ),
    _GalleryItem(
      image: 'assets/images/switzerland.jpg',
      title: 'Switzerland',
      location: 'Europe',
      category: 'Mountain',
    ),
    _GalleryItem(
      image: 'assets/images/kyoto.jpg',
      title: 'Kyoto',
      location: 'Japan',
      category: 'Culture',
    ),
    _GalleryItem(
      image: 'assets/images/paris.jpg',
      title: 'Paris',
      location: 'France',
      category: 'City',
    ),
    _GalleryItem(
      image: 'assets/images/dubai.jpg',
      title: 'Dubai',
      location: 'UAE',
      category: 'Luxury',
    ),
    _GalleryItem(
      image: 'assets/images/hero_home.jpg',
      title: 'The Journey',
      location: 'Travel Explorer',
      category: 'Inspiration',
    ),
    _GalleryItem(
      image: 'assets/images/hero_destinations.jpg',
      title: 'Discover More',
      location: 'Around the world',
      category: 'Destinations',
    ),
    _GalleryItem(
      image: 'assets/images/hero_hotels.jpg',
      title: 'Stay Beautifully',
      location: 'Luxury stays',
      category: 'Hotels',
    ),
    _GalleryItem(
      image: 'assets/images/hero_packages.jpg',
      title: 'Curated Escapes',
      location: 'Travel Explorer',
      category: 'Packages',
    ),
  ];

  String _selectedCategory = 'All';

  List<String> get _categories {
    final categories = <String>{'All'};

    for (final item in _items) {
      categories.add(item.category);
    }

    return categories.toList();
  }

  List<_GalleryItem> get _filteredItems {
    if (_selectedCategory == 'All') {
      return _items;
    }

    return _items
        .where((item) => item.category == _selectedCategory)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final isMobile = width < 650;
    final isTablet = width >= 650 && width < 1000;
    final isDesktop = width >= 1000;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        slivers: [
          const SliverToBoxAdapter(
            child: AppHeader(
              currentPage: 'Gallery',
              showActions: false,
            ),
          ),
          SliverToBoxAdapter(
            child: _buildHero(
              isDesktop,
              isMobile,
            ),
          ),
          SliverToBoxAdapter(
            child: _buildIntro(
              isDesktop,
              isMobile,
            ),
          ),
          SliverToBoxAdapter(
            child: _buildFilters(isDesktop),
          ),
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              isDesktop ? 60 : 24,
              25,
              isDesktop ? 60 : 24,
              65,
            ),
            sliver: SliverGrid(
              delegate: SliverChildBuilderDelegate(
                    (context, index) {
                  final item = _filteredItems[index];

                  return _GalleryCard(
                    item: item,
                    onTap: () {
                      _openImage(
                        context,
                        item,
                      );
                    },
                  );
                },
                childCount: _filteredItems.length,
              ),
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: isDesktop
                    ? 3
                    : isTablet
                    ? 2
                    : 1,
                crossAxisSpacing: isMobile ? 0 : 20,
                mainAxisSpacing: 20,
                childAspectRatio: isDesktop
                    ? 1.08
                    : isTablet
                    ? 1.0
                    : 0.92,
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: _buildClosingSection(
              isDesktop,
              isMobile,
            ),
          ),
          const SliverToBoxAdapter(
            child: AppFooter(),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(
      bool isDesktop,
      bool isMobile,
      ) {
    return SizedBox(
      height: isDesktop
          ? 500
          : isMobile
          ? 400
          : 440,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            'assets/images/hero_destinations.jpg',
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
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color.fromRGBO(0, 0, 0, 0.18),
                  Color.fromRGBO(0, 0, 0, 0.40),
                  Color.fromRGBO(0, 0, 0, 0.82),
                ],
              ),
            ),
          ),
          Positioned(
            left: isDesktop ? 60 : 24,
            right: isDesktop ? 60 : 24,
            bottom: isDesktop
                ? 65
                : isMobile
                ? 38
                : 48,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'A VISUAL JOURNAL',
                    style: GoogleFonts.manrope(
                      color: AppTheme.softGold,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 2.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'The Gallery',
                    style: GoogleFonts.playfairDisplay(
                      color: Colors.white,
                      fontSize: isDesktop
                          ? 60
                          : isMobile
                          ? 42
                          : 48,
                      fontWeight: FontWeight.w600,
                      height: 1.05,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'A collection of places, moments and landscapes '
                        'that make us want to keep exploring.',
                    style: GoogleFonts.manrope(
                      color: Colors.white.withValues(alpha: 0.86),
                      fontSize: isMobile ? 13 : 14,
                      height: 1.7,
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

  Widget _buildIntro(
      bool isDesktop,
      bool isMobile,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 60 : 24,
        isMobile ? 50 : 70,
        isDesktop ? 60 : 24,
        22,
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRAVEL IN FRAMES',
                  style: GoogleFonts.manrope(
                    color: AppTheme.gold,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Places that stay with you.',
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.charcoal,
                    fontSize: isDesktop
                        ? 40
                        : isMobile
                        ? 30
                        : 34,
                    fontWeight: FontWeight.w600,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: 12),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 700),
                  child: Text(
                    'Explore our visual collection and let your next '
                        'destination find you.',
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 13,
                      height: 1.7,
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (isDesktop)
            Text(
              '${_filteredItems.length.toString().padLeft(2, '0')} MOMENTS',
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.8,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildFilters(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 60 : 24,
        vertical: 5,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: _categories.map((category) {
            final selected = _selectedCategory == category;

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
                  ),
                  child: Text(
                    category,
                    style: GoogleFonts.manrope(
                      color: selected
                          ? Colors.white
                          : AppTheme.charcoal,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildClosingSection(
      bool isDesktop,
      bool isMobile,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 60 : 24,
        10,
        isDesktop ? 60 : 24,
        65,
      ),
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 70 : 28,
          vertical: isMobile ? 42 : 52,
        ),
        decoration: BoxDecoration(
          color: AppTheme.navy,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            Text(
              'KEEP EXPLORING',
              style: GoogleFonts.manrope(
                color: AppTheme.softGold,
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 2.2,
              ),
            ),
            const SizedBox(height: 13),
            Text(
              'Your next view\nis waiting.',
              textAlign: TextAlign.center,
              style: GoogleFonts.playfairDisplay(
                color: Colors.white,
                fontSize: isDesktop ? 40 : 30,
                fontWeight: FontWeight.w600,
                height: 1.18,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Browse destinations and discover a journey worth remembering.',
              textAlign: TextAlign.center,
              style: GoogleFonts.manrope(
                color: Colors.white.withValues(alpha: 0.70),
                fontSize: 13,
                height: 1.7,
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              height: 46,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/destinations',
                  );
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.softGold,
                  side: BorderSide(
                    color: AppTheme.softGold.withValues(alpha: 0.7),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(
                  'EXPLORE DESTINATIONS',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _openImage(
      BuildContext context,
      _GalleryItem item,
      ) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withValues(alpha: 0.90),
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.transparent,
          insetPadding: const EdgeInsets.all(18),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(
                  item.image,
                  fit: BoxFit.contain,
                  errorBuilder: (
                      context,
                      error,
                      stackTrace,
                      ) {
                    return Container(
                      height: 350,
                      color: AppTheme.navy,
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.image_not_supported_outlined,
                        color: Colors.white,
                        size: 50,
                      ),
                    );
                  },
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.45),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    onPressed: () {
                      Navigator.pop(dialogContext);
                    },
                    icon: const Icon(
                      Icons.close_rounded,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 18,
                bottom: 18,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 15,
                    vertical: 11,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.location,
                        style: GoogleFonts.manrope(
                          color: Colors.white.withValues(alpha: 0.75),
                          fontSize: 10,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GalleryCard extends StatefulWidget {
  final _GalleryItem item;
  final VoidCallback onTap;

  const _GalleryCard({
    required this.item,
    required this.onTap,
  });

  @override
  State<_GalleryCard> createState() => _GalleryCardState();
}

class _GalleryCardState extends State<_GalleryCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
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
          duration: const Duration(milliseconds: 220),
          transform: Matrix4.identity()
            ..translateByDouble(
              0.0,
              _isHovered ? -5.0 : 0.0,
              0.0,
              1.0,
            ),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(
                  alpha: _isHovered ? 0.12 : 0.05,
                ),
                blurRadius: _isHovered ? 25 : 14,
                offset: const Offset(0, 9),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(
                widget.item.image,
                fit: BoxFit.cover,
                errorBuilder: (
                    context,
                    error,
                    stackTrace,
                    ) {
                  return Container(
                    color: AppTheme.navy,
                    child: const Icon(
                      Icons.image_not_supported_outlined,
                      color: AppTheme.softGold,
                      size: 50,
                    ),
                  );
                },
              ),
              AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.black.withValues(
                        alpha: _isHovered ? 0.10 : 0.02,
                      ),
                      Colors.black.withValues(
                        alpha: _isHovered ? 0.72 : 0.55,
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 18,
                right: 18,
                bottom: 17,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.item.category.toUpperCase(),
                            style: GoogleFonts.manrope(
                              color: AppTheme.softGold,
                              fontSize: 8,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.5,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            widget.item.title,
                            style: GoogleFonts.playfairDisplay(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            widget.item.location,
                            style: GoogleFonts.manrope(
                              color: Colors.white.withValues(alpha: 0.78),
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.16),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.30),
                        ),
                      ),
                      child: const Icon(
                        Icons.arrow_outward_rounded,
                        color: Colors.white,
                        size: 18,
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
}

class _GalleryItem {
  final String image;
  final String title;
  final String location;
  final String category;

  const _GalleryItem({
    required this.image,
    required this.title,
    required this.location,
    required this.category,
  });
}
