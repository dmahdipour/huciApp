// signup_form.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/app_localizations.dart'; // Import the localization file
import '../../../../core/network/api_service.dart';
import '../../../home/presentation/pages/email_verification_screen.dart'; // Assuming this is the correct path

class SignupForm extends StatefulWidget {
  final AppLanguage
  language; // Assuming AppLanguage is defined somewhere accessible
  const SignupForm({super.key, this.language = AppLanguage.fa});

  @override
  State<SignupForm> createState() => _SignupFormState();
}

class _SignupFormState extends State<SignupForm> {
  final _formKey = GlobalKey<FormState>();
  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _referralController = TextEditingController();
  bool _isLoading = false;
  bool _obscurePassword = true;

  bool _isValidEmail(String email) {
    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );
    if (!emailRegex.hasMatch(email)) return false;
    final parts = email.split('@');
    final domain = parts[1];
    final tld = domain.split('.').last;
    final localPart = parts[0];
    if (!domain.contains('.') || tld.length < 2 || localPart.length < 3) {
      return false;
    }
    final consonantPattern = RegExp(
      r'[bcdfghjklmnpqrstvwxyz]{5,}',
      caseSensitive: false,
    );
    return !consonantPattern.hasMatch(localPart);
  }

  Future<void> _signup() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final response = await ApiService.instance.signup(
      username: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      password: _passwordController.text,
      referee:
          _referralController.text.isNotEmpty
              ? _referralController.text.trim()
              : null,
    );

    if (!mounted) return;

    if (response.success) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('pending_email', _emailController.text.trim());
      await prefs.setString(
        'pending_username',
        _usernameController.text.trim(),
      );

      if (mounted) {
        // Get localized string for success message
        final localizations = AppLocalizations(widget.language);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              localizations.accountCreated,
            ), // Use localized message
            backgroundColor: Colors.green,
          ),
        );
        Navigator.push(
          context,
          MaterialPageRoute(
            builder:
                (context) => EmailVerificationScreen(
                  email: _emailController.text.trim(),
                  language: widget.language,
                ),
          ),
        );
      }
    } else {
      final errorMessage = response.message;
      final localizations = AppLocalizations(
        widget.language,
      ); // Get localizations instance

      String userFriendlyMessage;
      // Use localized strings for specific error messages
      if (errorMessage.contains('با این ایمیل ثبت نام انجام شده است')) {
        userFriendlyMessage = localizations.emailRegistered;
      } else if (errorMessage.contains('این نام کاربری قبلاً انتخاب شده است')) {
        userFriendlyMessage = localizations.usernameTaken;
      } else {
        // Fallback for unknown errors - you might want to localize this generic error too
        // Or keep the original API error if it's already localized server-side
        userFriendlyMessage = errorMessage;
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

    if (mounted) setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _referralController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Get the localization instance for the current widget's language
    final localizations = AppLocalizations(widget.language);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _usernameController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: localizations.username, // Use localized label
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: Color(0xFF00CED1),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return localizations
                    .enterUsername; // Use localized validation message
              }
              if (value.length < 3) {
                return localizations
                    .usernameMinLength; // Use localized validation message
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: localizations.email, // Use localized label
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.email_outlined,
                color: Color(0xFF00CED1),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return localizations
                    .enterEmail; // Use localized validation message
              }
              if (!_isValidEmail(value)) {
                return localizations
                    .validEmail; // Use localized validation message
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: localizations.password, // Use localized label
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.lock_outline,
                color: Color(0xFF00CED1),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white70,
                ),
                onPressed:
                    () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return localizations
                    .enterPassword; // Use localized validation message
              }
              if (value.length < 6) {
                return localizations
                    .passwordMinLength; // Use localized validation message
              }
              return null;
            },
          ),
          const SizedBox(height: 16),

          TextFormField(
            controller: _referralController,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: localizations.referralCode, // Use localized label
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.card_giftcard_outlined,
                color: Color(0xFF00CED1),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.1),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _isLoading ? null : _signup,
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0xFF00CED1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 8,
              shadowColor: const Color(0xFF00CED1).withValues(alpha: 0.5),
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
                      localizations.signup, // Use localized button text
                      style: const TextStyle(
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
