
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/offer.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/pending_coupon.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class OffersScreen extends StatefulWidget {
  const OffersScreen({super.key});

  @override
  State<OffersScreen> createState() => _OffersScreenState();
}

class _OffersScreenState extends State<OffersScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _searchQuery = '';
  List<Offer> _offers = [];
  bool _isLoading = true;
  String? _errorMessage;

  static const String _heroImageUrl =
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=2000&q=85';

  final GlobalKey _offersKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _loadOffers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadOffers() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await ApiService.getOffers();

      if (!mounted) return;

      setState(() {
        _offers = result;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _offers = [];
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  List<Offer> get _filteredOffers {
    final query = _searchQuery.trim().toLowerCase();

    if (query.isEmpty) return _offers;

    return _offers.where((offer) {
      return offer.title.toLowerCase().contains(query) ||
          offer.description.toLowerCase().contains(query) ||
          offer.couponCode.toLowerCase().contains(query) ||
          '${offer.discount}%'.contains(query) ||
          offer.applicableOn.toLowerCase().contains(query);
    }).toList();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  Future<void> _copyCode(Offer offer) async {
    final code = offer.couponCode.trim();

    if (code.isEmpty) {
      _showMessage('Aa offer mate coupon code available nathi.');
      return;
    }

    await Clipboard.setData(ClipboardData(text: code));
    _showMessage('Coupon $code copied successfully!');
  }

  void _applyOffer(Offer offer) {
    final code = offer.couponCode.trim();

    if (code.isEmpty) {
      _showMessage('Aa offer mate coupon code available nathi.');
      return;
    }

    PendingCoupon.set(code);
    Navigator.of(context).pop();

    Navigator.pushNamed(
      context,
      '/packages',
    );
  }

  void _showOfferDialog(Offer offer) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final hasCode = offer.couponCode.trim().isNotEmpty;

        return Dialog(
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(22),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 48,
                        height: 48,
                        decoration: const BoxDecoration(
                          color: AppTheme.cream,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.local_offer_outlined,
                          color: AppTheme.gold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          offer.title,
                          style: GoogleFonts.playfairDisplay(
                            color: AppTheme.charcoal,
                            fontSize: 23,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(dialogContext),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 9,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.gold,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${offer.discount.toStringAsFixed(offer.discount % 1 == 0 ? 0 : 1)}% OFF',
                      style: GoogleFonts.manrope(
                        color: AppTheme.white,
                        fontWeight: FontWeight.w900,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Text(
                    offer.description.isEmpty
                        ? 'Enjoy this special travel offer.'
                        : offer.description,
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 12,
                      height: 1.7,
                    ),
                  ),
                  const SizedBox(height: 20),
                  _detailRow(
                    Icons.category_outlined,
                    'Applicable on',
                    offer.applicableOn.isEmpty
                        ? 'As per offer terms'
                        : offer.applicableOn,
                  ),
                  const SizedBox(height: 12),
                  _detailRow(
                    Icons.event_outlined,
                    'Valid until',
                    offer.validUntil.isEmpty
                        ? 'No expiry date specified'
                        : offer.validUntil,
                  ),
                  if (offer.originalPrice > 0) ...[
                    const SizedBox(height: 12),
                    _detailRow(
                      Icons.sell_outlined,
                      'Original price',
                      _formatPrice(offer.originalPrice, offer.currency),
                    ),
                  ],
                  if (offer.discountedPrice > 0) ...[
                    const SizedBox(height: 12),
                    _detailRow(
                      Icons.savings_outlined,
                      'Offer price',
                      _formatPrice(
                        offer.discountedPrice,
                        offer.currency,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppTheme.cream,
                      borderRadius: BorderRadius.circular(13),
                      border: Border.all(
                        color: AppTheme.lightGrey,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'YOUR COUPON CODE',
                          style: GoogleFonts.manrope(
                            color: AppTheme.grey,
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: SelectableText(
                                hasCode ? offer.couponCode : 'No code available',
                                style: GoogleFonts.manrope(
                                  color: AppTheme.navy,
                                  fontSize: 17,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                            ),
                            if (hasCode)
                              IconButton(
                                tooltip: 'Copy coupon code',
                                onPressed: () async {
                                  await Clipboard.setData(
                                    ClipboardData(
                                      text: offer.couponCode.trim(),
                                    ),
                                  );

                                  if (dialogContext.mounted) {
                                    ScaffoldMessenger.of(context)
                                      ..hideCurrentSnackBar()
                                      ..showSnackBar(
                                        const SnackBar(
                                          content: Text(
                                            'Coupon code copied!',
                                          ),
                                          behavior:
                                          SnackBarBehavior.floating,
                                        ),
                                      );
                                  }
                                },
                                icon: const Icon(
                                  Icons.copy_rounded,
                                  color: AppTheme.navy,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: ElevatedButton.icon(
                      onPressed: hasCode
                          ? () => _applyOffer(offer)
                          : null,
                      icon: const Icon(Icons.local_offer_outlined),
                      label: Text(
                        'APPLY OFFER',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 1,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.navy,
                        foregroundColor: AppTheme.white,
                        disabledBackgroundColor: AppTheme.lightGrey,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    width: double.infinity,
                    height: 44,
                    child: OutlinedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                        Navigator.pushNamed(context, '/packages');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppTheme.navy,
                        side: const BorderSide(color: AppTheme.lightGrey),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        'EXPLORE PACKAGES',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 17, color: AppTheme.gold),
        const SizedBox(width: 10),
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: GoogleFonts.manrope(
              color: AppTheme.charcoal,
              fontSize: 11,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  String _formatPrice(double value, String currency) {
    final amount = value.toStringAsFixed(2);
    final symbol = currency.trim().isEmpty ? '₹' : currency.trim();
    return '$symbol $amount';
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1000;
    final isTablet = width >= 650 && width < 1000;
    final offers = _filteredOffers;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          const SliverToBoxAdapter(
            child: AppHeader(currentPage: 'Offers'),
          ),
          SliverToBoxAdapter(
            child: Container(
              height: isDesktop ? 460 : 410,
              margin: const EdgeInsets.fromLTRB(14, 14, 14, 0),
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(28),
              ),
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.network(
                    _heroImageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      color: AppTheme.navy,
                    ),
                  ),
                  Container(
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                        colors: [
                          Color(0xE607171B),
                          Color(0x9507171B),
                          Color(0x2507171B),
                        ],
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 55 : 25,
                      vertical: 30,
                    ),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 590),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'EXCLUSIVE TRAVEL OFFERS',
                              style: GoogleFonts.manrope(
                                color: AppTheme.softGold,
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                letterSpacing: 2,
                              ),
                            ),
                            const SizedBox(height: 17),
                            Text(
                              'Travel more.\nSpend less.',
                              style: GoogleFonts.playfairDisplay(
                                color: Colors.white,
                                fontSize: isDesktop ? 56 : 42,
                                fontWeight: FontWeight.w600,
                                height: 1.08,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Discover special deals and unlock savings for your next journey.',
                              style: GoogleFonts.manrope(
                                color: Colors.white.withOpacity(0.88),
                                fontSize: 13,
                                height: 1.7,
                              ),
                            ),
                            const SizedBox(height: 23),
                            ElevatedButton.icon(
                              onPressed: () {
                                final target = _offersKey.currentContext;
                                if (target != null) {
                                  Scrollable.ensureVisible(
                                    target,
                                    duration: const Duration(
                                      milliseconds: 500,
                                    ),
                                    curve: Curves.easeOutCubic,
                                  );
                                }
                              },
                              icon: const Icon(
                                Icons.local_offer_outlined,
                                size: 17,
                              ),
                              label: Text(
                                'VIEW ALL OFFERS',
                                style: GoogleFonts.manrope(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: Colors.white,
                                foregroundColor: AppTheme.navy,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 14,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              key: _offersKey,
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 70 : 24,
                30,
                isDesktop ? 70 : 24,
                5,
              ),
              child: TextField(
                controller: _searchController,
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
                decoration: InputDecoration(
                  hintText: 'Search offers, discounts or coupon codes...',
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppTheme.gold,
                  ),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                    onPressed: () {
                      _searchController.clear();
                      setState(() => _searchQuery = '');
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                  filled: true,
                  fillColor: AppTheme.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: AppTheme.lightGrey,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(15),
                    borderSide: const BorderSide(
                      color: AppTheme.lightGrey,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 70 : 24,
                34,
                isDesktop ? 70 : 24,
                18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'TRAVEL BETTER',
                    style: GoogleFonts.manrope(
                      color: AppTheme.gold,
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.8,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Exclusive offers',
                    style: GoogleFonts.playfairDisplay(
                      color: AppTheme.charcoal,
                      fontSize: isDesktop ? 34 : 29,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_isLoading)
            const SliverFillRemaining(
              hasScrollBody: false,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppTheme.gold,
                ),
              ),
            )
          else if (_errorMessage != null)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(35),
                child: Column(
                  children: [
                    const Icon(
                      Icons.cloud_off_rounded,
                      color: AppTheme.gold,
                      size: 42,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Unable to load offers',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 24,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Please check your connection and try again.',
                      style: GoogleFonts.manrope(
                        color: AppTheme.grey,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 15),
                    ElevatedButton.icon(
                      onPressed: _loadOffers,
                      icon: const Icon(Icons.refresh),
                      label: const Text('TRY AGAIN'),
                    ),
                  ],
                ),
              ),
            )
          else if (offers.isEmpty)
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(45),
                  child: Center(
                    child: Text(
                      _searchQuery.isEmpty
                          ? 'No offers available'
                          : 'No offers found',
                      style: GoogleFonts.playfairDisplay(
                        color: AppTheme.charcoal,
                        fontSize: 25,
                      ),
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 70 : 24,
                  5,
                  isDesktop ? 70 : 24,
                  35,
                ),
                sliver: SliverGrid(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final offer = offers[index];

                      return _OfferCard(
                        offer: offer,
                        onTap: () => _showOfferDialog(offer),
                        onCopy: () => _copyCode(offer),
                      );
                    },
                    childCount: offers.length,
                  ),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: isDesktop ? 3 : isTablet ? 2 : 1,
                    crossAxisSpacing: 22,
                    mainAxisSpacing: 22,
                    childAspectRatio: isDesktop ? 0.88 : isTablet ? 0.84 : 0.9,
                  ),
                ),
              ),
          SliverToBoxAdapter(
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                isDesktop ? 70 : 24,
                20,
                isDesktop ? 70 : 24,
                45,
              ),
              child: Container(
                padding: const EdgeInsets.all(28),
                decoration: BoxDecoration(
                  color: AppTheme.navy,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: isDesktop
                    ? Row(
                  children: [
                    const Expanded(
                      child: _BottomOfferText(),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/packages');
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.gold,
                        foregroundColor: AppTheme.white,
                      ),
                      child: const Text('EXPLORE PACKAGES'),
                    ),
                  ],
                )
                    : Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _BottomOfferText(),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.pushNamed(context, '/packages');
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.gold,
                          foregroundColor: AppTheme.white,
                        ),
                        child: const Text('EXPLORE PACKAGES'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SliverToBoxAdapter(child: AppFooter()),
        ],
      ),
    );
  }
}

class _OfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback onTap;
  final VoidCallback onCopy;

  const _OfferCard({
    required this.offer,
    required this.onTap,
    required this.onCopy,
  });

  Widget _offerImage() {
    final image = offer.image.trim();

    if (image.isEmpty) {
      return _fallback();
    }

    if (image.startsWith('http://') || image.startsWith('https://')) {
      return Image.network(
        image,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    return Image.asset(
      image,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() {
    return Container(
      color: AppTheme.tealSoft,
      child: const Center(
        child: Icon(
          Icons.local_offer_outlined,
          color: AppTheme.gold,
          size: 44,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppTheme.white,
      borderRadius: BorderRadius.circular(20),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(color: AppTheme.lightGrey),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    _offerImage(),
                    Container(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.transparent,
                            Color(0x99000000),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      top: 13,
                      left: 13,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.gold,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${offer.discount.toStringAsFixed(offer.discount % 1 == 0 ? 0 : 1)}% OFF',
                          style: GoogleFonts.manrope(
                            color: AppTheme.white,
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 15,
                      right: 15,
                      bottom: 14,
                      child: Text(
                        offer.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.playfairDisplay(
                          color: Colors.white,
                          fontSize: 21,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                flex: 5,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        offer.description.isEmpty
                            ? 'Discover this exclusive travel offer.'
                            : offer.description,
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.manrope(
                          color: AppTheme.grey,
                          fontSize: 11,
                          height: 1.5,
                        ),
                      ),
                      const Spacer(),
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 9,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.cream,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                offer.couponCode.isEmpty
                                    ? 'SPECIAL OFFER'
                                    : offer.couponCode,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.manrope(
                                  color: AppTheme.navy,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 7),
                          IconButton(
                            tooltip: 'Copy coupon code',
                            onPressed: onCopy,
                            icon: const Icon(
                              Icons.copy_rounded,
                              color: AppTheme.navy,
                              size: 19,
                            ),
                          ),
                          Container(
                            width: 32,
                            height: 32,
                            decoration: const BoxDecoration(
                              color: AppTheme.navy,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.arrow_forward_rounded,
                              color: AppTheme.softGold,
                              size: 17,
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
        ),
      ),
    );
  }
}

class _BottomOfferText extends StatelessWidget {
  const _BottomOfferText();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'THE WORLD IS WAITING',
          style: GoogleFonts.manrope(
            color: AppTheme.softGold,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.8,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Turn a great offer\ninto a great journey.',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.white,
            fontSize: 28,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Explore our tour packages and make your next escape memorable.',
          style: GoogleFonts.manrope(
            color: AppTheme.white.withOpacity(0.72),
            fontSize: 11,
            height: 1.6,
          ),
        ),
      ],
    );
  }
}
