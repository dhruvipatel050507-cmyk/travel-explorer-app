import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class BookingSummary extends StatelessWidget {
  final String itemName;
  final String? location;
  final String? startDate;
  final String? endDate;
  final int guests;

  final double basePrice;
  final double taxes;
  final double discount;
  final double totalPrice;

  const BookingSummary({
    super.key,
    required this.itemName,
    this.location,
    this.startDate,
    this.endDate,
    this.guests = 1,
    this.basePrice = 0,
    this.taxes = 0,
    this.discount = 0,
    this.totalPrice = 0,
  });

  String _formatPrice(double value) {
    return '₹${value.toStringAsFixed(0)}';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isMobile ? 20 : 24),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: AppTheme.cardShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 22),
          _buildTripDetails(),
          const SizedBox(height: 24),
          _buildPriceDetails(),
          const SizedBox(height: 20),
          _buildTotal(),
        ],
      ),
    );
  }

  // ============================================================
  // HEADER
  // ============================================================

  Widget _buildHeader() {
    return Row(
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.navy,
            borderRadius: BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.receipt_long_rounded,
            color: AppTheme.softGold,
            size: 22,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'BOOKING SUMMARY',
                style: GoogleFonts.manrope(
                  color: AppTheme.gold,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.6,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Review your journey',
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 21,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ============================================================
  // TRIP DETAILS
  // ============================================================

  Widget _buildTripDetails() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppTheme.surfaceSoft,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: Column(
        children: [
          _SummaryRow(
            icon: Icons.explore_outlined,
            label: 'Experience',
            value: itemName,
          ),

          if (location != null && location!.trim().isNotEmpty)
            _SummaryRow(
              icon: Icons.location_on_outlined,
              label: 'Location',
              value: location!,
            ),

          if (startDate != null && startDate!.trim().isNotEmpty)
            _SummaryRow(
              icon: Icons.calendar_today_outlined,
              label: 'Start date',
              value: startDate!,
            ),

          if (endDate != null && endDate!.trim().isNotEmpty)
            _SummaryRow(
              icon: Icons.event_outlined,
              label: 'End date',
              value: endDate!,
            ),

          _SummaryRow(
            icon: Icons.people_outline_rounded,
            label: 'Guests',
            value: '$guests ${guests == 1 ? 'Guest' : 'Guests'}',
            showDivider: false,
          ),
        ],
      ),
    );
  }

  // ============================================================
  // PRICE DETAILS
  // ============================================================

  Widget _buildPriceDetails() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'PRICE DETAILS',
          style: GoogleFonts.manrope(
            color: AppTheme.gold,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.5,
          ),
        ),

        const SizedBox(height: 14),

        _PriceRow(
          label: 'Base price',
          value: _formatPrice(basePrice),
        ),

        const SizedBox(height: 11),

        _PriceRow(
          label: 'Taxes & fees',
          value: _formatPrice(taxes),
        ),

        if (discount > 0) ...[
          const SizedBox(height: 11),

          _PriceRow(
            label: 'Discount',
            value: '-${_formatPrice(discount)}',
            valueColor: AppTheme.successColor,
          ),
        ],
      ],
    );
  }

  // ============================================================
  // TOTAL
  // ============================================================

  Widget _buildTotal() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 17,
      ),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(17),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TOTAL',
                  style: GoogleFonts.manrope(
                    color: AppTheme.softGold,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.5,
                  ),
                ),

                const SizedBox(height: 4),

                Text(
                  'Amount payable',
                  style: GoogleFonts.manrope(
                    color: AppTheme.white.withOpacity(0.68),
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: 16),

          Text(
            _formatPrice(totalPrice),
            style: GoogleFonts.manrope(
              color: AppTheme.white,
              fontSize: 23,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// SUMMARY ROW
// ================================================================

class _SummaryRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final bool showDivider;

  const _SummaryRow({
    required this.icon,
    required this.label,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 11,
      ),
      decoration: showDivider
          ? BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: AppTheme.lightGrey.withOpacity(0.8),
          ),
        ),
      )
          : null,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppTheme.gold,
            size: 17,
          ),

          const SizedBox(width: 10),

          SizedBox(
            width: 82,
            child: Text(
              label,
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),

          const SizedBox(width: 8),

          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ================================================================
// PRICE ROW
// ================================================================

class _PriceRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _PriceRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),

        Text(
          value,
          style: GoogleFonts.manrope(
            color: valueColor ?? AppTheme.charcoal,
            fontSize: 12,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}