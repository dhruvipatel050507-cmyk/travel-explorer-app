// lib/routes/app_routes.dart

import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../models/destination.dart';
import '../models/hotel.dart';
import '../models/tour_package.dart';
import '../screens/booking_screen.dart';
import '../screens/contact_screen.dart';
import '../screens/destination_detail_screen.dart';
import '../screens/destinations_screen.dart';
import '../screens/explore_screen.dart';
import '../screens/forgot_password_screen.dart';
import '../screens/gallery_screen.dart';
import '../screens/home_screen.dart';
import '../screens/hotel_detail_screen.dart';
import '../screens/hotels_screen.dart';
import '../screens/login_screen.dart';
import '../screens/notifications_screen.dart';
import '../screens/offers_screen.dart';
import '../screens/package_detail_screen.dart';
import '../screens/packages_screen.dart';
import '../screens/profile_screen.dart';
import '../screens/settings_screen.dart';
import '../screens/signup_screen.dart';
import '../screens/splash_screen.dart';
import '../screens/support_screen.dart';
import '../screens/trips_screen.dart';
import '../screens/wishlist_screen.dart';
import '../theme/app_theme.dart';
import '../screens/trips_screen.dart' as trips;
import '../screens/wishlist_screen.dart' as wishlist;
import 'app_constants.dart';

class AppRoutes {
  AppRoutes._();

  // ============================================================
  // ROUTE GENERATOR
  // ============================================================

  static Route<dynamic> generateRoute(
      RouteSettings settings,
      ) {
    switch (settings.name) {
    // ========================================================
    // AUTH
    // ========================================================

      case AppConstants.splashRoute:
        return MaterialPageRoute(
          builder: (_) => const SplashScreen(),
          settings: settings,
        );

      case AppConstants.loginRoute:
        return MaterialPageRoute(
          builder: (_) => const LoginScreen(),
          settings: settings,
        );

      case AppConstants.signupRoute:
        return MaterialPageRoute(
          builder: (_) => const SignupScreen(),
          settings: settings,
        );

      case AppConstants.forgotPasswordRoute:
        return MaterialPageRoute(
          builder: (_) => const ForgotPasswordScreen(),
          settings: settings,
        );

    // ========================================================
    // MAIN
    // ========================================================

      case AppConstants.homeRoute:
        return MaterialPageRoute(
          builder: (_) => const HomeScreen(),
          settings: settings,
        );

      case AppConstants.exploreRoute:
        return MaterialPageRoute(
          builder: (_) => const ExploreScreen(),
          settings: settings,
        );

      case AppConstants.destinationsRoute:
        return MaterialPageRoute(
          builder: (_) => const DestinationsScreen(),
          settings: settings,
        );

      case AppConstants.hotelsRoute:
        return MaterialPageRoute(
          builder: (_) => const HotelsScreen(),
          settings: settings,
        );

      case AppConstants.packagesRoute:
        return MaterialPageRoute(
          builder: (_) => const PackagesScreen(),
          settings: settings,
        );

      case AppConstants.offersRoute:
        return MaterialPageRoute(
          builder: (_) => const OffersScreen(),
          settings: settings,
        );

      case AppConstants.galleryRoute:
        return MaterialPageRoute(
          builder: (_) => const GalleryScreen(),
          settings: settings,
        );

    // ========================================================
    // USER
    // ========================================================

      case AppConstants.tripsRoute:
        return MaterialPageRoute(
          builder: (_) => const TripsScreen(),
          settings: settings,
        );

      case AppConstants.wishlistRoute:
        return MaterialPageRoute(
          builder: (_) => const WishlistScreen(),
          settings: settings,
        );

      case AppConstants.notificationsRoute:
        return MaterialPageRoute(
          builder: (_) => const NotificationsScreen(),
          settings: settings,
        );

      case AppConstants.profileRoute:
        return MaterialPageRoute(
          builder: (_) => const ProfileScreen(),
          settings: settings,
        );

      case AppConstants.settingsRoute:
        return MaterialPageRoute(
          builder: (_) => const SettingsScreen(),
          settings: settings,
        );

      case AppConstants.supportRoute:
        return MaterialPageRoute(
          builder: (_) => SupportScreen(),
          settings: settings,
        );

      case AppConstants.contactRoute:
        return MaterialPageRoute(
          builder: (_) => const ContactScreen(),
          settings: settings,
        );

    // ========================================================
    // DETAILS
    // ========================================================

      case AppConstants.destinationDetailRoute:
        return _destinationDetailRoute(settings);

      case AppConstants.hotelDetailRoute:
        return _hotelDetailRoute(settings);

      case AppConstants.packageDetailRoute:
        return _packageDetailRoute(settings);

    // ========================================================
    // BOOKING
    // ========================================================

      case AppConstants.bookingRoute:
        return _bookingRoute(settings);

    // ========================================================
    // UNKNOWN
    // ========================================================

      default:
        return _unknownRoute(settings);
    }
  }

  // ============================================================
  // DESTINATION DETAIL
  // ============================================================

  static Route<dynamic> _destinationDetailRoute(
      RouteSettings settings,
      ) {
    final argument = settings.arguments;

    if (argument is Destination) {
      return MaterialPageRoute(
        builder: (_) => DestinationDetailScreen(
          destination: argument,
        ),
        settings: settings,
      );
    }

    return _unknownRoute(settings);
  }

  // ============================================================
  // HOTEL DETAIL
  // ============================================================

  static Route<dynamic> _hotelDetailRoute(
      RouteSettings settings,
      ) {
    final argument = settings.arguments;

    if (argument is Hotel) {
      return MaterialPageRoute(
        builder: (_) => HotelDetailScreen(
          hotel: argument,
        ),
        settings: settings,
      );
    }

    return _unknownRoute(settings);
  }

  // ============================================================
  // PACKAGE DETAIL
  // ============================================================

  static Route<dynamic> _packageDetailRoute(
      RouteSettings settings,
      ) {
    final argument = settings.arguments;

    if (argument is TourPackage) {
      return MaterialPageRoute(
        builder: (_) => PackageDetailScreen(
          package: argument,
        ),
        settings: settings,
      );
    }

    return _unknownRoute(settings);
  }

  // ============================================================
  // BOOKING
  // ============================================================

  static Route<dynamic> _bookingRoute(
      RouteSettings settings,
      ) {
    final argument = settings.arguments;

    if (argument is Booking) {
      return MaterialPageRoute(
        builder: (_) => BookingScreen(
          booking: argument,
        ),
        settings: settings,
      );
    }

    return _unknownRoute(settings);
  }

  // ============================================================
  // UNKNOWN ROUTE / 404 PAGE
  // ============================================================

  static Route<dynamic> _unknownRoute(
      RouteSettings settings,
      ) {
    return MaterialPageRoute(
      builder: (context) {
        return Scaffold(
          backgroundColor: AppTheme.ivory,
          body: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: 560,
                  ),
                  child: Container(
                    padding: const EdgeInsets.all(32),
                    decoration: BoxDecoration(
                      color: AppTheme.white,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(
                        color: AppTheme.lightGrey,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: AppTheme.navy.withOpacity(0.07),
                          blurRadius: 30,
                          offset: const Offset(0, 14),
                        ),
                      ],
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // ==================================================
                        // LOGO MARK
                        // ==================================================

                        Container(
                          width: 58,
                          height: 58,
                          decoration: BoxDecoration(
                            color: AppTheme.navy,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.travel_explore_rounded,
                            color: AppTheme.gold,
                            size: 29,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // ==================================================
                        // ERROR ICON
                        // ==================================================

                        Container(
                          width: 88,
                          height: 88,
                          decoration: const BoxDecoration(
                            color: AppTheme.tealSoft,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(
                            Icons.explore_off_rounded,
                            size: 42,
                            color: AppTheme.navy,
                          ),
                        ),

                        const SizedBox(height: 24),

                        Text(
                          'Page Not Found',
                          textAlign: TextAlign.center,
                          style: AppTheme.heading2.copyWith(
                            color: AppTheme.navy,
                          ),
                        ),

                        const SizedBox(height: 10),

                        Text(
                          'The page you are looking for could not be found. '
                              'Let us take you back to your travel journey.',
                          textAlign: TextAlign.center,
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.grey,
                            height: 1.5,
                          ),
                        ),

                        if (settings.name != null) ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: AppTheme.cream,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              settings.name!,
                              textAlign: TextAlign.center,
                              style: AppTheme.bodySmall.copyWith(
                                color: AppTheme.gold,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],

                        const SizedBox(height: 28),

                        // ==================================================
                        // BACK HOME
                        // ==================================================

                        SizedBox(
                          width: double.infinity,
                          height: 50,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              Navigator.pushNamedAndRemoveUntil(
                                context,
                                AppConstants.homeRoute,
                                    (route) => false,
                              );
                            },
                            icon: const Icon(
                              Icons.home_rounded,
                              size: 18,
                            ),
                            label: const Text(
                              'Back to Home',
                            ),
                          ),
                        ),

                        const SizedBox(height: 12),

                        // ==================================================
                        // BACK
                        // ==================================================

                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              if (Navigator.canPop(context)) {
                                Navigator.pop(context);
                              } else {
                                Navigator.pushNamedAndRemoveUntil(
                                  context,
                                  AppConstants.homeRoute,
                                      (route) => false,
                                );
                              }
                            },
                            icon: const Icon(
                              Icons.arrow_back_rounded,
                              size: 17,
                            ),
                            label: const Text(
                              'Go Back',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
      },
      settings: settings,
    );
  }
}