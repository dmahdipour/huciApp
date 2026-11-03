import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telegram_bot/core/localization/app_localizations.dart';
import 'package:telegram_bot/core/models/user_model.dart';
import 'package:telegram_bot/core/providers/user_provider.dart';
import 'package:provider/provider.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../home/presentation/pages/home_screen.dart';
import '../../../home/presentation/pages/forgot_password_email_screen.dart';
import '../../../home/presentation/pages/email_verification_screen.dart';
import '../../../../core/utils/version_checker.dart';
import '../../../../core/utils/tap_sound.dart';

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _emailOrUsernameController = TextEditingController();
  final _passwordController = TextEditingController();
  final _emailOrUsernameFocusNode = FocusNode();
  final _passwordFocusNode = FocusNode();

  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _formError;

  AppLocalizations get loc {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    return AppLocalizations(currentLanguage);
  }

  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _formError = null;
    });

    final input = _emailOrUsernameController.text.trim();
    final bool isEmail = input.contains('@');
    final String cleanInput = isEmail ? input.toLowerCase() : input;

    final response = await ApiService.instance.login(
      username: isEmail ? null : cleanInput,
      email: isEmail ? cleanInput : null,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (response.success) {
      final raw = response.data;
      final String? authToken = raw?['token'] as String?;
      final Map<String, dynamic>? userData =
          raw?['data'] as Map<String, dynamic>?;

      if (authToken != null && userData != null) {
        final userProvider = context.read<UserProvider>();

        // 1. Save the auth token (this saves to SharedPreferences AND ApiService headers)
        await userProvider.setAuthToken(authToken);

        // 2. Parse and save the user data
        final user = UserModel.fromJson(userData);
        await userProvider.updateUser(user);

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('show_welcome_overlay', true);

        if (!mounted) return;
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      } else {
        setState(() {
          _isLoading = false;
          _formError = loc.genericAuthError;
        });
      }
    } else {
      setState(() => _isLoading = false);

      final errorMessage =
          response.data?['error'] as String? ?? response.message;

      if (errorMessage.contains('یافت نشد') ||
          errorMessage.toLowerCase().contains('not found')) {
        setState(() => _formError = loc.userNotFound);
        return;
      }

      if (errorMessage.contains('تایید نشده') ||
          errorMessage.toLowerCase().contains('not verified')) {
        _showUnverifiedEmailDialog(cleanInput);
        return;
      }

      if (errorMessage.contains('رمز عبور صحیح نمی‌باشد') ||
          errorMessage.contains('incorrect')) {
        setState(() => _formError = loc.incorrectPassword);
      } else {
        setState(() => _formError = loc.genericAuthError);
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
                onPressed: TapSound.withSound(() => _handleResendCode(email)),
                icon: const Icon(Icons.refresh, size: 18),
                label: Text(loc.resendCode),
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF00CED1),
                ),
              ),
              ElevatedButton.icon(
                onPressed: TapSound.withSound(() {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder:
                          (context) => EmailVerificationScreen(email: email),
                    ),
                  );
                }),
                icon: const Icon(Icons.arrow_forward_ios_outlined, size: 18),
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
    final response = await ApiService.instance.resendConfirmEmail(email: email);
    if (!mounted) return;

    Navigator.pop(context);

    final msg = response.message;
    final notFound =
        !response.success &&
        (msg.contains('یافت نشد') || msg.toLowerCase().contains('not found'));

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          response.success
              ? loc.verificationSent
              : notFound
              ? loc.userNotFound
              : loc.genericAuthError,
        ),
        backgroundColor: response.success ? Colors.green : Colors.red,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );

    if (notFound) {
      setState(() => _formError = loc.userNotFound);
      return;
    }

    if (response.success) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => EmailVerificationScreen(email: email),
        ),
      );
    }
  }

  void _clearError() {
    if (_formError != null) setState(() => _formError = null);
  }

  @override
  void dispose() {
    _emailOrUsernameController.dispose();
    _passwordController.dispose();
    _emailOrUsernameFocusNode.dispose();
    _passwordFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: _emailOrUsernameController,
            focusNode: _emailOrUsernameFocusNode,
            style: const TextStyle(color: Colors.white),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            onFieldSubmitted:
                (_) => FocusScope.of(context).requestFocus(_passwordFocusNode),
            onChanged: (_) => _clearError(),
            decoration: InputDecoration(
              labelText: loc.emailOrUsername,
              labelStyle: const TextStyle(color: Colors.white70),
              prefixIcon: const Icon(
                Icons.person_outline,
                color: Color(0xFF00CED1),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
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

          TextFormField(
            controller: _passwordController,
            focusNode: _passwordFocusNode,
            obscureText: _obscurePassword,
            style: const TextStyle(color: Colors.white),
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _login(),
            onChanged: (_) => _clearError(),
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
                onPressed: TapSound.withSound(
                  () => setState(() => _obscurePassword = !_obscurePassword),
                ),
              ),
              filled: true,
              fillColor: Colors.white.withValues(alpha: 0.05),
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

          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: TapSound.withSound(
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ForgotPasswordEmailScreen(),
                  ),
                ),
              ),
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

          ElevatedButton(
            onPressed: TapSound.withSound(_isLoading ? null : _login),
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 16),
              backgroundColor: const Color(0xFF00CED1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 8,
              shadowColor: const Color(0xFF00CED1).withValues(alpha: 0.3),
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

  Widget _buildErrorBanner() {
    if (_formError == null) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(bottom: 8, top: 8),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Colors.redAccent.withValues(alpha: 0.15),
            Colors.red.withValues(alpha: 0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.redAccent.withValues(alpha: 0.4),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.redAccent.withValues(alpha: 0.1),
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
              color: Colors.redAccent.withValues(alpha: 0.2),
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
                color: Colors.white,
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
