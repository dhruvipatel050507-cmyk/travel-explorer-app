import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/booking.dart';
import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'trips_screen.dart';

class BookingSuccessScreen extends StatelessWidget {
  final Booking booking;

  const BookingSuccessScreen({
    super.key,
    required this.booking,
  });

  String _displayValue(String value) {
    final trimmed = value.trim();
    return trimmed.isEmpty ? 'Not provided' : trimmed;
  }

  String _formatDate(String value) {
    final trimmed = value.trim();

    if (trimmed.isEmpty) {
      return 'Not provided';
    }

    final parsed = DateTime.tryParse(trimmed);

    if (parsed == null) {
      return trimmed;
    }

    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${parsed.day.toString().padLeft(2, '0')} '
        '${months[parsed.month - 1]} '
        '${parsed.year}';
  }

  bool get _isHotel =>
      booking.itemType.trim().toUpperCase() == 'HOTEL';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      appBar: AppBar(
        backgroundColor: AppTheme.ivory,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Text(
          'Booking Confirmation',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.charcoal,
            fontSize: 23,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 950;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: isDesktop ? 40 : 18,
                vertical: 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1180,
                  ),
                  child: Column(
                    children: [
                      _buildSuccessHeader(),
                      const SizedBox(height: 22),
                      if (isDesktop)
                        Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: Column(
                                children: [
                                  _buildExperienceCard(),
                                  const SizedBox(height: 18),
                                  _buildTravellerCard(),
                                  const SizedBox(height: 18),
                                  _buildAddressCard(),
                                  const SizedBox(height: 18),
                                  _buildEmergencyCard(),
                                ],
                              ),
                            ),
                            const SizedBox(width: 22),
                            Expanded(
                              flex: 4,
                              child: Column(
                                children: [
                                  _buildBookingDetailsCard(),
                                  const SizedBox(height: 18),
                                  _buildPaymentCard(),
                                ],
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildExperienceCard(),
                            const SizedBox(height: 18),
                            _buildTravellerCard(),
                            const SizedBox(height: 18),
                            _buildAddressCard(),
                            const SizedBox(height: 18),
                            _buildEmergencyCard(),
                            const SizedBox(height: 18),
                            _buildBookingDetailsCard(),
                            const SizedBox(height: 18),
                            _buildPaymentCard(),
                          ],
                        ),
                      const SizedBox(height: 24),
                      _buildActions(context),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildSuccessHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 28,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        children: [
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: AppTheme.successColor.withOpacity(0.12),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.check_rounded,
              color: AppTheme.successColor,
              size: 38,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Booking Confirmed!',
            textAlign: TextAlign.center,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Your travel experience has been successfully booked.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 18),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 11,
            ),
            decoration: BoxDecoration(
              color: AppTheme.cream,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'Booking Reference: ${_displayValue(booking.bookingReference)}',
              style: GoogleFonts.manrope(
                color: AppTheme.navy,
                fontSize: 13,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceCard() {
    final image = booking.image.trim();

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: SizedBox(
              height: 220,
              width: double.infinity,
              child: image.isNotEmpty
                  ? Image.network(
                image,
                fit: BoxFit.cover,
                errorBuilder:
                    (context, error, stackTrace) {
                  return _imagePlaceholder();
                },
              )
                  : _imagePlaceholder(),
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.softGold,
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  _isHotel ? 'HOTEL STAY' : 'TOUR PACKAGE',
                  style: GoogleFonts.manrope(
                    color: AppTheme.charcoal,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            booking.itemName,
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 25,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 7),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppTheme.grey,
                size: 18,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  _displayValue(booking.location),
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 13,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTravellerCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
            icon: Icons.person_outline_rounded,
            title: 'Traveller Information',
            subtitle: 'Primary traveller details',
          ),
          const SizedBox(height: 20),
          _infoRow(
            icon: Icons.person_outline_rounded,
            label: 'Full Name',
            value: _displayValue(booking.travellerName),
          ),
          _infoRow(
            icon: Icons.email_outlined,
            label: 'Email',
            value: _displayValue(booking.travellerEmail),
          ),
          _infoRow(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: _displayValue(booking.travellerPhone),
          ),
          _infoRow(
            icon: Icons.calendar_month_outlined,
            label: 'Date of Birth',
            value: _formatDate(booking.dateOfBirth),
          ),
          _infoRow(
            icon: Icons.wc_outlined,
            label: 'Gender',
            value: _displayValue(booking.gender),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildAddressCard() {
    final addressParts = [
      booking.address.trim(),
      booking.city.trim(),
      booking.state.trim(),
      booking.country.trim(),
      booking.pincode.trim(),
    ].where((item) => item.isNotEmpty).toList();

    final fullAddress = addressParts.isEmpty
        ? 'Not provided'
        : addressParts.join(', ');

    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
            icon: Icons.location_on_outlined,
            title: 'Address Information',
            subtitle: 'Traveller contact address',
          ),
          const SizedBox(height: 20),
          _infoRow(
            icon: Icons.home_outlined,
            label: 'Address',
            value: fullAddress,
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildEmergencyCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
            icon: Icons.contact_emergency_outlined,
            title: 'Emergency Contact',
            subtitle: 'Emergency contact for this trip',
          ),
          const SizedBox(height: 20),
          _infoRow(
            icon: Icons.person_outline_rounded,
            label: 'Contact Name',
            value: _displayValue(
              booking.emergencyContactName,
            ),
          ),
          _infoRow(
            icon: Icons.phone_in_talk_outlined,
            label: 'Contact Phone',
            value: _displayValue(
              booking.emergencyContactPhone,
            ),
            showDivider: false,
          ),
        ],
      ),
    );
  }

  Widget _buildBookingDetailsCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _cardTitle(
            icon: Icons.receipt_long_outlined,
            title: 'Booking Details',
            subtitle: 'Your confirmed travel information',
          ),
          const SizedBox(height: 20),
          _infoRow(
            icon: Icons.confirmation_number_outlined,
            label: 'Reference',
            value: _displayValue(
              booking.bookingReference,
            ),
          ),
          _infoRow(
            icon: Icons.location_on_outlined,
            label: 'Destination',
            value: _displayValue(booking.location),
          ),
          _infoRow(
            icon: Icons.login_rounded,
            label: _isHotel
                ? 'Check-in'
                : 'Travel Date',
            value: _formatDate(booking.startDate),
          ),
          if (_isHotel)
            _infoRow(
              icon: Icons.logout_rounded,
              label: 'Check-out',
              value: _formatDate(booking.endDate),
            ),
          _infoRow(
            icon: Icons.people_outline_rounded,
            label: 'Guests',
            value: '${booking.guests}',
          ),
          if (booking.specialRequest.trim().isNotEmpty)
            _infoRow(
              icon: Icons.notes_outlined,
              label: 'Special Request',
              value: booking.specialRequest,
              showDivider: false,
            )
          else
            const SizedBox(height: 2),
        ],
      ),
    );
  }

  Widget _buildPaymentCard() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Summary',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.white,
              fontSize: 23,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 20),
          _darkInfoRow(
            'Booking Amount',
            '₹${booking.totalPrice.toStringAsFixed(0)}',
          ),
          const SizedBox(height: 8),
          _darkInfoRow(
            'Payment Status',
            _displayValue(booking.paymentStatus),
          ),
          const SizedBox(height: 16),
          Divider(
            color: AppTheme.white.withOpacity(0.18),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Icon(
                Icons.verified_rounded,
                color: AppTheme.successColor,
                size: 20,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Payment successfully completed.',
                  style: GoogleFonts.manrope(
                    color: AppTheme.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildActions(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final stacked = constraints.maxWidth < 600;

        if (stacked) {
          return Column(
            children: [
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeScreen(),
                      ),
                          (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.home_outlined,
                  ),
                  label: Text(
                    'Back to Home',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.navy,
                    foregroundColor: AppTheme.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TripsScreen(),
                      ),
                          (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.luggage_outlined,
                  ),
                  label: Text(
                    'View My Trips',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.navy,
                    side: BorderSide(
                      color: AppTheme.navy,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ],
          );
        }

        return Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const HomeScreen(),
                      ),
                          (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.home_outlined,
                  ),
                  label: Text(
                    'Back to Home',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.navy,
                    foregroundColor: AppTheme.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: SizedBox(
                height: 52,
                child: OutlinedButton.icon(
                  onPressed: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const TripsScreen(),
                      ),
                          (route) => false,
                    );
                  },
                  icon: const Icon(
                    Icons.luggage_outlined,
                  ),
                  label: Text(
                    'View My Trips',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppTheme.navy,
                    side: BorderSide(
                      color: AppTheme.navy,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15),
                    ),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _card({
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: AppTheme.cardShadow,
      ),
      child: child,
    );
  }

  Widget _cardTitle({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 42,
          height: 42,
          decoration: BoxDecoration(
            color: AppTheme.navy.withOpacity(0.08),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: AppTheme.navy,
            size: 21,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _infoRow({
    required IconData icon,
    required String label,
    required String value,
    bool showDivider = true,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 12,
      ),
      decoration: showDivider
          ? BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.lightGrey,
          ),
        ),
      )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: AppTheme.grey,
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 125,
            child: Text(
              label,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal,
                fontSize: 13,
                fontWeight: FontWeight.w700,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _darkInfoRow(
      String label,
      String value,
      ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(
              color: AppTheme.white.withOpacity(0.68),
              fontSize: 12,
            ),
          ),
        ),
        Text(
          value,
          style: GoogleFonts.manrope(
            color: AppTheme.white,
            fontSize: 13,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _imagePlaceholder() {
    return Container(
      color: AppTheme.cream,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        size: 52,
        color: AppTheme.grey,
      ),
    );
  }
}