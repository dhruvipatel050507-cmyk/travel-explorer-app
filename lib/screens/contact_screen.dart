import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key});

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();

  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final phoneController = TextEditingController();
  final subjectController = TextEditingController();
  final messageController = TextEditingController();

  String selectedTopic = 'General enquiry';

  bool _isSubmitting = false;

  final topics = const [
    'General enquiry',
    'Booking assistance',
    'Hotel enquiry',
    'Tour package',
    'Travel planning',
    'Feedback',
  ];

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    subjectController.dispose();
    messageController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    FocusScope.of(context).unfocus();

    setState(() {
      _isSubmitting = true;
    });

    try {
      final success = await ApiService.addRecord(
        'Contacts',
        {
          'name': nameController.text.trim(),
          'email': emailController.text.trim(),
          'phone': phoneController.text.trim(),
          'subject': subjectController.text.trim(),
          'message': messageController.text.trim(),
          'createdAt': DateTime.now().toIso8601String(),
        },
      );

      if (!mounted) {
        return;
      }

      if (success) {
        _clearForm();
        _showSuccessDialog();
      } else {
        _showErrorSnackBar(
          'Unable to send your message. Please try again.',
        );
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      _showErrorSnackBar(
        'Something went wrong. Please try again.',
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSubmitting = false;
        });
      }
    }
  }

  void _clearForm() {
    nameController.clear();
    emailController.clear();
    phoneController.clear();
    subjectController.clear();
    messageController.clear();

    setState(() {
      selectedTopic = 'General enquiry';
    });
  }

  void _showSuccessDialog() {
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          backgroundColor: AppTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: 460,
            ),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: AppTheme.successColor.withOpacity(0.10),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check_rounded,
                      color: AppTheme.successColor,
                      size: 36,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    'Message received',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Thank you for contacting Travel Explorer. '
                        'Your message has been successfully submitted. '
                        'Our travel team will get back to you soon.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      height: 1.65,
                      color: AppTheme.grey,
                    ),
                  ),
                  const SizedBox(height: 25),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.navy,
                        foregroundColor: AppTheme.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                      child: Text(
                        'Done',
                        style: GoogleFonts.manrope(
                          fontSize: 13,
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

  void _showErrorSnackBar(String message) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: GoogleFonts.manrope(
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
        backgroundColor: AppTheme.errorColor,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isDesktop = constraints.maxWidth >= 900;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              const SliverToBoxAdapter(
                child: AppHeader(
                  currentPage: 'Contact',
                ),
              ),
              SliverToBoxAdapter(
                child: _buildHero(isDesktop),
              ),
              SliverToBoxAdapter(
                child: _buildContactSection(isDesktop),
              ),
              SliverToBoxAdapter(
                child: _buildBottomCta(isDesktop),
              ),
              const SliverToBoxAdapter(
                child: AppFooter(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHero(bool isDesktop) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        isDesktop ? 30 : 16,
        18,
        isDesktop ? 30 : 16,
        0,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 70 : 25,
        vertical: isDesktop ? 65 : 48,
      ),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(
          isDesktop ? 30 : 24,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: isDesktop ? 25 : -15,
            top: -20,
            child: Container(
              width: isDesktop ? 190 : 120,
              height: isDesktop ? 190 : 120,
              decoration: BoxDecoration(
                color: AppTheme.gold.withOpacity(0.08),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Positioned(
            left: isDesktop ? 10 : -35,
            bottom: -55,
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                color: AppTheme.softGold.withOpacity(0.05),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                maxWidth: 900,
              ),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: AppTheme.softGold.withOpacity(0.25),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.chat_bubble_outline_rounded,
                          size: 14,
                          color: AppTheme.softGold,
                        ),
                        const SizedBox(width: 7),
                        Text(
                          'WE ARE HERE TO HELP',
                          style: GoogleFonts.manrope(
                            fontSize: 9,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.5,
                            color: AppTheme.softGold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),
                  Text(
                    'Let’s plan your\nnext journey.',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: isDesktop ? 56 : 39,
                      height: 1.05,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.white,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 650,
                    ),
                    child: Text(
                      'Have a question about a destination, hotel, '
                          'package or your next adventure? Our travel team '
                          'is ready to help.',
                      textAlign: TextAlign.center,
                      style: GoogleFonts.manrope(
                        fontSize: 13,
                        height: 1.7,
                        color: AppTheme.white.withOpacity(0.72),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactSection(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 64 : 20,
        vertical: isDesktop ? 70 : 45,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 1160,
          ),
          child: isDesktop
              ? Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 4,
                child: _buildContactInfo(isDesktop),
              ),
              const SizedBox(width: 55),
              Expanded(
                flex: 6,
                child: _buildFormCard(),
              ),
            ],
          )
              : Column(
            children: [
              _buildContactInfo(isDesktop),
              const SizedBox(height: 35),
              _buildFormCard(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContactInfo(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'CONTACT TRAVEL EXPLORER',
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.8,
            color: AppTheme.gold,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'We are only a message away.',
          style: GoogleFonts.playfairDisplay(
            fontSize: isDesktop ? 38 : 31,
            height: 1.12,
            fontWeight: FontWeight.w700,
            color: AppTheme.charcoal,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Whether you already know where you want to go '
              'or simply need some inspiration, we can help you '
              'find the right experience.',
          style: GoogleFonts.manrope(
            fontSize: 12.5,
            height: 1.75,
            color: AppTheme.grey,
          ),
        ),
        const SizedBox(height: 30),
        _buildInfoItem(
          icon: Icons.email_outlined,
          title: 'Email',
          value: 'hello@travelexplorer.com',
        ),
        const SizedBox(height: 16),
        _buildInfoItem(
          icon: Icons.phone_outlined,
          title: 'Phone',
          value: '+91 00000 00000',
        ),
        const SizedBox(height: 16),
        _buildInfoItem(
          icon: Icons.location_on_outlined,
          title: 'Office',
          value: 'India · Travel Explorer',
        ),
        const SizedBox(height: 28),
        _buildSupportCard(),
      ],
    );
  }

  Widget _buildInfoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: AppTheme.tealSoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: AppTheme.navy,
              size: 20,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title.toUpperCase(),
                  style: GoogleFonts.manrope(
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1,
                    color: AppTheme.grey,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.manrope(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.charcoal,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSupportCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppTheme.white,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.support_agent_rounded,
              color: AppTheme.gold,
              size: 21,
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Travel support',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: AppTheme.charcoal,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  'Need help choosing a destination or booking? '
                      'Send us your question and we will guide you.',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    height: 1.55,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius: BorderRadius.circular(27),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.035),
            blurRadius: 30,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 43,
                  height: 43,
                  decoration: BoxDecoration(
                    color: AppTheme.navy,
                    borderRadius: BorderRadius.circular(13),
                  ),
                  child: const Icon(
                    Icons.edit_note_rounded,
                    color: AppTheme.white,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Send us a message',
                        style: GoogleFonts.playfairDisplay(
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          color: AppTheme.charcoal,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        'Tell us what you need.',
                        style: GoogleFonts.manrope(
                          fontSize: 10.5,
                          color: AppTheme.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 27),
            LayoutBuilder(
              builder: (context, constraints) {
                if (constraints.maxWidth < 520) {
                  return Column(
                    children: [
                      _buildTextField(
                        controller: nameController,
                        label: 'Your name',
                        hint: 'Enter your name',
                        icon: Icons.person_outline_rounded,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      _buildTextField(
                        controller: emailController,
                        label: 'Email',
                        hint: 'you@example.com',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          final email = value?.trim() ?? '';

                          if (email.isEmpty) {
                            return 'Enter your email';
                          }

                          if (!email.contains('@') ||
                              !email.contains('.')) {
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),
                    ],
                  );
                }

                return Row(
                  children: [
                    Expanded(
                      child: _buildTextField(
                        controller: nameController,
                        label: 'Your name',
                        hint: 'Enter your name',
                        icon: Icons.person_outline_rounded,
                        validator: (value) {
                          if (value == null ||
                              value.trim().isEmpty) {
                            return 'Please enter your name';
                          }
                          return null;
                        },
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: _buildTextField(
                        controller: emailController,
                        label: 'Email',
                        hint: 'you@example.com',
                        icon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          final email = value?.trim() ?? '';

                          if (email.isEmpty) {
                            return 'Enter your email';
                          }

                          if (!email.contains('@') ||
                              !email.contains('.')) {
                            return 'Enter a valid email';
                          }

                          return null;
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 15),
            _buildTextField(
              controller: phoneController,
              label: 'Phone',
              hint: '+91 98765 43210',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
              validator: (value) {
                final phone = value?.trim() ?? '';

                if (phone.isEmpty) {
                  return 'Please enter your phone number';
                }

                if (phone.length < 10) {
                  return 'Enter a valid phone number';
                }

                return null;
              },
            ),
            const SizedBox(height: 15),
            _buildTopicField(),
            const SizedBox(height: 15),
            _buildTextField(
              controller: subjectController,
              label: 'Subject',
              hint: 'What can we help with?',
              icon: Icons.subject_rounded,
              validator: (value) {
                if (value == null ||
                    value.trim().isEmpty) {
                  return 'Please enter a subject';
                }

                return null;
              },
            ),
            const SizedBox(height: 15),
            _buildMessageField(),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton.icon(
                onPressed: _isSubmitting ? null : _submitForm,
                icon: _isSubmitting
                    ? const SizedBox(
                  width: 19,
                  height: 19,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: AppTheme.white,
                  ),
                )
                    : const Icon(
                  Icons.arrow_forward_rounded,
                  size: 19,
                ),
                label: Text(
                  _isSubmitting ? 'Sending...' : 'Send message',
                  style: GoogleFonts.manrope(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  disabledBackgroundColor:
                  AppTheme.navy.withOpacity(0.65),
                  foregroundColor: AppTheme.white,
                  disabledForegroundColor: AppTheme.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 15),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 14,
                  color: AppTheme.grey,
                ),
                const SizedBox(width: 6),
                Text(
                  'Your information is kept private.',
                  style: GoogleFonts.manrope(
                    fontSize: 10,
                    color: AppTheme.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      cursorColor: AppTheme.gold,
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.charcoal,
      ),
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(
          icon,
          size: 19,
          color: AppTheme.gold,
        ),
        labelStyle: GoogleFonts.manrope(
          fontSize: 11,
          color: AppTheme.grey,
        ),
        hintStyle: GoogleFonts.manrope(
          fontSize: 11,
          color: AppTheme.grey.withOpacity(0.70),
        ),
        filled: true,
        fillColor: AppTheme.ivory,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 17,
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
            color: AppTheme.gold,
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
      ),
    );
  }

  Widget _buildTopicField() {
    return DropdownButtonFormField<String>(
      initialValue: selectedTopic,
      onChanged: _isSubmitting
          ? null
          : (value) {
        if (value == null) {
          return;
        }

        setState(() {
          selectedTopic = value;
        });
      },
      dropdownColor: AppTheme.white,
      icon: const Icon(
        Icons.keyboard_arrow_down_rounded,
        color: AppTheme.grey,
      ),
      style: GoogleFonts.manrope(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppTheme.charcoal,
      ),
      decoration: InputDecoration(
        labelText: 'Topic',
        prefixIcon: const Icon(
          Icons.category_outlined,
          size: 19,
          color: AppTheme.gold,
        ),
        filled: true,
        fillColor: AppTheme.ivory,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 17,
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
            color: AppTheme.gold,
            width: 1.2,
          ),
        ),
      ),
      items: topics.map((topic) {
        return DropdownMenuItem<String>(
          value: topic,
          child: Text(topic),
        );
      }).toList(),
    );
  }

  Widget _buildMessageField() {
    return TextFormField(
      controller: messageController,
      maxLines: 5,
      minLines: 4,
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Please enter your message';
        }

        if (value.trim().length < 10) {
          return 'Please provide a little more detail';
        }

        return null;
      },
      cursorColor: AppTheme.gold,
      style: GoogleFonts.manrope(
        fontSize: 12,
        height: 1.5,
        color: AppTheme.charcoal,
      ),
      decoration: InputDecoration(
        labelText: 'Message',
        hintText: 'Tell us how we can help...',
        alignLabelWithHint: true,
        prefixIcon: const Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 5,
            bottom: 67,
          ),
          child: Icon(
            Icons.edit_note_rounded,
            size: 20,
            color: AppTheme.gold,
          ),
        ),
        labelStyle: GoogleFonts.manrope(
          fontSize: 11,
          color: AppTheme.grey,
        ),
        hintStyle: GoogleFonts.manrope(
          fontSize: 11,
          color: AppTheme.grey,
        ),
        filled: true,
        fillColor: AppTheme.ivory,
        contentPadding: const EdgeInsets.fromLTRB(
          8,
          17,
          14,
          17,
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
            color: AppTheme.gold,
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
      ),
    );
  }

  Widget _buildBottomCta(bool isDesktop) {
    return Container(
      margin: EdgeInsets.only(
        top: 10,
        bottom: 65,
      ),
      padding: EdgeInsets.symmetric(
        horizontal: isDesktop ? 70 : 24,
        vertical: isDesktop ? 55 : 45,
      ),
      color: AppTheme.cream,
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: 850,
          ),
          child: Column(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: AppTheme.white,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.travel_explore_rounded,
                  color: AppTheme.gold,
                  size: 25,
                ),
              ),
              const SizedBox(height: 17),
              Text(
                'Ready to explore?',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  fontSize: isDesktop ? 38 : 30,
                  fontWeight: FontWeight.w700,
                  color: AppTheme.charcoal,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Discover destinations, hotels and curated packages '
                    'for your next memorable journey.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  fontSize: 11,
                  height: 1.6,
                  color: AppTheme.grey,
                ),
              ),
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pushNamed(
                    context,
                    '/destinations',
                  );
                },
                icon: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 16,
                ),
                label: Text(
                  'EXPLORE DESTINATIONS',
                  style: GoogleFonts.manrope(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.7,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: AppTheme.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 23,
                    vertical: 15,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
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