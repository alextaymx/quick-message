# WhatsApp Quick Message

A Flutter mobile app that allows you to send WhatsApp messages without saving contacts and receive shared text from other apps.

## Features

- 📱 Send WhatsApp messages to any phone number without saving contacts
- 🌍 International phone number support with country code picker
- 📋 Paste phone numbers from clipboard
- 🔗 Receive shared text from other apps and open directly in WhatsApp
- 💾 Recent contacts history (optional)

## Prerequisites

Before you begin, ensure you have:
- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.0.0 or higher)
- Android Studio or Xcode for mobile development
- WhatsApp installed on your test device

## Setup Instructions

### 1. Install Dependencies

```bash
flutter pub get
```

### 2. Run the App

**For Android:**
```bash
flutter run
```

**For iOS:**
```bash
cd ios
pod install
cd ..
flutter run
```

## Platform-Specific Configuration

### Android

The app is configured to:
- Receive shared text from other apps (via Share menu)
- Detect WhatsApp installation (Android 11+)
- Minimum SDK: 21 (Android 5.0)
- Target SDK: 34

### iOS

The app is configured to:
- Query WhatsApp URL schemes
- Handle shared text (via custom URL schemes)
- Minimum iOS version: 12.0

## How It Works

1. **Send Message**: Enter phone number with country code → Add optional message → Tap "Open WhatsApp" → Opens WhatsApp chat
2. **Share to App**: Share text from any app → Select "WhatsApp Quick Message" → Enter phone number → Opens WhatsApp

## Technical Stack

- **Framework**: Flutter 3.x
- **State Management**: Riverpod
- **Phone Input**: intl_phone_field
- **URL Launching**: url_launcher (wa.me links)
- **Share Handling**: receive_sharing_intent
- **Storage**: shared_preferences

## Project Structure

```
lib/
├── main.dart                    # App entry point
├── models/                      # Data models
│   └── contact_model.dart
├── providers/                   # Riverpod providers
│   ├── message_provider.dart
│   └── share_provider.dart
├── screens/                     # UI screens
│   ├── message_screen.dart
│   └── share_handler_screen.dart
├── services/                    # Business logic
│   ├── whatsapp_service.dart
│   ├── clipboard_service.dart
│   └── storage_service.dart
└── widgets/                     # Reusable widgets
    ├── phone_input_widget.dart
    └── message_input_widget.dart
```

## License

This project is for educational and personal use.
