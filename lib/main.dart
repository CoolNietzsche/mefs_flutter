import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'core/constants/app_constants.dart';
import 'core/utils/app_theme.dart';
import 'presentation/providers/auth_provider.dart';
import 'presentation/providers/partner_provider.dart';
import 'presentation/screens/login_screen.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/screens/splash_screen.dart';
import 'services/odoo_service.dart';
import 'services/secure_storage_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Set preferred orientations
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Set system UI overlay style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
      systemNavigationBarColor: AppConstants.primaryColor,
      systemNavigationBarIconBrightness: Brightness.light,
    ),
  );
  
  runApp(const MEFSApp());
}

class MEFSApp extends StatelessWidget {
  const MEFSApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<SecureStorageService>(
          create: (_) => SecureStorageService(),
        ),
        Provider<OdooService>(
          create: (_) => OdooService(),
        ),
        ChangeNotifierProxyProvider2<SecureStorageService, OdooService, AuthProvider>(
          create: (context) => AuthProvider(
            context.read<SecureStorageService>(),
            context.read<OdooService>(),
          ),
          update: (context, storage, odoo, previous) =>
              previous ?? AuthProvider(storage, odoo),
        ),
        ChangeNotifierProxyProvider<OdooService, PartnerProvider>(
          create: (context) => PartnerProvider(
            context.read<OdooService>(),
          ),
          update: (context, odoo, previous) =>
              previous ?? PartnerProvider(odoo),
        ),
      ],
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        darkTheme: AppTheme.darkTheme,
        themeMode: ThemeMode.light,
        home: const AppInitializer(),
      ),
    );
  }
}

class AppInitializer extends StatefulWidget {
  const AppInitializer({super.key});

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> {
  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    await Future.delayed(const Duration(seconds: 2));
    if (mounted) {
      final authProvider = context.read<AuthProvider>();
      await authProvider.checkAutoLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AuthProvider>(
      builder: (context, authProvider, child) {
        // Show splash screen while initializing
        if (authProvider.isLoading) {
          return const SplashScreen();
        }
        
        // Navigate based on authentication state
        if (authProvider.isAuthenticated) {
          return const DashboardScreen();
        } else {
          return const LoginScreen();
        }
      },
    );
  }
}
