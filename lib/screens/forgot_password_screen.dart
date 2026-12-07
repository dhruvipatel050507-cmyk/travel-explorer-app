
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import 'reset_password_screen.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final emailController = TextEditingController();
  final otpController = TextEditingController();

  bool isLoading = false;
  bool otpSent = false;
  bool isVerifying = false;

  @override
  void dispose() {
    emailController.dispose();
    otpController.dispose();
    super.dispose();
  }

  Future<void> _sendOtp() async {
    if (!_formKey.currentState!.validate()) return;

    FocusScope.of(context).unfocus();

    setState(() => isLoading = true);

    try {
      final result = await ApiService.sendPasswordResetOtp(
        emailController.text.trim(),
      );

      if (!mounted) return;

      setState(() => otpSent = true);

      _showMessage(
        result['message']?.toString() ??
            'Reset OTP sent. Check your email inbox and spam folder.',
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(_errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Future<void> _verifyOtp() async {
    final otp = otpController.text.trim();

    if (otp.length != 6 || int.tryParse(otp) == null) {
      _showMessage('Please enter the valid 6-digit OTP.',
          isError: true);
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() => isVerifying = true);

    try {
      final token = await ApiService.verifyPasswordResetOtp(
        email: emailController.text.trim(),
        otp: otp,
      );

      if (!mounted) return;

      final email = emailController.text.trim();

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ResetPasswordScreen(
            email: email,
            token: token,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      _showMessage(_errorMessage(e), isError: true);
    } finally {
      if (mounted) setState(() => isVerifying = false);
    }
  }

  String _errorMessage(Object error) {
    return error.toString().replaceFirst('Exception: ', '');
  }

  void _showMessage(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor:
        isError ? AppTheme.errorColor : AppTheme.primaryColor,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isDesktop = constraints.maxWidth >= 900;

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                children: [
                  _buildTopBar(isDesktop),
                  Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: isDesktop ? 64 : 20,
                      vertical: isDesktop ? 52 : 24,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints:
                        const BoxConstraints(maxWidth: 1080),
                        child: isDesktop
                            ? Row(
                          crossAxisAlignment:
                          CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              flex: 5,
                              child: _buildEditorialPanel(),
                            ),
                            const SizedBox(width: 65),
                            Expanded(
                              flex: 4,
                              child: _buildResetCard(),
                            ),
                          ],
                        )
                            : Column(
                          children: [
                            _buildEditorialPanel(),
                            const SizedBox(height: 30),
                            _buildResetCard(),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildFooter(isDesktop),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildTopBar(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: 18,
      ),
      child: Row(
        children: [
          InkWell(
            onTap: () => Navigator.pop(context),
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
                size: 20,
                color: AppTheme.charcoal,
              ),
            ),
          ),
          const SizedBox(width: 15),
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: AppTheme.navy,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.explore_rounded,
              color: AppTheme.softGold,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'TRAVEL EXPLORER',
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 2.2,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                'Account recovery',
                style: GoogleFonts.playfairDisplay(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                ),
              ),
            ],
          ),
          const Spacer(),
          if (isDesktop)
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 9,
              ),
              decoration: BoxDecoration(
                color: AppTheme.tealSoft,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.verified_user_outlined,
                    size: 15,
                    color: AppTheme.successColor,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    'Secure recovery',
                    style: GoogleFonts.manrope(
                      fontSize: 10,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.navy,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEditorialPanel() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.12),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: AppTheme.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppTheme.softGold.withOpacity(0.25),
              ),
            ),
            child: const Icon(
              Icons.key_rounded,
              color: AppTheme.softGold,
              size: 25,
            ),
          ),
          const SizedBox(height: 27),
          Text(
            'A fresh start\nfor your journey.',
            style: GoogleFonts.playfairDisplay(
              fontSize: 40,
              height: 1.08,
              fontWeight: FontWeight.w600,
              color: AppTheme.white,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Verify your email address and create a new password '
                'to get back to exploring extraordinary destinations.',
            style: GoogleFonts.manrope(
              fontSize: 13,
              height: 1.75,
              color: AppTheme.white.withOpacity(0.72),
            ),
          ),
          const SizedBox(height: 32),
          Container(
            height: 1,
            color: AppTheme.white.withOpacity(0.10),
          ),
          const SizedBox(height: 25),
          _securityPoint(
            Icons.verified_user_outlined,
            'Secure account recovery',
          ),
          const SizedBox(height: 16),
          _securityPoint(
            Icons.mark_email_read_outlined,
            'One-time code sent to your email',
          ),
          const SizedBox(height: 16),
          _securityPoint(
            Icons.shield_outlined,
            'Protected password reset',
          ),
        ],
      ),
    );
  }

  Widget _securityPoint(IconData icon, String text) {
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
              color: AppTheme.white.withOpacity(0.72),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildResetCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: AppTheme.lightGrey),
        boxShadow: [
          BoxShadow(
            color: AppTheme.navy.withOpacity(0.055),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              otpSent ? 'Verify your email' : 'Forgot password?',
              style: GoogleFonts.playfairDisplay(
                fontSize: 29,
                fontWeight: FontWeight.w700,
                color: AppTheme.charcoal,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              otpSent
                  ? 'Enter the 6-digit code sent to your email.'
                  : 'Enter your registered email to receive a secure reset code.',
              style: GoogleFonts.manrope(
                fontSize: 12,
                height: 1.6,
                color: AppTheme.grey,
              ),
            ),
            const SizedBox(height: 25),
            _fieldLabel('EMAIL ADDRESS'),
            const SizedBox(height: 8),
            TextFormField(
              controller: emailController,
              enabled: !otpSent && !isLoading,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              cursorColor: AppTheme.primaryColor,
              validator: (value) {
                final email = value?.trim() ?? '';
                if (email.isEmpty) return 'Please enter your email';
                if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                    .hasMatch(email)) {
                  return 'Please enter a valid email';
                }
                return null;
              },
              style: GoogleFonts.manrope(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppTheme.charcoal,
              ),
              decoration: _inputDecoration(
                hint: 'you@example.com',
                icon: Icons.email_outlined,
              ),
            ),
            if (otpSent) ...[
              const SizedBox(height: 20),
              _fieldLabel('6-DIGIT VERIFICATION CODE'),
              const SizedBox(height: 8),
              TextFormField(
                controller: otpController,
                keyboardType: TextInputType.number,
                maxLength: 6,
                cursorColor: AppTheme.primaryColor,
                style: GoogleFonts.manrope(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 5,
                  color: AppTheme.charcoal,
                ),
                decoration: _inputDecoration(
                  hint: '••••••',
                  icon: Icons.password_rounded,
                ).copyWith(counterText: ''),
              ),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: isLoading || isVerifying
                      ? null
                      : () {
                    setState(() {
                      otpSent = false;
                      otpController.clear();
                    });
                  },
                  child: Text(
                    'Change email',
                    style: GoogleFonts.manrope(
                      color: AppTheme.primaryColor,
                      fontWeight: FontWeight.w700,
                      fontSize: 11,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 18),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppTheme.cream,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    size: 17,
                    color: AppTheme.gold,
                  ),
                  const SizedBox(width: 9),
                  Expanded(
                    child: Text(
                      otpSent
                          ? 'Check your inbox and spam folder. The code expires in 5 minutes.'
                          : 'Use the email address linked to your Travel Explorer account.',
                      style: GoogleFonts.manrope(
                        fontSize: 10,
                        height: 1.5,
                        color: AppTheme.grey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: (isLoading || isVerifying)
                    ? null
                    : otpSent
                    ? _verifyOtp
                    : _sendOtp,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryColor,
                  foregroundColor: AppTheme.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: (isLoading || isVerifying)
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
                      otpSent ? 'Verify code' : 'Send reset code',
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
            if (otpSent) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: isLoading || isVerifying
                      ? null
                      : _sendOtp,
                  child: Text(
                    'Resend OTP',
                    style: GoogleFonts.manrope(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.primaryColor,
                    ),
                  ),
                ),
              ),
            ],
            const SizedBox(height: 15),
            Center(
              child: InkWell(
                onTap: () => Navigator.pop(context),
                child: Text(
                  'Remember your password?  Sign in',
                  style: GoogleFonts.manrope(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryColor,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _fieldLabel(String text) {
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
        borderSide: BorderSide(color: AppTheme.lightGrey),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide(color: AppTheme.lightGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: const BorderSide(
          color: AppTheme.primaryColor,
          width: 1.2,
        ),
      ),
    );
  }

  Widget _buildFooter(bool isDesktop) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.only(top: isDesktop ? 30 : 15),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 24,
        vertical: 28,
      ),
      color: AppTheme.navy,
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
              Text(
                'Your journey starts here.',
                style: GoogleFonts.manrope(
                  fontSize: 10,
                  color: AppTheme.softGold,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
