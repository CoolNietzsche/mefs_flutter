# MEFS Quick Start Guide

## Prerequisites

1. **Flutter SDK** (3.16.0 or higher)
   - Install from: https://flutter.dev/docs/get-started/install
   - Verify: `flutter doctor`

2. **Android Studio** or **VS Code**
   - With Flutter and Dart plugins

3. **Android SDK**
   - API level 21 or higher

## Setup Instructions

### 1. Clone/Extract Project

```bash
cd mefs_flutter
```

### 2. Configure Flutter SDK Path

**Option A: Using local.properties**
```bash
cd android
cp local.properties.template local.properties
# Edit local.properties and set your Flutter SDK path
```

**Option B: Using environment variable**
```bash
export FLUTTER_ROOT=/path/to/flutter
```

### 3. Install Dependencies

```bash
flutter pub get
```

### 4. Run the App

**Debug Mode:**
```bash
flutter run
```

**Release Mode (on device):**
```bash
flutter run --release
```

## Building Release APK

### Option 1: Using Build Script (Recommended)

```bash
./build_apk.sh
```

This script will:
1. Clean previous builds
2. Install dependencies
3. Generate keystore (if not exists)
4. Analyze code
5. Run tests
6. Build release APK and App Bundle
7. Display build artifacts

### Option 2: Manual Build

```bash
# Generate keystore (first time only)
mkdir -p android/app/keystore
keytool -genkey -v \
  -keystore android/app/keystore/release.keystore \
  -alias mefs_release \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000 \
  -storepass mefs123456 \
  -keypass mefs123456 \
  -dname "CN=MEFS, OU=Development, O=MEFS, L=City, ST=State, C=US"

# Create key.properties
cat > android/key.properties << EOF
storePassword=mefs123456
keyPassword=mefs123456
keyAlias=mefs_release
storeFile=keystore/release.keystore
EOF

# Build APK
flutter build apk --release

# Build App Bundle
flutter build appbundle --release
```

## Output Files

After successful build:

| File | Location | Purpose |
|------|----------|---------|
| APK | `build/app/outputs/flutter-apk/MEFS-v1.0.0+1.apk` | Direct installation |
| App Bundle | `build/app/outputs/bundle/release/app-release.aab` | Play Store upload |

## Installing on Device

### Using ADB
```bash
adb install build/app/outputs/flutter-apk/MEFS-v1.0.0+1.apk
```

### Direct Transfer
1. Copy APK to device
2. Enable "Install from Unknown Sources" in Settings
3. Tap APK to install

## Configuration

### Backend Settings

Edit `lib/core/constants/app_constants.dart`:

```dart
static const String odooBaseUrl = 'https://erp.messeret.com';
static const String odooFallbackUrl = 'http://91.107.204.59:10018';
static const String odooDatabase = 'mml_db1';
```

### App Branding

- **Primary Color**: #0A1F44 (Dark Blue)
- **App Name**: MEFS
- **Icons**: Located in `assets/icons/`

## Testing Credentials

Use your Odoo credentials to login:
- **Database**: mml_db1
- **Username**: Your Odoo email
- **Password**: Your Odoo password

## Troubleshooting

### Build Errors

**Gradle sync failed:**
```bash
flutter clean
flutter pub get
cd android
./gradlew clean
```

**Keystore error:**
- Ensure `key.properties` exists in `android/` directory
- Verify keystore file path is correct

**Dependency issues:**
```bash
flutter pub upgrade
flutter clean
flutter pub get
```

### Runtime Errors

**Connection failed:**
- Check internet connection
- Verify backend URL in constants
- Try fallback URL

**Authentication failed:**
- Verify credentials
- Check database name
- Ensure user has access to res.partner model

## Development

### Project Structure
```
lib/
├── core/          # Constants, errors, utils
├── data/          # Models
├── domain/        # Entities
├── presentation/  # Screens, widgets, providers
└── services/      # Business logic
```

### Adding New Features

1. Create model in `lib/data/models/`
2. Create entity in `lib/domain/entities/`
3. Add API methods in `lib/services/odoo_service.dart`
4. Create provider in `lib/presentation/providers/`
5. Build UI in `lib/presentation/screens/`

### Code Style

- Follow Flutter lint rules
- Use `const` constructors where possible
- Prefer single quotes for strings
- Document public APIs

## CI/CD

### GitHub Actions

The project includes automated CI/CD:

1. **On Push/PR**: Code analysis and tests
2. **On Tag**: Build and release APK

### Manual Trigger

Go to GitHub Actions tab → Select "MEFS Flutter CI/CD" → Run workflow

## Support

For issues or questions:
1. Check `PROJECT.md` for technical details
2. Review `README.md` for general information
3. Contact development team

## Next Steps

1. ✅ Build the APK using `./build_apk.sh`
2. ✅ Test on Android device
3. ✅ Configure CI/CD in GitHub
4. 🔄 Customize branding (colors, icons)
5. 🔄 Add additional features

---

**Happy Coding! 🚀**
