# 🌍 Travel Explorer App

A Flutter-based travel planning application developed as an academic project. **Travel Explorer** helps users discover destinations, explore hotels and tour packages, save favourites, and manage their trips and bookings through a single mobile application.

> **Developer:** Dhruvi Patel  
> **Project:** Travel Explorer  
> **Framework:** Flutter  
> **Language:** Dart

---

## 📌 Table of Contents

- [Project Overview](#-project-overview)
- [Objectives](#-objectives)
- [Features](#-features)
- [Technology Stack](#-technology-stack)
- [Application Modules](#-application-modules)
- [Application Flow](#-application-flow)
- [Project Structure](#-project-structure)
- [Getting Started](#-getting-started)
- [Google Sheets and Apps Script Integration](#-google-sheets-and-apps-script-integration)
- [OTP Verification](#-otp-verification)
- [Configuration and Security](#-configuration-and-security)
- [Screenshots](#-screenshots)
- [Future Enhancements](#-future-enhancements)
- [Author](#-author)

---

## 🧭 Project Overview

Travel Explorer is designed to make travel discovery and trip management easier. Users can browse travel destinations, view hotel and tour-package information, search for travel options, add items to a wishlist, and review their trips and bookings.

The application is built with **Flutter and Dart**. It uses **Google Sheets with Google Apps Script** for the connected data workflow, with **Dio** used for HTTP communication.

The interface follows a navy, gold, ivory, and cream visual theme to provide a clean and travel-focused experience.

## 🎯 Objectives

- Provide one place to explore travel destinations and packages.
- Make it easy to view destination, hotel, and package details.
- Help users search and shortlist travel options.
- Allow users to save favourites in a wishlist.
- Provide a trips area to review bookings.
- Support an OTP-based verification flow.
- Build a responsive and user-friendly Flutter application.

## ✨ Features

### 1. Explore
- Discover travel content from the main Explore screen.
- Browse destination cards and related travel information.
- Navigate to detailed information from the available cards.

### 2. Destinations
- Browse the available destinations.
- Open a destination to view its details.
- Find travel options through the destination browsing experience.

### 3. Hotels
- Browse hotel information.
- Open hotel details to review the available information.

### 4. Tour Packages
- Browse tour packages.
- Open a package details screen.
- Review package information before planning a trip.

### 5. Search
- Search across supported travel content, including destinations, hotels, and packages.

### 6. Wishlist
- Save preferred travel items.
- Revisit shortlisted items through the wishlist feature.

### 7. My Trips
- View trip and booking information.
- Review bookings in the Trips section.

### 8. OTP Verification
- Verify users through an OTP workflow.
- OTP validity: **5 minutes**.
- Resend cooldown: **60 seconds**.
- Maximum verification attempts: **5**.

---

## 🧰 Technology Stack

| Technology | Purpose |
|---|---|
| Flutter | Cross-platform application UI and development |
| Dart | Application programming language |
| Google Sheets | Data storage used by the project workflow |
| Google Apps Script | Backend/web-app integration with Google Sheets |
| Dio | HTTP requests and API communication |
| Material Design / Flutter widgets | Application interface components |

---

## 📱 Application Modules

| Module / Screen | Description |
|---|---|
| Explore Screen | Main travel discovery screen |
| Destinations Screen | Browse destinations |
| Destination Details | View information about a selected destination |
| Hotels | Browse hotel options |
| Hotel Details | View selected hotel information |
| Packages Screen | Browse tour packages |
| Package Details | View selected package information |
| Search | Search supported travel content |
| Wishlist | View saved travel items |
| Trips Screen | View trips and booking information |
| OTP Verification | Verify a user through OTP |

*The exact screens and actions available depend on the current project implementation.*

---

## 🔄 Application Flow

1. Launch the Travel Explorer application.
2. Open the Explore section to discover travel options.
3. Browse destinations, hotels, or tour packages.
4. Select an item to open its details screen.
5. Search for travel content when needed.
6. Add preferred items to the wishlist.
7. Use the Trips section to review trip and booking information.
8. Complete OTP verification when the application requests it.

---

## 📁 Project Structure

The project uses a feature-oriented Flutter structure. The main folders include:

```text
travel_explorer_app/
│
├── android/                 # Android platform files
├── ios/                     # iOS platform files
├── lib/
│   ├── models/              # Data models
│   ├── screens/              # Application screens
│   ├── services/             # API and data services
│   ├── theme/                # App theme and styling
│   ├── utils/                # Shared utilities and session helpers
│   └── widgets/              # Reusable UI widgets
│
├── test/                    # Application tests
├── pubspec.yaml              # Dependencies and project configuration
├── pubspec.lock              # Locked dependency versions
└── README.md                 # Project documentation
```

This is a high-level overview. Keep the folder names aligned with the actual folders in your local project if they differ.

---

## 🚀 Getting Started

### Prerequisites

Install the following before running the project:

- Flutter SDK
- Dart SDK (included with Flutter)
- Android Studio or Visual Studio Code
- Android Emulator or a physical Android device
- Git (for version control)

### 1. Clone the repository

```bash
git clone https://github.com/dhruvipatel050507-cmyk/travel-explorer-app.git
```

### 2. Open the project folder

```bash
cd travel-explorer-app
```

### 3. Install dependencies

```bash
flutter pub get
```

### 4. Check the Flutter setup

```bash
flutter doctor
```

### 5. Run the application

Connect a device or start an emulator, then run:

```bash
flutter run
```

### 6. Build an APK (optional)

```bash
flutter build apk
```

The generated APK is normally available under:

```text
build/app/outputs/flutter-apk/app-release.apk
```

---

## 🔗 Google Sheets and Apps Script Integration

The project uses Google Sheets and Google Apps Script as part of its data integration workflow. The Flutter application communicates with the configured web endpoint using the Dio package.

To run the connected features in another environment:

1. Set up the required Google Sheet and Apps Script deployment used by the project.
2. Confirm that the Apps Script web app is deployed with the required access settings.
3. Configure the correct endpoint in the project's API service.
4. Confirm that the request and response formats match the application's service and model code.
5. Test the connected features from the running application.

**Note:** The actual Apps Script URL and deployment configuration are intentionally not included in this public README.

---

## 🔐 OTP Verification

The project includes an OTP verification workflow with these configured rules:

| Setting | Value |
|---|---:|
| OTP validity | 5 minutes |
| Resend cooldown | 60 seconds |
| Maximum verification attempts | 5 |

Keep any email credentials, API secrets, or private deployment configuration outside the public repository.

---

## 🔒 Configuration and Security

Before making the repository public, check that it does not contain:

- API keys or access tokens
- Email passwords or private credentials
- Private Google Apps Script or service-account credentials
- Signing keys, keystores, or passwords
- Personal or production user data

Use local configuration or a secure secret-management approach for sensitive values. Do not commit private credentials to GitHub.

---

## 🖼️ Screenshots

Add screenshots of the actual running application to a folder named `screenshots` in the project root. Then replace the example filenames below with the names of your image files.

```text
screenshots/
├── home_screen.png
├── explore_screen.png
├── destinations_screen.png
├── packages_screen.png
└── my_trips_screen.png
```


## 📸 Application Screenshots

### 🏠 Home Screen
![Home Screen](screenshots/home_screen.png)

### 🌍 Destinations Screen
![Destinations Screen](screenshots/destinations_screen.png)

### 🏨 Hotels Screen
![Hotels Screen](screenshots/hotels_screen.png)

### 🎁 Offers Screen
![Offers Screen](screenshots/offers_screen.png)

### ✈️ Packages Screen
![Packages Screen](screenshots/packages_screen.png)

### ❤️ Wishlist Screen
![Wishlist Screen](screenshots/wishlist_screen.png)

---

## 🌱 Future Enhancements

Possible improvements for future versions include:

- Online payment integration.
- Live booking availability and confirmation.
- Map and location-based travel discovery.
- User profile and account management improvements.
- Push notifications for booking updates.
- More advanced filters and sorting.
- Additional travel destinations, hotels, and packages.

These are suggested future enhancements and may not be part of the current implementation.

---

## 👩‍💻 Author

**Dhruvi Patel**

GitHub: [@dhruvipatel050507-cmyk](https://github.com/dhruvipatel050507-cmyk)

Repository: [travel-explorer-app](https://github.com/dhruvipatel050507-cmyk/travel-explorer-app)

---

## 🎓 Project Note

Travel Explorer is developed as an academic project to demonstrate Flutter application development, UI design, navigation between screens, data handling, API communication, and an OTP verification workflow.

---

⭐ If you find this project useful, feel free to explore the repository and its implementation.
