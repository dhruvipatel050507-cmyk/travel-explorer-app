
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_session.dart';

class WishlistButton extends StatefulWidget {
  final String itemId;
  final String itemType;
  final double size;

  const WishlistButton({
    super.key,
    required this.itemId,
    required this.itemType,
    this.size = 22,
  });

  @override
  State<WishlistButton> createState() => _WishlistButtonState();
}

class _WishlistButtonState extends State<WishlistButton> {
  bool _isWishlisted = false;
  bool _isLoading = true;
  bool _isProcessing = false;

  String? _wishlistRecordId;

  @override
  void initState() {
    super.initState();
    _loadWishlistStatus();
  }

  // LOAD CURRENT WISHLIST STATUS

  Future<void> _loadWishlistStatus() async {
    if (!AppSession.isLoggedIn || AppSession.userId.isEmpty) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      return;
    }

    try {
      final wishlist = await ApiService.getWishlist(
        AppSession.userId,
      );

      if (!mounted) return;

      final normalizedType = _normalizeType(widget.itemType);

      for (final item in wishlist) {
        final savedType = _normalizeType(item.itemType);

        final sameItem =
            item.itemId.toString() == widget.itemId.toString();

        final sameType = _typesMatch(
          savedType,
          normalizedType,
        );

        if (sameItem && sameType) {
          setState(() {
            _isWishlisted = true;
            _wishlistRecordId = item.id;
            _isLoading = false;
          });

          return;
        }
      }

      setState(() {
        _isWishlisted = false;
        _wishlistRecordId = null;
        _isLoading = false;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  // TOGGLE WISHLIST

  Future<void> _toggleWishlist() async {
    if (_isProcessing) return;

    if (!AppSession.isLoggedIn || AppSession.userId.isEmpty) {
      _showMessage(
        'Please sign in to save items to your wishlist.',
        isError: true,
      );
      return;
    }

    if (!mounted) return;

    setState(() {
      _isProcessing = true;
    });

    try {
      if (_isWishlisted) {
        await _removeFromWishlist();
      } else {
        await _addToWishlist();
      }
    } catch (e) {
      if (mounted) {
        _showMessage(
          _cleanErrorMessage(e),
          isError: true,
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isProcessing = false;
        });
      }
    }
  }

  // ADD TO WISHLIST

  Future<void> _addToWishlist() async {
    final userId = AppSession.userId.trim();

    final normalizedType = _normalizeType(widget.itemType);

    // Use a deterministic ID to help prevent duplicate rows.
    final recordId =
        'wishlist_${userId}_${normalizedType}_${widget.itemId}';

    final createdAt = DateTime.now().toIso8601String();

    final data = {
      'id': recordId,
      'userId': userId,
      'itemId': widget.itemId.toString(),
      'itemType': _displayType(normalizedType),
      'createdAt': createdAt,
    };

    await ApiService.addRecord(
      'Wishlist',
      data,
    );

    if (!mounted) return;

    setState(() {
      _isWishlisted = true;
      _wishlistRecordId = recordId;
    });

    _showMessage('Added to your wishlist');
  }

  // REMOVE FROM WISHLIST

  Future<void> _removeFromWishlist() async {
    if (_wishlistRecordId == null ||
        _wishlistRecordId!.trim().isEmpty) {
      // Refresh from Google Sheets if the record ID is missing.
      await _findWishlistRecord();

      if (!mounted) return;

      if (_wishlistRecordId == null ||
          _wishlistRecordId!.trim().isEmpty) {
        throw Exception('Wishlist item could not be found.');
      }
    }

    final recordId = _wishlistRecordId!;

    await ApiService.deleteRecord(
      'Wishlist',
      recordId,
    );

    if (!mounted) return;

    setState(() {
      _isWishlisted = false;
      _wishlistRecordId = null;
    });

    _showMessage('Removed from your wishlist');
  }

  // FIND EXISTING WISHLIST RECORD

  Future<void> _findWishlistRecord() async {
    final wishlist = await ApiService.getWishlist(
      AppSession.userId,
      true,
    );

    final normalizedType = _normalizeType(widget.itemType);

    for (final item in wishlist) {
      final sameItem =
          item.itemId.toString() == widget.itemId.toString();

      final sameType = _typesMatch(
        _normalizeType(item.itemType),
        normalizedType,
      );

      if (sameItem && sameType) {
        _wishlistRecordId = item.id;
        return;
      }
    }
  }

  // NORMALIZE ITEM TYPES

  String _normalizeType(String type) {
    final value = type
        .trim()
        .toLowerCase()
        .replaceAll('_', '')
        .replaceAll('-', '')
        .replaceAll(' ', '');

    if (value == 'destination' || value == 'destinations') {
      return 'destination';
    }

    if (value == 'hotel' || value == 'hotels') {
      return 'hotel';
    }

    if (value == 'package' ||
        value == 'packages' ||
        value == 'tourpackage' ||
        value == 'tourpackages') {
      return 'package';
    }

    return value;
  }

  bool _typesMatch(String first, String second) {
    return _normalizeType(first) == _normalizeType(second);
  }

  String _displayType(String type) {
    switch (_normalizeType(type)) {
      case 'destination':
        return 'DESTINATION';

      case 'hotel':
        return 'HOTEL';

      case 'package':
        return 'PACKAGE';

      default:
        return type.toUpperCase();
    }
  }

  // SHOW MESSAGE

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Row(
            children: [
              Icon(
                isError
                    ? Icons.error_outline_rounded
                    : (_isWishlisted
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded),
                color: AppTheme.white,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  message,
                  style: GoogleFonts.manrope(
                    color: AppTheme.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          backgroundColor:
          isError ? AppTheme.error : AppTheme.navy,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(milliseconds: 1600),
          margin: const EdgeInsets.all(16),
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  String _cleanErrorMessage(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }

    return message;
  }

  // BUILD WISHLIST BUTTON

  @override
  Widget build(BuildContext context) {
    final buttonSize = widget.size + 22;

    return Material(
      color: AppTheme.white.withValues(alpha: 0.95),
      shape: const CircleBorder(),
      elevation: 0,
      child: InkWell(
        onTap: _isLoading || _isProcessing
            ? null
            : _toggleWishlist,
        customBorder: const CircleBorder(),
        splashColor: AppTheme.gold.withValues(alpha: 0.10),
        highlightColor: AppTheme.gold.withValues(alpha: 0.05),
        child: SizedBox(
          width: buttonSize,
          height: buttonSize,
          child: Center(
            child: _isLoading || _isProcessing
                ? SizedBox(
              width: widget.size * 0.72,
              height: widget.size * 0.72,
              child: const CircularProgressIndicator(
                strokeWidth: 2,
                color: AppTheme.gold,
              ),
            )
                : AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: child,
                );
              },
              child: Icon(
                _isWishlisted
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                key: ValueKey(_isWishlisted),
                size: widget.size,
                color: _isWishlisted
                    ? AppTheme.error
                    : AppTheme.navy,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
