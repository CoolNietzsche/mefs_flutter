# MEFS Flutter Project - Technical Documentation

## Project Overview

**Name**: MEFS (Mobile ERP Frontend System)  
**Version**: 1.0.0  
**Platform**: Android (iOS support ready)  
**Framework**: Flutter 3.16+  
**Architecture**: Clean Architecture with Provider State Management

## Backend Integration

### Odoo Configuration
- **Primary URL**: https://erp.messeret.com
- **Fallback URL**: http://91.107.204.59:10018
- **Database**: mml_db1
- **Protocol**: JSON-RPC 2.0
- **Authentication**: Session-based with secure cookie storage

### API Endpoints
- `/web/session/authenticate` - User login
- `/web/session/destroy` - User logout
- `/jsonrpc` - Generic model operations (search_read, read, write, create, unlink)

## Project Structure

```
mefs_flutter/
├── android/                    # Android-specific configuration
│   ├── app/
│   │   ├── src/main/
│   │   │   ├── kotlin/com/mefs/erp/  # Kotlin source
│   │   │   └── res/           # Android resources
│   │   ├── build.gradle       # App-level build config
│   │   └── proguard-rules.pro # ProGuard configuration
│   ├── build.gradle           # Project-level build config
│   ├── settings.gradle        # Project settings
│   └── gradle.properties      # Gradle configuration
│
├── lib/                       # Dart source code
│   ├── core/                  # Core utilities
│   │   ├── constants/         # App constants
│   │   ├── errors/            # Error handling
│   │   └── utils/             # Utilities & themes
│   ├── data/                  # Data layer
│   │   └── models/            # Data models
│   ├── domain/                # Domain layer
│   │   └── entities/          # Business entities
│   ├── presentation/          # UI layer
│   │   ├── providers/         # State management
│   │   ├── screens/           # UI screens
│   │   └── widgets/           # Reusable widgets
│   ├── services/              # Business logic services
│   │   ├── odoo_service.dart
│   │   └── secure_storage_service.dart
│   └── main.dart              # App entry point
│
├── assets/                    # Static assets
│   ├── icons/                 # App icons
│   └── images/                # Images
│
├── test/                      # Unit & widget tests
├── .github/workflows/          # CI/CD configuration
│   └── build.yml              # GitHub Actions workflow
├── pubspec.yaml               # Flutter dependencies
└── README.md                  # User documentation
```

## Key Components

### 1. Authentication Flow
```
Login Screen → OdooService.authenticate() → SecureStorage.saveCredentials()
                                    ↓
                          AuthProvider.updateState()
                                    ↓
                          Dashboard Screen
```

### 2. Data Fetching Flow
```
Dashboard → PartnerProvider.fetchPartners() → OdooService.searchRead()
                                                      ↓
                                           JSON-RPC Call to Odoo
                                                      ↓
                                           PartnerModel.fromJson()
                                                      ↓
                                           UI Update
```

### 3. State Management
- **AuthProvider**: Manages user authentication state
- **PartnerProvider**: Manages partner data and pagination

## Security Features

1. **Secure Storage**: Credentials stored using AES-256 encryption via flutter_secure_storage
2. **Session Management**: Automatic session validation and expiration handling
3. **HTTPS Support**: Primary communication over HTTPS with HTTP fallback
4. **No Hardcoded Credentials**: All credentials provided at runtime

## Build Configuration

### Signing Configuration
- **Keystore**: `android/app/keystore/release.keystore`
- **Alias**: `mefs_release`
- **Password**: `mefs123456` (change in production)

### Build Commands
```bash
# Debug build
flutter run

# Release APK
flutter build apk --release

# App Bundle for Play Store
flutter build appbundle --release

# Using build script
./build_apk.sh
```

## CI/CD Pipeline

### GitHub Actions Workflow
1. **Analyze**: Code analysis and formatting checks
2. **Test**: Unit test execution
3. **Build**: APK and App Bundle generation
4. **Release**: Automatic release creation for tags

### Artifacts
- Signed APK: `MEFS-v{version}.apk`
- App Bundle: `app-release.aab`

## Dependencies

### Core Dependencies
- `flutter_odoo_rpc`: Odoo JSON-RPC client
- `provider`: State management
- `flutter_secure_storage`: Secure credential storage
- `http`: HTTP client

### UI Dependencies
- `flutter_spinkit`: Loading animations
- `google_fonts`: Custom fonts (optional)

## Error Handling

### Exception Types
- `NetworkException`: Network connectivity issues
- `ServerException`: Server-side errors
- `AuthenticationException`: Login failures
- `SessionExpiredException`: Session timeout
- `TimeoutException`: Request timeouts

### Error Display
- SnackBar notifications for user feedback
- Detailed logging for debugging

## Testing

### Test Structure
```
test/
├── unit/              # Unit tests
├── widget/            # Widget tests
└── integration/       # Integration tests
```

### Running Tests
```bash
# All tests
flutter test

# With coverage
flutter test --coverage

# Specific test file
flutter test test/widget_test.dart
```

## Deployment

### Local Deployment
```bash
# Install on connected device
adb install build/app/outputs/flutter-apk/app-release.apk
```

### Play Store Deployment
1. Build App Bundle: `flutter build appbundle`
2. Upload to Google Play Console
3. Configure signing in Play Console

## Troubleshooting

### Common Issues

1. **Gradle Build Failures**
   - Solution: `flutter clean && flutter pub get`

2. **Keystore Issues**
   - Ensure `key.properties` exists
   - Verify keystore path is correct

3. **Dependency Conflicts**
   - Run `flutter pub upgrade`
   - Check `pubspec.lock` for conflicts

4. **Network Errors**
   - Verify backend URL in constants
   - Check internet connectivity

## Performance Considerations

1. **Pagination**: Partner list uses offset-based pagination
2. **Lazy Loading**: Images and data loaded on demand
3. **Caching**: Session data cached locally
4. **Minification**: Enabled in release builds

## Future Enhancements

- [ ] Offline mode with local database
- [ ] Push notifications
- [ ] Biometric authentication
- [ ] Multi-language support
- [ ] Dark mode theme
- [ ] Data synchronization

## License

Copyright © 2024 MEFS. All rights reserved.

## Support

For technical support, contact the development team.
