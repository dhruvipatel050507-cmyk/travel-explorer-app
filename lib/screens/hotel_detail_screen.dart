
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/booking.dart';
import '../models/hotel.dart';
import '../models/review.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_session.dart';
import '../widgets/wishlist_button.dart';
import 'booking_screen.dart';

class HotelDetailScreen extends StatelessWidget {
  final Hotel hotel;

  const HotelDetailScreen({
    super.key,
    required this.hotel,
  });

  String _formatPrice(double price) =>
      '₹${price.toStringAsFixed(0)}';

  String _dateIso(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  void _openBooking(BuildContext context) {
    if (!AppSession.isLoggedIn) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in to book a hotel.'),
        ),
      );
      return;
    }

    final now = DateTime.now();
    final checkIn = DateTime(now.year, now.month, now.day)
        .add(const Duration(days: 1));
    final checkOut = checkIn.add(const Duration(days: 1));

    final price = hotel.pricePerNight;
    final taxes = price * 0.10;

    final booking = Booking(
      id: '',
      userId: AppSession.userId,
      itemId: hotel.id,
      itemType: 'HOTEL',
      itemName: hotel.name,
      image: hotel.image,
      location: hotel.location,
      startDate: _dateIso(checkIn),
      endDate: _dateIso(checkOut),
      guests: 1,
      rooms: 1,
      basePrice: price,
      subtotal: price,
      taxes: taxes,
      discount: 0,
      totalPrice: price + taxes,
      status: 'Pending',
      paymentStatus: 'Pending',
      bookingReference: '',
      specialRequest: '',
      createdAt: '',
    );

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookingScreen(booking: booking),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final wide = width >= 850;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: _buildHero(context, width),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: wide ? 30 : 17,
                    vertical: 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildBreadcrumb(context),
                      const SizedBox(height: 22),
                      _buildHeading(),
                      const SizedBox(height: 22),
                      _buildHighlights(),
                      const SizedBox(height: 30),
                      if (wide)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  _buildAbout(),
                                  const SizedBox(height: 28),
                                  _buildAmenities(),
                                  const SizedBox(height: 28),
                                  _buildPropertyDetails(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 25),
                            Expanded(
                              flex: 4,
                              child: _buildBookingCard(context),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildBookingCard(context),
                            const SizedBox(height: 28),
                            _buildAbout(),
                            const SizedBox(height: 28),
                            _buildAmenities(),
                            const SizedBox(height: 28),
                            _buildPropertyDetails(),
                          ],
                        ),
                      const SizedBox(height: 30),
                      _buildTrustSection(),
                      const SizedBox(height: 30),
                      HotelReviewsSection(hotelId: hotel.id),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
      width < 850 ? _buildBottomBar(context) : null,
    );
  }

  Widget _buildHero(BuildContext context, double width) {
    final height = width >= 850 ? 440.0 : 330.0;

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          _buildImage(width, height),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.45),
                  Colors.transparent,
                  Colors.black.withOpacity(0.72),
                ],
                stops: const [0, 0.38, 1],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: width >= 850 ? 36 : 17,
                vertical: 12,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _heroButton(
                    icon: Icons.arrow_back_rounded,
                    onTap: () => Navigator.pop(context),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.30),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: Colors.white.withOpacity(0.4),
                      ),
                    ),
                    child: Text(
                      'TRAVEL EXPLORER',
                      style: GoogleFonts.manrope(
                        color: Colors.white,
                        fontSize: 10,
                        letterSpacing: 1.4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  Container(
                    height: 44,
                    width: 44,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: Center(
                      child: WishlistButton(
                        itemId: hotel.id,
                        itemType: 'hotel',
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: width >= 850 ? 42 : 20,
            right: width >= 850 ? 42 : 20,
            bottom: 27,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 11,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.gold,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text(
                    hotel.hotelType.isNotEmpty
                        ? hotel.hotelType.toUpperCase()
                        : 'CURATED STAY',
                    style: GoogleFonts.manrope(
                      color: AppTheme.charcoal,
                      fontSize: 9,
                      letterSpacing: 1,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  hotel.name,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: width >= 850 ? 43 : 30,
                    fontWeight: FontWeight.w700,
                    height: 1.15,
                  ),
                ),
                const SizedBox(height: 9),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: Colors.white,
                      size: 17,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        hotel.location,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          color: Colors.white,
                          fontSize: 12,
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

  Widget _heroButton({
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return Container(
      height: 44,
      width: 44,
      decoration: const BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(
          icon,
          color: AppTheme.charcoal,
          size: 21,
        ),
      ),
    );
  }

  Widget _buildImage(double width, double height) {
    final fallback = Container(
      color: const Color(0xFFE9E7DF),
      alignment: Alignment.center,
      child: Icon(
        Icons.hotel_rounded,
        size: 60,
        color: Colors.grey.shade500,
      ),
    );

    final image = hotel.image.trim();

    if (image.isEmpty) return fallback;

    if (image.startsWith('https://') ||
        image.startsWith('http://')) {
      return Image.network(
        image,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => fallback,
      );
    }

    return Image.asset(
      image,
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => fallback,
    );
  }

  Widget _buildBreadcrumb(BuildContext context) {
    return Wrap(
      crossAxisAlignment: WrapCrossAlignment.center,
      spacing: 8,
      children: [
        InkWell(
          onTap: () => Navigator.pop(context),
          child: Text(
            'Hotels',
            style: GoogleFonts.manrope(
              fontSize: 12,
              color: Colors.grey.shade600,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Icon(
          Icons.chevron_right_rounded,
          size: 17,
          color: Colors.grey.shade500,
        ),
        Text(
          hotel.name,
          style: GoogleFonts.manrope(
            fontSize: 12,
            color: AppTheme.charcoal,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _buildHeading() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.star_rounded,
              color: Color(0xFFD5A33D),
              size: 20,
            ),
            const SizedBox(width: 4),
            Text(
              hotel.rating.toStringAsFixed(1),
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal,
                fontSize: 14,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 9),
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.shade400,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 9),
            Expanded(
              child: Text(
                hotel.roomType.isNotEmpty
                    ? hotel.roomType
                    : 'Comfortable accommodation',
                style: GoogleFonts.manrope(
                  color: Colors.grey.shade700,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text(
          'A stay worth remembering.',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.charcoal,
            fontSize: 27,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Discover comfort, thoughtful hospitality and a beautiful '
              'base for exploring your destination.',
          style: GoogleFonts.manrope(
            color: Colors.grey.shade600,
            fontSize: 13,
            height: 1.8,
          ),
        ),
      ],
    );
  }

  Widget _buildHighlights() {
    final highlights = [
      (
      Icons.location_on_outlined,
      'DESTINATION',
      hotel.location.isNotEmpty ? hotel.location : 'Explore the area',
      ),
      (
      Icons.star_outline_rounded,
      'GUEST RATING',
      hotel.rating > 0
          ? '${hotel.rating.toStringAsFixed(1)} / 5'
          : 'Not rated',
      ),
      (
      Icons.bed_outlined,
      'ROOM TYPE',
      hotel.roomType.isNotEmpty ? hotel.roomType : 'Contact property',
      ),
    ];

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 17,
        horizontal: 10,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          for (var i = 0; i < highlights.length; i++) ...[
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 7),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      highlights[i].$1,
                      color: AppTheme.primaryColor,
                      size: 21,
                    ),
                    const SizedBox(height: 9),
                    Text(
                      highlights[i].$2,
                      style: GoogleFonts.manrope(
                        color: Colors.grey.shade500,
                        fontSize: 9,
                        letterSpacing: 0.4,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      highlights[i].$3,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        color: AppTheme.charcoal,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (i < highlights.length - 1)
              Container(
                height: 48,
                width: 1,
                color: Colors.grey.shade200,
              ),
          ],
        ],
      ),
    );
  }

  Widget _section({
    required String eyebrow,
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          eyebrow,
          style: GoogleFonts.manrope(
            color: AppTheme.primaryColor,
            fontSize: 9,
            letterSpacing: 1.5,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          title,
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.charcoal,
            fontSize: 25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        child,
      ],
    );
  }

  Widget _buildAbout() {
    final description = hotel.description.trim().isNotEmpty
        ? hotel.description.trim()
        : 'Enjoy a comfortable stay with convenient access to your '
        'destination. Contact the property for further details '
        'about services, check-in times and room arrangements.';

    return _section(
      eyebrow: 'THE PROPERTY',
      title: 'About this stay',
      child: Text(
        description,
        style: GoogleFonts.manrope(
          color: Colors.grey.shade700,
          fontSize: 13,
          height: 1.9,
        ),
      ),
    );
  }

  Widget _buildAmenities() {
    final amenities = hotel.amenities
        .where((item) => item.trim().isNotEmpty)
        .toList();

    return _section(
      eyebrow: 'COMFORT & CONVENIENCE',
      title: 'Amenities',
      child: amenities.isEmpty
          ? _infoCard(
        'Please contact the property to confirm available amenities.',
      )
          : Wrap(
        spacing: 10,
        runSpacing: 10,
        children: amenities.map((amenity) {
          return Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _amenityIcon(amenity),
                  size: 17,
                  color: AppTheme.primaryColor,
                ),
                const SizedBox(width: 8),
                Text(
                  amenity,
                  style: GoogleFonts.manrope(
                    color: AppTheme.charcoal,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  IconData _amenityIcon(String value) {
    final text = value.toLowerCase();

    if (text.contains('wifi') || text.contains('internet')) {
      return Icons.wifi_rounded;
    }
    if (text.contains('pool')) return Icons.pool_rounded;
    if (text.contains('parking')) return Icons.local_parking_rounded;
    if (text.contains('restaurant') || text.contains('food')) {
      return Icons.restaurant_outlined;
    }
    if (text.contains('gym') || text.contains('fitness')) {
      return Icons.fitness_center_rounded;
    }
    if (text.contains('air') || text.contains('ac')) {
      return Icons.ac_unit_rounded;
    }
    if (text.contains('spa')) return Icons.spa_outlined;
    if (text.contains('bar')) return Icons.local_bar_outlined;
    if (text.contains('breakfast')) {
      return Icons.free_breakfast_outlined;
    }

    return Icons.check_circle_outline_rounded;
  }

  Widget _buildPropertyDetails() {
    return _section(
      eyebrow: 'BEFORE YOU ARRIVE',
      title: 'Property information',
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          children: [
            _propertyRow(
              Icons.hotel_outlined,
              'Property type',
              hotel.hotelType.isNotEmpty ? hotel.hotelType : 'Hotel',
            ),
            _propertyDivider(),
            _propertyRow(
              Icons.bed_outlined,
              'Room category',
              hotel.roomType.isNotEmpty
                  ? hotel.roomType
                  : 'Contact property',
            ),
            _propertyDivider(),
            _propertyRow(
              Icons.groups_outlined,
              'Room capacity',
              'Confirm with property',
            ),
            _propertyDivider(),
            _propertyRow(
              Icons.schedule_rounded,
              'Check-in / check-out',
              'Confirm with property',
            ),
          ],
        ),
      ),
    );
  }

  Widget _propertyDivider() =>
      Divider(height: 1, color: Colors.grey.shade200);

  Widget _propertyRow(
      IconData icon,
      String title,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.all(15),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 19, color: AppTheme.primaryColor),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: GoogleFonts.manrope(
                fontSize: 12,
                color: Colors.grey.shade600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: GoogleFonts.manrope(
                fontSize: 11,
                color: AppTheme.charcoal,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookingCard(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(23),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.045),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'YOUR STAY',
            style: GoogleFonts.manrope(
              color: AppTheme.primaryColor,
              fontSize: 10,
              letterSpacing: 1.5,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  _formatPrice(hotel.pricePerNight),
                  style: GoogleFonts.playfairDisplay(
                    color: AppTheme.charcoal,
                    fontSize: 31,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 5),
                child: Text(
                  '/ night',
                  style: GoogleFonts.manrope(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          Text(
            'Room rate listed by the property',
            style: GoogleFonts.manrope(
              color: Colors.grey.shade600,
              fontSize: 11,
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Divider(),
          ),
          _bookingInfoRow(
            Icons.calendar_month_outlined,
            'Flexible dates',
            'Choose dates next',
          ),
          const SizedBox(height: 15),
          _bookingInfoRow(
            Icons.meeting_room_outlined,
            'Room selection',
            'Choose quantity next',
          ),
          const SizedBox(height: 15),
          _bookingInfoRow(
            Icons.receipt_long_outlined,
            'Price breakdown',
            'Review before payment',
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 53,
            child: ElevatedButton(
              onPressed: () => _openBooking(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Reserve your stay',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Icon(Icons.arrow_forward_rounded, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(height: 13),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.verified_user_outlined,
                color: Colors.grey.shade600,
                size: 15,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  'Review your total before continuing',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    color: Colors.grey.shade600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _bookingInfoRow(
      IconData icon,
      String title,
      String subtitle,
      ) {
    return Row(
      children: [
        Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: AppTheme.primaryColor,
            size: 18,
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.charcoal,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  color: Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTrustSection() {
    return Container(
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEFE7),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 43,
            width: 43,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              Icons.travel_explore_rounded,
              color: AppTheme.primaryColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Travel with confidence',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Check your travel dates, guest capacity and final '
                      'price before proceeding. Availability must be '
                      'confirmed with the property.',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: Colors.grey.shade700,
                    height: 1.7,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        message,
        style: GoogleFonts.manrope(
          color: Colors.grey.shade600,
          fontSize: 12,
          height: 1.7,
        ),
      ),
    );
  }

  Widget _buildBottomBar(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 15,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _formatPrice(hotel.pricePerNight),
                    style: GoogleFonts.manrope(
                      fontSize: 19,
                      fontWeight: FontWeight.w900,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  Text(
                    'per night',
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: SizedBox(
                height: 49,
                child: ElevatedButton(
                  onPressed: () => _openBooking(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: Text(
                    'Reserve your stay',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ============================================================
// HOTEL REVIEWS
// ============================================================

class HotelReviewsSection extends StatefulWidget {
  final String hotelId;

  const HotelReviewsSection({
    super.key,
    required this.hotelId,
  });

  @override
  State<HotelReviewsSection> createState() =>
      _HotelReviewsSectionState();
}

class _HotelReviewsSectionState extends State<HotelReviewsSection> {
  List<AppReview> _reviews = [];

  bool _loading = true;
  bool _canReview = false;
  bool _alreadyReviewed = false;
  bool _submitting = false;

  double _averageRating = 0;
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
      final results = await Future.wait([
        ApiService.getReviews(
          itemId: widget.hotelId,
          itemType: 'HOTEL',
          forceRefresh: true,
        ),
        ApiService.getBookings(AppSession.userId),
      ]);

      final reviews = results[0] as List<AppReview>;
      final bookings = results[1] as List<Booking>;

      final userId = AppSession.userId.trim();

      final eligible = userId.isNotEmpty &&
          bookings.any((booking) {
            return booking.itemId.trim() == widget.hotelId.trim() &&
                booking.itemType.trim().toUpperCase() == 'HOTEL' &&
                booking.status.trim().toLowerCase() == 'confirmed';
          });

      final alreadyReviewed = userId.isNotEmpty &&
          reviews.any(
                (review) => review.userId.trim() == userId,
          );

      final average = reviews.isEmpty
          ? 0.0
          : reviews.fold<double>(
        0,
            (total, review) => total + review.rating,
      ) /
          reviews.length;

      if (!mounted) return;

      setState(() {
        _reviews = reviews;
        _canReview = eligible;
        _alreadyReviewed = alreadyReviewed;
        _averageRating = average;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() => _loading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not load reviews. Please try again.',
          ),
        ),
      );
    }
  }

  Future<void> _submitReview() async {
    if (!AppSession.isLoggedIn) {
      _showMessage('Please log in to submit a review.');
      return;
    }

    if (_reviewController.text.trim().isEmpty) {
      _showMessage('Please write your review first.');
      return;
    }

    if (!_canReview) {
      _showMessage(
        'A confirmed booking is required to review this hotel.',
      );
      return;
    }

    if (_alreadyReviewed) {
      _showMessage('You have already reviewed this hotel.');
      return;
    }

    setState(() => _submitting = true);

    try {
      final saved = await ApiService.submitReview(
        userId: AppSession.userId,
        itemId: widget.hotelId,
        itemType: 'HOTEL',
        rating: _selectedRating,
        review: _reviewController.text.trim(),
      );

      if (!mounted) return;

      if (!saved) {
        throw Exception(
          'Review could not be saved. Please try again.',
        );
      }

      _reviewController.clear();

      _showMessage('Your review was submitted successfully.');

      await _loadReviews();
    } catch (error) {
      if (!mounted) return;

      _showMessage(
        error.toString().replaceFirst('Exception: ', ''),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'GUEST EXPERIENCES',
          style: GoogleFonts.manrope(
            color: AppTheme.primaryColor,
            fontSize: 9,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 7),
        Text(
          'Ratings & Reviews',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.charcoal,
            fontSize: 25,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 16),
        _buildRatingSummary(),
        const SizedBox(height: 20),
        if (_loading)
          const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: CircularProgressIndicator(),
            ),
          )
        else ...[
          _buildReviewForm(),
          const SizedBox(height: 20),
          if (_reviews.isEmpty)
            _infoMessage(
              'No reviews yet. Guest experiences will appear here.',
            )
          else
            ..._reviews.map(_buildReviewCard),
        ],
      ],
    );
  }

  Widget _buildRatingSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Column(
            children: [
              Text(
                _reviews.isEmpty
                    ? '—'
                    : _averageRating.toStringAsFixed(1),
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 36,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Row(
                children: List.generate(
                  5,
                      (index) => Icon(
                    index < _averageRating.round()
                        ? Icons.star_rounded
                        : Icons.star_outline_rounded,
                    size: 17,
                    color: const Color(0xFFD5A33D),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _reviews.isEmpty
                      ? 'Be the first to share your experience'
                      : 'Guest feedback',
                  style: GoogleFonts.manrope(
                    color: AppTheme.charcoal,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${_reviews.length} '
                      '${_reviews.length == 1 ? 'review' : 'reviews'}',
                  style: GoogleFonts.manrope(
                    color: Colors.grey.shade600,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewForm() {
    if (!AppSession.isLoggedIn) {
      return _infoMessage(
        'Sign in to share your experience. Only guests with a '
            'confirmed booking can submit a review.',
      );
    }

    if (_alreadyReviewed) {
      return _infoMessage(
        'You have already reviewed this hotel. Thank you!',
      );
    }

    if (!_canReview) {
      return _infoMessage(
        'A confirmed booking for this hotel is required before '
            'you can write a review.',
      );
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFEDEFE7),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Share your experience',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'How was your stay?',
            style: GoogleFonts.manrope(
              color: Colors.grey.shade700,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: List.generate(5, (index) {
              final star = index + 1;

              return IconButton(
                onPressed: _submitting
                    ? null
                    : () => setState(
                      () => _selectedRating = star.toDouble(),
                ),
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  star <= _selectedRating
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  color: const Color(0xFFD5A33D),
                  size: 31,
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
              hintText: 'Tell other travellers about your stay...',
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              onPressed: _submitting ? null : _submitReview,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _submitting
                  ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : Text(
                'Submit review',
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReviewCard(AppReview review) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Verified guest',
                  style: GoogleFonts.manrope(
                    color: AppTheme.charcoal,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              ...List.generate(
                5,
                    (index) => Icon(
                  index < review.rating.round()
                      ? Icons.star_rounded
                      : Icons.star_outline_rounded,
                  size: 16,
                  color: const Color(0xFFD5A33D),
                ),
              ),
            ],
          ),
          if (review.createdAt.isNotEmpty) ...[
            const SizedBox(height: 5),
            Text(
              _formatReviewDate(review.createdAt),
              style: GoogleFonts.manrope(
                color: Colors.grey.shade500,
                fontSize: 10,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Text(
            review.review,
            style: GoogleFonts.manrope(
              color: Colors.grey.shade700,
              fontSize: 12,
              height: 1.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Text(
        message,
        style: GoogleFonts.manrope(
          color: Colors.grey.shade600,
          fontSize: 12,
          height: 1.7,
        ),
      ),
    );
  }

  String _formatReviewDate(String value) {
    final date = DateTime.tryParse(value);

    if (date == null) return value;

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }
}
