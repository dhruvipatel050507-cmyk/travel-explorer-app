import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/offer.dart';
import '../theme/app_theme.dart';

class OfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback? onTap;

  const OfferCard({
    super.key,
    required this.offer,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    final isMobile = width < 600;
    final isTablet = width >= 600 && width < 1000;

    final imageHeight = isMobile
        ? 185.0
        : isTablet
        ? 200.0
        : 210.0;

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
                    Colors.transparent,
                    Colors.transparent,
                    Colors.black.withValues(alpha: 0.64),
                  ],
                ),
              ),
            ),
          ),

          Positioned(
            top: 14,
            left: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 11,
                vertical: 8,
              ),
              decoration: BoxDecoration(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.local_offer_rounded,
                    color: AppTheme.gold,
                    size: 15,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${offer.discount}% OFF',
                    style: GoogleFonts.manrope(
                      color: AppTheme.white,
                      fontSize: 11,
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
    final image = offer.image.trim();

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
            Icons.local_offer_rounded,
            size: 44,
            color: AppTheme.navy.withValues(alpha: 0.22),
          ),
          const SizedBox(height: 8),
          Text(
            'Travel offer',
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
        19,
        isMobile ? 18 : 20,
        20,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'LIMITED TIME OFFER',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 10,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.5,
            ),
          ),

          const SizedBox(height: 7),

          Text(
            offer.title,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: isMobile ? 21 : 23,
              fontWeight: FontWeight.w700,
              height: 1.18,
            ),
          ),

          if (offer.description.isNotEmpty) ...[
            const SizedBox(height: 9),
            Text(
              offer.description,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ],

          if (offer.discountedPrice > 0 ||
              offer.originalPrice > 0) ...[
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                if (offer.discountedPrice > 0)
                  Text(
                    '₹${offer.discountedPrice.toStringAsFixed(0)}',
                    style: GoogleFonts.manrope(
                      color: AppTheme.navy,
                      fontSize: 23,
                      fontWeight: FontWeight.w800,
                    ),
                  ),

                if (offer.originalPrice > 0) ...[
                  const SizedBox(width: 9),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '₹${offer.originalPrice.toStringAsFixed(0)}',
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 12,
                        decoration: TextDecoration.lineThrough,
                        decorationThickness: 1.5,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],

          if (offer.couponCode.isNotEmpty) ...[
            const SizedBox(height: 16),
            _buildCoupon(),
          ],

          if (offer.validUntil != null) ...[
            const SizedBox(height: 13),
            Row(
              children: [
                const Icon(
                  Icons.schedule_outlined,
                  color: AppTheme.gold,
                  size: 15,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Valid until ${offer.validUntil}',
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildCoupon() {
    return Container(
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(
          color: AppTheme.gold.withValues(alpha: 0.20),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: AppTheme.navy,
              borderRadius: BorderRadius.circular(9),
            ),
            child: const Icon(
              Icons.confirmation_number_outlined,
              color: AppTheme.gold,
              size: 17,
            ),
          ),

          const SizedBox(width: 10),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  offer.couponCode,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    color: AppTheme.navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Coupon code',
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 8),

          Text(
            'USE CODE',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 0.8,
            ),
          ),
        ],
      ),
    );
  }
}