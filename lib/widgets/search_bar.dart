import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class SearchBarWidget extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final bool showFilter;
  final bool readOnly;

  const SearchBarWidget({
    super.key,
    this.controller,
    this.hintText = 'Search destinations, hotels...',
    this.onChanged,
    this.onTap,
    this.onFilterTap,
    this.showFilter = false,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isMobile = width < 600;

    return Container(
      height: isMobile ? 56 : 62,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          const SizedBox(width: 12),

          // Search icon
          Container(
            width: isMobile ? 36 : 39,
            height: isMobile ? 36 : 39,
            decoration: BoxDecoration(
              color: AppTheme.tealSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.search_rounded,
              color: AppTheme.navy,
              size: 20,
            ),
          ),

          const SizedBox(width: 10),

          // Text field
          Expanded(
            child: TextField(
              controller: controller,
              readOnly: readOnly,
              onTap: onTap,
              onChanged: onChanged,
              textInputAction: TextInputAction.search,
              textAlignVertical: TextAlignVertical.center,
              cursorColor: AppTheme.navy,
              style: GoogleFonts.manrope(
                fontSize: isMobile ? 12 : 13,
                fontWeight: FontWeight.w600,
                color: AppTheme.charcoal,
              ),
              decoration: InputDecoration(
                hintText: hintText,
                hintStyle: GoogleFonts.manrope(
                  fontSize: isMobile ? 11.5 : 12.5,
                  fontWeight: FontWeight.w400,
                  color: AppTheme.grey,
                ),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                disabledBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
              ),
            ),
          ),

          // Filter
          if (showFilter) ...[
            Container(
              width: 1,
              height: 32,
              color: AppTheme.lightGrey,
            ),
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: Material(
                color: AppTheme.navy,
                borderRadius: BorderRadius.circular(12),
                child: InkWell(
                  onTap: onFilterTap,
                  borderRadius: BorderRadius.circular(12),
                  child: const SizedBox(
                    width: 40,
                    height: 40,
                    child: Icon(
                      Icons.tune_rounded,
                      color: AppTheme.white,
                      size: 18,
                    ),
                  ),
                ),
              ),
            ),
          ] else
            const SizedBox(width: 12),
        ],
      ),
    );
  }
}