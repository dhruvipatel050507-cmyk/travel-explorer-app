// app_constants.dart

class AppConstants {
  AppConstants._();

  // ============================================================
  // APP
  // ============================================================

  static const String appName = 'Travel Explorer';

  static const String appTagline =
      'Beautiful journeys. Unforgettable stories.';

  // ============================================================
  // LOCAL ASSET PATH
  // ============================================================

  static const String imagePath = 'assets/images/';

  static const String heroHome =
      '${imagePath}hero_home.jpg';

  static const String heroDestinations =
      '${imagePath}hero_destinations.jpg';

  static const String heroHotels =
      '${imagePath}hero_hotels.jpg';

  static const String heroPackages =
      '${imagePath}hero_packages.jpg';

  static const String bali =
      '${imagePath}bali.jpg';

  static const String santorini =
      '${imagePath}santorini.jpg';

  static const String switzerland =
      '${imagePath}switzerland.jpg';

  static const String kyoto =
      '${imagePath}kyoto.jpg';

  static const String paris =
      '${imagePath}paris.jpg';

  static const String dubai =
      '${imagePath}dubai.jpg';

  // ============================================================
  // DESTINATION CATEGORIES
  // ============================================================

  static const List<String> destinationCategories = [
    'All',
    'Beach',
    'Mountain',
    'Culture',
    'City',
    'Luxury',
  ];

  // ============================================================
  // HOTEL CATEGORIES
  // ============================================================

  static const List<String> hotelCategories = [
    'All',
    'Luxury',
    'Beach',
    'City',
    'Resort',
  ];

  // ============================================================
  // PACKAGE CATEGORIES
  // ============================================================

  static const List<String> packageCategories = [
    'All',
    'Luxury',
    'Adventure',
    'Romantic',
    'Family',
    'Honeymoon',
  ];

  // ============================================================
  // WISHLIST CATEGORIES
  // ============================================================

  static const List<String> wishlistCategories = [
    'All',
    'Destinations',
    'Hotels',
    'Packages',
  ];

  // ============================================================
  // SUPPORT CATEGORIES
  // ============================================================

  static const List<String> supportCategories = [
    'All',
    'Booking',
    'Payment',
    'Trips',
    'Account',
  ];

  // ============================================================
  // NOTIFICATION FILTERS
  // ============================================================

  static const List<String> notificationFilters = [
    'All',
    'Trips',
    'Offers',
  ];

  // ============================================================
  // APP ROUTES
  // ============================================================

  static const String splashRoute = '/';

  static const String loginRoute = '/login';

  static const String signupRoute = '/signup';

  static const String forgotPasswordRoute =
      '/forgot-password';

  static const String homeRoute = '/home';

  static const String exploreRoute = '/explore';

  static const String destinationsRoute =
      '/destinations';

  static const String hotelsRoute = '/hotels';

  static const String packagesRoute = '/packages';

  static const String offersRoute = '/offers';

  static const String galleryRoute = '/gallery';

  static const String tripsRoute = '/trips';

  static const String wishlistRoute = '/wishlist';

  static const String notificationsRoute =
      '/notifications';

  static const String profileRoute = '/profile';

  static const String settingsRoute = '/settings';

  static const String supportRoute = '/support';

  static const String contactRoute = '/contact';

  static const String bookingRoute = '/booking';

  static const String destinationDetailRoute =
      '/destination-detail';

  static const String hotelDetailRoute =
      '/hotel-detail';

  static const String packageDetailRoute =
      '/package-detail';
}