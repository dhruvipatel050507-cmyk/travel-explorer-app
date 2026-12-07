import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/tour_package.dart';
import '../theme/app_theme.dart';
import 'wishlist_button.dart';

class PackageCard extends StatelessWidget {
  final TourPackage package;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;
  final bool isWishlisted;

  const PackageCard({
    super.key,
    required this.package,
    this.onTap,
    this.onWishlistTap,
    this.isWishlisted = false,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1000;

    final imageHeight = isMobile
        ? 195.0
        : isTablet
        ? 205.0
        : 215.0;

    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        splashColor: AppTheme.gold.withValues(alpha: 0.08),
        highlightColor: AppTheme.gold.withValues(alpha: 0.04),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
            boxShadow: AppTheme.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(22),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildImage(imageHeight),
                _buildContent(isMobile),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImage(double height) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildImageWidget(),

          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withValues(alpha: 0.10),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.60),
                  ],
                ),
              ),
            ),
          ),

          if (package.category.isNotEmpty)
            Positioned(
              top: 14,
              left: 14,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.white.withValues(alpha: 0.94),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  package.category.toUpperCase(),
                  style: GoogleFonts.manrope(
                    color: AppTheme.navy,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),

          Positioned(
            top: 14,
            right: 14,
            child: onWishlistTap == null
                ? WishlistButton(
              itemId: package.id,
              itemType: 'Package',
              size: 20,
            )
                : Material(
              color: AppTheme.white.withValues(alpha: 0.94),
              shape: const CircleBorder(),
              child: InkWell(
                onTap: onWishlistTap,
                customBorder: const CircleBorder(),
                child: SizedBox(
                  height: 42,
                  width: 42,
                  child: Icon(
                    isWishlisted
                        ? Icons.favorite_rounded
                        : Icons.favorite_border_rounded,
                    color: isWishlisted
                        ? AppTheme.error
                        : AppTheme.charcoal,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),

          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppTheme.white.withValues(alpha: 0.94),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    size: 16,
                    color: AppTheme.gold,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    package.rating.toStringAsFixed(1),
                    style: GoogleFonts.manrope(
                      color: AppTheme.charcoal,
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          Positioned(
            right: 14,
            bottom: 14,
            child: Container(
              height: 40,
              width: 40,
              decoration: const BoxDecoration(
                color: AppTheme.navy,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.arrow_outward_rounded,
                color: AppTheme.white,
                size: 19,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageWidget() {
    // Model field is "image", not "imageUrl".
    final image = package.image.trim();

    if (image.isEmpty) {
      return _buildPlaceholder();
    }

    if (image.startsWith('http://') || image.startsWith('https://')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, progress) {
          if (progress == null) {
            return child;
          }

          return _buildLoading();
        },
        errorBuilder: (_, __, ___) {
          return _buildPlaceholder();
        },
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return _buildPlaceholder();
      },
    );
  }

  Widget _buildLoading() {
    return Container(
      color: AppTheme.cream,
      alignment: Alignment.center,
      child: const SizedBox(
        width: 25,
        height: 25,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppTheme.gold,
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: AppTheme.cream,
      alignment: Alignment.center,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.luggage_rounded,
            size: 46,
            color: AppTheme.navy.withValues(alpha: 0.22),
          ),
          const SizedBox(height: 8),
          Text(
            'Travel package',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isMobile) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 18 : 20,
        18,
        isMobile ? 18 : 20,
        20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'TRAVEL PACKAGE',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            package.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: isMobile ? 21 : 23,
              fontWeight: FontWeight.w700,
              height: 1.18,
            ),
          ),

          const SizedBox(height: 11),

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
                  package.destination,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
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
                color: AppTheme.gold,
                size: 16,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  package.duration,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 17),

          Container(
            height: 1,
            color: AppTheme.lightGrey,
          ),

          const SizedBox(height: 15),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'STARTING FROM',
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '₹${package.price.toStringAsFixed(0)}',
                    style: GoogleFonts.manrope(
                      color: AppTheme.navy,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),

              const Spacer(),

              Text(
                'EXPLORE',
                style: GoogleFonts.manrope(
                  color: AppTheme.navy,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),

              const SizedBox(width: 5),

              const Icon(
                Icons.arrow_forward_rounded,
                color: AppTheme.gold,
                size: 17,
              ),
            ],
          ),
        ],
      ),
    );
  }
}