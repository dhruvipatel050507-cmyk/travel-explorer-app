
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';

class SignupScreen extends StatefulWidget {
  const SignupScreen({super.key});

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final otpController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  bool acceptTerms = false;

  bool isLoading = false;
  bool isSendingOtp = false;
  bool isVerifyingOtp = false;
  bool otpSent = false;
  bool emailVerified = false;

  String verificationToken = '';
  int resendSeconds = 0;
  Timer? resendTimer;

  @override
  void dispose() {
    resendTimer?.cancel();
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    otpController.dispose();
    super.dispose();
  }

  // ============================================================
  // EMAIL VALIDATION
  // ============================================================

  String? _validateEmail(String? value) {
    final email = value?.trim() ?? '';

    if (email.isEmpty) {
      return 'Please enter your email';
    }

    final emailRegex = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

    if (!emailRegex.hasMatch(email)) {
      return 'Please enter a valid email';
    }

    return null;
  }

  // ============================================================
  // RESET VERIFICATION WHEN EMAIL CHANGES
  // ============================================================

  void _onEmailChanged(String value) {
    if (emailVerified || otpSent || verificationToken.isNotEmpty) {
      resendTimer?.cancel();

      setState(() {
        emailVerified = false;
        otpSent = false;
        verificationToken = '';
        resendSeconds = 0;
        otpController.clear();
      });
    }
  }

  // ============================================================
  // SEND EMAIL OTP
  // ============================================================

  Future<void> _sendOtp() async {
    final emailError = _validateEmail(emailController.text);

    if (emailError != null) {
      _showErrorMessage(emailError);
      return;
    }

    if (emailVerified) {
      _showErrorMessage('This email is already verified.');
      return;
    }

    if (resendSeconds > 0) {
      _showErrorMessage(
        'Please wait $resendSeconds seconds before requesting another OTP.',
      );
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isSendingOtp = true;
    });

    try {
      await ApiService.sendEmailOtp(
        emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() {
        isSendingOtp = false;
        otpSent = true;
        emailVerified = false;
        verificationToken = '';
        otpController.clear();
        resendSeconds = 60;
      });

      _startResendCountdown();

      _showMessage(
        'OTP sent to ${emailController.text.trim()}. Please check your inbox.',
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isSendingOtp = false;
      });

      _showErrorMessage(_cleanErrorMessage(e));
    }
  }

  // ============================================================
  // RESEND COUNTDOWN
  // ============================================================

  void _startResendCountdown() {
    resendTimer?.cancel();

    resendTimer = Timer.periodic(
      const Duration(seconds: 1),
          (timer) {
        if (!mounted) {
          timer.cancel();
          return;
        }

        if (resendSeconds <= 1) {
          timer.cancel();

          setState(() {
            resendSeconds = 0;
          });
        } else {
          setState(() {
            resendSeconds--;
          });
        }
      },
    );
  }

  // ============================================================
  // VERIFY EMAIL OTP
  // ============================================================

  Future<void> _verifyOtp() async {
    final email = emailController.text.trim();
    final otp = otpController.text.trim();

    if (!otpSent) {
      _showErrorMessage('Please request an OTP first.');
      return;
    }

    if (otp.length != 6 || !RegExp(r'^\d{6}$').hasMatch(otp)) {
      _showErrorMessage('Please enter the 6-digit OTP.');
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isVerifyingOtp = true;
    });

    try {
      final token = await ApiService.verifyEmailOtp(
        email: email,
        otp: otp,
      );

      if (!mounted) return;

      setState(() {
        isVerifyingOtp = false;
        emailVerified = true;
        verificationToken = token;
        otpSent = false;
        resendSeconds = 0;
      });

      resendTimer?.cancel();

      _showMessage('Email verified successfully!');
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isVerifyingOtp = false;
      });

      _showErrorMessage(_cleanErrorMessage(e));
    }
  }

  // ============================================================
  // CREATE ACCOUNT
  // ============================================================

  Future<void> _createAccount() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (!emailVerified || verificationToken.isEmpty) {
      _showErrorMessage(
        'Please verify your email before creating your account.',
      );
      return;
    }

    if (!acceptTerms) {
      _showTermsMessage();
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      isLoading = true;
    });

    try {
      final fullName = nameController.text.trim();

      final nameParts = fullName
          .split(RegExp(r'\s+'))
          .where((part) => part.trim().isNotEmpty)
          .toList();

      final firstName =
      nameParts.isNotEmpty ? nameParts.first : fullName;

      final lastName = nameParts.length > 1
          ? nameParts.sublist(1).join(' ')
          : firstName;

      final success = await ApiService.signup(
        firstName: firstName,
        lastName: lastName,
        email: emailController.text.trim(),
        password: passwordController.text,
        phone: 'N/A',
        country: 'India',
        city: 'N/A',
        verificationToken: verificationToken,
      );

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      if (success) {
        _showSuccessDialog();
      } else {
        _showErrorMessage(
          'Account could not be created. Please try again.',
        );
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      _showErrorMessage(_cleanErrorMessage(e));
    }
  }

  // ============================================================
  // ERROR HANDLING
  // ============================================================

  String _cleanErrorMessage(Object error) {
    String message = error.toString();

    if (message.startsWith('Exception: ')) {
      message = message.substring(11);
    }

    return message;
  }

  void _showErrorMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.errorColor,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            message,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.white,
            ),
          ),
        ),
      );
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppTheme.primaryColor,
          margin: const EdgeInsets.all(16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          content: Text(
            message,
            style: GoogleFonts.manrope(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: AppTheme.white,
            ),
          ),
        ),
      );
  }

  void _showTermsMessage() {
    _showErrorMessage(
      'Please accept the terms and privacy policy.',
    );
  }

  // ============================================================
  // SUCCESS DIALOG
  // ============================================================

  void _showSuccessDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withValues(
                        alpha: 0.10,
                      ),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppTheme.successColor,
                      size: 35,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Account Created',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 27,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    'Your email has been verified and your '
                        'Travel Explorer account has been created. '
                        'Please sign in to continue your journey.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 12,
                      height: 1.65,
                      color: AppTheme.grey,
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);

                        Navigator.pushNamedAndRemoveUntil(
                          context,
                          '/login',
                              (route) => false,
                        );
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryColor,
                        foregroundColor: AppTheme.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        'Continue to Sign In',
                        style: GoogleFonts.manrope(
                          fontSize: 12,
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

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          return SafeArea(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildTopBar(isDesktop),
                  _buildMainContent(isDesktop),
                  _buildFooter(isDesktop),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // TOP BAR
  // ============================================================

  Widget _buildTopBar(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 18,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: isLoading ? null : () => Navigator.pop(context),
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: AppTheme.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppTheme.lightGrey),
              ),
              child: const Icon(
                Icons.arrow_back_rounded,
                color: AppTheme.charcoal,
                size: 20,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TRAVEL EXPLORER',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2.2,
                    color: AppTheme.primaryColor,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  'Create your account',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
              ],
            ),
          ),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AppTheme.primaryColor,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.person_add_alt_1_rounded,
              color: AppTheme.white,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // MAIN CONTENT
  // ============================================================

  Widget _buildMainContent(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: isDesktop ? 55 : 25,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: isDesktop
              ? Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: 5,
                child: _buildEditorialPanel(),
              ),
              const SizedBox(width: 70),
              Expanded(
                flex: 5,
                child: _buildSignupCard(),
              ),
            ],
          )
              : Column(
            children: [
              _buildEditorialPanel(),
              const SizedBox(height: 35),
              _buildSignupCard(),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // EDITORIAL PANEL
  // ============================================================

  Widget _buildEditorialPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(38),
      decoration: BoxDecoration(
        color: AppTheme.primaryColor,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.gold.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(
                color: AppTheme.softGold.withValues(alpha: 0.30),
              ),
            ),
            child: const Icon(
              Icons.public_rounded,
              color: AppTheme.softGold,
              size: 25,
            ),
          ),
          const SizedBox(height: 28),
          Text(
            'More places.\nMore memories.',
            style: GoogleFonts.playfairDisplay(
              fontSize: 44,
              height: 1.08,
              fontWeight: FontWeight.w600,
              color: AppTheme.white,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Create your Travel Explorer account and make '
                'every journey easier to discover, save and plan.',
            style: GoogleFonts.manrope(
              fontSize: 13,
              height: 1.75,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 32),
          Container(
            height: 1,
            color: Colors.white.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 25),
          _buildFeaturePoint(
            Icons.explore_outlined,
            'Discover inspiring destinations',
          ),
          const SizedBox(height: 16),
          _buildFeaturePoint(
            Icons.favorite_border_rounded,
            'Create your personal wishlist',
          ),
          const SizedBox(height: 16),
          _buildFeaturePoint(
            Icons.luggage_outlined,
            'Manage your travel plans',
          ),
          const SizedBox(height: 16),
          _buildFeaturePoint(
            Icons.local_offer_outlined,
            'Find exclusive travel offers',
          ),
        ],
      ),
    );
  }

  Widget _buildFeaturePoint(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 19, color: AppTheme.softGold),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: GoogleFonts.manrope(
              fontSize: 11.5,
              fontWeight: FontWeight.w600,
              color: Colors.white70,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SIGNUP CARD
  // ============================================================

  Widget _buildSignupCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.lightGrey),
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create account',
              style: GoogleFonts.playfairDisplay(
                fontSize: 31,
                fontWeight: FontWeight.w700,
                color: AppTheme.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Join Travel Explorer and start planning.',
              style: GoogleFonts.manrope(
                fontSize: 12,
                color: AppTheme.grey,
              ),
            ),
            const SizedBox(height: 25),

            _buildLabel('FULL NAME'),
            const SizedBox(height: 8),
            _buildNameField(),

            const SizedBox(height: 15),

            _buildLabel('EMAIL ADDRESS'),
            const SizedBox(height: 8),
            _buildEmailField(),

            const SizedBox(height: 10),
            _buildEmailVerificationStatus(),

            if (!emailVerified) ...[
              const SizedBox(height: 10),
              _buildSendOtpButton(),
            ],

            if (otpSent && !emailVerified) ...[
              const SizedBox(height: 18),
              _buildLabel('6-DIGIT EMAIL OTP'),
              const SizedBox(height: 8),
              _buildOtpField(),
              const SizedBox(height: 12),
              _buildVerifyOtpButton(),
              const SizedBox(height: 10),
              _buildResendOtpRow(),
            ],

            const SizedBox(height: 20),

            _buildLabel('PASSWORD'),
            const SizedBox(height: 8),
            _buildPasswordField(),

            const SizedBox(height: 15),

            _buildLabel('CONFIRM PASSWORD'),
            const SizedBox(height: 8),
            _buildConfirmPasswordField(),

            const SizedBox(height: 15),

            _buildTermsRow(),

            const SizedBox(height: 21),

            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: isLoading ? null : _createAccount,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: AppTheme.white,
                  disabledBackgroundColor:
                  AppTheme.primaryColor.withValues(alpha: 0.55),
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: isLoading
                    ? const SizedBox(
                  width: 21,
                  height: 21,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.white,
                  ),
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      'Create account',
                      style: GoogleFonts.manrope(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Icon(
                      Icons.arrow_forward_rounded,
                      size: 18,
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 21),

            Center(
              child: Wrap(
                alignment: WrapAlignment.center,
                children: [
                  Text(
                    'Already have an account? ',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      color: AppTheme.grey,
                    ),
                  ),
                  InkWell(
                    onTap: isLoading
                        ? null
                        : () {
                      Navigator.pushReplacementNamed(
                        context,
                        '/login',
                      );
                    },
                    child: Text(
                      'Sign in',
                      style: GoogleFonts.manrope(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppTheme.primaryColor,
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
  // EMAIL VERIFICATION STATUS
  // ============================================================

  Widget _buildEmailVerificationStatus() {
    if (emailVerified) {
      return Row(
        children: [
          const Icon(
            Icons.verified_rounded,
            size: 18,
            color: AppTheme.successColor,
          ),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              'Email verified successfully',
              style: GoogleFonts.manrope(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: AppTheme.successColor,
              ),
            ),
          ),
        ],
      );
    }

    return Row(
      children: [
        Icon(
          Icons.info_outline_rounded,
          size: 16,
          color: AppTheme.grey,
        ),
        const SizedBox(width: 7),
        Expanded(
          child: Text(
            'Verify your email before creating an account.',
            style: GoogleFonts.manrope(
              fontSize: 10.5,
              color: AppTheme.grey,
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // SEND OTP BUTTON
  // ============================================================

  Widget _buildSendOtpButton() {
    return SizedBox(
      width: double.infinity,
      height: 46,
      child: OutlinedButton(
        onPressed: isSendingOtp ||
            isVerifyingOtp ||
            isLoading ||
            resendSeconds > 0
            ? null
            : _sendOtp,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppTheme.primaryColor,
          side: const BorderSide(color: AppTheme.primaryColor),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isSendingOtp
            ? const SizedBox(
          width: 19,
          height: 19,
          child: CircularProgressIndicator(strokeWidth: 2),
        )
            : Text(
          resendSeconds > 0
              ? 'Resend OTP in ${resendSeconds}s'
              : 'Send Email OTP',
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // OTP FIELD
  // ============================================================

  Widget _buildOtpField() {
    return TextFormField(
      controller: otpController,
      keyboardType: TextInputType.number,
      maxLength: 6,
      cursorColor: AppTheme.primaryColor,
      enabled: !isVerifyingOtp && !isLoading,
      onChanged: (_) => setState(() {}),
      style: GoogleFonts.manrope(
        fontSize: 18,
        fontWeight: FontWeight.w800,
        letterSpacing: 8,
        color: AppTheme.charcoal,
      ),
      decoration: _inputDecoration(
        hint: '000000',
        icon: Icons.mark_email_read_outlined,
      ).copyWith(
        counterText: '',
      ),
    );
  }

  // ============================================================
  // VERIFY OTP BUTTON
  // ============================================================

  Widget _buildVerifyOtpButton() {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isVerifyingOtp || isSendingOtp || isLoading
            ? null
            : _verifyOtp,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppTheme.successColor,
          foregroundColor: AppTheme.white,
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: isVerifyingOtp
            ? const SizedBox(
          width: 19,
          height: 19,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: AppTheme.white,
          ),
        )
            : Text(
          'Verify Email',
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // RESEND OTP ROW
  // ============================================================

  Widget _buildResendOtpRow() {
    return Center(
      child: TextButton(
        onPressed: resendSeconds > 0 ||
            isSendingOtp ||
            isVerifyingOtp ||
            isLoading
            ? null
            : _sendOtp,
        child: Text(
          resendSeconds > 0
              ? 'You can resend in ${resendSeconds}s'
              : 'Resend OTP',
          style: GoogleFonts.manrope(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: AppTheme.primaryColor,
          ),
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
        fontSize: 9,
        fontWeight: FontWeight.w800,
        letterSpacing: 1.2,
        color: AppTheme.grey,
      ),
    );
  }

  // ============================================================
  // NAME FIELD
  // ============================================================

  Widget _buildNameField() {
    return TextFormField(
      controller: nameController,
      textCapitalization: TextCapitalization.words,
      cursorColor: AppTheme.primaryColor,
      enabled: !isLoading,
      validator: (value) {
        final name = value?.trim() ?? '';

        if (name.isEmpty) {
          return 'Please enter your name';
        }

        if (name.length < 2) {
          return 'Please enter a valid name';
        }

        return null;
      },
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.charcoal,
      ),
      decoration: _inputDecoration(
        hint: 'Enter your full name',
        icon: Icons.person_outline_rounded,
      ),
    );
  }

  // ============================================================
  // EMAIL FIELD
  // ============================================================

  Widget _buildEmailField() {
    return TextFormField(
      controller: emailController,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      autocorrect: false,
      cursorColor: AppTheme.primaryColor,
      enabled: !isLoading && !isSendingOtp && !isVerifyingOtp,
      onChanged: _onEmailChanged,
      validator: _validateEmail,
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.charcoal,
      ),
      decoration: _inputDecoration(
        hint: 'you@example.com',
        icon: Icons.email_outlined,
      ),
    );
  }

  // ============================================================
  // PASSWORD FIELD
  // ============================================================

  Widget _buildPasswordField() {
    return TextFormField(
      controller: passwordController,
      obscureText: obscurePassword,
      cursorColor: AppTheme.primaryColor,
      enabled: !isLoading,
      validator: (value) {
        final password = value ?? '';

        if (password.isEmpty) {
          return 'Please enter a password';
        }

        if (password.length < 6) {
          return 'Use at least 6 characters';
        }

        return null;
      },
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.charcoal,
      ),
      decoration: _inputDecoration(
        hint: 'Create a password',
        icon: Icons.lock_outline_rounded,
      ).copyWith(
        suffixIcon: IconButton(
          onPressed: isLoading
              ? null
              : () {
            setState(() {
              obscurePassword = !obscurePassword;
            });
          },
          icon: Icon(
            obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 19,
            color: AppTheme.grey,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // CONFIRM PASSWORD FIELD
  // ============================================================

  Widget _buildConfirmPasswordField() {
    return TextFormField(
      controller: confirmPasswordController,
      obscureText: obscureConfirmPassword,
      cursorColor: AppTheme.primaryColor,
      enabled: !isLoading,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please confirm your password';
        }

        if (value != passwordController.text) {
          return 'Passwords do not match';
        }

        return null;
      },
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.charcoal,
      ),
      decoration: _inputDecoration(
        hint: 'Repeat your password',
        icon: Icons.lock_reset_outlined,
      ).copyWith(
        suffixIcon: IconButton(
          onPressed: isLoading
              ? null
              : () {
            setState(() {
              obscureConfirmPassword =
              !obscureConfirmPassword;
            });
          },
          icon: Icon(
            obscureConfirmPassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            size: 19,
            color: AppTheme.grey,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // TERMS
  // ============================================================

  Widget _buildTermsRow() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 22,
          height: 22,
          child: Checkbox(
            value: acceptTerms,
            onChanged: isLoading
                ? null
                : (value) {
              setState(() {
                acceptTerms = value ?? false;
              });
            },
            activeColor: AppTheme.primaryColor,
            side: const BorderSide(
              color: AppTheme.lightGrey,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(5),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text.rich(
            TextSpan(
              text: 'I agree to the ',
              style: GoogleFonts.manrope(
                fontSize: 10.5,
                height: 1.5,
                color: AppTheme.grey,
              ),
              children: [
                TextSpan(
                  text: 'Terms of Service',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryColor,
                  ),
                ),
                TextSpan(
                  text: ' and ',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    color: AppTheme.grey,
                  ),
                ),
                TextSpan(
                  text: 'Privacy Policy',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.primaryColor,
                  ),
                ),
                TextSpan(
                  text: '.',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        size: 20,
        color: AppTheme.primaryColor,
      ),
      hintStyle: GoogleFonts.manrope(
        fontSize: 11,
        color: AppTheme.grey,
      ),
      filled: true,
      fillColor: AppTheme.ivory,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 18,
      ),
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppTheme.primaryColor,
          width: 1.2,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppTheme.errorColor,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppTheme.errorColor,
        ),
      ),
    );
  }

  // ============================================================
  // FOOTER
  // ============================================================

  Widget _buildFooter(bool isDesktop) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(
        top: isDesktop ? 30 : 15,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 24,
        vertical: 28,
      ),
      color: AppTheme.primaryColor,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1080),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  'TRAVEL EXPLORER',
                  style: GoogleFonts.playfairDisplay(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.white,
                  ),
                ),
              ),
              Flexible(
                child: Text(
                  'Discover. Explore. Remember.',
                  textAlign: TextAlign.end,
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    color: AppTheme.softGold,
                    fontWeight: FontWeight.w600,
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
