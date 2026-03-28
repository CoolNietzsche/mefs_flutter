# MEFS - Mobile ERP Frontend System

A production-ready Flutter application that connects to an Odoo backend via JSON-RPC.

## Features

- **Authentication**: Secure login with email and password
- **Dashboard**: View and manage res.partner records
- **Secure Storage**: Credentials stored securely using flutter_secure_storage
- **Auto-login**: Automatic session restoration on app restart
- **Offline Support**: Network error handling and retry mechanisms
- **Modern UI**: Clean, responsive design with Material 3

## Backend Configuration

- **Base URL**: https://erp.messeret.com
- **Fallback URL**: http://91.107.204.59:10018
- **Database**: mml_db1
- **Protocol**: JSON-RPC

## Architecture

```
lib/
├── core/
│   ├── constants/        # App constants and configuration
│   ├── errors/          # Error handling and exceptions
│   └── utils/           # Utility functions and themes
├── data/
│   ├── models/          # Data models (User, Partner)
│   └── repositories/    # Data repositories
├── domain/
│   └── entities/        # Domain entities
├── presentation/
│   ├── providers/       # State management (Provider)
│   ├── screens/         # UI screens
│   └── widgets/         # Reusable widgets
└── services/
    ├── odoo_service.dart        # Odoo JSON-RPC client
    └── secure_storage_service.dart  # Secure storage
```

## Getting Started

### Prerequisites

- Flutter SDK 3.16.0 or higher
- Dart SDK 3.0.0 or higher
- Android Studio / Xcode (for mobile development)

### Installation

1. Clone the repository:
```bash
git clone <repository-url>
cd mefs_flutter
```

2. Install dependencies:
```bash
flutter pub get
```

3. Run the app:
```bash
flutter run
```

### Building for Production

#### Android APK

```bash
# Generate keystore (first time only)
keytool -genkey -v \
  -keystore android/app/keystore/release.keystore \
  -alias mefs_release \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000

# Create key.properties file
cat > android/key.properties << EOF
storePassword=your_password
keyPassword=your_password
keyAlias=mefs_release
storeFile=keystore/release.keystore
EOF

# Build release APK
flutter build apk --release

# Build App Bundle for Play Store
flutter build appbundle --release
```

The APK will be located at:
- `build/app/outputs/flutter-apk/app-release.apk`

## CI/CD

This project includes GitHub Actions workflows for:

- **Code Analysis**: Runs on every push/PR
- **Testing**: Runs unit tests
- **Build**: Creates signed APK and App Bundle
- **Release**: Automatically creates GitHub releases for tagged versions

### Manual Workflow Trigger

You can manually trigger the build workflow from the GitHub Actions tab.

## Project Structure

### State Management

Uses Provider for state management with the following providers:

- `AuthProvider`: Manages authentication state
- `PartnerProvider`: Manages partner data

### Services

- `OdooService`: Handles all Odoo JSON-RPC communication
- `SecureStorageService`: Securely stores credentials

### Screens

- `LoginScreen`: User authentication
- `DashboardScreen`: Main dashboard with partner list
- `PartnerDetailScreen`: Partner details view
- `SplashScreen`: App initialization screen

## Security

- Credentials stored using `flutter_secure_storage`
- HTTPS support with HTTP fallback
- Session management with automatic expiration handling
- No hardcoded credentials

## Configuration

Edit `lib/core/constants/app_constants.dart` to modify:

- Backend URLs
- Database name
- Timeouts and retry settings
- UI colors and theming

## Dependencies

Key dependencies:

- `flutter_odoo_rpc`: Odoo JSON-RPC client
- `provider`: State management
- `flutter_secure_storage`: Secure credential storage
- `http`: HTTP client
- `flutter_spinkit`: Loading animations

## Troubleshooting

### Build Issues

1. **Gradle errors**: Run `flutter clean` and `flutter pub get`
2. **Keystore issues**: Ensure `key.properties` exists and points to valid keystore
3. **Dependency conflicts**: Run `flutter pub upgrade`

### Runtime Issues

1. **Connection errors**: Check network and backend URL configuration
2. **Authentication failures**: Verify credentials and database name
3. **Session expired**: App will automatically redirect to login

## License

Copyright © 2024 MEFS. All rights reserved.

## Support

For support, please contact the development team.
