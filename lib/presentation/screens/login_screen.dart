import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../core/constants/app_constants.dart';
import '../../core/errors/error_handler.dart';
import '../providers/auth_provider.dart';
import '../widgets/loading_overlay.dart';
import 'dashboard_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;
  bool _rememberMe = true;

  @override
  void initState() {
    super.initState();
    _loadSavedUsername();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _loadSavedUsername() async {
    // Username will be loaded by auth provider during auto-login check
  }

  Future<void> _login() async {
    // Hide keyboard
    FocusScope.of(context).unfocus();

    // Validate form
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final authProvider = context.read<AuthProvider>();
    authProvider.setRememberMe(_rememberMe);

    final success = await authProvider.login(
      username: _emailController.text.trim(),
      password: _passwordController.text,
    );

    if (success && mounted) {
      // Show success message
      ErrorHandler.showSuccessSnackBar(
        context,
        'Welcome back!',
      );

      // Navigate to dashboard
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const DashboardScreen(),
        ),
      );
    } else if (mounted) {
      // Show error message
      final errorMessage = authProvider.errorMessage;
      if (errorMessage != null) {
        ErrorHandler.showErrorSnackBar(
          context,
          Exception(errorMessage) as dynamic,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<AuthProvider>(
        builder: (context, authProvider, child) {
          return LoadingOverlay(
            isLoading: authProvider.isLoading,
            message: 'Signing in...',
            child: Container(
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
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(AppConstants.spacingXL),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          // Logo and Title
                          _buildHeader(),
                          
                          const SizedBox(height: AppConstants.spacingXXL),
                          
                          // Login Form
                          _buildLoginForm(),
                          
                          const SizedBox(height: AppConstants.spacingXL),
                          
                          // Footer
                          _buildFooter(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      children: [
        // App Logo
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusLarge),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: const Center(
            child: Text(
              'M',
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: AppConstants.primaryColor,
              ),
            ),
          ),
        ),
        
        const SizedBox(height: AppConstants.spacingXL),
        
        // App Name
        const Text(
          AppConstants.appName,
          style: TextStyle(
            fontSize: AppConstants.fontSizeTitle,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        
        const SizedBox(height: AppConstants.spacingXS),
        
        // App Full Name
        Text(
          AppConstants.appFullName,
          style: TextStyle(
            fontSize: AppConstants.fontSizeRegular,
            color: Colors.white.withOpacity(0.8),
          ),
          textAlign: TextAlign.center,
        ),
        
        const SizedBox(height: AppConstants.spacingL),
        
        // Version
        Text(
          'Version ${AppConstants.appVersion}',
          style: TextStyle(
            fontSize: AppConstants.fontSizeSmall,
            color: Colors.white.withOpacity(0.6),
          ),
        ),
      ],
    );
  }

  Widget _buildLoginForm() {
    return Container(
      padding: const EdgeInsets.all(AppConstants.spacingXL),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppConstants.borderRadiusXLarge),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Login Title
            const Text(
              'Sign In',
              style: TextStyle(
                fontSize: AppConstants.fontSizeXXLarge,
                fontWeight: FontWeight.bold,
                color: AppConstants.textPrimaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppConstants.spacingXS),
            
            Text(
              'Enter your credentials to continue',
              style: TextStyle(
                fontSize: AppConstants.fontSizeRegular,
                color: AppConstants.textSecondaryColor,
              ),
              textAlign: TextAlign.center,
            ),
            
            const SizedBox(height: AppConstants.spacingXL),
            
            // Email Field
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autocorrect: false,
              enableSuggestions: true,
              decoration: InputDecoration(
                labelText: 'Email',
                hintText: 'Enter your email',
                prefixIcon: const Icon(Icons.email_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return ErrorMessages.requiredField;
                }
                // Basic email validation
                final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                if (!emailRegex.hasMatch(value.trim())) {
                  return ErrorMessages.invalidEmail;
                }
                return null;
              },
            ),
            
            const SizedBox(height: AppConstants.spacingM),
            
            // Password Field
            TextFormField(
              controller: _passwordController,
              obscureText: _obscurePassword,
              textInputAction: TextInputAction.done,
              onFieldSubmitted: (_) => _login(),
              decoration: InputDecoration(
                labelText: 'Password',
                hintText: 'Enter your password',
                prefixIcon: const Icon(Icons.lock_outlined),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscurePassword
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  onPressed: () {
                    setState(() {
                      _obscurePassword = !_obscurePassword;
                    });
                  },
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                ),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return ErrorMessages.requiredField;
                }
                if (value.length < 4) {
                  return 'Password must be at least 4 characters';
                }
                return null;
              },
            ),
            
            const SizedBox(height: AppConstants.spacingM),
            
            // Remember Me
            Row(
              children: [
                Checkbox(
                  value: _rememberMe,
                  onChanged: (value) {
                    setState(() {
                      _rememberMe = value ?? true;
                    });
                  },
                  activeColor: AppConstants.primaryColor,
                ),
                const Text(
                  'Remember me',
                  style: TextStyle(
                    color: AppConstants.textPrimaryColor,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: AppConstants.spacingL),
            
            // Login Button
            SizedBox(
              height: 50,
              child: ElevatedButton(
                onPressed: _login,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppConstants.primaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
                  ),
                  elevation: 2,
                ),
                child: const Text(
                  'SIGN IN',
                  style: TextStyle(
                    fontSize: AppConstants.fontSizeMedium,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        // Server Info
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spacingM,
            vertical: AppConstants.spacingS,
          ),
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.1),
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusMedium),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_outlined,
                size: 16,
                color: Colors.white.withOpacity(0.7),
              ),
              const SizedBox(width: AppConstants.spacingS),
              Text(
                'Server: ${AppConstants.odooBaseUrl}',
                style: TextStyle(
                  fontSize: AppConstants.fontSizeSmall,
                  color: Colors.white.withOpacity(0.7),
                ),
              ),
            ],
          ),
        ),
        
        const SizedBox(height: AppConstants.spacingM),
        
        // Database Info
        Text(
          'Database: ${AppConstants.odooDatabase}',
          style: TextStyle(
            fontSize: AppConstants.fontSizeSmall,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
        
        const SizedBox(height: AppConstants.spacingXL),
        
        // Copyright
        Text(
          '© 2024 MEFS. All rights reserved.',
          style: TextStyle(
            fontSize: AppConstants.fontSizeSmall,
            color: Colors.white.withOpacity(0.5),
          ),
        ),
      ],
    );
  }
}
