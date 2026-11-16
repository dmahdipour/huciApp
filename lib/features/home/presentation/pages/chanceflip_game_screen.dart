import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telegram_bot/core/providers/music_provider.dart';
import 'package:telegram_bot/core/utils/page_music.dart';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../../../auth/presentation/pages/auth_screen.dart';
import 'chanceflip_play_screen.dart';
import '../../../../core/utils/tap_sound.dart';

class ChanceflipGameScreen extends StatefulWidget {
  const ChanceflipGameScreen({super.key});

  @override
  State<ChanceflipGameScreen> createState() => _ChanceflipGameScreenState();
}

class _ChanceflipGameScreenState extends State<ChanceflipGameScreen>
    with PageMusic {
  // Palette — one accent, flat surfaces
  static const _accent = Color(0xFF3B82F6);
  static const _surface = Color(0xFF0F172A);
  static const _surfaceInner = Color(0xFF1E293B);
  static const _border = Color(0x1AFFFFFF); // ~10% white
  static const _muted = Color(0x99FFFFFF); // ~60% white
  static const _waiting = Color(0xFFF59E0B);
  static const _ready = Color(0xFF10B981);

  bool _isPlayable = false;
  bool _isLoading = true;
  bool _isChecking = false;
  Timer? _pollingTimer;
  String _waitingMessage = '';
  int _retryCount = 0;
  static const int _maxRetries = 100;

  static const List<String> _huciPoem = [
    'آدمیان ندیده غیر از شانس',
    'پرس پرسان ز هم که شانس کجاست',
  ];

  @override
  AppMusic get pageMusic => AppMusic.chanceFlip;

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
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFFEF4444),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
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
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
                    children: [
                      _buildGameImageCard(),
                      const SizedBox(height: 16),
                      _buildPlayButton(localizations),
                      if (!_isLoading) _buildStatusIndicator(localizations),
                      const SizedBox(height: 24),
                      _buildRulesCard(localizations),
                      const SizedBox(height: 12),
                      _buildDescriptionSection(localizations, currentLanguage),
                      // const SizedBox(height: 12),
                      // _buildTutorialSection(localizations),
                    ],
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
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 12),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: TapSound.withRequiredSound(() => Navigator.pop(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              localizations.chanceFlipTitle,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGameImageCard() {
    return Container(
      height: 220,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: _surfaceInner,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: AnimatedOpacity(
        duration: const Duration(milliseconds: 300),
        opacity: _isPlayable ? 1 : 0.55,
        child: ColorFiltered(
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
            errorBuilder:
                (context, error, stackTrace) => const Center(
                  child: Icon(
                    Icons.sports_esports_outlined,
                    size: 64,
                    color: Colors.white24,
                  ),
                ),
          ),
        ),
      ),
    );
  }

  Widget _buildPlayButton(AppLocalizations localizations) {
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
    );

    if (_isLoading) {
      return Container(
        height: 52,
        decoration: BoxDecoration(
          color: _surfaceInner,
          borderRadius: BorderRadius.circular(12),
        ),
        child: const Center(
          child: SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(color: _accent, strokeWidth: 2),
          ),
        ),
      );
    }

    return SizedBox(
      height: 52,
      child: FilledButton(
        onPressed: TapSound.withSound(
          _isPlayable ? () => _handlePlayButtonTap(localizations) : null,
        ),
        style: FilledButton.styleFrom(
          backgroundColor: _accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: _surfaceInner,
          disabledForegroundColor: _muted,
          shape: shape,
          textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (_isChecking && !_isPlayable)
              const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: _muted),
              )
            else
              Icon(
                _isPlayable
                    ? Icons.play_arrow_rounded
                    : Icons.lock_outline_rounded,
                size: 22,
              ),
            const SizedBox(width: 8),
            Text(
              _isPlayable
                  ? localizations.playChanceFlip
                  : localizations.gameUnavailable,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(AppLocalizations localizations) {
    final color = _isPlayable ? _ready : _waiting;
    final text =
        _isPlayable
            ? localizations.gameReadyStatus
            : (_waitingMessage.isNotEmpty
                ? _waitingMessage
                : localizations.gameCheckingStatus);

    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _muted,
                fontSize: 13.5,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Keep in sync with ChanceflipPlayScreen
  static const List<int> _levelQuestions = [1, 2, 3, 4, 7];
  static const List<int> _levelTimes = [5, 8, 12, 15, 16];
  static const List<int> _levelPoints = [1, 2, 3, 4, 15];

  /// Rules at a glance: the question type + a level table.
  Widget _buildRulesCard(AppLocalizations localizations) {
    Widget chip(String text, Color color) => Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.5)),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 13,
          fontWeight: FontWeight.w700,
        ),
      ),
    );

    Widget cell(IconData icon, String value, {Color color = _muted}) => Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 5),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );

    return Container(
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _accent.withOpacity(0.45)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // What you answer
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _accent.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(15),
              ),
            ),
            child: Column(
              children: [
                Directionality(
                  textDirection: TextDirection.ltr,
                  child: Text(
                    '48,213,672  ÷  6,284',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  localizations.isRemainderZero,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: _muted, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    chip(localizations.trueBtn, _ready),
                    const SizedBox(width: 10),
                    chip(localizations.falseBtn, const Color(0xFFEF4444)),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 8),

          // Level rows: level · questions · time · points
          for (int i = 0; i < _levelQuestions.length; i++)
            Container(
              margin: const EdgeInsets.fromLTRB(12, 4, 12, 0),
              padding: const EdgeInsets.symmetric(vertical: 9),
              decoration: BoxDecoration(
                color: i.isEven ? _surfaceInner.withOpacity(0.55) : null,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                children: [
                  SizedBox(
                    width: 44,
                    child: Center(
                      child: Container(
                        width: 26,
                        height: 26,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _accent.withOpacity(0.18),
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '${i + 1}',
                          style: const TextStyle(
                            color: _accent,
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: cell(
                      Icons.help_outline_rounded,
                      '${_levelQuestions[i]}',
                    ),
                  ),
                  Expanded(
                    child: cell(Icons.timer_outlined, '${_levelTimes[i]}s'),
                  ),
                  Expanded(
                    child: cell(
                      Icons.star_rounded,
                      '+${_levelPoints[i]}',
                      color: const Color(0xFFF5B83D),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }

  Widget _buildDescriptionSection(
    AppLocalizations localizations,
    AppLanguage currentLanguage,
  ) {
    final isRtl = currentLanguage == AppLanguage.fa;
    final dir = isRtl ? TextDirection.rtl : TextDirection.ltr;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            localizations.chanceFlipDescriptionTitle,
            textDirection: dir,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            localizations.chanceFlipDescription,
            textDirection: dir,
            style: const TextStyle(
              color: Color(0xFFCBD5E1),
              fontSize: 14,
              height: 1.85,
            ),
          ),
          const SizedBox(height: 18),
          const Divider(color: _border, height: 1),
          const SizedBox(height: 18),
          Text(
            localizations.chanceFlipPoemIntro,
            textDirection: dir,
            style: const TextStyle(
              color: _muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          _buildPoem(),
        ],
      ),
    );
  }

  Widget _buildPoem() {
    const lineStyle = TextStyle(
      color: Color(0xFFE2C98A),
      fontSize: 15,
      height: 1.8,
      fontWeight: FontWeight.w500,
    );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: _surfaceInner.withOpacity(0.6),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Directionality(
        textDirection: TextDirection.rtl,
        child: Column(
          children: [
            // Mobile beyt layout: first hemistich right, second left,
            // each on its own line so nothing wraps mid-hemistich.
            for (int i = 0; i < _huciPoem.length; i++)
              Align(
                alignment:
                    i.isEven
                        ? AlignmentDirectional.centerStart
                        : AlignmentDirectional.centerEnd,
                child: Text(_huciPoem[i], style: lineStyle),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildTutorialSection(AppLocalizations localizations) {
    return Material(
      color: _surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: TapSound.withSound(
          () => _launchURL(
            'https://youtube.com/shorts/-_f0ljGKSno?feature=share',
            localizations,
          ),
        ),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _border),
          ),
          child: Row(
            children: [
              const Icon(
                Icons.play_circle_outline_rounded,
                color: Color(0xFFEF4444),
                size: 26,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      localizations.viewVideoIn,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'YouTube',
                      style: TextStyle(color: _muted, fontSize: 13),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.open_in_new_rounded, color: _muted, size: 18),
            ],
          ),
        ),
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
