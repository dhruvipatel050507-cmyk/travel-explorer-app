import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/hotel.dart';
import '../theme/app_theme.dart';
import 'wishlist_button.dart';

class HotelCard extends StatelessWidget {
  final Hotel hotel;
  final VoidCallback? onTap;
  final VoidCallback? onWishlistTap;

  const HotelCard({
    super.key,
    required this.hotel,
    this.onTap,
    this.onWishlistTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 620;
    final isTablet = width >= 620 && width < 1000;

    final imageHeight = isMobile
        ? 205.0
        : isTablet
        ? 215.0
        : 225.0;

    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        splashColor: AppTheme.gold.withValues(alpha: 0.07),
        highlightColor: AppTheme.cream.withValues(alpha: 0.35),
        child: Container(
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x0C102A2E),
                blurRadius: 24,
                offset: Offset(0, 9),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildImage(imageHeight),
              _buildContent(isMobile),
            ],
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
                    Colors.black.withValues(alpha: 0.02),
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.38),
                  ],
                  stops: const [
                    0,
                    0.52,
                    1,
                  ],
                ),
              ),
            ),
          ),

          // Wishlist
          Positioned(
            top: 13,
            right: 13,
            child: Material(
              color: AppTheme.white.withValues(alpha: 0.96),
              shape: const CircleBorder(),
              child: onWishlistTap == null
                  ? WishlistButton(
                itemId: hotel.id,
                itemType: 'Hotel',
                size: 19,
              )
                  : InkWell(
                onTap: onWishlistTap,
                customBorder: const CircleBorder(),
                child: const SizedBox(
                  width: 42,
                  height: 42,
                  child: Icon(
                    Icons.favorite_border_rounded,
                    color: AppTheme.charcoal,
                    size: 19,
                  ),
                ),
              ),
            ),
          ),

          // Rating
          Positioned(
            left: 13,
            bottom: 13,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 7,
              ),
              decoration: BoxDecoration(
                color: AppTheme.white.withValues(alpha: 0.96),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.star_rounded,
                    color: AppTheme.gold,
                    size: 15,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    hotel.rating.toStringAsFixed(1),
                    style: GoogleFonts.manrope(
                      color: AppTheme.charcoal,
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Open arrow
          Positioned(
            right: 13,
            bottom: 13,
            child: Container(
              width: 39,
              height: 39,
              decoration: BoxDecoration(
                color: AppTheme.navy,
                shape: BoxShape.circle,
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x26102A2E),
                    blurRadius: 12,
                    offset: Offset(0, 5),
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_outward_rounded,
                color: AppTheme.white,
                size: 18,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageWidget() {
    final image = hotel.image.trim();
    if (image.isEmpty) {
      return _buildPlaceholder();
    }

    if (image.startsWith('http://') ||
        image.startsWith('https://')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.medium,
        loadingBuilder: (
            context,
            child,
            progress,
            ) {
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
      filterQuality: FilterQuality.medium,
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
        width: 23,
        height: 23,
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
            Icons.hotel_rounded,
            size: 43,
            color: AppTheme.navy.withValues(alpha: 0.20),
          ),
          const SizedBox(height: 7),
          Text(
            'Hotel image',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 11,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(bool isMobile) {
    final amenities = hotel.amenities.take(3).toList();

    return Padding(
      padding: EdgeInsets.fromLTRB(
        isMobile ? 17 : 19,
        18,
        isMobile ? 17 : 19,
        18,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Category
          Text(
            'HOTEL',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 9.5,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 6),

          // Hotel name
          Text(
            hotel.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: isMobile ? 20 : 22,
              fontWeight: FontWeight.w700,
              height: 1.15,
            ),
          ),

          const SizedBox(height: 8),

          // Location
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: AppTheme.gold,
                size: 15,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  hotel.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),

          // Amenities
          if (amenities.isNotEmpty) ...[
            const SizedBox(height: 13),
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: amenities
                  .map(_buildAmenity)
                  .toList(),
            ),
          ],

          const SizedBox(height: 15),

          Divider(
            height: 1,
            thickness: 1,
            color: AppTheme.lightGrey,
          ),

          const SizedBox(height: 13),

          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Price
              Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  Text(
                    'STARTING FROM',
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 8.5,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.05,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.end,
                    children: [
                      Text(
                        '₹${hotel.pricePerNight.toStringAsFixed(0)}',
                        style: GoogleFonts.manrope(
                          color: AppTheme.navy,
                          fontSize: 19,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Padding(
                        padding:
                        const EdgeInsets.only(
                          bottom: 2,
                        ),
                        child: Text(
                          '/ night',
                          style: GoogleFonts.manrope(
                            color: AppTheme.grey,
                            fontSize: 10,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),

              const Spacer(),

              // View hotel
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'VIEW',
                    style: GoogleFonts.manrope(
                      color: AppTheme.navy,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Container(
                    width: 28,
                    height: 28,
                    decoration: BoxDecoration(
                      color: AppTheme.cream,
                      borderRadius:
                      BorderRadius.circular(9),
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppTheme.navy,
                      size: 15,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAmenity(String amenity) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 5,
      ),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: AppTheme.lightGrey.withValues(alpha: 0.75),
        ),
      ),
      child: Text(
        amenity,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: GoogleFonts.manrope(
          color: AppTheme.charcoal,
          fontSize: 9.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}