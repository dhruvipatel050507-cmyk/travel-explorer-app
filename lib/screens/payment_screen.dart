import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/booking.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'booking_success_screen.dart';

class PaymentScreen extends StatefulWidget {
  final Booking booking;

  const PaymentScreen({
    super.key,
    required this.booking,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  String _selectedMethod = 'UPI';
  String? _selectedBank;
  bool _isProcessing = false;

  final _upiController = TextEditingController();
  final _cardNameController = TextEditingController();
  final _cardNumberController = TextEditingController();
  final _expiryController = TextEditingController();
  final _cvvController = TextEditingController();

  @override
  void dispose() {
    _upiController.dispose();
    _cardNameController.dispose();
    _cardNumberController.dispose();
    _expiryController.dispose();
    _cvvController.dispose();
    super.dispose();
  }

  String _formatPrice(double value) {
    return '₹${value.toStringAsFixed(2)}';
  }

  bool get _isPackage =>
      widget.booking.itemType.toUpperCase() == 'PACKAGE';

  String get _itemTypeLabel =>
      _isPackage ? 'TOUR PACKAGE' : 'HOTEL BOOKING';

  int get _numberOfNights {
    final start = DateTime.tryParse(widget.booking.startDate);
    final end = DateTime.tryParse(widget.booking.endDate);

    if (start == null || end == null) return 1;

    final days = end.difference(start).inDays;
    return days < 1 ? 1 : days;
  }

  double get _totalAmount => widget.booking.totalPrice;

  void _showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: GoogleFonts.manrope(
              fontWeight: FontWeight.w600,
            ),
          ),
          backgroundColor:
          isError ? Colors.red.shade700 : AppTheme.charcoal,
          behavior: SnackBarBehavior.floating,
        ),
      );
  }

  bool _validatePaymentDetails() {
    if (_selectedMethod == 'UPI') {
      final upi = _upiController.text.trim();
      final upiPattern = RegExp(
        r'^[a-zA-Z0-9._-]+@[a-zA-Z0-9.-]+$',
      );

      if (!upiPattern.hasMatch(upi)) {
        _showMessage(
          'Please enter a valid UPI ID, e.g. name@upi.',
          isError: true,
        );
        return false;
      }

      return true;
    }

    if (_selectedMethod == 'CARD') {
      final name = _cardNameController.text.trim();
      final cardNumber =
      _cardNumberController.text.replaceAll(RegExp(r'\D'), '');
      final expiry = _expiryController.text.trim();
      final cvv = _cvvController.text.trim();

      if (name.isEmpty) {
        _showMessage(
          'Please enter the cardholder name.',
          isError: true,
        );
        return false;
      }

      if (!RegExp(r'^\d{12,19}$').hasMatch(cardNumber)) {
        _showMessage(
          'Please enter a valid card number.',
          isError: true,
        );
        return false;
      }

      final expiryMatch =
      RegExp(r'^(0[1-9]|1[0-2])\s*/\s*(\d{2})$')
          .firstMatch(expiry);

      if (expiryMatch == null) {
        _showMessage(
          'Enter expiry in MM/YY format.',
          isError: true,
        );
        return false;
      }

      final month = int.parse(expiryMatch.group(1)!);
      final year = 2000 + int.parse(expiryMatch.group(2)!);
      final now = DateTime.now();

      if (DateTime(year, month).isBefore(
        DateTime(now.year, now.month),
      )) {
        _showMessage(
          'Your card has expired.',
          isError: true,
        );
        return false;
      }

      if (!RegExp(r'^\d{3,4}$').hasMatch(cvv)) {
        _showMessage(
          'Please enter a valid CVV.',
          isError: true,
        );
        return false;
      }

      return true;
    }

    if (_selectedMethod == 'BANK') {
      if (_selectedBank == null) {
        _showMessage(
          'Please select your bank.',
          isError: true,
        );
        return false;
      }

      return true;
    }

    return false;
  }


  Future<void> _processPayment() async {
    if (_isProcessing || !_validatePaymentDetails()) return;

    FocusScope.of(context).unfocus();
    setState(() => _isProcessing = true);

    try {
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;

      final userId = widget.booking.userId.trim();

      if (userId.isEmpty) {
        _showMessage(
          'User ID missing. Please log in again and retry.',
          isError: true,
        );
        return;
      }

      final confirmedBooking = widget.booking.copyWith(
        status: 'Confirmed',
        paymentStatus: 'Paid',
      );

      // 1. Save confirmed booking first.
      await ApiService.addRecord(
        'Bookings',
        confirmedBooking.toJson(),
      );

      // 2. Create booking notification.
      // This assumes the Apps Script accepts these field names.
      final notificationId =
          'booking_${DateTime.now().millisecondsSinceEpoch}';

      final notificationData = <String, dynamic>{
        'id': notificationId,
        'userId': userId,
        'title': 'Booking Confirmed!',
        'message':
        'Your booking for ${confirmedBooking.itemName} has been confirmed.',
        'type': 'booking',
        'relatedId': confirmedBooking.id,
        'isRead': false,
        'createdAt': DateTime.now().toIso8601String(),
      };

      try {
        await ApiService.addRecord(
          'Notifications',
          notificationData,
        );
      } catch (notificationError) {
        debugPrint(
          'Notification save failed: $notificationError',
        );
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => BookingSuccessScreen(
            booking: confirmedBooking,
          ),
        ),
      );
    } catch (e, stackTrace) {
      debugPrint('Booking save failed: $e');
      debugPrintStack(stackTrace: stackTrace);

      if (!mounted) return;

      _showMessage(
        'We could not save your booking. Please try again.',
        isError: true,
      );
    } finally {
      if (mounted) {
        setState(() => _isProcessing = false);
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: _isProcessing
              ? null
              : () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppTheme.charcoal,
        ),
        title: Text(
          'Secure Payment',
          style: GoogleFonts.playfairDisplay(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: isWide ? 40 : 18,
            vertical: 26,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Complete Your Payment',
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isWide ? 34 : 29,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Review your booking and choose a payment method.',
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 28),
                  if (isWide)
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          flex: 6,
                          child: _buildPaymentSection(),
                        ),
                        const SizedBox(width: 26),
                        Expanded(
                          flex: 4,
                          child: _buildBookingSummary(),
                        ),
                      ],
                    )
                  else ...[
                    _buildBookingSummary(),
                    const SizedBox(height: 22),
                    _buildPaymentSection(),
                  ],
                  const SizedBox(height: 22),
                  _buildSecurityNote(),
                  const SizedBox(height: 18),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel({required Widget child, EdgeInsets? padding}) {
    return Container(
      width: double.infinity,
      padding: padding ?? const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 20,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildPaymentSection() {
    return _panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              _iconContainer(Icons.lock_outline_rounded),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Payment Method',
                      style: GoogleFonts.playfairDisplay(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.charcoal,
                      ),
                    ),
                    Text(
                      'Choose your preferred option',
                      style: GoogleFonts.manrope(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _paymentMethodTile(
            value: 'UPI',
            title: 'UPI',
            subtitle: 'Google Pay, PhonePe, Paytm & more',
            icon: Icons.account_balance_wallet_outlined,
          ),
          const SizedBox(height: 11),
          _paymentMethodTile(
            value: 'CARD',
            title: 'Credit / Debit Card',
            subtitle: 'Visa, Mastercard, RuPay & more',
            icon: Icons.credit_card_outlined,
          ),
          const SizedBox(height: 11),
          _paymentMethodTile(
            value: 'BANK',
            title: 'Net Banking',
            subtitle: 'Select your bank',
            icon: Icons.account_balance_outlined,
          ),
          const SizedBox(height: 23),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _selectedMethod == 'UPI'
                ? _buildUpiForm()
                : _selectedMethod == 'CARD'
                ? _buildCardForm()
                : _buildBankForm(),
          ),
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              onPressed: _isProcessing ? null : _processPayment,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.primaryColor,
                foregroundColor: Colors.white,
                disabledBackgroundColor:
                AppTheme.primaryColor.withOpacity(0.6),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: _isProcessing
                    ? Row(
                  key: const ValueKey('loading'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      height: 19,
                      width: 19,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor:
                        AlwaysStoppedAnimation(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 11),
                    Text(
                      'Processing...',
                      style: GoogleFonts.manrope(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                )
                    : Row(
                  key: const ValueKey('pay'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.lock_outline_rounded, size: 18),
                    const SizedBox(width: 9),
                    Text(
                      'Pay ${_formatPrice(_totalAmount)}',
                      style: GoogleFonts.manrope(
                        fontSize: 14,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Demo checkout only. No real payment is processed.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 10.5,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentMethodTile({
    required String value,
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    final selected = _selectedMethod == value;

    return InkWell(
      borderRadius: BorderRadius.circular(15),
      onTap: _isProcessing
          ? null
          : () => setState(() => _selectedMethod = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: selected
              ? AppTheme.primaryColor.withOpacity(0.055)
              : Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: selected
                ? AppTheme.primaryColor
                : Colors.grey.shade200,
            width: selected ? 1.4 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 43,
              width: 43,
              decoration: BoxDecoration(
                color: selected
                    ? AppTheme.primaryColor.withOpacity(0.1)
                    : AppTheme.cream,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: selected
                    ? AppTheme.primaryColor
                    : AppTheme.charcoal,
              ),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: GoogleFonts.manrope(
                      fontSize: 10.5,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked
                  : Icons.radio_button_off,
              color: selected
                  ? AppTheme.primaryColor
                  : Colors.grey.shade400,
              size: 21,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUpiForm() {
    return Column(
      key: const ValueKey('upi'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('UPI ID'),
        const SizedBox(height: 9),
        TextField(
          controller: _upiController,
          enabled: !_isProcessing,
          keyboardType: TextInputType.emailAddress,
          decoration: _inputDecoration(
            hint: 'example@upi',
            icon: Icons.account_balance_wallet_outlined,
          ),
        ),
      ],
    );
  }

  Widget _buildCardForm() {
    return Column(
      key: const ValueKey('card'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Card Details'),
        const SizedBox(height: 10),
        TextField(
          controller: _cardNameController,
          enabled: !_isProcessing,
          textCapitalization: TextCapitalization.words,
          decoration: _inputDecoration(
            hint: 'Cardholder name',
            icon: Icons.person_outline_rounded,
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _cardNumberController,
          enabled: !_isProcessing,
          keyboardType: TextInputType.number,
          maxLength: 19,
          decoration: _inputDecoration(
            hint: 'Card number',
            icon: Icons.credit_card_outlined,
          ).copyWith(counterText: ''),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _expiryController,
                enabled: !_isProcessing,
                keyboardType: TextInputType.datetime,
                decoration: _inputDecoration(
                  hint: 'MM/YY',
                  icon: Icons.calendar_month_outlined,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: _cvvController,
                enabled: !_isProcessing,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                decoration: _inputDecoration(
                  hint: 'CVV',
                  icon: Icons.lock_outline_rounded,
                ).copyWith(counterText: ''),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBankForm() {
    return Column(
      key: const ValueKey('bank'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel('Select Your Bank'),
        const SizedBox(height: 10),
        DropdownButtonFormField<String>(
          value: _selectedBank,
          decoration: _inputDecoration(
            hint: 'Choose your bank',
            icon: Icons.account_balance_outlined,
          ),
          items: const [
            DropdownMenuItem(
              value: 'SBI',
              child: Text('State Bank of India'),
            ),
            DropdownMenuItem(
              value: 'HDFC',
              child: Text('HDFC Bank'),
            ),
            DropdownMenuItem(
              value: 'ICICI',
              child: Text('ICICI Bank'),
            ),
            DropdownMenuItem(
              value: 'AXIS',
              child: Text('Axis Bank'),
            ),
            DropdownMenuItem(
              value: 'BOB',
              child: Text('Bank of Baroda'),
            ),
          ],
          onChanged: _isProcessing
              ? null
              : (value) => setState(() => _selectedBank = value),
        ),
      ],
    );
  }

  Widget _buildBookingSummary() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.charcoal,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Booking Summary',
            style: GoogleFonts.playfairDisplay(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 20),
          _buildBookingPreview(),
          const SizedBox(height: 20),
          Divider(color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 14),
          _summaryRow('Base Price', _formatPrice(widget.booking.basePrice)),
          const SizedBox(height: 10),
          _summaryRow(
            _isPackage ? 'Guests' : 'Nights',
            _isPackage
                ? '${widget.booking.guests}'
                : '$_numberOfNights',
          ),
          const SizedBox(height: 10),
          _summaryRow('Taxes', _formatPrice(widget.booking.taxes)),
          if (widget.booking.discount > 0) ...[
            const SizedBox(height: 10),
            _summaryRow(
              'Discount',
              '-${_formatPrice(widget.booking.discount)}',
            ),
          ],
          const SizedBox(height: 15),
          Divider(color: Colors.white.withOpacity(0.15)),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total Amount',
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              Flexible(
                child: Text(
                  _formatPrice(_totalAmount),
                  textAlign: TextAlign.end,
                  style: GoogleFonts.manrope(
                    fontSize: 20,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.gold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBookingPreview() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(13),
          child: _buildImage(
            widget.booking.image,
            width: 82,
            height: 82,
          ),
        ),
        const SizedBox(width: 13),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.gold.withOpacity(0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  _itemTypeLabel,
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: AppTheme.gold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                widget.booking.itemName,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Icon(
                    Icons.location_on_outlined,
                    size: 13,
                    color: Colors.white.withOpacity(0.65),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      widget.booking.location,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.manrope(
                        fontSize: 10.5,
                        color: Colors.white.withOpacity(0.65),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildSecurityNote() {
    return _panel(
      padding: const EdgeInsets.all(17),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.info_outline_rounded,
            color: AppTheme.primaryColor,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Demo Payment Information',
                  style: GoogleFonts.manrope(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.charcoal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'This checkout simulates a payment and does not charge real money. '
                      'A booking is marked confirmed after the booking record is saved. '
                      'Do not enter real card details.',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    color: Colors.grey.shade600,
                    height: 1.55,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _iconContainer(IconData icon) {
    return Container(
      height: 44,
      width: 44,
      decoration: BoxDecoration(
        color: AppTheme.primaryColor.withOpacity(0.09),
        borderRadius: BorderRadius.circular(13),
      ),
      child: Icon(
        icon,
        color: AppTheme.primaryColor,
        size: 21,
      ),
    );
  }

  Widget _sectionLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        fontSize: 13,
        fontWeight: FontWeight.w800,
        color: AppTheme.charcoal,
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.manrope(
        fontSize: 12,
        color: Colors.grey.shade500,
      ),
      prefixIcon: Icon(
        icon,
        size: 19,
        color: Colors.grey.shade600,
      ),
      filled: true,
      fillColor: AppTheme.backgroundColor,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 15,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(color: Colors.grey.shade200),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide(
          color: AppTheme.primaryColor,
          width: 1.4,
        ),
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 12,
              color: Colors.white.withOpacity(0.65),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Text(
          value,
          textAlign: TextAlign.end,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Colors.white,
          ),
        ),
      ],
    );
  }

  Widget _buildImage(
      String image, {
        required double width,
        required double height,
      }) {
    final fallback = Container(
      width: width,
      height: height,
      color: Colors.grey.shade200,
      child: const Icon(
        Icons.image_outlined,
        color: Colors.grey,
      ),
    );

    if (image.trim().isEmpty) return fallback;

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
}