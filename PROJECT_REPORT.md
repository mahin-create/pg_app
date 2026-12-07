# PG App (Paying Guest App) - Project Report

## 1. Overview & MVVM Architecture
**PG App** is a cross-platform Flutter mobile application designed for students and working professionals looking for Paying Guest (PG) hostels, and for PG owners to list and manage their hostels.

- **Architecture Pattern:** **MVVM (Model - View - ViewModel)** backed by BLoC/Cubit and Repositories (`View -> ViewModel (BLoC) -> Model/Repository -> Firebase`)
  - **Model (`model/`):** Data models (`PGModel`, `UserModel`) and Firebase repositories (`AuthRepository`, `PGRepository`)
  - **View (`view/`):** Flutter UI screens and reusable widgets (`pages/`, `widgets/`)
  - **ViewModel (`viewmodel/`):** Feature BLoCs and Cubits (`AuthBloc`, `UserHomeBloc`, `AllPGsBloc`, `FavouritesBloc`, `PGDetailsBloc`, `UserProfileBloc`, `CompareCubit`, `OwnerDashboardBloc`, `OwnerPGFormBloc`, `OwnerProfileBloc`, `NotificationsCubit`, `ThemeCubit`)
- **Framework & Language:** Flutter (Dart)
- **State Management & Routing:** `flutter_bloc` (BLoC / Cubit), `go_router`
- **Backend Services:** Firebase Authentication, Cloud Firestore, Firebase Storage, Firebase Cloud Messaging (FCM)
- **Location & Maps:** `geolocator`, `geocoding`, `flutter_map` (OpenStreetMap)
- **Notifications & Widget:** `flutter_local_notifications`, `timezone`, `home_widget`

---

## 2. Role-Based Architecture & Authentication
- **Splash Screen (`SplashPage`)**: Checks existing authentication state and routes directly to the user's role dashboard.
- **Sign In (`LoginPage`)**: Includes a **User / PG Owner** role selector and validates that the signed-in account matches the chosen role.
- **Sign Up (`RegisterPage`)**:
  - **User**: Full Name, Date of Birth (Date Picker), Email, Password, Address, 10-digit Phone Number, Gender (Male / Female / Other), Occupation (**Studying** or **Employee**), plus conditional fields:
    - *Studying*: College/School Name, Course/Degree, Year of Study.
    - *Employee*: Company Name, Years of Experience.
  - **PG Owner**: Owner Name, PG Name, PG Contact (10 digits), Owner Email, Password, Address + Interactive Map Pin, Rent Range (Min - Max), Gender (Boys / Girls / Unisex), Sharing (multi-select), Room Type (AC / Non-AC), Food (With / Without), Features (multi-select + custom), and Multiple PG Photos.
- **Forgot Password (`ForgotPasswordPage`)** & **Logout** from Profile for both roles.

---

## 3. User Module (4 Bottom Navigation Tabs)
1. **Home (`UserHomePage`)**:
   - Auto-detects current GPS location and lists nearby PG hostels sorted by proximity.
   - Displays `"No PG hostels available in this location."` if none match.
   - **Change Location** bottom sheet with place search, popular area shortcuts, GPS reset, and map picker.
   - Shows the **Daily Motivational Quote** banner.
2. **All PGs (`AllPGsPage`)**:
   - Lists all available PGs with live search and multi-criteria filtering (Gender, AC/Non-AC, With/Without Food, Sharing Type, Rent Range slider, Sort).
3. **Favourites (`FavouritesPage`) & Compare (`ComparePage`)**:
   - Displays favourited PGs with one-tap removal and side-by-side **Compare PGs** table (rent range, gender, sharing, AC/Non-AC, food, features, location, contact).
4. **Profile (`UserProfilePage`)**:
   - View and edit all registration details, toggle Dark Mode, preview daily quote notification, and log out.
5. **PG Details (`PGDetailsPage`)**:
   - Photo gallery carousel, rent range, amenities, tap-to-call contact card, embedded interactive map + external map directions, favourite toggle, compare toggle, and share button.

---

## 4. PG Owner Module (3 Bottom Navigation Tabs)
1. **Home / Dashboard (`OwnerDashboardPage`)**:
   - Displays the daily motivational quote, owner's PG listing details, **Edit PG** (`EditPGPage`), and **Add New PG** (`AddPGPage`).
2. **Favourites (`OwnerFavouritesPage`)**:
   - Displays **only the count** of users who have favourited each PG.
   - **Privacy Enforcement**: Favourites are stored inside each user's private document and only an atomic `favouriteCount` integer is updated on the PG document—owners can never see user names, emails, or personal details.
3. **Profile (`OwnerProfilePage`)**:
   - View and edit owner profile details, toggle Dark Mode, preview quote notification, and log out.

---

## 5. Mandatory Features Implemented
- **New PG Notification**:
  - Users subscribe to FCM topic `all_users` and also listen to real-time new PG additions in Firestore to show immediate local notifications formatted as `"New PG added: <PG Name> in <Area> - Rs. <Min> to Rs. <Max>"`. Tapping the notification opens `PGDetailsPage` for that PG.
- **Daily Motivational Quote**:
  - Offline-ready date-indexed quote list (`QuoteService`) displayed on both User and Owner Home screens and scheduled daily at **8:00 AM** using `flutter_local_notifications` + `timezone`.
- **Android Home Screen Widget (`PGHomeWidgetProvider`)**:
  - Native Android `AppWidgetProvider` synced via `home_widget` displaying today's motivational quote and the latest PG added. Tapping the widget launches the app.

---

## 6. Creative Features Added
1. **Interactive Map View Explorer (`PGMapView`)**: Toggle between List View and an interactive OpenStreetMap view showing rent badges on map pins with tap-to-preview bottom cards.
2. **Dark Mode Theme (`ThemeCubit`)**: Persistent Light/Dark theme switch available across both User and Owner modules.
3. **One-Tap PG Sharing (`share_plus`)**: Share formatted PG details, rent range, features, and contact directly from PG Details.

---

## 7. Build & Platform Notes
- **Android APK**: Built via `flutter build apk --release` -> `build/app/outputs/flutter-apk/app-release.apk`.
- **iOS IPA**: Requires macOS with Xcode and an Apple Developer signing certificate (`flutter build ipa`). `ios/Runner/Info.plist` already includes the required location and photo usage descriptions.
