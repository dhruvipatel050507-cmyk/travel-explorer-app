import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/notification.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_footer.dart';
import '../widgets/app_header.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedFilter = 0;

  bool _isLoading = true;
  String? _errorMessage;

  List<AppNotification> _notifications = [];

  final List<String> _filters = const [
    'All',
    'Trips',
    'Offers',
  ];

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  Future<void> _loadNotifications() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final notifications = await ApiService.getNotifications();

      if (!mounted) return;

      setState(() {
        _notifications = notifications;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
        _errorMessage = e.toString().replaceFirst(
          'Exception: ',
          '',
        );
      });
    }
  }

  List<AppNotification> get _filteredNotifications {
    if (_selectedFilter == 0) {
      return _notifications;
    }

    final selectedCategory = _filters[_selectedFilter];

    return _notifications.where((notification) {
      final type = notification.type.toLowerCase().trim();

      if (selectedCategory == 'Trips') {
        return type == 'trip' ||
            type == 'trips' ||
            type == 'booking' ||
            type == 'bookings';
      }

      if (selectedCategory == 'Offers') {
        return type == 'offer' ||
            type == 'offers';
      }

      return true;
    }).toList();
  }

  int get _unreadCount {
    return _notifications
        .where((notification) => !notification.isRead)
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 1000;

    return Scaffold(
      backgroundColor: AppTheme.ivory,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: AppHeader(
              currentPage: 'Notifications',
            ),
          ),

          SliverToBoxAdapter(
            child: _buildHero(isDesktop),
          ),

          SliverToBoxAdapter(
            child: _buildToolbar(isDesktop),
          ),

          if (_isLoading)
            SliverToBoxAdapter(
              child: _buildLoadingState(),
            )
          else if (_errorMessage != null)
            SliverToBoxAdapter(
              child: _buildErrorState(),
            )
          else if (_filteredNotifications.isEmpty)
              SliverToBoxAdapter(
                child: _buildEmptyState(),
              )
            else
              SliverPadding(
                padding: EdgeInsets.fromLTRB(
                  isDesktop ? 70 : 24,
                  12,
                  isDesktop ? 70 : 24,
                  35,
                ),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) {
                      final notification =
                      _filteredNotifications[index];

                      return Padding(
                        padding: const EdgeInsets.only(
                          bottom: 12,
                        ),
                        child: _NotificationCard(
                          notification: notification,
                          onTap: () {
                            _openNotification(notification);
                          },
                          onDismiss: () {
                            _removeNotification(notification);
                          },
                        ),
                      );
                    },
                    childCount:
                    _filteredNotifications.length,
                  ),
                ),
              ),

          SliverToBoxAdapter(
            child: _buildBottomSection(isDesktop),
          ),

          SliverToBoxAdapter(
            child: AppFooter(),
          ),
        ],
      ),
    );
  }

  Widget _buildHero(bool isDesktop) {
    return Container(
      margin: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 20,
        24,
        isDesktop ? 70 : 20,
        0,
      ),
      padding: EdgeInsets.all(
        isDesktop ? 42 : 26,
      ),
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(28),
      ),
      child: isDesktop
          ? Row(
        children: [
          Expanded(
            child: _buildHeroText(isDesktop),
          ),
          const SizedBox(width: 40),
          _buildHeroVisual(),
        ],
      )
          : Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeroText(isDesktop),
          const SizedBox(height: 25),
          _buildHeroVisual(),
        ],
      ),
    );
  }

  Widget _buildHeroText(bool isDesktop) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'STAY CONNECTED',
          style: GoogleFonts.manrope(
            color: AppTheme.softGold,
            fontSize: 10,
            fontWeight: FontWeight.w800,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 12),
        Text(
          'Your travel\nupdates, in one place.',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.white,
            fontSize: isDesktop ? 43 : 34,
            fontWeight: FontWeight.w600,
            height: 1.1,
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Stay informed about bookings, trips, special offers and important travel updates.',
          style: GoogleFonts.manrope(
            color: AppTheme.white.withOpacity(0.72),
            fontSize: 12,
            height: 1.7,
          ),
        ),
        const SizedBox(height: 22),
        if (_unreadCount > 0)
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: AppTheme.gold,
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              '$_unreadCount unread update${_unreadCount == 1 ? '' : 's'}',
              style: GoogleFonts.manrope(
                color: AppTheme.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          )
        else
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: AppTheme.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              'You are all caught up',
              style: GoogleFonts.manrope(
                color: AppTheme.white,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHeroVisual() {
    return Container(
      width: 150,
      height: 150,
      decoration: BoxDecoration(
        color: AppTheme.white.withOpacity(0.07),
        shape: BoxShape.circle,
        border: Border.all(
          color: AppTheme.softGold.withOpacity(0.25),
        ),
      ),
      child: Center(
        child: Container(
          width: 92,
          height: 92,
          decoration: BoxDecoration(
            color: AppTheme.softGold,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppTheme.gold.withOpacity(0.20),
                blurRadius: 25,
                spreadRadius: 4,
              ),
            ],
          ),
          child: const Icon(
            Icons.notifications_none_rounded,
            color: AppTheme.navy,
            size: 43,
          ),
        ),
      ),
    );
  }

  Widget _buildToolbar(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 24,
        35,
        isDesktop ? 70 : 24,
        8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      'YOUR ACTIVITY',
                      style: GoogleFonts.manrope(
                        color: AppTheme.gold,
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.8,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      'Recent notifications',
                      style: GoogleFonts.playfairDisplay(
                        color: AppTheme.charcoal,
                        fontSize: isDesktop ? 30 : 26,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              if (isDesktop)
                TextButton.icon(
                  onPressed: _notifications.isEmpty
                      ? null
                      : _markAllAsRead,
                  icon: const Icon(
                    Icons.done_all_rounded,
                    size: 17,
                  ),
                  label: Text(
                    'MARK ALL READ',
                    style: GoogleFonts.manrope(
                      fontSize: 9,
                      fontWeight: FontWeight.w900,
                      letterSpacing: 0.8,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    foregroundColor: AppTheme.navy,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: List.generate(
                      _filters.length,
                          (index) {
                        final selected =
                            _selectedFilter == index;

                        return Padding(
                          padding: const EdgeInsets.only(
                            right: 8,
                          ),
                          child: ChoiceChip(
                            label: Text(
                              _filters[index],
                            ),
                            selected: selected,
                            onSelected: (_) {
                              setState(() {
                                _selectedFilter = index;
                              });
                            },
                            labelStyle:
                            GoogleFonts.manrope(
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              color: selected
                                  ? AppTheme.white
                                  : AppTheme.grey,
                            ),
                            selectedColor: AppTheme.navy,
                            backgroundColor:
                            AppTheme.white,
                            side: BorderSide(
                              color: selected
                                  ? AppTheme.navy
                                  : AppTheme.lightGrey,
                            ),
                            shape:
                            RoundedRectangleBorder(
                              borderRadius:
                              BorderRadius.circular(
                                20,
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ),
              if (!isDesktop)
                IconButton(
                  onPressed: _notifications.isEmpty
                      ? null
                      : _markAllAsRead,
                  tooltip: 'Mark all as read',
                  icon: const Icon(
                    Icons.done_all_rounded,
                    color: AppTheme.navy,
                    size: 19,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 85,
      ),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(
              color: AppTheme.cream,
              shape: BoxShape.circle,
            ),
            child: const Center(
              child: SizedBox(
                width: 27,
                height: 27,
                child: CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: AppTheme.gold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(
            'Loading notifications...',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 24,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Checking your latest travel updates.',
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 70,
      ),
      child: Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: 520,
          ),
          padding: const EdgeInsets.all(28),
          decoration: BoxDecoration(
            color: AppTheme.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color: AppTheme.lightGrey,
            ),
          ),
          child: Column(
            children: [
              Container(
                width: 65,
                height: 65,
                decoration: const BoxDecoration(
                  color: AppTheme.cream,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.cloud_off_outlined,
                  color: AppTheme.gold,
                  size: 31,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                'Unable to load notifications',
                textAlign: TextAlign.center,
                style: GoogleFonts.playfairDisplay(
                  color: AppTheme.charcoal,
                  fontSize: 26,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 9),
              Text(
                _errorMessage ??
                    'Something went wrong while loading your notifications.',
                textAlign: TextAlign.center,
                style: GoogleFonts.manrope(
                  color: AppTheme.grey,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadNotifications,
                icon: const Icon(
                  Icons.refresh_rounded,
                  size: 17,
                ),
                label: Text(
                  'TRY AGAIN',
                  style: GoogleFonts.manrope(
                    fontSize: 9,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.navy,
                  foregroundColor: AppTheme.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 13,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 70,
      ),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: const BoxDecoration(
              color: AppTheme.cream,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: AppTheme.gold,
              size: 38,
            ),
          ),
          const SizedBox(height: 19),
          Text(
            'Nothing here yet',
            style: GoogleFonts.playfairDisplay(
              color: AppTheme.charcoal,
              fontSize: 29,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'New travel updates, booking alerts and offers will appear here.',
            textAlign: TextAlign.center,
            style: GoogleFonts.manrope(
              color: AppTheme.grey,
              fontSize: 12,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection(bool isDesktop) {
    return Padding(
      padding: EdgeInsets.fromLTRB(
        isDesktop ? 70 : 24,
        25,
        isDesktop ? 70 : 24,
        55,
      ),
      child: Container(
        padding: EdgeInsets.all(
          isDesktop ? 32 : 24,
        ),
        decoration: BoxDecoration(
          color: AppTheme.tealSoft,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: AppTheme.lightGrey,
          ),
        ),
        child: isDesktop
            ? Row(
          children: [
            _buildBottomIcon(),
            const SizedBox(width: 18),
            Expanded(
              child: _buildBottomText(),
            ),
            const SizedBox(width: 25),
            _buildSettingsButton(),
          ],
        )
            : Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildBottomIcon(),
            const SizedBox(height: 17),
            _buildBottomText(),
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: _buildSettingsButton(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomIcon() {
    return Container(
      width: 54,
      height: 54,
      decoration: BoxDecoration(
        color: AppTheme.navy,
        borderRadius: BorderRadius.circular(15),
      ),
      child: const Icon(
        Icons.tune_rounded,
        color: AppTheme.softGold,
        size: 25,
      ),
    );
  }

  Widget _buildBottomText() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Customize your alerts',
          style: GoogleFonts.playfairDisplay(
            color: AppTheme.charcoal,
            fontSize: 24,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Choose which travel updates you would like to receive.',
          style: GoogleFonts.manrope(
            color: AppTheme.grey,
            fontSize: 11,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  Widget _buildSettingsButton() {
    return OutlinedButton(
      onPressed: () {
        Navigator.pushNamed(
          context,
          '/settings',
        );
      },
      style: OutlinedButton.styleFrom(
        foregroundColor: AppTheme.navy,
        side: const BorderSide(
          color: AppTheme.navy,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 14,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(9),
        ),
      ),
      child: Text(
        'NOTIFICATION SETTINGS',
        style: GoogleFonts.manrope(
          fontSize: 9,
          fontWeight: FontWeight.w900,
          letterSpacing: 1,
        ),
      ),
    );
  }

  void _openNotification(
      AppNotification notification,
      ) {
    final index = _notifications.indexWhere(
          (item) => item.id == notification.id,
    );

    if (index != -1 &&
        !_notifications[index].isRead) {
      setState(() {
        _notifications[index] =
            _notifications[index].copyWith(
              isRead: true,
            );
      });
    }

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.fromLTRB(
            24,
            12,
            24,
            30,
          ),
          decoration: const BoxDecoration(
            color: AppTheme.ivory,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppTheme.lightGrey,
                      borderRadius:
                      BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 23),
                Row(
                  children: [
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.cream,
                        borderRadius:
                        BorderRadius.circular(14),
                      ),
                      child: Icon(
                        _getNotificationIcon(
                          notification.type,
                        ),
                        color: AppTheme.gold,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        notification.title,
                        style:
                        GoogleFonts.playfairDisplay(
                          color: AppTheme.charcoal,
                          fontSize: 24,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text(
                  notification.message,
                  style: GoogleFonts.manrope(
                    color: AppTheme.grey,
                    fontSize: 12,
                    height: 1.7,
                  ),
                ),
                const SizedBox(height: 15),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: AppTheme.cream,
                    borderRadius:
                    BorderRadius.circular(8),
                  ),
                  child: Text(
                    notification.createdAt,
                    style: GoogleFonts.manrope(
                      color: AppTheme.gold,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.8,
                    ),
                  ),
                ),
                const SizedBox(height: 23),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppTheme.navy,
                      foregroundColor: AppTheme.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                        BorderRadius.circular(10),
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
        );
      },
    );
  }

  Future<void> _removeNotification(
      AppNotification notification,
      ) async {
    final oldNotifications =
    List<AppNotification>.from(_notifications);

    setState(() {
      _notifications.removeWhere(
            (item) => item.id == notification.id,
      );
    });

    try {
      await ApiService.deleteRecord(
        'Notifications',
        notification.id,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.navy,
          content: Text(
            'Notification removed.',
            style: GoogleFonts.manrope(
              color: AppTheme.white,
              fontSize: 11,
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _notifications = oldNotifications;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.error,
          content: Text(
            'Unable to remove notification.',
            style: GoogleFonts.manrope(
              color: AppTheme.white,
              fontSize: 11,
            ),
          ),
        ),
      );
    }
  }

  Future<void> _markAllAsRead() async {
    final unreadNotifications = _notifications
        .where(
          (notification) =>
      !notification.isRead &&
          notification.id.isNotEmpty,
    )
        .toList();

    if (unreadNotifications.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.navy,
          content: Text(
            'All notifications are already read.',
            style: GoogleFonts.manrope(
              color: AppTheme.white,
              fontSize: 11,
            ),
          ),
        ),
      );
      return;
    }

    setState(() {
      _notifications = _notifications.map(
            (notification) {
          return notification.copyWith(
            isRead: true,
          );
        },
      ).toList();
    });

    try {
      for (final notification in unreadNotifications) {
        await ApiService.updateRecord(
          'Notifications',
          notification.id,
          {
            'isRead': 'true',
          },
        );
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.navy,
          content: Text(
            'All notifications marked as read.',
            style: GoogleFonts.manrope(
              color: AppTheme.white,
              fontSize: 11,
            ),
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      await _loadNotifications();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: AppTheme.error,
          content: Text(
            'Some notifications could not be updated.',
            style: GoogleFonts.manrope(
              color: AppTheme.white,
              fontSize: 11,
            ),
          ),
        ),
      );
    }
  }

  IconData _getNotificationIcon(String type) {
    final value = type.toLowerCase().trim();

    if (value == 'trip' ||
        value == 'trips' ||
        value == 'booking' ||
        value == 'bookings') {
      return Icons.luggage_outlined;
    }

    if (value == 'offer' ||
        value == 'offers') {
      return Icons.local_offer_outlined;
    }

    if (value == 'success' ||
        value == 'confirmed' ||
        value == 'confirmation') {
      return Icons.check_circle_outline;
    }

    if (value == 'destination' ||
        value == 'destinations') {
      return Icons.public_outlined;
    }

    if (value == 'alert' ||
        value == 'warning') {
      return Icons.warning_amber_rounded;
    }

    return Icons.notifications_none_rounded;
  }
}

// ============================================================================
// NOTIFICATION CARD
// ============================================================================

class _NotificationCard extends StatefulWidget {
  final AppNotification notification;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  const _NotificationCard({
    required this.notification,
    required this.onTap,
    required this.onDismiss,
  });

  @override
  State<_NotificationCard> createState() =>
      _NotificationCardState();
}

class _NotificationCardState
    extends State<_NotificationCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final unread = !widget.notification.isRead;

    return MouseRegion(
      onEnter: (_) {
        setState(() {
          _isHovered = true;
        });
      },
      onExit: (_) {
        setState(() {
          _isHovered = false;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        transform: Matrix4.identity()
          ..translateByDouble(
            0,
            _isHovered ? -2 : 0,
            0,
            1,
          ),
        decoration: BoxDecoration(
          color: AppTheme.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: unread
                ? AppTheme.softGold.withOpacity(0.55)
                : AppTheme.lightGrey,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(
                _isHovered ? 0.07 : 0.025,
              ),
              blurRadius: _isHovered ? 20 : 10,
              offset: const Offset(0, 7),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Dismissible(
          key: ValueKey(
            '${widget.notification.id}-${widget.notification.createdAt}',
          ),
          direction: DismissDirection.endToStart,
          onDismissed: (_) {
            widget.onDismiss();
          },
          background: Container(
            color: AppTheme.error,
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 25),
            child: const Icon(
              Icons.delete_outline_rounded,
              color: AppTheme.white,
            ),
          ),
          child: InkWell(
            onTap: widget.onTap,
            child: Padding(
              padding: const EdgeInsets.all(17),
              child: Row(
                crossAxisAlignment:
                CrossAxisAlignment.start,
                children: [
                  _buildIcon(unread),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildContent(unread),
                  ),
                  const SizedBox(width: 8),
                  const Icon(
                    Icons.arrow_forward_ios_rounded,
                    color: AppTheme.grey,
                    size: 12,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildIcon(bool unread) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 48,
          height: 48,
          decoration: BoxDecoration(
            color: unread
                ? AppTheme.tealSoft
                : AppTheme.cream,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            _getIcon(widget.notification.type),
            color: AppTheme.gold,
            size: 22,
          ),
        ),
        if (unread)
          Positioned(
            right: -2,
            top: -2,
            child: Container(
              width: 9,
              height: 9,
              decoration: const BoxDecoration(
                color: AppTheme.gold,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
  }

  IconData _getIcon(String type) {
    final value = type.toLowerCase().trim();

    if (value == 'trip' ||
        value == 'trips' ||
        value == 'booking' ||
        value == 'bookings') {
      return Icons.luggage_outlined;
    }

    if (value == 'offer' ||
        value == 'offers') {
      return Icons.local_offer_outlined;
    }

    if (value == 'success' ||
        value == 'confirmed' ||
        value == 'confirmation') {
      return Icons.check_circle_outline;
    }

    if (value == 'destination' ||
        value == 'destinations') {
      return Icons.public_outlined;
    }

    if (value == 'alert' ||
        value == 'warning') {
      return Icons.warning_amber_rounded;
    }

    return Icons.notifications_none_rounded;
  }

  Widget _buildContent(bool unread) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Text(
                widget.notification.title,
                style: GoogleFonts.manrope(
                  color: AppTheme.charcoal,
                  fontSize: 12,
                  fontWeight: unread
                      ? FontWeight.w900
                      : FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              _formatDate(
                widget.notification.createdAt,
              ),
              style: GoogleFonts.manrope(
                color: AppTheme.grey,
                fontSize: 8,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Text(
          widget.notification.message,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: GoogleFonts.manrope(
            color: AppTheme.grey,
            fontSize: 9.5,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  String _formatDate(String value) {
    if (value.trim().isEmpty) {
      return '';
    }

    try {
      final date = DateTime.parse(value);
      final now = DateTime.now();
      final difference = now.difference(date);

      if (difference.inMinutes < 1) {
        return 'Just now';
      }

      if (difference.inMinutes < 60) {
        return '${difference.inMinutes} min ago';
      }

      if (difference.inHours < 24) {
        return '${difference.inHours} hr ago';
      }

      if (difference.inDays == 1) {
        return 'Yesterday';
      }

      if (difference.inDays < 7) {
        return '${difference.inDays} days ago';
      }

      return '${date.day.toString().padLeft(2, '0')}/'
          '${date.month.toString().padLeft(2, '0')}/'
          '${date.year}';
    } catch (_) {
      return value;
    }
  }
}