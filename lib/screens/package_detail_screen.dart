import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/booking.dart';
import '../models/tour_package.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/wishlist_button.dart';
import 'booking_screen.dart';
import '../utils/app_session.dart';
import '../models/review.dart';
import '../services/api_service.dart';

class PackageDetailScreen extends StatelessWidget {
  final TourPackage package;

  const PackageDetailScreen({
    super.key,
    required this.package,
  });

  // ============================================================
  // IMAGE
  // ============================================================

  Widget _buildImage() {
    final image = package.image.trim();

    if (image.isEmpty) {
      return _buildImagePlaceholder();
    }

    if (image.startsWith('http://') ||
        image.startsWith('https://')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        errorBuilder: (
            context,
            error,
            stackTrace,
            ) {
          return _buildImagePlaceholder();
        },
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (
          context,
          error,
          stackTrace,
          ) {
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
          size: 70,
        ),
      ),
    );
  }

  // ============================================================
  // OPEN BOOKING SCREEN
  // ============================================================

  void _openBooking(BuildContext context) {
    final booking = Booking(
      id: '',
      userId: AppSession.userId,
      itemId: package.id,
      itemType: 'PACKAGE',
      itemName: package.title,
      image: package.image,
      location: package.destination,
      startDate: '',
      endDate: '',
      guests: 1,
      basePrice: package.price,
      taxes: 0,
      discount: 0,
      totalPrice: package.price,
      status: 'Pending',
      paymentStatus: 'Pending',
      bookingReference: '',
      specialRequest: '',
      createdAt: '',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BookingScreen(
          booking: booking,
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

    final isDesktop = width >= 1000;
    final isTablet = width >= 650 && width < 1000;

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
              currentPage: 'Packages',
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
            ),
          ),

          // ======================================================
          // DETAILS
          // ======================================================

          SliverToBoxAdapter(
            child: _buildDetails(
              context,
              isDesktop,
              isTablet,
            ),
          ),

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
      ) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 18,
        18,
        isDesktop ? 70 : 18,
        0,
      ),
      height: isDesktop ? 540 : 410,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        color: AppTheme.tealSoft,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          // IMAGE
          _buildImage(),

          // OVERLAY
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.08),
                  Colors.transparent,
                  Colors.black.withOpacity(0.78),
                ],
              ),
            ),
          ),

          // BACK BUTTON
          Positioned(
            top: 20,
            left: 20,
            child: _HeroCircleButton(
              icon: Icons.arrow_back_rounded,
              onTap: () {
                Navigator.pop(context);
              },
            ),
          ),

          // WISHLIST
          Positioned(
            top: 20,
            right: 20,
            child: WishlistButton(
              itemId: package.id,
              itemType: 'package',
              size: 44,
            ),
          ),

          // HERO CONTENT
          Positioned(
            left: isDesktop ? 55 : 25,
            right: isDesktop ? 55 : 25,
            bottom: isDesktop ? 48 : 30,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.softGold,
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    package.category.toUpperCase(),
                    style: GoogleFonts.manrope(
                      color: AppTheme.navy,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                const SizedBox(height: 13),

                Text(
                  package.title,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.white,
                    fontSize: isDesktop ? 50 : 35,
                    fontWeight: FontWeight.w600,
                    height: 1.08,
                  ),
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: AppTheme.softGold,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        package.destination,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          color: AppTheme.white.withOpacity(0.92),
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 18),
                    const Icon(
                      Icons.schedule_outlined,
                      color: AppTheme.softGold,
                      size: 17,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        package.duration,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          color: AppTheme.white.withOpacity(0.88),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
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
    );
  }

  // ============================================================
  // DETAILS
  // ============================================================

  Widget _buildDetails(
      BuildContext context,
      bool isDesktop,
      bool isTablet,
      ) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 24,
        38,
        isDesktop ? 70 : 24,
        65,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // QUICK INFO
          _buildQuickInfo(
            isDesktop,
          ),

          const SizedBox(height: 40),

          // DESCRIPTION
          _buildSectionLabel(
            'ABOUT THIS JOURNEY',
          ),

          const SizedBox(height: 10),

          Text(
            'An experience worth remembering.',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: isDesktop ? 35 : 28,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 14),

          ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 850,
            ),
            child: Text(
              package.description,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 14,
                height: 1.85,
              ),
            ),
          ),

          const SizedBox(height: 42),

          // TRIP INFORMATION
          _buildSectionLabel(
            'TRIP INFORMATION',
          ),

          const SizedBox(height: 18),

          _buildInformationGrid(
            isDesktop,
          ),

          const SizedBox(height: 45),

          // BOOKING / PRICE
          _buildPriceCard(
            context,
            isDesktop,
          ),

          const SizedBox(height: 28),

          // RATINGS & REVIEWS
          _buildSectionLabel('TRAVELLER REVIEWS'),

          const SizedBox(height: 16),

          PackageReviewsSection(packageId: package.id),

          const SizedBox(height: 35),

          // BACK BUTTON
          Center(
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.pop(context);
              },
              icon: const Icon(
                Icons.arrow_back_rounded,
                size: 17,
              ),
              label: Text(
                'Back to Tour Packages',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppTheme.navy,
                side: const BorderSide(
                  color: AppTheme.lightGrey,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 13,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // SECTION LABEL
  // ============================================================

  Widget _buildSectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        color: AppTheme.gold,
        fontSize: 10,
        fontWeight: FontWeight.w800,
        letterSpacing: 2,
      ),
    );
  }

  // ============================================================
  // QUICK INFO
  // ============================================================

  Widget _buildQuickInfo(bool isDesktop) {
    final items = [
      _QuickInfoData(
        icon: Icons.location_on_outlined,
        title: 'Destination',
        value: package.destination,
      ),
      _QuickInfoData(
        icon: Icons.schedule_outlined,
        title: 'Duration',
        value: package.duration,
      ),
      _QuickInfoData(
        icon: Icons.star_outline_rounded,
        title: 'Rating',
        value: '${package.rating.toStringAsFixed(1)} / 5',
      ),
      _QuickInfoData(
        icon: Icons.category_outlined,
        title: 'Category',
        value: package.category,
      ),
    ];

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isDesktop ? 28 : 20,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(22),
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
      child: isDesktop
          ? Row(
        children: List.generate(
          items.length,
              (index) {
            return Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: _InfoItem(
                      data: items[index],
                    ),
                  ),
                  if (index != items.length - 1)
                    Container(
                      height: 45,
                      width: 1,
                      color: AppTheme.lightGrey,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      )
          : Column(
        children: List.generate(
          items.length,
              (index) {
            return Column(
              children: [
                _InfoItem(
                  data: items[index],
                ),
                if (index != items.length - 1)
                  const Divider(
                    height: 28,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  // ============================================================
  // INFORMATION GRID
  // ============================================================

  Widget _buildInformationGrid(
      bool isDesktop,
      ) {
    final items = [
      {
        'icon': Icons.flight_takeoff_rounded,
        'title': 'Travel Experience',
        'text':
        'A carefully planned travel experience designed for comfort, discovery and memorable moments.',
      },
      {
        'icon': Icons.explore_outlined,
        'title': 'Destination',
        'text':
        'Explore the highlights, atmosphere and unique experiences of ${package.destination}.',
      },
      {
        'icon': Icons.schedule_outlined,
        'title': 'Duration',
        'text':
        'Enjoy a ${package.duration} journey with thoughtfully planned travel experiences.',
      },
      {
        'icon': Icons.auto_awesome_outlined,
        'title': 'Curated Experience',
        'text':
        'A premium travel package designed to make your holiday smoother and more enjoyable.',
      },
    ];

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: isDesktop ? 2 : 1,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
        childAspectRatio: isDesktop ? 3.15 : 2.45,
      ),
      itemBuilder: (context, index) {
        final item = items[index];

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: AppTheme.tealSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  item['icon'] as IconData,
                  color: AppTheme.navy,
                  size: 21,
                ),
              ),
              const SizedBox(width: 15),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item['title'] as String,
                      style: GoogleFonts.manrope(
                        color: AppTheme.charcoal,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      item['text'] as String,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 10.5,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // PRICE CARD
  // ============================================================

  Widget _buildPriceCard(
      BuildContext context,
      bool isDesktop,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isDesktop ? 34 : 25,
      ),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.12),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: isDesktop
          ? Row(
        children: [
          Expanded(
            child: _buildPriceContent(),
          ),
          const SizedBox(width: 30),
          _buildBookingButton(context),
        ],
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildPriceContent(),
          const SizedBox(height: 23),
          SizedBox(
            width: double.infinity,
            child: _buildBookingButton(context),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PRICE CONTENT
  // ============================================================

  Widget _buildPriceContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PACKAGE PRICE',
          style: GoogleFonts.manrope(
            color: AppTheme.softGold,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          '₹${package.price.toStringAsFixed(0)}',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.white,
            fontSize: 38,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          'per person',
          style: GoogleFonts.manrope(
            color: AppTheme.white.withOpacity(0.62),
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BOOKING BUTTON
  // ============================================================

  Widget _buildBookingButton(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: () {
        _openBooking(context);
      },
      icon: const Icon(
        Icons.calendar_month_outlined,
        size: 17,
      ),
      label: Text(
        'Book This Package',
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
          horizontal: 25,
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
// HERO CIRCLE BUTTON
// ==================================================================

class _HeroCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _HeroCircleButton({
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white.withOpacity(0.94),
      shape: const CircleBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(
          width: 44,
          height: 44,
          child: Icon(
            icon,
            color: AppTheme.navy,
            size: 20,
          ),
        ),
      ),
    );
  }
}

// ==================================================================
// QUICK INFO DATA
// ==================================================================

class _QuickInfoData {
  final IconData icon;
  final String title;
  final String value;

  const _QuickInfoData({
    required this.icon,
    required this.title,
    required this.value,
  });
}

// ==================================================================
// INFO ITEM
// ==================================================================

class _InfoItem extends StatelessWidget {
  final _QuickInfoData data;

  const _InfoItem({
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppTheme.tealSoft,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            data.icon,
            color: AppTheme.gold,
            size: 19,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                data.title,
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                data.value,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  color: AppTheme.charcoal,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class PackageReviewsSection extends StatefulWidget {
  final String packageId;

  const PackageReviewsSection({
    super.key,
    required this.packageId,
  });

  @override
  State<PackageReviewsSection> createState() =>
      _PackageReviewsSectionState();
}

class _PackageReviewsSectionState
    extends State<PackageReviewsSection> {
  List<AppReview> _reviews = [];
  bool _loading = true;
  bool _eligible = false;
  bool _alreadyReviewed = false;
  bool _submitting = false;

  double _selectedRating = 5;
  final TextEditingController _reviewController =
  TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadReviews();
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  Future<void> _loadReviews() async {
    if (mounted) {
      setState(() => _loading = true);
    }

    try {
      final reviews = await ApiService.getReviews(
        itemId: widget.packageId,
        itemType: 'PACKAGE',
        forceRefresh: true,
      );

      bool eligible = false;
      bool alreadyReviewed = false;

      if (AppSession.isLoggedIn &&
          AppSession.userId.trim().isNotEmpty) {
        final bookings = await ApiService.getBookings(
          AppSession.userId,
        );

        eligible = bookings.any((booking) {
          return booking.itemId.trim() ==
              widget.packageId.trim() &&
              ['PACKAGE', 'PACKAGES', 'TOURPACKAGE',
                'TOURPACKAGES']
                  .contains(
                booking.itemType.trim().toUpperCase(),
              ) &&
              booking.status.trim().toLowerCase() ==
                  'confirmed';
        });

        alreadyReviewed = reviews.any(
              (review) =>
          review.userId.trim() ==
              AppSession.userId.trim(),
        );
      }

      if (!mounted) return;

      setState(() {
        _reviews = reviews;
        _eligible = eligible;
        _alreadyReviewed = alreadyReviewed;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load package reviews.'),
        ),
      );
    }
  }

  Future<void> _submitReview() async {
    final reviewText = _reviewController.text.trim();

    if (reviewText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please write your review first.'),
        ),
      );
      return;
    }

    setState(() => _submitting = true);

    try {
      final saved = await ApiService.submitReview(
        userId: AppSession.userId,
        itemId: widget.packageId,
        itemType: 'PACKAGE',
        rating: _selectedRating,
        review: reviewText,
      );

      if (!mounted) return;

      if (!saved) {
        throw Exception('Review could not be saved.');
      }

      _reviewController.clear();

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your review has been submitted!'),
        ),
      );

      await _loadReviews();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString().replaceFirst('Exception: ', ''),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  Widget _buildStars(double rating, {double size = 18}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (index) {
        return Icon(
          index < rating.round()
              ? Icons.star_rounded
              : Icons.star_outline_rounded,
          color: AppTheme.gold,
          size: size,
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final average = _reviews.isEmpty
        ? 0.0
        : _reviews.fold<double>(
      0,
          (sum, review) => sum + review.rating,
    ) /
        _reviews.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AppTheme.lightGrey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Guest experiences',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 25,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),

          if (_loading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: CircularProgressIndicator(),
              ),
            )
          else ...[
            Row(
              children: [
                Text(
                  average.toStringAsFixed(1),
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 34,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.navy,
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildStars(average),
                    Text(
                      '${_reviews.length} review${_reviews.length == 1 ? '' : 's'}',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: AppTheme.grey,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            const SizedBox(height: 22),

            if (!AppSession.isLoggedIn)
              const Text(
                  'Login to share your travel experience.')
            else if (!_eligible)
              const Text(
                  'Only guests with a confirmed booking for this package can write a review.')
            else if (_alreadyReviewed)
                const Text(
                    'Thank you! You have already reviewed this package.')
              else
                _buildReviewForm(),

            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 12),

            if (_reviews.isEmpty)
              Text(
                'No reviews yet. Be the first to share your experience after your confirmed trip.',
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 13,
                  height: 1.6,
                ),
              )
            else
              ..._reviews.map((review) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 16),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.ivory,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              'Verified guest',
                              style: GoogleFonts.manrope(
                                fontWeight: FontWeight.w800,
                                fontSize: 12,
                                color: AppTheme.charcoal,
                              ),
                            ),
                          ),
                          _buildStars(
                            review.rating,
                            size: 15,
                          ),
                        ],
                      ),
                      if (review.createdAt.isNotEmpty) ...[
                        const SizedBox(height: 5),
                        Text(
                          review.createdAt.length >= 10
                              ? review.createdAt.substring(0, 10)
                              : review.createdAt,
                          style: GoogleFonts.manrope(
                            fontSize: 10,
                            color: AppTheme.grey,
                          ),
                        ),
                      ],
                      const SizedBox(height: 10),
                      Text(
                        review.review,
                        style: GoogleFonts.manrope(
                          fontSize: 13,
                          height: 1.7,
                          color: AppTheme.charcoal,
                        ),
                      ),
                    ],
                  ),
                );
              }),
          ],
        ],
      ),
    );
  }

  Widget _buildReviewForm() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.ivory,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Write your review',
            style: GoogleFonts.manrope(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: AppTheme.charcoal,
            ),
          ),
          const SizedBox(height: 12),

          Row(
            children: List.generate(5, (index) {
              final rating = index + 1;

              return IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: _submitting
                    ? null
                    : () {
                  setState(() {
                    _selectedRating = rating.toDouble();
                  });
                },
                icon: Icon(
                  rating <= _selectedRating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: AppTheme.gold,
                  size: 30,
                ),
              );
            }),
          ),

          TextField(
            controller: _reviewController,
            enabled: !_submitting,
            maxLines: 4,
            maxLength: 1000,
            decoration: InputDecoration(
              hintText:
              'Tell us about your travel experience...',
              filled: true,
              fillColor: AppTheme.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.lightGrey,
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: AppTheme.lightGrey,
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed:
              _submitting ? null : _submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.navy,
                foregroundColor: AppTheme.white,
                padding: const EdgeInsets.symmetric(
                  vertical: 15,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                ),
              )
                  : const Text('Submit Review'),
            ),
          ),
        ],
      ),
    );
  }
}