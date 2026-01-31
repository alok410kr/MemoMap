# MemoMap

**MemoMap** is a Flutter-based location-aware note-taking application that combines the power of **Google Maps** with intelligent task management. Create notes, set location-based reminders, and never forget important tasks tied to specific places.

---

##  Features

###  Authentication
- **Google Sign-In Integration**: Secure and seamless authentication using Google accounts
- **Persistent Sessions**: Stay signed in across app restarts

###  Note Management
- **Rich Note Creation**: Create notes with titles, descriptions, and multiple tasks
- **Dynamic Task Lists**: Add unlimited tasks with automatic new task creation
- **Priority Levels**: Set priority (Low, Moderate, High) for each note
- **Pin Important Notes**: Pin notes to keep them at the top of your list
- **Swipe to Delete**: Quick deletion with confirmation dialog
- **Auto-Save**: Notes are automatically saved as you type

###  Location Features
- **Interactive Map Selection**: Choose any location on Google Maps
- **Location Search**: Search for places with autocomplete suggestions
- **Current Location**: Quickly tag your current location
- **Address Display**: Automatic address resolution from coordinates
- **Priority-Based Radius**: Different notification radii based on note priority
  - Low Priority: 100m
  - Moderate Priority: 500m
  - High Priority: 1000m

###  Smart Reminders
- **Location-Based Notifications**: Get reminded when you're near a tagged location
- **Time-Based Reminders**: Schedule notifications for specific dates and times
- **Silent Mode**: Option to disable notification sounds
- **Background Service**: Continuous location monitoring even when app is closed

###  User Interface
- **Modern Material Design**: Clean and intuitive interface
- **Smooth Animations**: Polished transitions and interactions
- **Visual Priority Indicators**: Color-coded priority badges
- **Bottom Sheet Dialogs**: Elegant location and settings dialogs
- **Responsive Layout**: Optimized for different screen sizes

---

##  Tech Stack

### Core Framework
- **Flutter & Dart**: Cross-platform mobile development
- **Provider**: State management solution

### Firebase Integration
- **Firebase Authentication**: Google Sign-In implementation
- **Firebase Core**: Firebase SDK initialization

### Location & Maps
- **google_maps_flutter**: Interactive map integration
- **geolocator**: GPS location services
- **geocoding**: Address resolution from coordinates
- **location**: Real-time location tracking

### Notifications & Background
- **flutter_local_notifications**: Local notification system
- **flutter_background_service**: Background task execution
- **android_alarm_manager_plus**: Scheduled task management

### Storage & Utilities
- **shared_preferences**: Local data persistence
- **fluttertoast**: User feedback messages
- **share_plus**: Note sharing functionality
- **logger**: Debug logging

---

##  Getting Started

### Prerequisites
- Flutter SDK (3.0 or higher)
- Android Studio / VS Code
- Google Maps API Key
- Firebase Project

### Installation

1. **Clone the repository**
   ```bash
   git clone https://github.com/alok410kr/MemoMap.git
   cd MemoMap
   ```

2. **Install dependencies**
   ```bash
   flutter pub get
   ```

3. **⚠️ IMPORTANT: Configure Firebase & API Keys**
   
   This repository does NOT include sensitive credentials. You must set up your own:
   
   - **Firebase Configuration**: Follow the detailed guide in [SECURITY_SETUP.md](SECURITY_SETUP.md)
   - **Google Maps API Keys**: Get keys from [Google Cloud Console](https://console.cloud.google.com/)
   
   Required files (see SECURITY_SETUP.md for details):
   - `lib/firebase_options.dart`
   - `android/app/google-services.json`
   - `ios/Runner/GoogleService-Info.plist`
   - Google Maps API keys in AndroidManifest.xml and AppDelegate.swift

4. **Run the app**
   ```bash
   flutter run
   ```

---

##  Usage Guide

### Creating a Note
1. Tap the **+** button on the home screen
2. Enter a **title** (required)
3. Add a **description** (optional)
4. Add **tasks** - new task fields appear automatically as you type
5. Tap **"Add Location"** to set a location reminder
6. Select location on the map and tap **"Done"**
7. Set **priority level** (Low/Moderate/High)
8. Tap **"Save"** to save and return to home

### Managing Notes
- **View Note**: Tap any note card to open and edit
- **Delete Note**: Swipe left on a note card and confirm
- **Pin Note**: Tap the pin icon in the note editor
- **Share Note**: Tap the share icon to share note content
- **Set Time Reminder**: Tap the three-dot menu → Time Reminder

### Location Features
- **Change Location**: Tap the location button in any note
- **Search Places**: Use the search bar in map view
- **Current Location**: Tap the location icon in map view
- **View on Map**: See all your notes on the map tab

---

##  Project Structure

```
lib/
├── src/
│   ├── core/
│   │   ├── constants/      # App colors, strings, FAQ data
│   │   └── utils/          # Helper functions and utilities
│   ├── domain/
│   │   └── entities/       # Data models (Note, Task, User, etc.)
│   ├── presentation/
│   │   ├── pages/          # UI screens
│   │   │   ├── authentication/
│   │   │   ├── create_note/
│   │   │   ├── home/
│   │   │   ├── settings/
│   │   │   └── support/
│   │   └── providers/      # State management
│   └── shared/
│       └── services/       # Background services, API calls
└── main.dart
```

---

##  Key Features Implementation

### Location-Based Reminders
The app uses **geofencing** to monitor user location in the background. When you enter the specified radius of a tagged location, you receive a notification.

### Background Service
A persistent background service runs to:
- Monitor location changes
- Check proximity to tagged locations
- Trigger notifications when conditions are met
- Optimize battery usage with smart location updates

### Priority System
Notes have three priority levels affecting notification behavior:
- **Low**: 100m radius, green badge
- **Moderate**: 500m radius, orange badge  
- **High**: 1000m radius, red badge

---

##  Roadmap

###  Upcoming Features
- [ ] **Offline Mode** - Full functionality without internet
- [ ] **Note Categories** - Organize notes with custom categories
- [ ] **Voice Notes** - Record audio notes
- [ ] **Dark Mode** - System-wide dark theme support
- [ ] **Collaborative Notes** - Share and edit with others
- [ ] **Cloud Sync** - Backup across devices
- [ ] **Widgets** - Home screen widgets for quick access
- [ ] **Export/Import** - Backup notes to files
- [ ] **Recurring Reminders** - Set repeating location reminders
- [ ] **Note Templates** - Pre-defined note formats

###  Known Issues
- Background service may stop on some devices with aggressive battery optimization
- Location permissions need to be set to "Allow all the time" for background reminders

---

##  Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/AmazingFeature`)
3. Commit your changes (`git commit -m 'Add some AmazingFeature'`)
4. Push to the branch (`git push origin feature/AmazingFeature`)
5. Open a Pull Request

---

##  License

This project is licensed under the MIT License - see the LICENSE file for details.

---

##  Acknowledgements

- **Flutter Team** - Amazing cross-platform framework
- **Firebase** - Authentication and backend services
- **Google Maps Platform** - Map and location services
- **Open Source Community** - All the amazing packages used

---

##  Contact

**Alok Kumar**
- GitHub: [@alok410kr](https://github.com/alok410kr)
- Repository: [MemoMap](https://github.com/alok410kr/MemoMap)

---


