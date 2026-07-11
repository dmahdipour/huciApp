import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telegram_bot/core/localization/app_localizations.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/localization/app_language.dart';
import '../../../home/presentation/pages/home_screen.dart';
import '../../../home/presentation/pages/forgot_password_email_screen.dart';

class LoginForm extends StatefulWidget {
  final AppLanguage language;
  const LoginForm({super.key, this.language = AppLanguage.en});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailOrUsernameController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final localization = AppLocalizations.of(widget.language);

    final input = _emailOrUsernameController.text.trim();
    final bool isEmail = input.contains("@");

    final response = await ApiService.login(
      username: isEmail ? null : input,
      email: isEmail ? input : null,
      password: _passwordController.text,
    );

    if (response['success']) {
      // Extract user data from response
      final userData = response['data'];

      if (userData != null) {
        final prefs = await SharedPreferences.getInstance();

        // Save user ID
        if (userData['id'] != null) {
          await prefs.setString('user_id', userData['id'].toString());
        }

        // Save username - prioritize user_name, then name, then email prefix
        String displayName = '';
        if (userData['user_name'] != null &&
            userData['user_name'] != '-' &&
            userData['user_name'].isNotEmpty) {
          displayName = userData['user_name'];
        } else if (userData['name'] != null &&
            userData['name'] != '-' &&
            userData['name'].isNotEmpty) {
          displayName = userData['name'];
        } else {
          // Fallback to email prefix (part before @)
          displayName = input.contains('@') ? input.split('@')[0] : input;
        }

        await prefs.setString('user_username', displayName);
        await prefs.setString('user_email', userData['email'] ?? input);
        await prefs.setBool('is_logged_in', true);
      }

      if (mounted) {
        // Navigate to HomeScreen and remove all previous routes
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    } else {
      if (mounted) {
        // Handle specific error messages
        final errorMessage = response['message'] ?? 'Login failed';
        String userFriendlyMessage;

        if (errorMessage.contains('کاربری با این مشخصات یافت نشد')) {
          userFriendlyMessage = localization.userNotFound;
        } else if (errorMessage.contains('رمز عبور صحیح نمی‌باشد')) {
          userFriendlyMessage = localization.incorrectPassword;
        } else {
          userFriendlyMessage = '❌ $errorMessage';
        }

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(userFriendlyMessage),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
      }
    }

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _emailOrUsernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localization = AppLocalizations.of(widget.language);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Email or Username
          TextFormField(
            controller: _emailOrUsernameController,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: localization.emailOrUsername,
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: Color(0xFF00CED1),
              ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return localization.enterEmailUsername;
              }
              if (value.length < 3) {
                return localization.validEmailUsername;
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: localization.password,
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.lock_outline,
                color: Color(0xFF00CED1),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword ? Icons.visibility : Icons.visibility_off,
                  color: Colors.white70,
                ),
                onPressed:
                    () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return localization.enterPassword;
              }
              return null;
            },
          ),
          const SizedBox(height: 8),

          // Forgot Password
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ForgotPasswordEmailScreen(),
                  ),
                );
              },
              child: Text(
                localization.forgotPassword,
                style: const TextStyle(color: Color(0xFF00CED1), fontSize: 13),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Login Button
          ElevatedButton(
            onPressed: _isLoading ? null : _login,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0xFF00CED1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 8,
              shadowColor: const Color(0xFF00CED1).withOpacity(0.5),
            ),
            child:
                _isLoading
                    ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                    : Text(
                      localization.login,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
