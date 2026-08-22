import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../auth/presentation/pages/auth_screen.dart'; // <-- Add this import
import 'chanceflip_play_screen.dart';

class ChanceflipGameScreen extends StatefulWidget {
  const ChanceflipGameScreen({super.key});

  @override
  State<ChanceflipGameScreen> createState() => _ChanceflipGameScreenState();
}

class _ChanceflipGameScreenState extends State<ChanceflipGameScreen> {
  bool _isPlayable = false;
  bool _isLoading = true;
  bool _isChecking = false;
  Timer? _pollingTimer;
  String _waitingMessage = '';
  int _retryCount = 0;
  static const int _maxRetries = 100;

  @override
  void initState() {
    super.initState();
    _forceTokenRefresh();
  }

  @override
  void dispose() {
    _pollingTimer?.cancel();
    super.dispose();
  }

  Future<void> _forceTokenRefresh() async {
    final prefs = await SharedPreferences.getInstance();
    final authToken = prefs.getString('auth_token');

    if (authToken != null && authToken.isNotEmpty) {
      ApiService.instance.setAuthToken(authToken);
      debugPrint('✅ Token forcefully restored in ChanceflipGameScreen');
    } else {
      debugPrint('⚠️ No token found in SharedPreferences.');
    }

    _checkPlayableStatus();
  }

  Future<void> _checkPlayableStatus() async {
    if (_isChecking) return;
    setState(() => _isChecking = true);

    try {
      final response = await ApiService.instance.checkGamePlayable();
      if (!mounted) return;

      if (response.success && response.data != null) {
        final playable = response.data!['playable'] as bool? ?? false;
        final message = response.data!['message'] as String? ?? '';

        final (hours, minutes) = _parseWaitingTime(message);
        final localizations = AppLocalizations(
          Provider.of<LanguageProvider>(context, listen: false).currentLanguage,
        );

        setState(() {
          _isPlayable = playable;
          _waitingMessage = _formatWaitingMessage(
            hours,
            minutes,
            localizations,
          );
          _isLoading = false;
        });

        if (!playable && _retryCount < _maxRetries) {
          _startPolling();
        } else {
          _pollingTimer?.cancel();
        }
      } else {
        _handleError();
      }
    } catch (e) {
      debugPrint('  Error checking playable status: $e');
      _handleError();
    } finally {
      if (mounted) setState(() => _isChecking = false);
    }
  }

  (int hours, int minutes) _parseWaitingTime(String message) {
    int hours = 0;
    int minutes = 0;
    try {
      final hoursMatch = RegExp(r'(\d+)\s*ساعت').firstMatch(message);
      if (hoursMatch != null) hours = int.parse(hoursMatch.group(1)!);

      final minutesMatch = RegExp(r'(\d+)\s*دقیقه').firstMatch(message);
      if (minutesMatch != null) minutes = int.parse(minutesMatch.group(1)!);
    } catch (e) {
      debugPrint('  Error parsing waiting time: $e');
    }
    return (hours, minutes);
  }

  String _formatWaitingMessage(
    int hours,
    int minutes,
    AppLocalizations localizations,
  ) {
    return localizations.waitingTimeMessage(hours, minutes);
  }

  void _startPolling() {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 10), (timer) {
      if (_retryCount >= _maxRetries) {
        timer.cancel();
        return;
      }
      _retryCount++;
      _checkPlayableStatus();
    });
  }

  void _handleError() {
    setState(() {
      _isLoading = false;
      _waitingMessage = '';
    });
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) _checkPlayableStatus();
    });
  }

  void _handlePlayButtonTap(AppLocalizations localizations) {
    if (_isPlayable) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const ChanceflipPlayScreen()),
      );
    }
  }

  Future<void> _launchURL(String url, AppLocalizations localizations) async {
    final uri = Uri.parse(url);
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.openingYouTubeTutorial),
            backgroundColor: const Color(0xFFEF4444),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, localizations),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        _buildGameImageCard(),
                        const SizedBox(height: 24),
                        _buildPlayButton(localizations),
                        const SizedBox(height: 24),
                        _buildTutorialSection(localizations),
                        if (!_isLoading) _buildStatusIndicator(localizations),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Text(
            localizations.chanceFlipTitle,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameImageCard() {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            ColorFiltered(
              colorFilter:
                  _isPlayable
                      ? const ColorFilter.mode(
                        Colors.transparent,
                        BlendMode.multiply,
                      )
                      : const ColorFilter.matrix(<double>[
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0.2126,
                        0.7152,
                        0.0722,
                        0,
                        0,
                        0,
                        0,
                        0,
                        1,
                        0,
                      ]),
              child: Image.asset(
                'assets/img/ChanceFlip.png',
                fit: BoxFit.cover,
                width: double.infinity,
                height: 250,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    height: 250,
                    color: const Color(0xFF1E293B),
                    child: const Center(
                      child: Icon(
                        Icons.sports_esports,
                        size: 80,
                        color: Colors.white24,
                      ),
                    ),
                  );
                },
              ),
            ),
            Container(
              height: 250,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black.withOpacity(0.4)],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlayButton(AppLocalizations localizations) {
    if (_isLoading) {
      return Container(
        height: 56,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          color: const Color(0xFF1e293b),
        ),
        child: const Center(
          child: CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00CED1)),
          ),
        ),
      );
    }
    final buttonColor =
        _isPlayable
            ? const LinearGradient(
              colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
            )
            : const LinearGradient(
              colors: [Color(0xFF475569), Color(0xFF64748B)],
            );
    return Container(
      height: 56,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: buttonColor,
        boxShadow:
            _isPlayable
                ? [
                  BoxShadow(
                    color: const Color(0xFF3B82F6).withOpacity(0.4),
                    blurRadius: 15,
                    offset: const Offset(0, 5),
                  ),
                ]
                : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: _isPlayable ? () => _handlePlayButtonTap(localizations) : null,
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (_isChecking)
                  const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                    ),
                  )
                else
                  Icon(
                    _isPlayable
                        ? Icons.play_arrow_rounded
                        : Icons.lock_outline_rounded,
                    color: Colors.white,
                    size: 28,
                  ),
                const SizedBox(width: 8),
                Text(
                  _isPlayable
                      ? localizations.playChanceFlip
                      : localizations.gameUnavailable,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTutorialSection(AppLocalizations localizations) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0f172a),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF3B82F6).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(
                  Icons.video_library,
                  color: Color(0xFF3B82F6),
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                localizations.viewVideoIn,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            onTap:
                () => _launchURL(
                  'https://youtube.com/shorts/-_f0ljGKSno?feature=share',
                  localizations,
                ),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFF1e293b),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Row(
                children: [
                  Icon(
                    Icons.play_circle_outline,
                    color: Color(0xFFEF4444),
                    size: 24,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Watch Tutorial on YouTube',
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ),
                  Icon(Icons.open_in_new, color: Colors.white54, size: 16),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusIndicator(AppLocalizations localizations) {
    if (!_isPlayable) {
      final displayMessage =
          _waitingMessage.isNotEmpty
              ? _waitingMessage
              : localizations.gameCheckingStatus;
      return Container(
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF59E0B).withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFF59E0B)),
        ),
        child: Row(
          children: [
            const Icon(
              Icons.hourglass_empty,
              color: Color(0xFFF59E0B),
              size: 20,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                displayMessage,
                style: const TextStyle(
                  color: Color(0xFFF59E0B),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      );
    }
    return Container(
      margin: const EdgeInsets.only(top: 16),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF10B981).withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF10B981)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline,
            color: Color(0xFF10B981),
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              localizations.gameReadyStatus,
              style: const TextStyle(
                color: Color(0xFF10B981),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AmbientGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final centerA = Offset(w * -0.10, h * 0.08);
    final radiusA = w * 1.6;
    final paintA =
        Paint()
          ..shader = RadialGradient(
            colors: const [
              Color(0xFF0F2847),
              Color(0xFF0C1E36),
              Color(0xFF0A1628),
              Color(0xFF050C18),
              Color(0xFF020617),
            ],
            stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerA, radius: radiusA));
    canvas.drawRect(Offset.zero & size, paintA);
    final centerB = Offset(w * 1.08, h * 0.92);
    final radiusB = w * 1.65;
    final paintB =
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: const [
              Color(0xFF1E1145),
              Color(0xFF130D30),
              Color(0xFF0A071C),
              Color(0xFF040310),
              Color(0xFF020617),
            ],
            stops: const [0.0, 0.28, 0.55, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerB, radius: radiusB));
    canvas.drawRect(Offset.zero & size, paintB);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
