import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';

class CustomSearchBar extends StatelessWidget {
  final TextEditingController? controller;
  final String hintText;
  final ValueChanged<String>? onChanged;
  final VoidCallback? onTap;
  final VoidCallback? onFilterTap;
  final bool showFilter;
  final bool readOnly;

  const CustomSearchBar({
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
    final isTablet = width >= 600 && width < 1000;

    final double height = isMobile
        ? 56
        : isTablet
        ? 60
        : 64;

    return Container(
      height: height,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(
          isMobile ? 16 : 18,
        ),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: AppTheme.softShadow,
      ),
      child: Row(
        children: [
          // Search icon
          Padding(
            padding: EdgeInsets.only(
              left: isMobile ? 11 : 14,
            ),
            child: Container(
              width: isMobile ? 36 : 40,
              height: isMobile ? 36 : 40,
              decoration: BoxDecoration(
                color: AppTheme.tealSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                Icons.search_rounded,
                color: AppTheme.navy,
                size: isMobile ? 19 : 21,
              ),
            ),
          ),

          const SizedBox(width: 10),

          // Search field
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
                  fontSize: isMobile ? 11.5 : 13,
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
              height: isMobile ? 30 : 34,
              color: AppTheme.lightGrey,
            ),

            const SizedBox(width: 7),

            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: onFilterTap,
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: EdgeInsets.symmetric(
                    horizontal: isMobile ? 8 : 11,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: isMobile ? 36 : 39,
                        height: isMobile ? 36 : 39,
                        decoration: BoxDecoration(
                          color: AppTheme.navy,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.tune_rounded,
                          color: AppTheme.white,
                          size: isMobile ? 17 : 19,
                        ),
                      ),

                      if (!isMobile) ...[
                        const SizedBox(width: 8),
                        Text(
                          'FILTER',
                          style: GoogleFonts.manrope(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1,
                            color: AppTheme.charcoal,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ] else
            SizedBox(
              width: isMobile ? 11 : 15,
            ),
        ],
      ),
    );
  }
}