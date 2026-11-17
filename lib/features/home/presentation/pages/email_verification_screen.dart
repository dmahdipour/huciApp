import 'package:flutter/material.dart';
import 'package:telegram_bot/features/home/presentation/pages/home_screen.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import 'package:flutter/services.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/utils/tap_sound.dart';

class EmailVerificationScreen extends StatefulWidget {
  final String email;

  const EmailVerificationScreen({super.key, required this.email});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final List<TextEditingController> _codeControllers = List.generate(
    5,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _focusNodes = List.generate(5, (_) => FocusNode());
  bool _isLoading = false;
  bool _canResend = false;
  int _resendTimer = 60;

  @override
  void initState() {
    super.initState();
    _startResendTimer();
  }

  AppLocalizations get loc {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    return AppLocalizations(currentLanguage);
  }

  void _startResendTimer() {
    Future.delayed(const Duration(seconds: 1), () {
      if (mounted && _resendTimer > 0) {
        setState(() => _resendTimer--);
        _startResendTimer();
      } else if (mounted) {
        setState(() => _canResend = true);
      }
    });
  }

  Future<void> _verifyCode() async {
    final code = _codeControllers.map((c) => c.text).join();
    if (code.length != 5) {
      _showError(loc.completeCode);
      return;
    }

    setState(() => _isLoading = true);

    final response = await ApiService.instance.confirmEmail(
      email: widget.email,
      confirmCode: code,
    );

    if (!mounted) return;

    if (response.success) {
      _showSuccess(loc.emailVerified);

      // 💡 The token/user may sit one level deeper depending on how
      // confirmEmail() unwraps — this finds them at EITHER depth.
      final raw = response.data;
      final Map<String, dynamic> l1 =
          raw is Map<String, dynamic> ? raw : <String, dynamic>{};
      final Map<String, dynamic> tokenLevel =
          l1['token'] is String
              ? l1
              : (l1['data'] is Map<String, dynamic>
                  ? l1['data'] as Map<String, dynamic>
                  : l1);

      final String? authToken = tokenLevel['token'] as String?;
      final Map<String, dynamic>? userData =
          tokenLevel['data'] as Map<String, dynamic>?;

      final prefs = await SharedPreferences.getInstance();

      if (authToken != null && userData != null) {
        // 💡 Mirror login EXACTLY: fill the cache right here, right now
        final userProvider = context.read<UserProvider>();
        await userProvider.setAuthToken(authToken);
        await userProvider.updateUser(UserModel.fromJson(userData));
      } else {
        // 💡 Old-shape fallback (message only) — keeps working if backend rolls back
        await prefs.setString('user_email', widget.email);
        final username = prefs.getString('pending_username') ?? '';
        if (username.isNotEmpty) {
          await prefs.setString('user_username', username);
        }
      }

      await prefs.setBool('is_logged_in', true);
      await prefs.remove('pending_username');
      await prefs.remove('pending_email');

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const HomeScreen()),
          (route) => false,
        );
      }
    } else {
      _showError(response.message);
    }

    if (mounted) setState(() => _isLoading = false);
  }

  Future<void> _resendCode() async {
    if (!_canResend) return;

    setState(() => _isLoading = true);

    final response = await ApiService.instance.resendConfirmEmail(
      email: widget.email,
    );

    if (!mounted) return;

    if (response.success) {
      _showSuccess(loc.verificationCodeResent);
      setState(() {
        _canResend = false;
        _resendTimer = 60;
      });
      _startResendTimer();
    } else {
      _showError(response.message);
    }

    if (mounted) setState(() => _isLoading = false);
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  void dispose() {
    for (final c in _codeControllers) c.dispose();
    for (final n in _focusNodes) n.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07101E), Color(0xFF0A1628), Color(0xFF0F1D32)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SizedBox(height: 40),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      colors: [Color(0xFF00B4C8), Color(0xFF0090A8)],
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00CED1).withValues(alpha: 0.4),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.email_rounded,
                    color: Colors.white,
                    size: 50,
                  ),
                ),
                const SizedBox(height: 30),
                Text(
                  loc.verifyEmail,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  loc.verificationSent,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.7),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  widget.email,
                  style: const TextStyle(
                    color: Color(0xFF00CED1),
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 16),
                // 💡 Spam hint — saves "I didn't get the code!" support messages
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF59E0B).withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFFF59E0B).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        color: Color(0xFFF59E0B),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          loc.checkSpamHint,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: const Color(
                              0xFFF59E0B,
                            ).withValues(alpha: 0.9),
                            fontSize: 12,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 28),
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      return Container(
                        width: 45,
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        child: TextField(
                          controller: _codeControllers[index],
                          focusNode: _focusNodes[index],
                          textAlign: TextAlign.center,
                          keyboardType: TextInputType.number,
                          // 💡 digits only — letters can't even land
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                          decoration: InputDecoration(
                            counterText: '',
                            filled: true,
                            fillColor: Colors.white.withValues(alpha: 0.1),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: BorderSide(
                                color: Colors.white.withValues(alpha: 0.3),
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(
                                color: Color(0xFF00CED1),
                                width: 2,
                              ),
                            ),
                          ),
                          onChanged: (value) {
                            // 💡 PASTE: "205728" lands in one box → spread it like Telegram
                            if (value.length > 1) {
                              final digits = value.replaceAll(
                                RegExp(r'\D'),
                                '',
                              );
                              for (int i = 0; i < 5; i++) {
                                _codeControllers[i].text =
                                    i < digits.length ? digits[i] : '';
                              }
                              if (digits.length >= 5) {
                                _focusNodes[4].requestFocus();
                                _verifyCode();
                              } else {
                                _focusNodes[digits.length].requestFocus();
                              }
                              return;
                            }
                            // 💡 TYPE: auto-advance / auto-backspace
                            if (value.isNotEmpty && index < 4) {
                              _focusNodes[index + 1].requestFocus();
                            } else if (value.isEmpty && index > 0) {
                              _focusNodes[index - 1].requestFocus();
                            }
                            // 💡 TELEGRAM-STYLE: the 5th digit submits by itself
                            if (index == 4 && value.isNotEmpty) {
                              _verifyCode();
                            }
                          },
                        ),
                      );
                    }),
                  ),
                ),
                const SizedBox(height: 30),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: TapSound.withSound(
                      _isLoading ? null : _verifyCode,
                    ),
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      backgroundColor: const Color(0xFF00CED1),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                      shadowColor: const Color(
                        0xFF00CED1,
                      ).withValues(alpha: 0.5),
                    ),
                    child:
                        _isLoading
                            ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white,
                                ),
                              ),
                            )
                            : Text(
                              loc.verify,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                  ),
                ),
                const SizedBox(height: 20),
                TextButton(
                  onPressed: TapSound.withSound(
                    _canResend && !_isLoading ? _resendCode : null,
                  ),
                  child: Text(
                    _canResend
                        ? loc.resendCode
                        : '${loc.resendCode} ${_resendTimer}s',
                    style: TextStyle(
                      color:
                          _canResend ? const Color(0xFF00CED1) : Colors.white38,
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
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
