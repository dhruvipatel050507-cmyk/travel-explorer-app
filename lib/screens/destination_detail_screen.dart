import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/destination.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';
import '../widgets/wishlist_button.dart';

class DestinationDetailScreen
    extends StatelessWidget {
  final Destination destination;

  const DestinationDetailScreen({
    super.key,
    required this.destination,
  });

  @override
  Widget build(BuildContext context) {
    final width =
        MediaQuery.of(context).size.width;

    final isDesktop = width >= 1100;
    final isTablet =
        width >= 700 && width < 1100;
    final isMobile = width < 700;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        physics:
        const BouncingScrollPhysics(),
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
              isDesktop,
              isTablet,
              isMobile,
            ),
          ),

          // =====================================================
          // MAIN CONTENT
          // =====================================================

          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints:
                const BoxConstraints(
                  maxWidth: 1240,
                ),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isDesktop
                        ? 60
                        : isTablet
                        ? 38
                        : 20,
                    vertical:
                    isDesktop ? 55 : 38,
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      // QUICK FACTS
                      _buildQuickFacts(
                        isDesktop,
                        isTablet,
                      ),

                      const SizedBox(
                        height: 48,
                      ),

                      // ABOUT + PLAN
                      if (isDesktop)
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 7,
                              child:
                              _buildAboutSection(),
                            ),
                            const SizedBox(
                              width: 50,
                            ),
                            Expanded(
                              flex: 4,
                              child:
                              _buildPlanCard(
                                context,
                              ),
                            ),
                          ],
                        )
                      else ...[
                        _buildAboutSection(),

                        const SizedBox(
                          height: 32,
                        ),

                        _buildPlanCard(
                          context,
                        ),
                      ],

                      const SizedBox(
                        height: 60,
                      ),

                      // WHY VISIT
                      _buildExperienceSection(
                        isMobile,
                      ),

                      const SizedBox(
                        height: 60,
                      ),

                      // CTA
                      _buildBottomCta(
                        context,
                        isMobile,
                      ),

                      const SizedBox(
                        height: 22,
                      ),

                      // BACK
                      _buildBackButton(
                        context,
                      ),

                      const SizedBox(
                        height: 20,
                      ),
                    ],
                  ),
                ),
              ),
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
      bool isDesktop,
      bool isTablet,
      bool isMobile,
      ) {
    final heroHeight = isDesktop
        ? 560.0
        : isTablet
        ? 500.0
        : 430.0;

    return SizedBox(
      height: heroHeight,
      child: Stack(
        fit: StackFit.expand,
        children: [
          // GOOGLE SHEETS IMAGE
          _buildNetworkImage(),



          // OVERLAY
          Container(
            decoration:
            BoxDecoration(
              gradient:
              LinearGradient(
                begin:
                Alignment.topCenter,
                end:
                Alignment.bottomCenter,
                colors: [
                  Colors.black
                      .withOpacity(0.10),
                  Colors.transparent,
                  Colors.black
                      .withOpacity(0.78),
                ],
                stops: const [
                  0,
                  0.42,
                  1,
                ],
              ),
            ),
          ),

          // TOP LEFT BACK BUTTON
          Positioned(
            top: 20,
            left: isMobile
                ? 20
                : 45,
            child: _circleButton(
              icon: Icons
                  .arrow_back_rounded,
              onTap: () {
                Navigator.pop(
                  context,
                );
              },
            ),
          ),

          // ======================================================
// WISHLIST
// ======================================================

          Positioned(
            top: 20,
            right: 20,
            child: WishlistButton(
              itemId: destination.id,
              itemType: 'destination',
              size: 44,
            ),
          ),

          // HERO INFO
          Positioned(
            left: isDesktop
                ? 70
                : isTablet
                ? 42
                : 22,
            right: isDesktop
                ? 70
                : isTablet
                ? 42
                : 22,
            bottom:
            isDesktop ? 55 : 38,
            child: ConstrainedBox(
              constraints:
              const BoxConstraints(
                maxWidth: 900,
              ),
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  if (destination
                      .category
                      .trim()
                      .isNotEmpty)
                    Container(
                      padding:
                      const EdgeInsets
                          .symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration:
                      BoxDecoration(
                        color:
                        AppTheme.gold,
                        borderRadius:
                        BorderRadius
                            .circular(
                          30,
                        ),
                      ),
                      child: Text(
                        destination
                            .category
                            .toUpperCase(),
                        style: GoogleFonts
                            .manrope(
                          color:
                          AppTheme
                              .white,
                          fontSize: 9,
                          fontWeight:
                          FontWeight
                              .w800,
                          letterSpacing:
                          1.4,
                        ),
                      ),
                    ),

                  const SizedBox(
                    height: 15,
                  ),

                  Text(
                    destination.name
                        .isNotEmpty
                        ? destination.name
                        : 'Destination',
                    style: GoogleFonts
                        .playfairDisplay(
                      color:
                      AppTheme.white,
                      fontSize: isDesktop
                          ? 61
                          : isTablet
                          ? 49
                          : 39,
                      fontWeight:
                      FontWeight.w600,
                      height: 1.02,
                    ),
                  ),

                  const SizedBox(
                    height: 11,
                  ),

                  Row(
                    children: [
                      const Icon(
                        Icons
                            .location_on_outlined,
                        color:
                        AppTheme.softGold,
                        size: 18,
                      ),
                      const SizedBox(
                        width: 7,
                      ),
                      Flexible(
                        child: Text(
                          destination
                              .country
                              .isNotEmpty
                              ? destination
                              .country
                              : 'Explore this destination',
                          style:
                          GoogleFonts
                              .manrope(
                            color: AppTheme
                                .white
                                .withOpacity(
                              0.88,
                            ),
                            fontSize: 13,
                            fontWeight:
                            FontWeight
                                .w600,
                          ),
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
    );
  }

  // ============================================================
  // CIRCLE BUTTON
  // ============================================================

  Widget _circleButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.black
            .withOpacity(0.30),
        shape: BoxShape.circle,
        border: Border.all(
          color: Colors.white
              .withOpacity(0.20),
        ),
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(
          icon,
          color: AppTheme.white,
          size: 18,
        ),
      ),
    );
  }

  // ============================================================
  // NETWORK IMAGE
  // ============================================================

  Widget _buildNetworkImage() {
    final imageUrl =
    destination.image.trim();

    if (imageUrl.isEmpty) {
      return Container(
        color: AppTheme.navy,
        child: const Center(
          child: Icon(
            Icons
                .image_not_supported_outlined,
            color: AppTheme.white,
            size: 58,
          ),
        ),
      );
    }

    return Image.network(
      imageUrl,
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
            child:
            CircularProgressIndicator(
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
          color: AppTheme.navy,
          child: Column(
            mainAxisAlignment:
            MainAxisAlignment.center,
            children: [
              const Icon(
                Icons
                    .broken_image_outlined,
                color: Colors.white70,
                size: 50,
              ),
              const SizedBox(
                height: 12,
              ),
              Text(
                'Image unavailable',
                style:
                GoogleFonts.manrope(
                  color:
                  Colors.white70,
                  fontSize: 12,
                  fontWeight:
                  FontWeight.w600,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // ============================================================
  // QUICK FACTS
  // ============================================================

  Widget _buildQuickFacts(
      bool isDesktop,
      bool isTablet,
      ) {
    final facts = [
      _FactItem(
        Icons.star_rounded,
        destination.rating > 0
            ? destination.rating
            .toStringAsFixed(1)
            : '—',
        'Traveller rating',
      ),
      _FactItem(
        Icons.public_rounded,
        destination.country,
        'Country',
      ),
      _FactItem(
        Icons.explore_outlined,
        destination.category,
        'Travel style',
      ),
    ];

    return Container(
      padding: EdgeInsets.all(
        isDesktop ? 23 : 17,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius:
        BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow:
        AppTheme.cardShadow,
      ),
      child: isDesktop
          ? Row(
        children:
        _buildFactChildren(
          facts,
        ),
      )
          : Wrap(
        spacing: 10,
        runSpacing: 12,
        children: facts
            .map(_factCard)
            .toList(),
      ),
    );
  }

  List<Widget> _buildFactChildren(
      List<_FactItem> facts,
      ) {
    final children = <Widget>[];

    for (var i = 0;
    i < facts.length;
    i++) {
      children.add(
        Expanded(
          child: _factCard(
            facts[i],
          ),
        ),
      );

      if (i != facts.length - 1) {
        children.add(
          Container(
            width: 1,
            height: 42,
            margin:
            const EdgeInsets
                .symmetric(
              horizontal: 18,
            ),
            color:
            AppTheme.lightGrey,
          ),
        );
      }
    }

    return children;
  }

  Widget _factCard(
      _FactItem fact,
      ) {
    return Row(
      mainAxisSize:
      MainAxisSize.min,
      children: [
        Container(
          width: 45,
          height: 45,
          decoration:
          BoxDecoration(
            color:
            AppTheme.tealSoft,
            borderRadius:
            BorderRadius.circular(
              13,
            ),
          ),
          child: Icon(
            fact.icon,
            color: AppTheme.navy,
            size: 21,
          ),
        ),

        const SizedBox(
          width: 12,
        ),

        Flexible(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment
                .start,
            children: [
              Text(
                fact.value.isNotEmpty
                    ? fact.value
                    : '—',
                maxLines: 1,
                overflow:
                TextOverflow.ellipsis,
                style: GoogleFonts
                    .manrope(
                  color:
                  AppTheme.charcoal,
                  fontSize: 13,
                  fontWeight:
                  FontWeight.w800,
                ),
              ),

              const SizedBox(
                height: 3,
              ),

              Text(
                fact.label,
                style:
                GoogleFonts.manrope(
                  color:
                  AppTheme.grey,
                  fontSize: 10,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // ABOUT SECTION
  // ============================================================

  Widget _buildAboutSection() {
    final description =
    destination.description
        .trim();

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          'ABOUT THE DESTINATION',
          style: GoogleFonts.manrope(
            color: AppTheme.gold,
            fontSize: 10,
            fontWeight:
            FontWeight.w800,
            letterSpacing: 2.2,
          ),
        ),

        const SizedBox(
          height: 13,
        ),

        Text(
          'A journey worth remembering.',
          style: GoogleFonts
              .playfairDisplay(
            color:
            AppTheme.charcoal,
            fontSize: 37,
            fontWeight:
            FontWeight.w600,
            height: 1.12,
          ),
        ),

        const SizedBox(
          height: 20,
        ),

        Text(
          description.isNotEmpty
              ? description
              : 'Discover unforgettable '
              'landscapes, local culture, '
              'remarkable experiences and '
              'beautiful moments in '
              '${destination.name}.',
          style: GoogleFonts.manrope(
            color: AppTheme.grey,
            fontSize: 14,
            height: 1.9,
          ),
        ),

        const SizedBox(
          height: 25,
        ),

        Container(
          padding:
          const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color:
            AppTheme.tealSoft,
            borderRadius:
            BorderRadius.circular(
              16,
            ),
          ),
          child: Row(
            crossAxisAlignment:
            CrossAxisAlignment
                .start,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration:
                BoxDecoration(
                  color:
                  AppTheme.white,
                  borderRadius:
                  BorderRadius
                      .circular(
                    11,
                  ),
                ),
                child: const Icon(
                  Icons
                      .lightbulb_outline_rounded,
                  color:
                  AppTheme.gold,
                  size: 20,
                ),
              ),
              const SizedBox(
                width: 13,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment
                      .start,
                  children: [
                    Text(
                      'TRAVEL TIP',
                      style: GoogleFonts
                          .manrope(
                        fontSize: 9,
                        fontWeight:
                        FontWeight
                            .w800,
                        letterSpacing:
                        1.4,
                        color:
                        AppTheme.navy,
                      ),
                    ),
                    const SizedBox(
                      height: 5,
                    ),
                    Text(
                      destination.bestTime
                          .trim()
                          .isNotEmpty
                          ? 'Best time to visit: ${destination.bestTime}'
                          : 'Plan your visit according to the season and experiences you want to enjoy.',
                      style:
                      GoogleFonts
                          .manrope(
                        fontSize: 11.5,
                        height: 1.55,
                        color:
                        AppTheme.grey,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PLAN CARD
  // ============================================================

  Widget _buildPlanCard(
      BuildContext context,
      ) {
    return Container(
      padding:
      const EdgeInsets.all(27),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius:
        BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy
                .withOpacity(0.16),
            blurRadius: 30,
            offset:
            const Offset(0, 15),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                decoration:
                BoxDecoration(
                  color: AppTheme.white
                      .withOpacity(
                    0.08,
                  ),
                  borderRadius:
                  BorderRadius.circular(
                    11,
                  ),
                ),
                child: const Icon(
                  Icons
                      .flight_takeoff_rounded,
                  color:
                  AppTheme.softGold,
                  size: 19,
                ),
              ),

              const SizedBox(
                width: 11,
              ),

              Text(
                'PLAN YOUR ESCAPE',
                style:
                GoogleFonts.manrope(
                  color:
                  AppTheme.softGold,
                  fontSize: 9,
                  fontWeight:
                  FontWeight.w800,
                  letterSpacing: 1.8,
                ),
              ),
            ],
          ),

          const SizedBox(
            height: 20,
          ),

          Text(
            'Explore ${destination.name}',
            style: GoogleFonts
                .playfairDisplay(
              color:
              AppTheme.white,
              fontSize: 28,
              fontWeight:
              FontWeight.w600,
              height: 1.1,
            ),
          ),

          const SizedBox(
            height: 25,
          ),

          _infoRow(
            Icons.location_on_outlined,
            destination.country,
          ),

          const SizedBox(
            height: 15,
          ),

          _infoRow(
            Icons.explore_outlined,
            destination.category,
          ),

          const SizedBox(
            height: 15,
          ),

          _infoRow(
            Icons.star_outline_rounded,
            destination.rating > 0
                ? '${destination.rating.toStringAsFixed(1)} traveller rating'
                : 'Rating not available',
          ),

          if (destination
              .priceFrom > 0) ...[
            const SizedBox(
              height: 15,
            ),
            _infoRow(
              Icons
                  .payments_outlined,
              'From ${_priceText()}',
            ),
          ],

          const SizedBox(
            height: 26,
          ),

          SizedBox(
            width: double.infinity,
            child:
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pushNamed(
                  context,
                  '/packages',
                );
              },
              icon: const Icon(
                Icons
                    .arrow_forward_rounded,
                size: 17,
              ),
              label: Text(
                'EXPLORE PACKAGES',
                style: GoogleFonts
                    .manrope(
                  fontSize: 10.5,
                  fontWeight:
                  FontWeight.w800,
                  letterSpacing:
                  1.2,
                ),
              ),
              style:
              ElevatedButton.styleFrom(
                backgroundColor:
                AppTheme.gold,
                foregroundColor:
                AppTheme.white,
                elevation: 0,
                padding:
                const EdgeInsets
                    .symmetric(
                  vertical: 16,
                ),
                shape:
                RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius
                      .circular(
                    11,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PRICE
  // ============================================================

  String _priceText() {
    final currency =
    destination.currency.trim();

    final currencyText =
    currency.isEmpty
        ? '₹'
        : currency;

    return '$currencyText${destination.priceFrom.toStringAsFixed(0)}';
  }

  // ============================================================
  // INFO ROW
  // ============================================================

  Widget _infoRow(
      IconData icon,
      String text,
      ) {
    return Row(
      children: [
        Icon(
          icon,
          color:
          AppTheme.softGold,
          size: 19,
        ),

        const SizedBox(
          width: 12,
        ),

        Expanded(
          child: Text(
            text.trim().isNotEmpty
                ? text
                : 'Not available',
            style: GoogleFonts
                .manrope(
              color: AppTheme.white
                  .withOpacity(0.82),
              fontSize: 13,
              fontWeight:
              FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // WHY VISIT
  // ============================================================

  Widget _buildExperienceSection(
      bool isMobile,
      ) {
    final experiences = [
      (
      Icons.landscape_outlined,
      'Scenic landscapes',
      ),
      (
      Icons.groups_outlined,
      'Local culture',
      ),
      (
      Icons.auto_awesome_outlined,
      'Unique experiences',
      ),
      (
      Icons.photo_camera_outlined,
      'Beautiful photography',
      ),
    ];

    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          'WHY VISIT',
          style: GoogleFonts.manrope(
            color: AppTheme.gold,
            fontSize: 10,
            fontWeight:
            FontWeight.w800,
            letterSpacing: 2.2,
          ),
        ),

        const SizedBox(
          height: 13,
        ),

        Text(
          'Moments that stay with you.',
          style: GoogleFonts
              .playfairDisplay(
            color:
            AppTheme.charcoal,
            fontSize:
            isMobile ? 30 : 36,
            fontWeight:
            FontWeight.w600,
            height: 1.12,
          ),
        ),

        const SizedBox(
          height: 27,
        ),

        Wrap(
          spacing: 12,
          runSpacing: 12,
          children:
          experiences.map(
                (item) {
              return Container(
                padding:
                const EdgeInsets
                    .symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
                decoration:
                BoxDecoration(
                  color:
                  AppTheme.white,
                  borderRadius:
                  BorderRadius
                      .circular(
                    15,
                  ),
                  border: Border.all(
                    color: AppTheme
                        .lightGrey,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors
                          .black
                          .withOpacity(
                        0.025,
                      ),
                      blurRadius: 12,
                      offset:
                      const Offset(
                        0,
                        5,
                      ),
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize:
                  MainAxisSize.min,
                  children: [
                    Container(
                      width: 34,
                      height: 34,
                      decoration:
                      BoxDecoration(
                        color: AppTheme
                            .tealSoft,
                        borderRadius:
                        BorderRadius
                            .circular(
                          10,
                        ),
                      ),
                      child: Icon(
                        item.$1,
                        color:
                        AppTheme
                            .navy,
                        size: 17,
                      ),
                    ),

                    const SizedBox(
                      width: 10,
                    ),

                    Text(
                      item.$2,
                      style:
                      GoogleFonts
                          .manrope(
                        color:
                        AppTheme
                            .charcoal,
                        fontSize: 11.5,
                        fontWeight:
                        FontWeight
                            .w700,
                      ),
                    ),
                  ],
                ),
              );
            },
          ).toList(),
        ),
      ],
    );
  }

  // ============================================================
  // BOTTOM CTA
  // ============================================================

  Widget _buildBottomCta(
      BuildContext context,
      bool isMobile,
      ) {
    return Container(
      width: double.infinity,
      padding:
      EdgeInsets.symmetric(
        horizontal:
        isMobile ? 24 : 35,
        vertical:
        isMobile ? 32 : 40,
      ),
      decoration:
      BoxDecoration(
        color: AppTheme.cream,
        borderRadius:
        BorderRadius.circular(
          22,
        ),
        border: Border.all(
          color: AppTheme.softGold
              .withOpacity(0.45),
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration:
            BoxDecoration(
              color: AppTheme.white,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons
                  .flight_takeoff_rounded,
              color:
              AppTheme.gold,
              size: 22,
            ),
          ),

          const SizedBox(
            height: 16,
          ),

          Text(
            'READY FOR YOUR NEXT JOURNEY?',
            textAlign:
            TextAlign.center,
            style:
            GoogleFonts.manrope(
              color:
              AppTheme.gold,
              fontSize: 10,
              fontWeight:
              FontWeight.w800,
              letterSpacing: 2,
            ),
          ),

          const SizedBox(
            height: 12,
          ),

          Text(
            'Your next story begins here.',
            textAlign:
            TextAlign.center,
            style: GoogleFonts
                .playfairDisplay(
              color:
              AppTheme.charcoal,
              fontSize:
              isMobile ? 28 : 32,
              fontWeight:
              FontWeight.w600,
              height: 1.12,
            ),
          ),

          const SizedBox(
            height: 21,
          ),

          ElevatedButton.icon(
            onPressed: () {
              Navigator.pushNamed(
                context,
                '/packages',
              );
            },
            icon: const Icon(
              Icons
                  .arrow_forward_rounded,
              size: 17,
            ),
            label: Text(
              'DISCOVER TOUR PACKAGES',
              style: GoogleFonts.manrope(
                fontSize: 10.5,
                fontWeight:
                FontWeight.w800,
                letterSpacing: 1.1,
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
              const EdgeInsets
                  .symmetric(
                horizontal: 24,
                vertical: 16,
              ),
              shape:
              RoundedRectangleBorder(
                borderRadius:
                BorderRadius.circular(
                  11,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // BACK BUTTON
  // ============================================================

  Widget _buildBackButton(
      BuildContext context,
      ) {
    return Center(
      child:
      OutlinedButton.icon(
        onPressed: () {
          Navigator.pop(context);
        },
        icon: const Icon(
          Icons.arrow_back_rounded,
          size: 17,
        ),
        label: Text(
          'BACK TO DESTINATIONS',
          style: GoogleFonts.manrope(
            fontSize: 10,
            fontWeight:
            FontWeight.w800,
            letterSpacing: 1,
          ),
        ),
        style:
        OutlinedButton.styleFrom(
          foregroundColor:
          AppTheme.navy,
          side: const BorderSide(
            color:
            AppTheme.lightGrey,
          ),
          padding:
          const EdgeInsets
              .symmetric(
            horizontal: 20,
            vertical: 14,
          ),
          shape:
          RoundedRectangleBorder(
            borderRadius:
            BorderRadius.circular(
              11,
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================
// FACT MODEL
// ============================================================

class _FactItem {
  final IconData icon;
  final String value;
  final String label;

  const _FactItem(
      this.icon,
      this.value,
      this.label,
      );
}