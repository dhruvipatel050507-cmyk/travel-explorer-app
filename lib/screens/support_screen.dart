import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class SupportScreen extends StatefulWidget {
  const SupportScreen({super.key});

  @override
  State<SupportScreen> createState() => _SupportScreenState();
}

class _SupportScreenState extends State<SupportScreen> {
  final TextEditingController _searchController =
  TextEditingController();

  String _selectedCategory = 'All';

  final List<String> _categories = [
    'All',
    'Booking',
    'Payment',
    'Trips',
    'Account',
  ];

  final List<_FaqItem> _faqs = const [
    _FaqItem(
      category: 'Booking',
      question: 'How can I book a destination?',
      answer:
      'Choose a destination, hotel or tour package and select the booking option. Enter your travel dates and guest details, then confirm your reservation.',
    ),
    _FaqItem(
      category: 'Booking',
      question: 'Can I change my travel dates?',
      answer:
      'Yes. If your reservation allows date changes, you can update your travel dates before your journey begins. Availability and additional charges may apply.',
    ),
    _FaqItem(
      category: 'Payment',
      question: 'When do I need to pay?',
      answer:
      'Your booking summary displays the total amount and payment status. Payment processing can be connected to your preferred payment provider later.',
    ),
    _FaqItem(
      category: 'Payment',
      question: 'Where can I see my booking amount?',
      answer:
      'Your complete price breakdown is shown during checkout and in your booking confirmation.',
    ),
    _FaqItem(
      category: 'Trips',
      question: 'Where can I see my upcoming trips?',
      answer:
      'Open My Trips from your account navigation. Your confirmed upcoming and previous journeys can be displayed there.',
    ),
    _FaqItem(
      category: 'Trips',
      question: 'Can I view my booking reference?',
      answer:
      'Yes. Every confirmed reservation has a booking reference that can be used when contacting Travel Explorer support.',
    ),
    _FaqItem(
      category: 'Account',
      question: 'How can I update my profile?',
      answer:
      'Open your Profile section to update your account information and preferences.',
    ),
    _FaqItem(
      category: 'Account',
      question: 'I forgot my password. What should I do?',
      answer:
      'Use the Forgot Password option on the login screen and follow the available password recovery steps.',
    ),
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<_FaqItem> get _filteredFaqs {
    final query = _searchController.text.trim().toLowerCase();

    return _faqs.where((faq) {
      final matchesCategory =
          _selectedCategory == 'All' ||
              faq.category == _selectedCategory;

      final matchesSearch =
          query.isEmpty ||
              faq.question.toLowerCase().contains(query) ||
              faq.answer.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  // ============================================================
  // CONTACT DIALOG
  // ============================================================

  void _showContactDialog({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: AppTheme.white,
          insetPadding:
          const EdgeInsets.symmetric(horizontal: 22),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
          child: ConstrainedBox(
            constraints:
            const BoxConstraints(maxWidth: 460),
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: AppTheme.tealSoft,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      icon,
                      color: AppTheme.navy,
                      size: 29,
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.playfairDisplay(
                      fontSize: 27,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.charcoal,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    subtitle,
                    textAlign: TextAlign.center,
                    style: GoogleFonts.manrope(
                      fontSize: 13,
                      height: 1.7,
                      color: AppTheme.grey,
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(dialogContext);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.navy,
                        foregroundColor: AppTheme.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(13),
                        ),
                      ),
                      child: Text(
                        'CLOSE',
                        style: GoogleFonts.manrope(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1,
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
          final isDesktop =
              constraints.maxWidth >= 1000;
          final isTablet =
              constraints.maxWidth >= 650;

          return CustomScrollView(
            physics: const BouncingScrollPhysics(),
            slivers: [
              // --------------------------------------------------
              // HEADER
              // --------------------------------------------------

              const SliverToBoxAdapter(
                child: AppHeader(),
              ),

              // --------------------------------------------------
              // HERO
              // --------------------------------------------------

              SliverToBoxAdapter(
                child: _buildHero(
                  isDesktop,
                  isTablet,
                ),
              ),

              // --------------------------------------------------
              // MAIN CONTENT
              // --------------------------------------------------

              SliverToBoxAdapter(
                child: _buildMainContent(
                  isDesktop,
                  isTablet,
                ),
              ),

              // --------------------------------------------------
              // FOOTER
              // --------------------------------------------------

              const SliverToBoxAdapter(
                child: AppFooter(),
              ),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // HERO
  // ============================================================

  Widget _buildHero(
      bool isDesktop,
      bool isTablet,
      ) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.navy,
            AppTheme.tealDark,
          ],
        ),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(
          isDesktop
              ? 72
              : isTablet
              ? 42
              : 20,
          isDesktop
              ? 58
              : isTablet
              ? 48
              : 42,
          isDesktop
              ? 72
              : isTablet
              ? 42
              : 20,
          isDesktop
              ? 62
              : isTablet
              ? 52
              : 46,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints:
            const BoxConstraints(maxWidth: 1120),
            child: Column(
              children: [
                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.white
                        .withOpacity(0.08),
                    borderRadius:
                    BorderRadius.circular(30),
                    border: Border.all(
                      color: AppTheme.softGold
                          .withOpacity(0.30),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.support_agent_rounded,
                        color: AppTheme.softGold,
                        size: 15,
                      ),
                      const SizedBox(width: 7),
                      Text(
                        'TRAVEL WITH CONFIDENCE',
                        style:
                        GoogleFonts.manrope(
                          fontSize: 9,
                          fontWeight:
                          FontWeight.w800,
                          letterSpacing: 1.6,
                          color:
                          AppTheme.softGold,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                Text(
                  'How can we help?',
                  textAlign: TextAlign.center,
                  style:
                  GoogleFonts.playfairDisplay(
                    fontSize: isDesktop
                        ? 54
                        : isTablet
                        ? 46
                        : 38,
                    fontWeight:
                    FontWeight.w600,
                    height: 1.08,
                    color: AppTheme.white,
                  ),
                ),

                const SizedBox(height: 13),

                ConstrainedBox(
                  constraints:
                  const BoxConstraints(
                    maxWidth: 650,
                  ),
                  child: Text(
                    'Find answers, explore booking guidance, or connect with our travel support team.',
                    textAlign: TextAlign.center,
                    style:
                    GoogleFonts.manrope(
                      fontSize: isDesktop
                          ? 14
                          : 12,
                      height: 1.7,
                      color: AppTheme.white
                          .withOpacity(0.72),
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                _buildSearchBox(
                  isDesktop,
                  isTablet,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SEARCH
  // ============================================================

  Widget _buildSearchBox(
      bool isDesktop,
      bool isTablet,
      ) {
    return Container(
      constraints:
      const BoxConstraints(maxWidth: 760),
      height: isDesktop
          ? 64
          : isTablet
          ? 60
          : 56,
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius:
        BorderRadius.circular(17),
        border: Border.all(
          color: AppTheme.white
              .withOpacity(0.20),
        ),
        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(0.16),
            blurRadius: 28,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (_) {
          setState(() {});
        },
        style: GoogleFonts.manrope(
          fontSize: 13,
          color: AppTheme.charcoal,
          fontWeight: FontWeight.w600,
        ),
        decoration: InputDecoration(
          hintText:
          'Search your question...',
          hintStyle:
          GoogleFonts.manrope(
            fontSize: 13,
            color: AppTheme.grey,
          ),
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppTheme.gold,
            size: 23,
          ),
          suffixIcon:
          _searchController.text.isNotEmpty
              ? IconButton(
            onPressed: () {
              _searchController
                  .clear();

              setState(() {});
            },
            icon: const Icon(
              Icons.close_rounded,
              color: AppTheme.grey,
              size: 19,
            ),
          )
              : null,
          border: InputBorder.none,
          contentPadding:
          const EdgeInsets.symmetric(
            horizontal: 10,
            vertical: 20,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MAIN CONTENT
  // ============================================================

  Widget _buildMainContent(
      bool isDesktop,
      bool isTablet,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        isDesktop
            ? 72
            : isTablet
            ? 42
            : 20,
        isDesktop
            ? 64
            : isTablet
            ? 52
            : 42,
        isDesktop
            ? 72
            : isTablet
            ? 42
            : 20,
        isDesktop
            ? 70
            : isTablet
            ? 55
            : 45,
      ),
      child: Center(
        child: ConstrainedBox(
          constraints:
          const BoxConstraints(
            maxWidth: 1120,
          ),
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              _buildSectionIntro(
                isDesktop,
              ),

              const SizedBox(height: 28),

              _buildCategoryBar(),

              const SizedBox(height: 30),

              _buildFaqSection(
                isDesktop,
              ),

              const SizedBox(height: 58),

              _buildContactSection(
                isDesktop,
                isTablet,
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ============================================================
  // SECTION INTRO
  // ============================================================

  Widget _buildSectionIntro(
      bool isDesktop,
      ) {
    return Row(
      crossAxisAlignment:
      CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                'FREQUENTLY ASKED',
                style: GoogleFonts.manrope(
                  fontSize: 9,
                  fontWeight:
                  FontWeight.w800,
                  letterSpacing: 1.9,
                  color: AppTheme.gold,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Answers for your journey',
                style:
                GoogleFonts.playfairDisplay(
                  fontSize:
                  isDesktop ? 38 : 30,
                  fontWeight:
                  FontWeight.w600,
                  color:
                  AppTheme.charcoal,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                'Everything you need to know before, during and after your trip.',
                style: GoogleFonts.manrope(
                  fontSize: 12,
                  height: 1.6,
                  color: AppTheme.grey,
                ),
              ),
            ],
          ),
        ),
        if (isDesktop)
          Container(
            padding:
            const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: AppTheme.tealSoft,
              borderRadius:
              BorderRadius.circular(30),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.verified_outlined,
                  color: AppTheme.navy,
                  size: 15,
                ),
                const SizedBox(width: 7),
                Text(
                  '${_filteredFaqs.length} ANSWERS',
                  style:
                  GoogleFonts.manrope(
                    fontSize: 8,
                    fontWeight:
                    FontWeight.w800,
                    letterSpacing: 1,
                    color:
                    AppTheme.navy,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  // ============================================================
  // CATEGORY BAR
  // ============================================================

  Widget _buildCategoryBar() {
    return SizedBox(
      height: 46,
      child: ListView.separated(
        scrollDirection:
        Axis.horizontal,
        physics:
        const BouncingScrollPhysics(),
        itemCount: _categories.length,
        separatorBuilder:
            (context, index) =>
        const SizedBox(width: 8),
        itemBuilder:
            (context, index) {
          final category =
          _categories[index];

          final selected =
              category ==
                  _selectedCategory;

          return InkWell(
            onTap: () {
              setState(() {
                _selectedCategory =
                    category;
              });
            },
            borderRadius:
            BorderRadius.circular(30),
            child: AnimatedContainer(
              duration: const Duration(
                milliseconds: 220,
              ),
              padding:
              const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 11,
              ),
              decoration: BoxDecoration(
                color: selected
                    ? AppTheme.navy
                    : AppTheme.white,
                borderRadius:
                BorderRadius.circular(
                  30,
                ),
                border: Border.all(
                  color: selected
                      ? AppTheme.navy
                      : AppTheme.lightGrey,
                ),
                boxShadow: selected
                    ? [
                  BoxShadow(
                    color: AppTheme.navy
                        .withOpacity(
                      0.12,
                    ),
                    blurRadius: 12,
                    offset:
                    const Offset(
                      0,
                      5,
                    ),
                  ),
                ]
                    : null,
              ),
              child: Text(
                category,
                style:
                GoogleFonts.manrope(
                  fontSize: 10,
                  fontWeight:
                  FontWeight.w800,
                  color: selected
                      ? AppTheme.white
                      : AppTheme.charcoal,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // FAQ SECTION
  // ============================================================

  Widget _buildFaqSection(
      bool isDesktop,
      ) {
    final faqs = _filteredFaqs;

    if (faqs.isEmpty) {
      return _buildEmptySearchState();
    }

    if (isDesktop) {
      return GridView.builder(
        shrinkWrap: true,
        physics:
        const NeverScrollableScrollPhysics(),
        itemCount: faqs.length,
        gridDelegate:
        const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 18,
          mainAxisSpacing: 18,
          childAspectRatio: 1.95,
        ),
        itemBuilder:
            (context, index) {
          return _buildFaqCard(
            faqs[index],
          );
        },
      );
    }

    return Column(
      children: faqs.map(
            (faq) {
          return Padding(
            padding:
            const EdgeInsets.only(
              bottom: 14,
            ),
            child: _buildFaqCard(
              faq,
            ),
          );
        },
      ).toList(),
    );
  }

  // ============================================================
  // FAQ CARD
  // ============================================================

  Widget _buildFaqCard(
      _FaqItem faq,
      ) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius:
        BorderRadius.circular(20),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
        boxShadow: [
          BoxShadow(
            color:
            Colors.black.withOpacity(
              0.025,
            ),
            blurRadius: 16,
            offset:
            const Offset(0, 7),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(
          dividerColor:
          Colors.transparent,
          splashColor: AppTheme.navy
              .withOpacity(0.04),
        ),
        child: ExpansionTile(
          tilePadding:
          const EdgeInsets.symmetric(
            horizontal: 20,
            vertical: 7,
          ),
          childrenPadding:
          const EdgeInsets.fromLTRB(
            20,
            0,
            20,
            20,
          ),
          iconColor: AppTheme.gold,
          collapsedIconColor:
          AppTheme.grey,
          title: Text(
            faq.question,
            style:
            GoogleFonts.manrope(
              fontSize: 12,
              fontWeight:
              FontWeight.w800,
              color:
              AppTheme.charcoal,
            ),
          ),
          subtitle: Padding(
            padding:
            const EdgeInsets.only(
              top: 5,
            ),
            child: Row(
              children: [
                Container(
                  width: 5,
                  height: 5,
                  decoration:
                  const BoxDecoration(
                    color: AppTheme.gold,
                    shape:
                    BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  faq.category
                      .toUpperCase(),
                  style:
                  GoogleFonts.manrope(
                    fontSize: 8,
                    fontWeight:
                    FontWeight.w800,
                    letterSpacing:
                    0.8,
                    color:
                    AppTheme.gold,
                  ),
                ),
              ],
            ),
          ),
          children: [
            Align(
              alignment:
              Alignment.centerLeft,
              child: Container(
                width: double.infinity,
                padding:
                const EdgeInsets.all(
                  13,
                ),
                decoration:
                BoxDecoration(
                  color:
                  AppTheme.surfaceSoft,
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
                ),
                child: Text(
                  faq.answer,
                  style:
                  GoogleFonts.manrope(
                    fontSize: 11,
                    height: 1.7,
                    color:
                    AppTheme.grey,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // EMPTY SEARCH
  // ============================================================

  Widget _buildEmptySearchState() {
    return Container(
      width: double.infinity,
      padding:
      const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 58,
      ),
      decoration: BoxDecoration(
        color: AppTheme.white,
        borderRadius:
        BorderRadius.circular(24),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: Column(
        children: [
          Container(
            width: 66,
            height: 66,
            decoration: BoxDecoration(
              color: AppTheme.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.search_off_rounded,
              color: AppTheme.navy,
              size: 29,
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'No answers found',
            style:
            GoogleFonts.playfairDisplay(
              fontSize: 24,
              fontWeight:
              FontWeight.w600,
              color:
              AppTheme.charcoal,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Try another search or choose a different category.',
            textAlign: TextAlign.center,
            style:
            GoogleFonts.manrope(
              fontSize: 12,
              color:
              AppTheme.grey,
            ),
          ),
          const SizedBox(height: 20),
          TextButton(
            onPressed: () {
              _searchController.clear();

              setState(() {
                _selectedCategory =
                'All';
              });
            },
            child: Text(
              'CLEAR FILTERS',
              style:
              GoogleFonts.manrope(
                fontSize: 9,
                fontWeight:
                FontWeight.w800,
                letterSpacing: 1,
                color:
                AppTheme.navy,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // CONTACT SECTION
  // ============================================================

  Widget _buildContactSection(
      bool isDesktop,
      bool isTablet,
      ) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(
        isDesktop
            ? 38
            : isTablet
            ? 30
            : 22,
      ),
      decoration: BoxDecoration(
        color: AppTheme.cream,
        borderRadius:
        BorderRadius.circular(28),
        border: Border.all(
          color: AppTheme.lightGrey,
        ),
      ),
      child: isDesktop
          ? Row(
        children: [
          Expanded(
            child:
            _buildContactIntro(),
          ),
          const SizedBox(
            width: 42,
          ),
          Expanded(
            child:
            _buildContactOptions(),
          ),
        ],
      )
          : Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          _buildContactIntro(),
          const SizedBox(height: 28),
          _buildContactOptions(),
        ],
      ),
    );
  }

  Widget _buildContactIntro() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius:
            BorderRadius.circular(14),
          ),
          child: const Icon(
            Icons.support_agent_rounded,
            color: AppTheme.gold,
            size: 24,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'STILL NEED HELP?',
          style: GoogleFonts.manrope(
            fontSize: 9,
            fontWeight:
            FontWeight.w800,
            letterSpacing: 1.8,
            color: AppTheme.gold,
          ),
        ),
        const SizedBox(height: 9),
        Text(
          'Talk to our travel team.',
          style:
          GoogleFonts.playfairDisplay(
            fontSize: 31,
            fontWeight:
            FontWeight.w600,
            color:
            AppTheme.charcoal,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          'Our support team can help with bookings, trips, account questions and general travel assistance.',
          style: GoogleFonts.manrope(
            fontSize: 12,
            height: 1.7,
            color: AppTheme.grey,
          ),
        ),
      ],
    );
  }

  // ============================================================
  // CONTACT OPTIONS
  // ============================================================

  Widget _buildContactOptions() {
    return Column(
      children: [
        _buildContactCard(
          icon:
          Icons.chat_bubble_outline_rounded,
          title: 'Live assistance',
          subtitle:
          'Connect with our support team',
          onTap: () {
            _showContactDialog(
              title: 'Live assistance',
              subtitle:
              'Live chat can be connected to your support service or API later.',
              icon:
              Icons.chat_bubble_outline_rounded,
            );
          },
        ),
        const SizedBox(height: 12),
        _buildContactCard(
          icon: Icons.email_outlined,
          title: 'Email support',
          subtitle:
          'Send us your travel question',
          onTap: () {
            _showContactDialog(
              title: 'Email support',
              subtitle:
              'Email support can be connected to your official support email later.',
              icon:
              Icons.email_outlined,
            );
          },
        ),
        const SizedBox(height: 12),
        _buildContactCard(
          icon:
          Icons.phone_in_talk_outlined,
          title: 'Call support',
          subtitle:
          'Speak with a travel specialist',
          onTap: () {
            _showContactDialog(
              title: 'Call support',
              subtitle:
              'Your official support phone number can be connected here later.',
              icon:
              Icons.phone_in_talk_outlined,
            );
          },
        ),
      ],
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Material(
      color: AppTheme.white,
      borderRadius:
      BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius:
        BorderRadius.circular(17),
        child: Padding(
          padding:
          const EdgeInsets.all(15),
          child: Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppTheme.tealSoft,
                  borderRadius:
                  BorderRadius.circular(
                    12,
                  ),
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
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style:
                      GoogleFonts.manrope(
                        fontSize: 12,
                        fontWeight:
                        FontWeight.w800,
                        color:
                        AppTheme.charcoal,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style:
                      GoogleFonts.manrope(
                        fontSize: 10,
                        color:
                        AppTheme.grey,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                width: 31,
                height: 31,
                decoration: BoxDecoration(
                  color: AppTheme.ivory,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.arrow_forward_rounded,
                  size: 15,
                  color: AppTheme.navy,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ================================================================
// FAQ MODEL
// ================================================================

class _FaqItem {
  final String category;
  final String question;
  final String answer;

  const _FaqItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}