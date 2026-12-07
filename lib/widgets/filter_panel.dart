import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class FilterValues {
  final RangeValues priceRange;
  final String? category;
  final String? location;
  final double? rating;

  const FilterValues({
    required this.priceRange,
    this.category,
    this.location,
    this.rating,
  });

  FilterValues copyWith({
    RangeValues? priceRange,
    String? category,
    String? location,
    double? rating,
  }) {
    return FilterValues(
      priceRange: priceRange ?? this.priceRange,
      category: category ?? this.category,
      location: location ?? this.location,
      rating: rating ?? this.rating,
    );
  }

  bool get hasActiveFilters {
    return category != null ||
        location != null ||
        rating != null ||
        priceRange.start != priceRange.end;
  }
}

class FilterPanel extends StatefulWidget {
  final List<String> categories;
  final List<String> locations;

  final double minPrice;
  final double maxPrice;

  final RangeValues? initialPriceRange;
  final String? initialCategory;
  final String? initialLocation;
  final double? initialRating;

  final bool showPrice;
  final bool showCategory;
  final bool showLocation;
  final bool showRating;

  final ValueChanged<FilterValues>? onApply;
  final VoidCallback? onClear;

  const FilterPanel({
    super.key,
    this.categories = const [],
    this.locations = const [],
    this.minPrice = 0,
    this.maxPrice = 100000,
    this.initialPriceRange,
    this.initialCategory,
    this.initialLocation,
    this.initialRating,
    this.showPrice = true,
    this.showCategory = true,
    this.showLocation = true,
    this.showRating = true,
    this.onApply,
    this.onClear,
  });

  @override
  State<FilterPanel> createState() => _FilterPanelState();
}

class _FilterPanelState extends State<FilterPanel> {
  late RangeValues _priceRange;

  String? _selectedCategory;
  String? _selectedLocation;
  double? _selectedRating;

  @override
  void initState() {
    super.initState();

    final double safeMin = widget.minPrice;
    final double safeMax =
    widget.maxPrice > widget.minPrice
        ? widget.maxPrice
        : widget.minPrice + 1;

    final initial = widget.initialPriceRange;

    if (initial != null) {
      _priceRange = RangeValues(
        initial.start.clamp(safeMin, safeMax),
        initial.end.clamp(safeMin, safeMax),
      );
    } else {
      _priceRange = RangeValues(
        safeMin,
        safeMax,
      );
    }

    _selectedCategory = widget.initialCategory;
    _selectedLocation = widget.initialLocation;
    _selectedRating = widget.initialRating;
  }

  String _formatPrice(double value) {
    if (value >= 100000) {
      return '₹${(value / 100000).toStringAsFixed(1)}L';
    }

    if (value >= 1000) {
      return '₹${(value / 1000).toStringAsFixed(1)}K';
    }

    return '₹${value.toStringAsFixed(0)}';
  }

  void _clearFilters() {
    final double safeMin = widget.minPrice;
    final double safeMax =
    widget.maxPrice > widget.minPrice
        ? widget.maxPrice
        : widget.minPrice + 1;

    setState(() {
      _priceRange = RangeValues(
        safeMin,
        safeMax,
      );

      _selectedCategory = null;
      _selectedLocation = null;
      _selectedRating = null;
    });

    widget.onClear?.call();
  }

  void _applyFilters() {
    final values = FilterValues(
      priceRange: _priceRange,
      category: _selectedCategory,
      location: _selectedLocation,
      rating: _selectedRating,
    );

    widget.onApply?.call(values);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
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
          // ============================================================
          // HEADER
          // ============================================================

          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.tealSoft,
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.tune_rounded,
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
                      'Filter Results',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.navy,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Refine your travel search',
                      style: GoogleFonts.manrope(
                        fontSize: 12.5,
                        color: AppTheme.grey,
                      ),
                    ),
                  ],
                ),
              ),
              TextButton(
                onPressed: _clearFilters,
                child: Text(
                  'Clear All',
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.errorColor,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 22),

          // ============================================================
          // PRICE
          // ============================================================

          if (widget.showPrice) ...[
            _sectionTitle(
              icon: Icons.currency_rupee_rounded,
              title: 'Price Range',
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _priceBadge(
                  _formatPrice(_priceRange.start),
                ),
                Text(
                  'to',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    color: AppTheme.grey,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                _priceBadge(
                  _formatPrice(_priceRange.end),
                ),
              ],
            ),

            const SizedBox(height: 8),

            SliderTheme(
              data: SliderTheme.of(context).copyWith(
                activeTrackColor: AppTheme.gold,
                inactiveTrackColor: AppTheme.lightGrey,
                thumbColor: AppTheme.gold,
                overlayColor: AppTheme.gold.withOpacity(0.12),
                trackHeight: 4,
                rangeThumbShape: const RoundRangeSliderThumbShape(
                  enabledThumbRadius: 8,
                ),
              ),
              child: RangeSlider(
                values: _priceRange,
                min: widget.minPrice,
                max: widget.maxPrice > widget.minPrice
                    ? widget.maxPrice
                    : widget.minPrice + 1,
                onChanged: (RangeValues values) {
                  setState(() {
                    _priceRange = values;
                  });
                },
              ),
            ),

            const SizedBox(height: 18),
          ],

          // ============================================================
          // CATEGORY
          // ============================================================

          if (widget.showCategory && widget.categories.isNotEmpty) ...[
            _sectionTitle(
              icon: Icons.category_outlined,
              title: 'Category',
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: widget.categories.contains(_selectedCategory)
                  ? _selectedCategory
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: 'Select category',
                prefixIcon: const Icon(
                  Icons.explore_outlined,
                  size: 20,
                ),
                filled: true,
                fillColor: AppTheme.surfaceSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppTheme.lightGrey,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppTheme.lightGrey,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppTheme.gold,
                    width: 1.4,
                  ),
                ),
              ),
              items: widget.categories.map((String category) {
                return DropdownMenuItem<String>(
                  value: category,
                  child: Text(
                    category,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: AppTheme.charcoal,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _selectedCategory = value;
                });
              },
            ),

            const SizedBox(height: 18),
          ],

          // ============================================================
          // LOCATION
          // ============================================================

          if (widget.showLocation && widget.locations.isNotEmpty) ...[
            _sectionTitle(
              icon: Icons.location_on_outlined,
              title: 'Location',
            ),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              value: widget.locations.contains(_selectedLocation)
                  ? _selectedLocation
                  : null,
              isExpanded: true,
              decoration: InputDecoration(
                hintText: 'Select location',
                prefixIcon: const Icon(
                  Icons.location_on_outlined,
                  size: 20,
                ),
                filled: true,
                fillColor: AppTheme.surfaceSoft,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppTheme.lightGrey,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppTheme.lightGrey,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: const BorderSide(
                    color: AppTheme.gold,
                    width: 1.4,
                  ),
                ),
              ),
              items: widget.locations.map((String location) {
                return DropdownMenuItem<String>(
                  value: location,
                  child: Text(
                    location,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: AppTheme.charcoal,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                );
              }).toList(),
              onChanged: (String? value) {
                setState(() {
                  _selectedLocation = value;
                });
              },
            ),

            const SizedBox(height: 18),
          ],

          // ============================================================
          // RATING
          // ============================================================

          if (widget.showRating) ...[
            _sectionTitle(
              icon: Icons.star_border_rounded,
              title: 'Minimum Rating',
            ),

            const SizedBox(height: 12),

            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                _ratingChip(0, 'Any'),
                _ratingChip(3, '3+'),
                _ratingChip(4, '4+'),
                _ratingChip(4.5, '4.5+'),
              ],
            ),

            const SizedBox(height: 20),
          ],

          // ============================================================
          // APPLY BUTTON
          // ============================================================

          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: _applyFilters,
              icon: const Icon(
                Icons.check_rounded,
                size: 19,
              ),
              label: Text(
                'Apply Filters',
                style: GoogleFonts.manrope(
                  fontSize: 13.5,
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
        ],
      ),
    );
  }

  // ============================================================
  // SECTION TITLE
  // ============================================================

  Widget _sectionTitle({
    required IconData icon,
    required String title,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 18,
          color: AppTheme.gold,
        ),
        const SizedBox(width: 8),
        Text(
          title,
          style: GoogleFonts.manrope(
            fontSize: 13.5,
            fontWeight: FontWeight.w800,
            color: AppTheme.charcoal,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // PRICE BADGE
  // ============================================================

  Widget _priceBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        text,
        style: GoogleFonts.manrope(
          fontSize: 12,
          fontWeight: FontWeight.w800,
          color: AppTheme.navy,
        ),
      ),
    );
  }

  // ============================================================
  // RATING CHIP
  // ============================================================

  Widget _ratingChip(
      double rating,
      String label,
      ) {
    final bool selected = rating == 0
        ? _selectedRating == null
        : _selectedRating == rating;

    return GestureDetector(
      onTap: () {
        setState(() {
          if (rating == 0) {
            _selectedRating = null;
          } else {
            _selectedRating = rating;
          }
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 13,
          vertical: 9,
        ),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.navy
              : AppTheme.surfaceSoft,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected
                ? AppTheme.navy
                : AppTheme.lightGrey,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (rating > 0) ...[
              Icon(
                Icons.star_rounded,
                size: 15,
                color: selected
                    ? AppTheme.gold
                    : AppTheme.gold,
              ),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: selected
                    ? AppTheme.white
                    : AppTheme.charcoal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}