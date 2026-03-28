import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppConstants.primaryColor,
              AppConstants.primaryColorLight,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Logo Container
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(
                      AppConstants.borderRadiusLarge,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: const Center(
                    child: Text(
                      'M',
                      style: TextStyle(
                        fontSize: 64,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.primaryColor,
                      ),
                    ),
                  ),
                ),
                
                const SizedBox(height: AppConstants.spacingXXL),
                
                // App Name
                const Text(
                  AppConstants.appName,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 2,
                  ),
                ),
                
                const SizedBox(height: AppConstants.spacingXS),
                
                // App Full Name
                Text(
                  AppConstants.appFullName,
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    color: Colors.white.withOpacity(0.8),
                    letterSpacing: 1,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: AppConstants.spacingXXL),
                
                // Loading Indicator
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(
                      Colors.white.withOpacity(0.8),
                    ),
                    strokeWidth: 3,
                  ),
                ),
                
                const SizedBox(height: AppConstants.spacingXL),
                
                // Loading Text
                Text(
                  'Loading...',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeRegular,
                    color: Colors.white.withOpacity(0.7),
                  ),
                ),
                
                const Spacer(),
                
                // Version Info
                Text(
                  'Version ${AppConstants.appVersion}',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeSmall,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
                
                const SizedBox(height: AppConstants.spacingL),
                
                // Powered by
                Text(
                  'Powered by Odoo',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeSmall,
                    color: Colors.white.withOpacity(0.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
