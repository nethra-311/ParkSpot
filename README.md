# 🚗 ParkSpot – Smart Parking Slot Finder

### Find Parking. Save Time. Park Smart!

## 📌 About the Project

ParkSpot is a smart parking mobile application developed using Flutter. It helps vehicle owners find nearby parking locations, check parking slot availability, view parking charges, and reserve parking spaces conveniently.

The application aims to reduce the time spent searching for parking spaces and provide a simple and efficient parking management experience.

## 🎯 Problem Statement

Finding an available parking space in crowded areas is often difficult and time-consuming. Drivers may not know the availability, location, or charges of nearby parking facilities.

ParkSpot addresses this problem by providing parking information through a single mobile application.

## 💡 Proposed Solution

ParkSpot provides an interactive map, parking availability dashboard, slot booking facility, booking history, and an admin management interface.

Users can explore parking locations, check available slots, view estimated charges, and manage their reservations.

## ✨ Key Features

### 1. 🗺️ Interactive Parking Map
- Displays parking locations on an interactive map.
- Uses OpenStreetMap.
- Allows users to select parking locations.
- Displays parking details and availability.

### 2. 📊 Parking Availability
- Displays total parking slots.
- Shows available and occupied slots.
- Provides availability status.
- Uses visual indicators for parking status.

### 3. 🔍 Smart Search and Filters
- Search parking locations.
- Filter based on availability.
- Filter based on parking charges and other criteria.
- Reset filters to view all locations.

### 4. 🅿️ Slot Booking
- View available parking slots.
- Select a parking slot.
- Choose booking duration.
- Calculate estimated parking charges.
- Confirm parking reservations.

### 5. 📖 Booking History
- View previous bookings.
- Check booking details.
- Cancel eligible bookings.

### 6. 🛠️ Admin Dashboard
- Manage parking locations.
- Add, edit, and delete parking details.
- Manage parking slots.
- Update parking charges.
- Manage parking availability.

## 🛠️ Technologies Used

| Technology | Purpose |
|---|---|
| Flutter | Mobile application development |
| Dart | Programming language |
| Flutter Map | Interactive map integration |
| OpenStreetMap | Map data and geographical locations |
| LatLong2 | Geographic coordinates |
| SharedPreferences | Local data persistence |
| Material 3 | User interface design |
| GitHub | Version control |
| GitHub Actions | Automated Android APK build |

## 🏗️ Application Modules

1. Map Module
2. Availability Module
3. Booking Module
4. Booking History Module
5. Admin Module

## ⚙️ Installation and Setup

### Prerequisites
- Flutter SDK
- Dart SDK
- Android Studio or Visual Studio Code
- Android device or emulator

### Step 1: Clone the Repository

```bash
git clone https://github.com/nethra-311/ParkSpot.git
```

### Step 2: Navigate to the Flutter Project

```bash
cd ParkSpot/Source-Code
```

### Step 3: Install Dependencies

```bash
flutter pub get
```

### Step 4: Run the Application

For Android:

```bash
flutter run
```

For Chrome:

```bash
flutter run -d chrome
```

## 📱 Android APK

ParkSpot is designed to be distributed as an installable Android application.

To generate a release APK:

```bash
flutter build apk --release
```

The generated APK will be available at:

```text
build/app/outputs/flutter-apk/app-release.apk
```

The GitHub Actions workflow can also build and upload the Android APK as a downloadable artifact.

## 📂 Project Structure

```text
ParkSpot/
│
├── Source-Code/
│   ├── android/
│   ├── lib/
│   │   ├── models/
│   │   ├── providers/
│   │   ├── repositories/
│   │   ├── screens/
│   │   ├── themes/
│   │   └── main.dart
│   │
│   ├── test/
│   ├── pubspec.yaml
│   └── README.md
│
└── .github/
    └── workflows/
        └── flutter-build.yml
```

*Note: The folder structure above is a simplified overview. Refer to the repository for the complete structure.*

## 🔮 Future Enhancements

- Real-time parking availability using IoT sensors.
- GPS-based navigation to parking locations.
- Online payment integration.
- User authentication and profile management.
- Cloud database integration.
- Push notifications and booking reminders.

## 📌 Current Implementation Note

The current application uses demo parking locations and simulated parking availability to demonstrate the application's functionality.

Real-time sensor-based parking detection and cloud integration are planned as future enhancements.

## 🎯 Project Objective

The main objective of ParkSpot is to make parking easier, faster, and more convenient by connecting vehicle owners with parking information through a user-friendly mobile application.

## 👩‍💻 Developed By

**Nethra R**

B.Sc. Computer Science

## 📄 License

This project is developed for academic and educational purposes.

---

**ParkSpot – Find Parking. Save Time. Park Smart!** 🚗
