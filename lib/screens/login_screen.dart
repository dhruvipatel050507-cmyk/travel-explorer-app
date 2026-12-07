import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../utils/app_session.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _emailController =
  TextEditingController();

  final TextEditingController _passwordController =
  TextEditingController();

  bool _isLoading = false;
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOGIN
  // ============================================================

  Future<void> _login() async {
    FocusScope.of(context).unfocus();

    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      // ========================================================
      // EXISTING API CALL - DO NOT CHANGE
      // ========================================================

      final user = await ApiService.login(
        _emailController.text.trim(),
        _passwordController.text,
      );

      if (!mounted) return;

      if (user == null) {
        setState(() {
          _isLoading = false;
        });

        _showMessage(
          'Invalid email or password.',
          isError: true,
        );

        return;
      }

      // Existing session logic
      AppSession.setUser(user);

      setState(() {
        _isLoading = false;
      });

      // Existing navigation
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/home',
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });

      _showMessage(
        _cleanErrorMessage(e),
        isError: true,
      );
    }
  }

  // ============================================================
  // ERROR MESSAGE
  // ============================================================

  String _cleanErrorMessage(Object error) {
    final message = error.toString();

    if (message.startsWith('Exception: ')) {
      return message.substring(11);
    }

    return message;
  }

  void _showMessage(
      String message, {
        bool isError = false,
      }) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.white,
            ),
          ),
          backgroundColor:
          isError ? AppTheme.errorColor : AppTheme.navy,
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      );
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth;

            final desktop = width >= 1000;
            final tablet =
                width >= 650 && width < 1000;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(
                horizontal: desktop
                    ? 70
                    : tablet
                    ? 40
                    : 20,
                vertical: 30,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 1100,
                  ),
                  child: desktop
                      ? Row(
                    crossAxisAlignment:
                    CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        flex: 5,
                        child: _buildWelcomeSection(),
                      ),
                      const SizedBox(width: 55),
                      Expanded(
                        flex: 4,
                        child: _buildLoginCard(),
                      ),
                    ],
                  )
                      : Column(
                    children: [
                      _buildCompactBrand(),
                      const SizedBox(height: 30),
                      _buildLoginCard(),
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

  // ============================================================
  // DESKTOP WELCOME
  // ============================================================

  Widget _buildWelcomeSection() {
    return Padding(
      padding: const EdgeInsets.only(right: 25),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _buildBrandMark(),

          const SizedBox(height: 25),

          Text(
            'TRAVEL EXPLORER',
            style: GoogleFonts.manrope(
              color: AppTheme.gold,
              fontSize: 10,
              fontWeight: FontWeight.w900,
              letterSpacing: 3,
            ),
          ),

          const SizedBox(height: 15),

          Text(
            'Your next\njourney begins here.',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.navy,
              fontSize: 51,
              fontWeight: FontWeight.w600,
              height: 1.05,
            ),
          ),

          const SizedBox(height: 22),

          Text(
            'Discover beautiful destinations, luxurious stays '
                'and unforgettable travel experiences.',
            style: GoogleFonts.manrope(
              color: AppTheme.charcoal.withOpacity(0.70),
              fontSize: 14,
              height: 1.8,
            ),
          ),



          const SizedBox(height: 30),

          Row(
            children: [
              _buildFeature(
                Icons.public_rounded,
                'Explore',
              ),
              const SizedBox(width: 24),
              _buildFeature(
                Icons.hotel_rounded,
                'Stay',
              ),
              const SizedBox(width: 24),
              _buildFeature(
                Icons.flight_takeoff_rounded,
                'Travel',
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MOBILE BRAND
  // ============================================================

  Widget _buildCompactBrand() {
    return Column(
      children: [
        _buildBrandMark(),

        const SizedBox(height: 15),

        Text(
          'TRAVEL EXPLORER',
          style: GoogleFonts.manrope(
            color: AppTheme.gold,
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 2.5,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          'Welcome back',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.navy,
            fontSize: 27,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // BRAND MARK
  // ============================================================

  Widget _buildBrandMark() {
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(23),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.07),
            blurRadius: 25,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 49,
            height: 49,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.cream,
              border: Border.all(
                color: AppTheme.gold,
                width: 1.3,
              ),
            ),
          ),
          Container(
            width: 35,
            height: 35,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.navy,
            ),
            child: const Icon(
              Icons.explore_rounded,
              color: AppTheme.softGold,
              size: 21,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // FEATURE
  // ============================================================

  Widget _buildFeature(
      IconData icon,
      String label,
      ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppTheme.softGold.withOpacity(0.30),
            shape: BoxShape.circle,
          ),
          child: Icon(
            icon,
            size: 17,
            color: AppTheme.gold,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: GoogleFonts.manrope(
            color: AppTheme.charcoal,
            fontSize: 11,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // LOGIN CARD
  // ============================================================

  Widget _buildLoginCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.06),
            blurRadius: 30,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment:
          CrossAxisAlignment.start,
          children: [
            Text(
              'WELCOME BACK',
              style: GoogleFonts.manrope(
                color: AppTheme.gold,
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 2,
              ),
            ),

            const SizedBox(height: 9),

            Text(
              'Sign in',
              style: GoogleFonts.playfairDisplay(
                color: AppTheme.navy,
                fontSize: 34,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              'Continue your travel journey with us.',
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal.withOpacity(0.60),
                fontSize: 12,
                height: 1.5,
              ),
            ),

            const SizedBox(height: 28),

            // EMAIL
            _buildLabel('EMAIL ADDRESS'),

            const SizedBox(height: 8),

            TextFormField(
              controller: _emailController,
              keyboardType:
              TextInputType.emailAddress,
              textInputAction:
              TextInputAction.next,
              enabled: !_isLoading,
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              decoration: _inputDecoration(
                hint: 'Enter your email',
                icon: Icons.email_outlined,
              ),
              validator: (value) {
                final email =
                    value?.trim() ?? '';

                if (email.isEmpty) {
                  return 'Please enter your email';
                }

                if (!email.contains('@') ||
                    !email.contains('.')) {
                  return 'Please enter a valid email';
                }

                return null;
              },
            ),

            const SizedBox(height: 20),

            // PASSWORD
            _buildLabel('PASSWORD'),

            const SizedBox(height: 8),

            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              enabled: !_isLoading,
              textInputAction:
              TextInputAction.done,
              onFieldSubmitted: (_) {
                if (!_isLoading) {
                  _login();
                }
              },
              style: GoogleFonts.manrope(
                color: AppTheme.charcoal,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
              decoration: _inputDecoration(
                hint: 'Enter your password',
                icon: Icons.lock_outline_rounded,
                suffix: IconButton(
                  onPressed: _isLoading
                      ? null
                      : () {
                    setState(() {
                      _obscurePassword =
                      !_obscurePassword;
                    });
                  },
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                    size: 19,
                    color: AppTheme.grey,
                  ),
                ),
              ),
              validator: (value) {
                if (value == null ||
                    value.isEmpty) {
                  return 'Please enter your password';
                }

                return null;
              },
            ),

            const SizedBox(height: 8),

            Align(
              alignment:
              Alignment.centerRight,
              child: TextButton(
                onPressed: _isLoading
                    ? null
                    : () {
                  Navigator.pushNamed(
                    context,
                    '/forgot-password',
                  );
                },
                style: TextButton.styleFrom(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 0,
                    vertical: 4,
                  ),
                  foregroundColor:
                  AppTheme.gold,
                ),
                child: Text(
                  'Forgot Password?',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // SIGN IN BUTTON
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton(
                onPressed:
                _isLoading ? null : _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: AppTheme.white,
                  disabledBackgroundColor:
                  AppTheme.navy.withOpacity(0.55),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                    BorderRadius.circular(15),
                  ),
                ),
                child: _isLoading
                    ? const SizedBox(
                  width: 22,
                  height: 22,
                  child:
                  CircularProgressIndicator(
                    strokeWidth: 2.2,
                    valueColor:
                    AlwaysStoppedAnimation<
                        Color>(
                      AppTheme.white,
                    ),
                  ),
                )
                    : Row(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Text(
                      'SIGN IN',
                      style:
                      GoogleFonts.manrope(
                        fontSize: 10,
                        fontWeight:
                        FontWeight.w900,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(width: 9),
                    const Icon(
                      Icons
                          .arrow_forward_rounded,
                      size: 17,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 25),

            // SIGN UP
            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  Text(
                    "Don't have an account? ",
                    style: GoogleFonts.manrope(
                      color: AppTheme.grey,
                      fontSize: 11,
                    ),
                  ),
                  TextButton(
                    onPressed: _isLoading
                        ? null
                        : () {
                      Navigator.pushNamed(
                        context,
                        '/signup',
                      );
                    },
                    style: TextButton.styleFrom(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 2,
                        vertical: 2,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize:
                      MaterialTapTargetSize
                          .shrinkWrap,
                      foregroundColor:
                      AppTheme.gold,
                    ),
                    child: Text(
                      'Create Account',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight:
                        FontWeight.w900,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // LABEL
  // ============================================================

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: GoogleFonts.manrope(
        color: AppTheme.charcoal,
        fontSize: 9,
        fontWeight: FontWeight.w900,
        letterSpacing: 1.2,
      ),
    );
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: GoogleFonts.manrope(
        color: AppTheme.grey.withOpacity(0.70),
        fontSize: 12,
      ),
      prefixIcon: Icon(
        icon,
        size: 19,
        color: AppTheme.navy,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: AppTheme.ivory,
      contentPadding:
      const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 16,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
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
          width: 1.2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppTheme.errorColor,
        ),
      ),
      focusedErrorBorder:
      OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(
          color: AppTheme.errorColor,
          width: 1.2,
        ),
      ),
    );
  }
}