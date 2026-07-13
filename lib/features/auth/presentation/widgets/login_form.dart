import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telegram_bot/core/localization/app_localizations.dart';
import 'package:telegram_bot/core/models/user_model.dart';
import 'package:telegram_bot/core/providers/user_provider.dart';
import 'package:provider/provider.dart';
import '../../../../core/api/api_service.dart';
import '../../../../core/localization/app_language.dart';
import '../../../home/presentation/pages/home_screen.dart';
import '../../../home/presentation/pages/forgot_password_email_screen.dart';
import '../../../home/presentation/pages/email_verification_screen.dart';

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

  // 🌟 NEW: State for the inline error banner
  String? _formError;

  // Helper to get localization
  AppLocalizations get loc => AppLocalizations(widget.language);

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _formError = null; // Clear previous errors
    });

    final input = _emailOrUsernameController.text.trim();
    final bool isEmail = input.contains('@');

    final response = await ApiService.login(
      username: isEmail ? null : input,
      email: isEmail ? input : null,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (response['success']) {
      final raw = response['data'];
      final userData =
          (raw is Map && raw.containsKey('data')) ? raw['data'] : raw;
      if (userData != null) {
        final user = UserModel.fromJson(userData);
        final userProvider = context.read<UserProvider>();
        await userProvider.updateUser(user);

        // Reset welcome overlay so it shows on each new login
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('show_welcome_overlay', true);

        if (mounted) {
          Navigator.of(context).pushAndRemoveUntil(
            MaterialPageRoute(builder: (context) => const HomeScreen()),
            (route) => false,
          );
        }
      }
    } else {
      setState(() => _isLoading = false);

      final responseData = response['data'];
      final errorMessage =
          responseData?['error'] ??
          response['message'] ??
          response['error'] ??
          '';

      // 1. Handle Unverified Email
      if (errorMessage.contains('تایید نشده') ||
          errorMessage.toLowerCase().contains('not verified')) {
        _showUnverifiedEmailDialog(input);
        return;
      }

      // 2. Handle Standard Auth Errors (Show Inline Banner)
      if (errorMessage.contains('کاربری با این مشخصات یافت نشد')) {
        setState(() => _formError = loc.userNotFound);
      } else if (errorMessage.contains('رمز عبور صحیح نمی‌باشد') ||
          errorMessage.contains('incorrect')) {
        setState(() => _formError = loc.incorrectPassword);
      } else {
        // Fallback for any other backend error
        setState(
          () =>
              _formError =
                  errorMessage.isNotEmpty
                      ? '❌ $errorMessage'
                      : loc.userNotFound,
        );
      }
    }
  }

  void _showUnverifiedEmailDialog(String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF0f172a),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                const Icon(
                  Icons.mark_email_unread,
                  color: Color(0xFFF59E0B),
                  size: 24,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    loc.emailNotVerifiedTitle,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
            content: Text(
              loc.emailNotVerifiedMessage,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => _handleResendCode(email),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(loc.resendCode),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF00CED1),
                ),
              ),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => EmailVerificationScreen(email: email),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward, size: 18),
                label: Text(loc.enterCode),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00CED1),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
    );
  }

  Future<void> _handleResendCode(String email) async {
    final response = await ApiService.resendConfirmEmail(email: email);
    if (mounted) {
      Navigator.pop(context); // Close dialog
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            response['success']
                ? loc.verificationSent
                : (response['message'] ?? 'Failed'),
          ),
          backgroundColor: response['success'] ? Colors.green : Colors.red,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    }
  }

  // 🌟 Helper to clear error when user starts typing
  void _clearError() {
    if (_formError != null) {
      setState(() => _formError = null);
    }
  }

  @override
  void dispose() {
    _emailOrUsernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            onChanged: (_) => _clearError(), // 🌟 Clear error on type
            decoration: InputDecoration(
              labelText: loc.emailOrUsername,
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: Color(0xFF00CED1),
              ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return loc.enterEmailUsername;
              if (value.length < 3) return loc.validEmailUsername;
              return null;
            },
          ),
          const SizedBox(height: 16),

          // Password
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            style: const TextStyle(color: Colors.white),
            onChanged: (_) => _clearError(), // 🌟 Clear error on type
            decoration: InputDecoration(
              labelText: loc.password,
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.lock_outline,
                color: Color(0xFF00CED1),
              ),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: Colors.white54,
                ),
                onPressed:
                    () => setState(() => _obscurePassword = !_obscurePassword),
              ),
              filled: true,
              fillColor: Colors.white.withOpacity(0.05),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) return loc.enterPassword;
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
                loc.forgotPassword,
                style: const TextStyle(
                  color: Color(0xFF00CED1),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),

          // 🌟 INLINE ERROR BANNER
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: _buildErrorBanner(),
            crossFadeState:
                _formError == null
                    ? CrossFadeState.showFirst
                    : CrossFadeState.showSecond,
            duration: const Duration(milliseconds: 300),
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
              shadowColor: const Color(0xFF00CED1).withOpacity(0.3),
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
                      loc.login,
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

  // 🌟 Beautiful Glassmorphic Error Banner Widget
  Widget _buildErrorBanner() {
    if (_formError == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 8, top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.redAccent.withOpacity(0.15),
            Colors.red.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.redAccent.withOpacity(0.4), width: 1),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withOpacity(0.1),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.redAccent.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.error_outline,
              color: Colors.redAccent,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _formError!,
              style: const TextStyle(
                color:
                    Colors
                        .white, // Clean white text is easier to read on dark red bg than pure red text
                fontSize: 13,
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
