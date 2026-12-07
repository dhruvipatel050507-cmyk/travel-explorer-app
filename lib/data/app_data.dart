import '../models/destination.dart';
import '../models/hotel.dart';
import '../models/offer.dart';
import '../models/tour_package.dart';

class AppData {
  AppData._();

  // ============================================================
  // DESTINATIONS
  // ============================================================

  static const List<Destination> destinations = [
    Destination(
      id: 'dest_001',
      name: 'Dubai',
      country: 'UAE',
      category: 'International',
      image: 'assets/images/dubai.jpg',
      rating: 4.8,
      description:
      'Experience the luxury, modern architecture, desert adventures and vibrant lifestyle of Dubai.',
      bestTime: 'November - March',
      priceFrom: 45000,
      currency: 'INR',
      createdAt: '2026-01-01',
    ),

    Destination(
      id: 'dest_002',
      name: 'Paris',
      country: 'France',
      category: 'International',
      image: 'assets/images/paris.jpg',
      rating: 4.9,
      description:
      'Discover the romantic streets, iconic landmarks, museums and timeless charm of Paris.',
      bestTime: 'April - June',
      priceFrom: 75000,
      currency: 'INR',
      createdAt: '2026-01-02',
    ),

    Destination(
      id: 'dest_003',
      name: 'Bali',
      country: 'Indonesia',
      category: 'Beach',
      image: 'assets/images/bali.jpg',
      rating: 4.8,
      description:
      'Relax on beautiful beaches, explore temples and experience the natural beauty of Bali.',
      bestTime: 'April - October',
      priceFrom: 40000,
      currency: 'INR',
      createdAt: '2026-01-03',
    ),

    Destination(
      id: 'dest_004',
      name: 'Switzerland',
      country: 'Switzerland',
      category: 'Mountains',
      image: 'assets/images/switzerland.jpg',
      rating: 4.9,
      description:
      'Experience snow-covered mountains, beautiful lakes, scenic trains and charming alpine towns.',
      bestTime: 'December - February',
      priceFrom: 95000,
      currency: 'INR',
      createdAt: '2026-01-04',
    ),

    Destination(
      id: 'dest_005',
      name: 'Kyoto',
      country: 'Japan',
      category: 'Heritage',
      image: 'assets/images/kyoto.jpg',
      rating: 4.8,
      description:
      'Explore ancient temples, traditional streets, peaceful gardens and the timeless culture of Kyoto.',
      bestTime: 'March - May',
      priceFrom: 70000,
      currency: 'INR',
      createdAt: '2026-01-05',
    ),

    Destination(
      id: 'dest_006',
      name: 'Santorini',
      country: 'Greece',
      category: 'Beach',
      image: 'assets/images/santorini.jpg',
      rating: 4.9,
      description:
      'Enjoy whitewashed villages, beautiful blue domes, Mediterranean views and unforgettable sunsets.',
      bestTime: 'April - October',
      priceFrom: 85000,
      currency: 'INR',
      createdAt: '2026-01-06',
    ),
  ];

  // ============================================================
  // TOUR PACKAGES
  // ============================================================

  static const List<TourPackage> packages = [
    TourPackage(
      id: 'pkg_001',
      title: 'Dubai Luxury Escape',
      destination: 'Dubai',
      image: 'assets/images/dubai.jpg',
      category: 'International',
      duration: '5 Days / 4 Nights',
      rating: 4.8,
      description:
      'A premium Dubai holiday covering city highlights, desert safari, shopping and luxury experiences.',
      price: 79999,
      currency: 'INR',
      highlights:
      'Burj Khalifa, Desert Safari, Dubai Marina, Shopping, Luxury Hotel',
      createdAt: '2026-01-01',
    ),

    TourPackage(
      id: 'pkg_002',
      title: 'Romantic Paris Getaway',
      destination: 'Paris',
      image: 'assets/images/paris.jpg',
      category: 'International',
      duration: '6 Days / 5 Nights',
      rating: 4.9,
      description:
      'Enjoy a romantic European getaway with Paris sightseeing, iconic attractions and local experiences.',
      price: 129999,
      currency: 'INR',
      highlights:
      'Eiffel Tower, Louvre Museum, Seine Cruise, Champs-Elysees, City Tour',
      createdAt: '2026-01-02',
    ),

    TourPackage(
      id: 'pkg_003',
      title: 'Bali Beach Holiday',
      destination: 'Bali',
      image: 'assets/images/bali.jpg',
      category: 'Beach',
      duration: '5 Days / 4 Nights',
      rating: 4.8,
      description:
      'Relax in Bali with beaches, temples, cultural experiences and comfortable accommodation.',
      price: 64999,
      currency: 'INR',
      highlights:
      'Beach Resort, Temple Tour, Water Sports, Sunset Dinner, Ubud',
      createdAt: '2026-01-03',
    ),

    TourPackage(
      id: 'pkg_004',
      title: 'Swiss Alpine Experience',
      destination: 'Switzerland',
      image: 'assets/images/switzerland.jpg',
      category: 'Mountains',
      duration: '7 Days / 6 Nights',
      rating: 4.9,
      description:
      'Discover Switzerland through alpine villages, mountain views, lakes and scenic travel experiences.',
      price: 159999,
      currency: 'INR',
      highlights:
      'Interlaken, Jungfraujoch, Lucerne, Scenic Train, Alpine Villages',
      createdAt: '2026-01-04',
    ),

    TourPackage(
      id: 'pkg_005',
      title: 'Kyoto Cultural Escape',
      destination: 'Kyoto',
      image: 'assets/images/kyoto.jpg',
      category: 'Heritage',
      duration: '5 Days / 4 Nights',
      rating: 4.8,
      description:
      'Experience traditional Japanese culture through temples, gardens, historic streets and local cuisine.',
      price: 89999,
      currency: 'INR',
      highlights:
      'Fushimi Inari, Kinkaku-ji, Arashiyama, Tea Ceremony, Local Cuisine',
      createdAt: '2026-01-05',
    ),

    TourPackage(
      id: 'pkg_006',
      title: 'Santorini Island Escape',
      destination: 'Santorini',
      image: 'assets/images/santorini.jpg',
      category: 'Beach',
      duration: '5 Days / 4 Nights',
      rating: 4.9,
      description:
      'Enjoy a beautiful Greek island escape with scenic villages, sea views and unforgettable sunsets.',
      price: 109999,
      currency: 'INR',
      highlights:
      'Oia Sunset, Caldera Cruise, Fira, Beach Day, Greek Dinner',
      createdAt: '2026-01-06',
    ),
  ];

  // ============================================================
  // HOTELS
  // ============================================================

  static const List<Hotel> hotels = [
    Hotel(
      id: 'hotel_001',
      name: 'Marina Grand Hotel',
      location: 'Dubai Marina, Dubai',
      image:
      'https://images.unsplash.com/photo-1566073771259-6a8506099945?auto=format&fit=crop&w=1200&q=80',
      rating: 4.8,
      pricePerNight: 12500,
      currency: 'INR',
      amenities: [
        'Free Wi-Fi',
        'Swimming Pool',
        'Breakfast',
        'Spa',
        'Gym',
      ],
      roomType: 'Deluxe Room',
      hotelType: 'Luxury Hotel',
      description:
      'A luxurious hotel in Dubai Marina offering premium rooms, modern facilities and excellent city views.',
      createdAt: '2026-01-01',
    ),

    Hotel(
      id: 'hotel_002',
      name: 'Paris Central Hotel',
      location: 'Paris, France',
      image:
      'https://images.unsplash.com/photo-1564501049412-61c2a3083791?auto=format&fit=crop&w=1200&q=80',
      rating: 4.7,
      pricePerNight: 18500,
      currency: 'INR',
      amenities: [
        'Free Wi-Fi',
        'Breakfast',
        'Restaurant',
        'Airport Transfer',
      ],
      roomType: 'Premium Room',
      hotelType: 'City Hotel',
      description:
      'A comfortable central Paris hotel close to major attractions, restaurants and shopping areas.',
      createdAt: '2026-01-02',
    ),

    Hotel(
      id: 'hotel_003',
      name: 'Bali Paradise Resort',
      location: 'Seminyak, Bali',
      image:
      'https://images.unsplash.com/photo-1582719478250-c89cae4dc85b?auto=format&fit=crop&w=1200&q=80',
      rating: 4.8,
      pricePerNight: 8500,
      currency: 'INR',
      amenities: [
        'Beach Access',
        'Swimming Pool',
        'Free Wi-Fi',
        'Breakfast',
        'Spa',
      ],
      roomType: 'Garden Villa',
      hotelType: 'Beach Resort',
      description:
      'A tropical Bali resort with beach access, relaxing surroundings, modern rooms and wellness facilities.',
      createdAt: '2026-01-03',
    ),

    Hotel(
      id: 'hotel_004',
      name: 'Swiss Alpine Hotel',
      location: 'Interlaken, Switzerland',
      image:
      'https://images.unsplash.com/photo-1551882547-ff40c63fe5fa?auto=format&fit=crop&w=1200&q=80',
      rating: 4.9,
      pricePerNight: 22000,
      currency: 'INR',
      amenities: [
        'Mountain View',
        'Free Wi-Fi',
        'Breakfast',
        'Spa',
        'Restaurant',
      ],
      roomType: 'Mountain View Suite',
      hotelType: 'Alpine Resort',
      description:
      'A scenic alpine hotel in Interlaken offering mountain views, comfortable rooms and premium facilities.',
      createdAt: '2026-01-04',
    ),

    Hotel(
      id: 'hotel_005',
      name: 'Kyoto Heritage Hotel',
      location: 'Kyoto, Japan',
      image:
      'https://images.unsplash.com/photo-1540959733332-eab4deabeeaf?auto=format&fit=crop&w=1200&q=80',
      rating: 4.8,
      pricePerNight: 14500,
      currency: 'INR',
      amenities: [
        'Free Wi-Fi',
        'Breakfast',
        'Restaurant',
        'Garden',
      ],
      roomType: 'Traditional Room',
      hotelType: 'Heritage Hotel',
      description:
      'A peaceful Kyoto hotel combining traditional Japanese atmosphere with modern comfort.',
      createdAt: '2026-01-05',
    ),

    Hotel(
      id: 'hotel_006',
      name: 'Santorini Sea View Resort',
      location: 'Santorini, Greece',
      image:
      'https://images.unsplash.com/photo-1570077188670-e3a8d69ac5ff?auto=format&fit=crop&w=1200&q=80',
      rating: 4.9,
      pricePerNight: 19500,
      currency: 'INR',
      amenities: [
        'Sea View',
        'Swimming Pool',
        'Free Wi-Fi',
        'Breakfast',
        'Spa',
      ],
      roomType: 'Sea View Suite',
      hotelType: 'Luxury Resort',
      description:
      'A beautiful Santorini resort offering sea views, relaxing rooms, pool facilities and island hospitality.',
      createdAt: '2026-01-06',
    ),
  ];

  // ============================================================
  // OFFERS
  // ============================================================

  static const List<Offer> offers = [
    Offer(
      id: 'offer_001',
      title: 'Summer Travel Sale',
      image:
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
      discount: 20,
      description:
      'Save on selected holiday packages and destinations during our summer travel sale.',
      couponCode: 'SUMMER20',
      originalPrice: 50000,
      discountedPrice: 40000,
      currency: 'INR',
      validUntil: '2026-12-31',
      applicableOn: 'Tour Packages',
      createdAt: '2026-01-01',
    ),

    Offer(
      id: 'offer_002',
      title: 'International Escape',
      image:
      'https://images.unsplash.com/photo-1488646953014-85cb44e25828?auto=format&fit=crop&w=1200&q=80',
      discount: 15,
      description:
      'Get special savings on selected international holiday packages.',
      couponCode: 'TRAVEL15',
      originalPrice: 100000,
      discountedPrice: 85000,
      currency: 'INR',
      validUntil: '2026-12-31',
      applicableOn: 'International Packages',
      createdAt: '2026-01-02',
    ),

    Offer(
      id: 'offer_003',
      title: 'Weekend Getaway',
      image:
      'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1200&q=80',
      discount: 10,
      description:
      'Plan a quick weekend escape with special prices on selected stays.',
      couponCode: 'WEEKEND10',
      originalPrice: 30000,
      discountedPrice: 27000,
      currency: 'INR',
      validUntil: '2026-12-31',
      applicableOn: 'Hotels',
      createdAt: '2026-01-03',
    ),

    Offer(
      id: 'offer_004',
      title: 'Beach Holiday Deal',
      image:
      'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
      discount: 25,
      description:
      'Enjoy special discounts on selected beach destinations and packages.',
      couponCode: 'BEACH25',
      originalPrice: 80000,
      discountedPrice: 60000,
      currency: 'INR',
      validUntil: '2026-12-31',
      applicableOn: 'Beach Packages',
      createdAt: '2026-01-04',
    ),
  ];

  // ============================================================
  // GALLERY
  // ============================================================

  static const List<String> galleryImages = [
    'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1469474968028-56623f02e42e?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1500534623283-312aade485b7?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1470770841072-f978cf4d019e?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1528127269322-539801943592?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1530789253388-582c481c54b0?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1499856871958-5b9627545d1a?auto=format&fit=crop&w=1200&q=80',
    'https://images.unsplash.com/photo-1524492412937-b28074a5d7da?auto=format&fit=crop&w=1200&q=80',
  ];

  // ============================================================
  // CATEGORY LISTS
  // ============================================================

  static const List<String> destinationCategories = [
    'All',
    'International',
    'Beach',
    'Mountains',
    'Heritage',
  ];

  static const List<String> packageCategories = [
    'All',
    'International',
    'Beach',
    'Mountains',
    'Heritage',
  ];

  // ============================================================
  // FEATURED / POPULAR DATA
  // ============================================================

  static List<Destination> get popularDestinations {
    final list = [...destinations];

    list.sort(
          (a, b) => b.rating.compareTo(a.rating),
    );

    return list.take(6).toList();
  }

  static List<TourPackage> get popularPackages {
    final list = [...packages];

    list.sort(
          (a, b) => b.rating.compareTo(a.rating),
    );

    return list.take(6).toList();
  }

  static List<Hotel> get featuredHotels {
    final list = [...hotels];

    list.sort(
          (a, b) => b.rating.compareTo(a.rating),
    );

    return list.take(6).toList();
  }

  static List<Offer> get activeOffers {
    return offers;
  }

  // ============================================================
  // PRICE RANGES
  // ============================================================

  static double get minPackagePrice {
    if (packages.isEmpty) {
      return 0;
    }

    return packages
        .map((package) => package.price)
        .reduce((a, b) => a < b ? a : b);
  }

  static double get maxPackagePrice {
    if (packages.isEmpty) {
      return 0;
    }

    return packages
        .map((package) => package.price)
        .reduce((a, b) => a > b ? a : b);
  }

  static double get minHotelPrice {
    if (hotels.isEmpty) {
      return 0;
    }

    return hotels
        .map((hotel) => hotel.pricePerNight)
        .reduce((a, b) => a < b ? a : b);
  }

  static double get maxHotelPrice {
    if (hotels.isEmpty) {
      return 0;
    }

    return hotels
        .map((hotel) => hotel.pricePerNight)
        .reduce((a, b) => a > b ? a : b);
  }

  // ============================================================
  // DESTINATION SEARCH
  // ============================================================

  static List<Destination> searchDestinations(
      String query, {
        String? category,
        double? minimumRating,
      }) {
    final searchQuery = query.trim().toLowerCase();

    return destinations.where((destination) {
      final matchesQuery =
          searchQuery.isEmpty ||
              destination.name.toLowerCase().contains(searchQuery) ||
              destination.country.toLowerCase().contains(searchQuery) ||
              destination.category.toLowerCase().contains(searchQuery);

      final matchesCategory =
          category == null ||
              category.isEmpty ||
              category == 'All' ||
              destination.category == category;

      final matchesRating =
          minimumRating == null || destination.rating >= minimumRating;

      return matchesQuery && matchesCategory && matchesRating;
    }).toList();
  }

  // ============================================================
  // PACKAGE SEARCH
  // ============================================================

  static List<TourPackage> searchPackages(
      String query, {
        String? category,
        double? minimumRating,
      }) {
    final searchQuery = query.trim().toLowerCase();

    return packages.where((package) {
      final matchesQuery =
          searchQuery.isEmpty ||
              package.title.toLowerCase().contains(searchQuery) ||
              package.destination.toLowerCase().contains(searchQuery) ||
              package.category.toLowerCase().contains(searchQuery) ||
              package.description.toLowerCase().contains(searchQuery);

      final matchesCategory =
          category == null ||
              category.isEmpty ||
              category == 'All' ||
              package.category == category;

      final matchesRating =
          minimumRating == null || package.rating >= minimumRating;

      return matchesQuery && matchesCategory && matchesRating;
    }).toList();
  }

  // ============================================================
  // HOTEL SEARCH
  // ============================================================

  static List<Hotel> searchHotels(
      String query, {
        double? minimumRating,
        double? maximumPrice,
      }) {
    final searchQuery = query.trim().toLowerCase();

    return hotels.where((hotel) {
      final matchesQuery =
          searchQuery.isEmpty ||
              hotel.name.toLowerCase().contains(searchQuery) ||
              hotel.location.toLowerCase().contains(searchQuery) ||
              hotel.description.toLowerCase().contains(searchQuery) ||
              hotel.amenities.any(
                    (amenity) => amenity.toLowerCase().contains(searchQuery),
              );

      final matchesRating =
          minimumRating == null || hotel.rating >= minimumRating;

      final matchesPrice =
          maximumPrice == null || hotel.pricePerNight <= maximumPrice;

      return matchesQuery && matchesRating && matchesPrice;
    }).toList();
  }

  static List<String> get hotelLocations {
    final locations =
    hotels.map((hotel) => hotel.location).toSet().toList();

    locations.sort();

    return [
      'All',
      ...locations,
    ];
  }

  // ============================================================
  // OFFER SEARCH
  // ============================================================

  static List<Offer> searchOffers(String query) {
    final searchQuery = query.trim().toLowerCase();

    if (searchQuery.isEmpty) {
      return offers;
    }

    return offers.where((offer) {
      final discountText = '${offer.discount}%';

      return offer.title.toLowerCase().contains(searchQuery) ||
          offer.description.toLowerCase().contains(searchQuery) ||
          discountText.toLowerCase().contains(searchQuery) ||
          offer.couponCode.toLowerCase().contains(searchQuery);
    }).toList();
  }

  // ============================================================
  // GET BY ID
  // ============================================================

  static Destination? getDestinationById(String id) {
    try {
      return destinations.firstWhere(
            (destination) => destination.id == id,
      );
    } catch (_) {
      return null;
    }
  }

  static TourPackage? getPackageById(String id) {
    try {
      return packages.firstWhere(
            (package) => package.id == id,
      );
    } catch (_) {
      return null;
    }
  }

  static Hotel? getHotelById(String id) {
    try {
      return hotels.firstWhere(
            (hotel) => hotel.id == id,
      );
    } catch (_) {
      return null;
    }
  }

  static Offer? getOfferById(String id) {
    try {
      return offers.firstWhere(
            (offer) => offer.id == id,
      );
    } catch (_) {
      return null;
    }
  }
}