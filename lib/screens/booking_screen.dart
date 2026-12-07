import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/booking.dart';
import '../models/offer.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_session.dart';
import 'payment_screen.dart';

class BookingScreen extends StatefulWidget {
  final Booking booking;

// Actual hotel room capacity.
// Existing BookingScreen calls will continue working.
  final int roomCapacity;

  const BookingScreen({
    super.key,
    required this.booking,
    this.roomCapacity = 2,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  late final TextEditingController _phoneController;
  late final TextEditingController _dobController;
  late final TextEditingController _emergencyNameController;
  late final TextEditingController _emergencyPhoneController;
  late final TextEditingController _requestController;
  late final TextEditingController _couponController;

  late DateTime _startDate;
  late DateTime _endDate;

  int _guests = 1;
  int _rooms = 1;

  String _gender = 'Prefer not to say';

  bool _loadingOffers = false;
  bool _checkingCoupon = false;
  bool _couponApplied = false;
  bool _submitting = false;

  Offer? _appliedOffer;
  List<Offer> _offers = [];

// Hotel-specific room capacity, supplied by Hotel model.
  int get _roomCapacity =>
      widget.roomCapacity.clamp(1, 20).toInt();

  bool get _isHotel {
    final type = widget.booking.itemType.toUpperCase();
    return type.contains('HOTEL') || type.contains('STAY');
  }

  bool get _isPackage {
    final type = widget.booking.itemType.toUpperCase();
    return type.contains('PACKAGE') ||
        type.contains('TOUR') ||
        type.contains('TRIP');
  }

  String get _bookingType => _isHotel ? 'HOTEL' : 'PACKAGE';

  String get _itemLabel =>
      _isHotel ? 'Hotel reservation' : 'Tour package';

  int get _requiredRooms {
    if (!_isHotel) return 1;
    return (_guests / _roomCapacity).ceil();
  }

  void _updateGuests(int value) {
    setState(() {
      _guests = value.clamp(1, 20).toInt();

      if (_isHotel) {
        _rooms = _requiredRooms;
      }
    });
  }

  @override
  void initState() {
    super.initState();

    _nameController =
        TextEditingController(text: widget.booking.travellerName);
    _emailController =
        TextEditingController(text: widget.booking.travellerEmail);
    _phoneController =
        TextEditingController(text: widget.booking.travellerPhone);
    _dobController =
        TextEditingController(text: widget.booking.dateOfBirth);
    _emergencyNameController =
        TextEditingController(text: widget.booking.emergencyContactName);
    _emergencyPhoneController =
        TextEditingController(text: widget.booking.emergencyContactPhone);
    _requestController =
        TextEditingController(text: widget.booking.specialRequest);
    _couponController =
        TextEditingController(text: widget.booking.couponCode);

    _guests = widget.booking.guests.clamp(1, 20).toInt();
    _rooms = _isHotel ? _requiredRooms : 1;

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final parsedStart = DateTime.tryParse(widget.booking.startDate);
    final parsedEnd = DateTime.tryParse(widget.booking.endDate);

    _startDate = parsedStart != null && !parsedStart.isBefore(today)
        ? parsedStart
        : today.add(const Duration(days: 1));

    _endDate = parsedEnd != null && parsedEnd.isAfter(_startDate)
        ? parsedEnd
        : _startDate.add(const Duration(days: 1));

    if (!_isHotel) {
      _endDate = _startDate;
    }

    _loadOffers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _dobController.dispose();
    _emergencyNameController.dispose();
    _emergencyPhoneController.dispose();
    _requestController.dispose();
    _couponController.dispose();
    super.dispose();
  }

  int get _nights {
    final days = _endDate.difference(_startDate).inDays;
    return days < 1 ? 1 : days;
  }

  double get _subtotal {
    if (_isHotel) {
      return widget.booking.basePrice * _nights * _rooms;
    }
    return widget.booking.basePrice * _guests;
  }

  double get _taxes => _subtotal * 0.10;

  double get _discount {
    if (_couponApplied && _appliedOffer != null) {
      final percentage = _appliedOffer!.discount.clamp(0, 100);
      return _subtotal * percentage / 100;
    }
    return 0;
  }

  double get _total =>
      (_subtotal + _taxes - _discount).clamp(0, double.infinity).toDouble();

  String _money(double amount) => '₹${amount.toStringAsFixed(0)}';

  String _dateLabel(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _dateIso(DateTime date) {
    final month = date.month.toString().padLeft(2, '0');
    final day = date.day.toString().padLeft(2, '0');
    return '${date.year}-$month-$day';
  }

  Future<void> _loadOffers() async {
    if (!mounted) return;

    setState(() => _loadingOffers = true);

    try {
      final offers = await ApiService.getOffers(forceRefresh: true);

      if (!mounted) return;

      setState(() {
        _offers = offers;
        _loadingOffers = false;
      });

      if (_couponController.text.trim().isNotEmpty) {
        await _applyCoupon(showMessages: false);
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => _loadingOffers = false);
    }
  }

  bool _offerIsApplicable(Offer offer) {
    // Check expiry date. An offer is valid through the whole expiry date.
    final expiryText = offer.validUntil.trim();
    if (expiryText.isNotEmpty) {
      final expiry = DateTime.tryParse(expiryText);
      if (expiry == null) return false;

      final endOfExpiryDay = DateTime(
        expiry.year,
        expiry.month,
        expiry.day,
        23,
        59,
        59,
      );

      if (DateTime.now().isAfter(endOfExpiryDay)) {
        return false;
      }
    }

    String normalize(String value) {
      return value
          .trim()
          .toLowerCase()
          .replaceAll(RegExp(r'[^a-z0-9]'), '');
    }

    final appliesTo = offer.applicableOn.trim().toLowerCase();

    // Blank / universal offers apply to all bookings.
    if (appliesTo.isEmpty ||
        appliesTo == 'all' ||
        appliesTo == 'all bookings') {
      return true;
    }

    // Hotel-specific offers must explicitly mention hotel/stay.
    if (_isHotel) {
      return appliesTo.contains('hotel') || appliesTo.contains('stay');
    }

    // Generic tour/package offers.
    if (appliesTo.contains('tour') ||
        appliesTo.contains('package') ||
        appliesTo.contains('trip')) {
      return true;
    }

    // Destination-specific offers, e.g. applicableOn = Bali.
    final target = normalize(offer.applicableOn);
    final bookingLocation = normalize(widget.booking.location);
    final bookingItemName = normalize(widget.booking.itemName);

    if (target.isEmpty) return false;

    return bookingLocation.contains(target) ||
        bookingItemName.contains(target);
  }

  Future<void> _applyCoupon({bool showMessages = true}) async {
    final code = _couponController.text.trim();

    if (code.isEmpty) {
      if (showMessages) _message('Please enter a coupon code.');
      return;
    }

    if (_loadingOffers) {
      if (showMessages) {
        _message('Offers are still loading. Please try again.');
      }
      return;
    }

    setState(() => _checkingCoupon = true);

    try {
      final matching = _offers.where(
            (offer) =>
        offer.couponCode.trim().toLowerCase() == code.toLowerCase(),
      );

      if (matching.isEmpty) {
        _clearCouponState();
        if (showMessages) _message('Invalid coupon code.');
        return;
      }

      final offer = matching.first;

      if (!_offerIsApplicable(offer)) {
        _clearCouponState();
        if (showMessages) {
          _message(
            'This coupon is expired or not applicable to this booking.',
          );
        }
        return;
      }

      if (offer.discount <= 0) {
        _clearCouponState();
        if (showMessages) {
          _message('This coupon has no valid discount.');
        }
        return;
      }

      setState(() {
        _appliedOffer = offer;
        _couponApplied = true;
      });

      if (showMessages) {
        _message(
          '${offer.discount.toStringAsFixed(0)}% discount applied!',
        );
      }
    } catch (_) {
      if (showMessages) {
        _message('Could not validate the coupon. Try again.');
      }
    } finally {
      if (mounted) {
        setState(() => _checkingCoupon = false);
      }
    }
  }

  void _clearCouponState() {
    if (!mounted) return;

    setState(() {
      _appliedOffer = null;
      _couponApplied = false;
    });
  }

  void _removeCoupon() {
    _couponController.clear();
    _clearCouponState();
    _message('Coupon removed.');
  }

  void _message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          text,
          style: GoogleFonts.manrope(fontWeight: FontWeight.w600),
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _selectDate({required bool isStart}) async {
    final today = DateTime.now();
    final firstAllowed = DateTime(today.year, today.month, today.day);

    final picked = await showDatePicker(
      context: context,
      initialDate: isStart ? _startDate : _endDate,
      firstDate: isStart
          ? firstAllowed
          : _startDate.add(const Duration(days: 1)),
      lastDate: DateTime(today.year + 3),
      helpText: isStart
          ? (_isHotel ? 'SELECT CHECK-IN DATE' : 'SELECT TRAVEL DATE')
          : 'SELECT CHECK-OUT DATE',
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppTheme.primaryColor,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: AppTheme.charcoal,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked == null || !mounted) return;

    setState(() {
      if (isStart) {
        _startDate = picked;

        if (!_endDate.isAfter(_startDate)) {
          _endDate = _startDate.add(const Duration(days: 1));
        }
      } else {
        _endDate = picked;
      }
    });
  }

  Future<void> _selectDob() async {
    final now = DateTime.now();

    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year - 25, now.month, now.day),
      firstDate: DateTime(1900),
      lastDate: now,
      helpText: 'SELECT DATE OF BIRTH',
    );

    if (picked == null || !mounted) return;

    setState(() {
      _dobController.text = _dateIso(picked);
    });
  }

  Future<void> _continueToPayment() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      _message('Please complete the required details.');
      return;
    }

    final today = DateTime.now();
    final todayOnly = DateTime(today.year, today.month, today.day);

    if (_startDate.isBefore(todayOnly)) {
      _message('Please select a valid travel date.');
      return;
    }

    if (_isHotel && !_endDate.isAfter(_startDate)) {
      _message('Check-out must be after check-in.');
      return;
    }

    if (_couponController.text.trim().isNotEmpty && !_couponApplied) {
      _message(
        'Please apply or remove the entered coupon before continuing.',
      );
      return;
    }

    if (_total <= 0) {
      _message('The booking total is invalid.');
      return;
    }

    setState(() => _submitting = true);

    try {
      final currentUserId = AppSession.userId.trim();

      if (currentUserId.isEmpty) {
        _message('Please log in again before continuing.');
        return;
      }

      final preparedBooking = widget.booking.copyWith(
        userId: currentUserId,
        itemType: _bookingType,
        startDate: _dateIso(_startDate),
        endDate: _dateIso(_isHotel ? _endDate : _startDate),
        guests: _guests,
        rooms: _isHotel ? _rooms : 1,
        travellerName: _nameController.text.trim(),
        travellerEmail: _emailController.text.trim(),
        travellerPhone: _phoneController.text.trim(),
        dateOfBirth: _dobController.text.trim(),
        gender: _gender,

// Address fields intentionally remain blank.
        address: '',
        city: '',
        state: '',
        country: '',
        pincode: '',

        emergencyContactName: _emergencyNameController.text.trim(),
        emergencyContactPhone: _emergencyPhoneController.text.trim(),
        subtotal: _subtotal,
        taxes: _taxes,
        discount: _discount,
        totalPrice: _total,
        couponCode: _couponApplied ? _appliedOffer!.couponCode : '',
        specialRequest: _requestController.text.trim(),
        status: 'Pending',
        paymentStatus: 'Pending',
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => PaymentScreen(booking: preparedBooking),
        ),
      );
    } catch (_) {
      if (mounted) {
        _message('Could not continue to payment. Please try again.');
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.of(context).size.width >= 900;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppTheme.backgroundColor,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: _submitting ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded),
          color: AppTheme.charcoal,
        ),
        title: Text(
          'Complete Your Booking',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.charcoal,
            fontWeight: FontWeight.w700,
            fontSize: 22,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(
            horizontal: wide ? 42 : 18,
            vertical: 22,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1180),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHero(),
                    const SizedBox(height: 24),
                    if (wide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                _buildTravelDetails(),
                                const SizedBox(height: 18),
                                _buildTravellerDetails(),
                                const SizedBox(height: 18),
                                _buildCouponSection(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 22),
                          Expanded(
                            flex: 4,
                            child: _buildSummary(),
                          ),
                        ],
                      )
                    else
                      Column(
                        children: [
                          _buildTravelDetails(),
                          const SizedBox(height: 18),
                          _buildTravellerDetails(),
                          const SizedBox(height: 18),
                          _buildCouponSection(),
                          const SizedBox(height: 18),
                          _buildSummary(),
                        ],
                      ),
                    const SizedBox(height: 24),
                    _buildContinueButton(),
                    const SizedBox(height: 16),
                    _buildFootnote(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHero() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: AppTheme.charcoal,
        borderRadius: BorderRadius.circular(22),
      ),
      child: Row(
        children: [
          Container(
            height: 54,
            width: 54,
            decoration: BoxDecoration(
              color: AppTheme.gold.withOpacity(0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              _isHotel ? Icons.hotel_rounded : Icons.luggage_rounded,
              color: AppTheme.gold,
              size: 27,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'YOUR NEXT ADVENTURE',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    letterSpacing: 1.7,
                    color: AppTheme.gold,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  widget.booking.itemName,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.playfairDisplay(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (widget.booking.location.isNotEmpty) ...[
                  const SizedBox(height: 5),
                  Text(
                    widget.booking.location,
                    style: GoogleFonts.manrope(
                      color: Colors.white70,
                      fontSize: 12,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTravelDetails() {
    return _panel(
      title: _isHotel ? 'Your Stay' : 'Your Journey',
      subtitle: _isHotel
          ? 'Choose your dates and room requirements.'
          : 'Choose when you would like to travel.',
      icon: _isHotel ? Icons.bed_outlined : Icons.flight_takeoff_rounded,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: _dateTile(
                  title: _isHotel ? 'CHECK-IN' : 'TRAVEL DATE',
                  date: _startDate,
                  icon: Icons.calendar_today_outlined,
                  onTap: () => _selectDate(isStart: true),
                ),
              ),
              if (_isHotel) ...[
                const SizedBox(width: 12),
                Expanded(
                  child: _dateTile(
                    title: 'CHECK-OUT',
                    date: _endDate,
                    icon: Icons.event_available_outlined,
                    onTap: () => _selectDate(isStart: false),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          if (_isHotel) ...[
            _counterRow(
              icon: Icons.meeting_room_outlined,
              title: 'Required rooms',
              subtitle: '$_roomCapacity guest(s) per room',
              value: _rooms,
              min: 1,
              max: 20,
              onChanged: (_) {},
            ),
            const Divider(height: 24),
          ],
          _counterRow(
            icon: Icons.people_outline_rounded,
            title: _isHotel ? 'Guests' : 'Travellers',
            subtitle: _isHotel
                ? 'Maximum $_roomCapacity guest(s) per room'
                : 'Price is calculated per traveller',
            value: _guests,
            min: 1,
            max: 20,
            onChanged: _updateGuests,
          ),
          if (_isHotel) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppTheme.backgroundColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Rooms are calculated using this hotel\'s room capacity. '
                    'Actual availability is subject to confirmation by the hotel.',
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  color: Colors.grey.shade700,
                  height: 1.5,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTravellerDetails() {
    return _panel(
      title: 'Lead Traveller',
      subtitle: 'Enter the contact details for this booking.',
      icon: Icons.person_outline_rounded,
      child: Column(
        children: [
          _field(
            controller: _nameController,
            label: 'Full name',
            hint: 'Enter traveller name',
            icon: Icons.person_outline_rounded,
            validator: (value) {
              if (value == null || value.trim().length < 2) {
                return 'Enter your full name';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          _field(
            controller: _emailController,
            label: 'Email address',
            hint: 'you@example.com',
            icon: Icons.mail_outline_rounded,
            keyboardType: TextInputType.emailAddress,
            validator: (value) {
              final email = value?.trim() ?? '';
              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                  .hasMatch(email)) {
                return 'Enter a valid email address';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          _field(
            controller: _phoneController,
            label: 'Phone number',
            hint: '10-digit mobile number',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
            validator: (value) {
              final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
              if (digits.length < 10 || digits.length > 15) {
                return 'Enter a valid phone number';
              }
              return null;
            },
          ),
          const SizedBox(height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(13),
            onTap: _selectDob,
            child: InputDecorator(
              decoration: _decoration(
                label: 'Date of birth (optional)',
                icon: Icons.cake_outlined,
              ),
              child: Text(
                _dobController.text.isEmpty
                    ? 'Select date of birth'
                    : _dobController.text,
                style: GoogleFonts.manrope(
                  fontSize: 13,
                  color: _dobController.text.isEmpty
                      ? Colors.grey.shade500
                      : AppTheme.charcoal,
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          DropdownButtonFormField<String>(
            value: _gender,
            decoration: _decoration(
              label: 'Gender (optional)',
              icon: Icons.person_pin_outlined,
            ),
            items: const [
              DropdownMenuItem(value: 'Female', child: Text('Female')),
              DropdownMenuItem(value: 'Male', child: Text('Male')),
              DropdownMenuItem(value: 'Other', child: Text('Other')),
              DropdownMenuItem(
                value: 'Prefer not to say',
                child: Text('Prefer not to say'),
              ),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _gender = value);
            },
          ),
          const SizedBox(height: 20),
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'EMERGENCY CONTACT',
              style: GoogleFonts.manrope(
                fontSize: 10,
                letterSpacing: 1.3,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _field(
            controller: _emergencyNameController,
            label: 'Emergency contact name (optional)',
            hint: 'Contact person',
            icon: Icons.contact_phone_outlined,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _emergencyPhoneController,
            label: 'Emergency contact phone (optional)',
            hint: 'Contact number',
            icon: Icons.phone_in_talk_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 14),
          _field(
            controller: _requestController,
            label: 'Special requests (optional)',
            hint: 'Any preferences or additional information?',
            icon: Icons.notes_rounded,
            maxLines: 3,
          ),
        ],
      ),
    );
  }

  Widget _buildCouponSection() {
    return _panel(
      title: 'Offers & Coupons',
      subtitle: 'Apply an eligible offer to save on your booking.',
      icon: Icons.local_offer_outlined,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _couponController,
                  enabled: !_checkingCoupon && !_couponApplied,
                  textCapitalization: TextCapitalization.characters,
                  style: GoogleFonts.manrope(
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                  decoration: _decoration(
                    label: 'Coupon code',
                    hint: 'Enter coupon code',
                    icon: Icons.sell_outlined,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              SizedBox(
                height: 52,
                child: ElevatedButton(
                  onPressed: _checkingCoupon || _loadingOffers
                      ? null
                      : _couponApplied
                      ? _removeCoupon
                      : () => _applyCoupon(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                  child: _checkingCoupon || _loadingOffers
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : Text(
                    _couponApplied ? 'Remove' : 'Apply',
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_couponApplied && _appliedOffer != null) ...[
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFEAF5EB),
                borderRadius: BorderRadius.circular(13),
                border: Border.all(color: const Color(0xFFC7E6CD)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.check_circle_outline_rounded,
                    color: Color(0xFF26733B),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${_appliedOffer!.couponCode} applied',
                          style: GoogleFonts.manrope(
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                            color: const Color(0xFF26733B),
                          ),
                        ),
                        Text(
                          '${_appliedOffer!.discount.toStringAsFixed(0)}% off your eligible subtotal',
                          style: GoogleFonts.manrope(
                            fontSize: 11,
                            color: const Color(0xFF26733B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '-${_money(_discount)}',
                    style: GoogleFonts.manrope(
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF26733B),
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (!_couponApplied && _offers.isNotEmpty) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                '${_offers.length} offer(s) available to check',
                style: GoogleFonts.manrope(
                  color: Colors.grey.shade600,
                  fontSize: 11,
                ),
              ),
            ),
          ],
          if (!_couponApplied && _loadingOffers)
            const Padding(
              padding: EdgeInsets.only(top: 12),
              child: LinearProgressIndicator(minHeight: 2),
            ),
        ],
      ),
    );
  }

  Widget _buildSummary() {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: AppTheme.charcoal,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.10),
            blurRadius: 22,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Price Summary',
            style: GoogleFonts.playfairDisplay(
              fontSize: 23,
              fontWeight: FontWeight.w700,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            'Transparent pricing, no hidden fees.',
            style: GoogleFonts.manrope(
              color: Colors.white60,
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 20),
          _summaryRow(
            _isHotel ? 'Room rate / night' : 'Price / traveller',
            _money(widget.booking.basePrice),
          ),
          const SizedBox(height: 12),
          if (_isHotel) ...[
            _summaryRow('Nights', '$_nights'),
            const SizedBox(height: 12),
            _summaryRow('Guests', '$_guests'),
            const SizedBox(height: 12),
            _summaryRow('Rooms', '$_rooms'),
          ] else ...[
            _summaryRow('Travellers', '$_guests'),
          ],
          const SizedBox(height: 12),
          _summaryRow('Subtotal', _money(_subtotal)),
          const SizedBox(height: 12),
          _summaryRow('Taxes (10%)', _money(_taxes)),
          if (_discount > 0) ...[
            const SizedBox(height: 12),
            _summaryRow(
              'Coupon discount',
              '-${_money(_discount)}',
              valueColor: const Color(0xFF8ED7A0),
            ),
          ],
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Divider(color: Colors.white24),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Text(
                  'TOTAL',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.1,
                    color: Colors.white70,
                  ),
                ),
              ),
              Text(
                _money(_total),
                style: GoogleFonts.manrope(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppTheme.gold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(
                Icons.verified_user_outlined,
                size: 17,
                color: AppTheme.gold,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Your booking details and final price will be passed to the payment step.',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    height: 1.5,
                    color: Colors.white70,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContinueButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: _submitting ? null : _continueToPayment,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.primaryColor,
          foregroundColor: Colors.white,
          disabledBackgroundColor:
          AppTheme.primaryColor.withOpacity(0.55),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: _submitting
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            color: Colors.white,
            strokeWidth: 2,
          ),
        )
            : Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.lock_outline_rounded, size: 18),
            const SizedBox(width: 10),
            Flexible(
              child: Text(
                'Continue to Payment · ${_money(_total)}',
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w800,
                  fontSize: 13,
                ),
              ),
            ),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_rounded, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildFootnote() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 15,
          color: Colors.grey.shade600,
        ),
        const SizedBox(width: 7),
        Flexible(
          child: Text(
            'Demo checkout only. No real payment is charged.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: Colors.grey.shade600,
              fontSize: 11,
            ),
          ),
        ),
      ],
    );
  }

  Widget _panel({
    required String title,
    required String subtitle,
    required IconData icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.025),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                height: 43,
                width: 43,
                decoration: BoxDecoration(
                  color: AppTheme.primaryColor.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: AppTheme.primaryColor,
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
                        color: Colors.grey.shade600,
                        fontSize: 11,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }

  Widget _dateTile({
    required String title,
    required DateTime date,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppTheme.backgroundColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 15, color: AppTheme.primaryColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      letterSpacing: 0.5,
                      fontWeight: FontWeight.w800,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 9),
            Text(
              _dateLabel(date),
              style: GoogleFonts.manrope(
                fontSize: 13,
                fontWeight: FontWeight.w800,
                color: AppTheme.charcoal,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              'Change date',
              style: GoogleFonts.manrope(
                color: AppTheme.primaryColor,
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _counterRow({
    required IconData icon,
    required String title,
    required String subtitle,
    required int value,
    required int min,
    required int max,
    required ValueChanged<int> onChanged,
  }) {
    return Row(
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: AppTheme.backgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: AppTheme.charcoal, size: 20),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: GoogleFonts.manrope(
                  fontWeight: FontWeight.w800,
                  color: AppTheme.charcoal,
                  fontSize: 13,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                subtitle,
                style: GoogleFonts.manrope(
                  color: Colors.grey.shade600,
                  fontSize: 10,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        _stepButton(
          icon: Icons.remove_rounded,
          enabled: value > min,
          onTap: () => onChanged(value - 1),
        ),
        SizedBox(
          width: 36,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppTheme.charcoal,
            ),
          ),
        ),
        _stepButton(
          icon: Icons.add_rounded,
          enabled: value < max,
          onTap: () => onChanged(value + 1),
        ),
      ],
    );
  }

  Widget _stepButton({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: enabled ? onTap : null,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 32,
        width: 32,
        decoration: BoxDecoration(
          color: enabled
              ? AppTheme.primaryColor.withOpacity(0.08)
              : Colors.grey.shade100,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: enabled
                ? AppTheme.primaryColor.withOpacity(0.20)
                : Colors.grey.shade200,
          ),
        ),
        child: Icon(
          icon,
          size: 17,
          color: enabled
              ? AppTheme.primaryColor
              : Colors.grey.shade400,
        ),
      ),
    );
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      maxLines: maxLines,
      style: GoogleFonts.manrope(
        fontSize: 13,
        color: AppTheme.charcoal,
      ),
      decoration: _decoration(
        label: label,
        hint: hint,
        icon: icon,
      ),
    );
  }

  InputDecoration _decoration({
    required String label,
    required IconData icon,
    String? hint,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: GoogleFonts.manrope(
        fontSize: 12,
        color: Colors.grey.shade700,
      ),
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: Colors.redAccent),
      ),
    );
  }

  Widget _summaryRow(
      String label,
      String value, {
        Color? valueColor,
      }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.manrope(
              fontSize: 11.5,
              color: Colors.white70,
            ),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          value,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: valueColor ?? Colors.white,
          ),
        ),
      ],
    );
  }
}
