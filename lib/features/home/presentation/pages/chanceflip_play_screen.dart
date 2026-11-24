import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:telegram_bot/core/providers/music_provider.dart';
import 'package:telegram_bot/core/utils/page_music.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import 'chanceflip_game_screen.dart';
import '../../../../core/utils/tap_sound.dart';

class ChanceflipPlayScreen extends StatefulWidget {
  const ChanceflipPlayScreen({super.key});

  @override
  State<ChanceflipPlayScreen> createState() => _ChanceflipPlayScreenState();
}

class _ChanceflipPlayScreenState extends State<ChanceflipPlayScreen>
    with PageMusic {
  // Palette — one accent, flat surfaces
  static const _accent = Color(0xFF3B82F6);
  static const _surface = Color(0xFF0F172A);
  static const _surfaceInner = Color(0xFF1E293B);
  static const _border = Color(0x1AFFFFFF);
  static const _muted = Color(0x99FFFFFF);
  static const _green = Color(0xFF10B981);
  static const _red = Color(0xFFEF4444);

  static const List<int> levelQuestions = [1, 2, 3, 4, 7];
  static const List<int> levelTimes = [5, 8, 12, 15, 16];

  // Dividend range (7–8 digits) — same for both answers
  static const int _minDividend = 1000000;
  static const int _maxDividend = 99999999;

  final Random _random = Random.secure();

  int _currentLevel = 1;
  int _currentQuestion = 0;
  int _timeLeft = 5;
  bool _isPlaying = true;
  bool _isSubmitting = false;
  int _lastCompletedLevel = 0;

  int? _dividend;
  int? _divisor;
  bool? _isRemainderZero;
  Timer? _timer;

  @override
  AppMusic get pageMusic => AppMusic.chanceFlip;

  @override
  void initState() {
    super.initState();
    _startLevel();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startLevel() {
    _timeLeft = levelTimes[_currentLevel - 1];
    _currentQuestion = 0;
    _generateQuestion();
    _startTimer();
  }

  /// Both answers come from the same construction: n = d·q (+ r).
  /// - Same size distribution → the dividend's magnitude gives nothing away.
  /// - r is a multiple of 10·gcd(d, 63) → last digit, parity, ÷5, ÷3, ÷9
  ///   and ÷7 shortcuts can't reveal a "false" question.
  /// - No loops → can't hang.
  void _generateQuestion() {
    final d = _random.nextInt(9000) + 1000; // 4-digit divisor
    final qMin = (_minDividend + d - 1) ~/ d;
    final qMax = (_maxDividend - d) ~/ d; // room for a remainder
    final q = qMin + _random.nextInt(qMax - qMin + 1);

    final divisible = _random.nextBool();
    var n = d * q;

    if (!divisible) {
      final step = 10 * d.gcd(63);
      final maxK = (d - 1) ~/ step; // ≥ 1 because d ≥ 1000
      n += step * (1 + _random.nextInt(maxK)); // 0 < r < d
    }

    _divisor = d;
    _dividend = n;
    _isRemainderZero = divisible;

    debugPrint(
      '${divisible ? '✅' : '❌'} $n ÷ $d = ${n ~/ d} (remainder: ${n % d})',
    );
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!_isPlaying) {
        timer.cancel();
        return;
      }
      if (_timeLeft > 0) {
        setState(() => _timeLeft--);
      } else {
        timer.cancel();
        debugPrint('⏰ TIME OUT at Level $_currentLevel');
        _gameOver();
      }
    });
  }

  void _handleAnswer(bool userSaysTrue) {
    if (!_isPlaying) return;
    HapticFeedback.selectionClick();

    if (userSaysTrue == _isRemainderZero) {
      final nextQuestion = _currentQuestion + 1;
      final levelComplete = nextQuestion >= levelQuestions[_currentLevel - 1];

      if (levelComplete) {
        _lastCompletedLevel = _currentLevel;

        if (_currentLevel == 5) {
          setState(() => _currentQuestion = nextQuestion);
          _gameOver(isWin: true);
          return;
        }

        setState(() {
          _currentLevel++;
          _currentQuestion = 0;
          _timeLeft = levelTimes[_currentLevel - 1];
          _generateQuestion();
        });
        _startTimer();
      } else {
        setState(() {
          _currentQuestion = nextQuestion;
          _generateQuestion();
        });
      }
    } else {
      debugPrint('  WRONG ANSWER at Level $_currentLevel');
      HapticFeedback.heavyImpact();
      _gameOver();
    }
  }

  Future<void> _gameOver({bool isWin = false}) async {
    if (!_isPlaying) return;
    setState(() {
      _isPlaying = false;
      _isSubmitting = true;
    });
    _timer?.cancel();

    // Submit exactly what was earned. Failing level 1 → 0 (no points).
    // The submit still happens so the server records the play/cooldown.
    final levelToSubmit = isWin ? 5 : _lastCompletedLevel;
    final displayPoints = levelToSubmit;

    debugPrint(
      '📤 SUBMITTING SCORE: Level $levelToSubmit (display: $displayPoints)',
    );

    try {
      final submitResponse = await ApiService.instance.submitGameScore(
        level: levelToSubmit,
      );
      debugPrint('📥 Submit Response: ${submitResponse.data}');

      if (!mounted) return;

      final scoreResponse = await ApiService.instance.getScore();
      debugPrint('📥 Score Response: ${scoreResponse.data}');

      int newTotalScore = 0;
      if (scoreResponse.success && scoreResponse.data != null) {
        newTotalScore =
            scoreResponse.data?['score'] ??
            scoreResponse.data?['data']?['score'] ??
            0;
      }
      debugPrint('💰 NEW TOTAL SCORE: $newTotalScore');

      if (mounted && newTotalScore > 0) {
        final userProvider = context.read<UserProvider>();
        await userProvider.updateScore(newTotalScore);
        debugPrint('✅ UserProvider updated with total score: $newTotalScore');
      }

      if (!mounted) return;
      setState(() => _isSubmitting = false);
      _showResultDialog(displayPoints, isWin);
    } catch (e, stackTrace) {
      debugPrint('  Error: $e');
      debugPrint('Stack: $stackTrace');
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showResultDialog(0, isWin);
      }
    }
  }

  void _showResultDialog(int pointsEarned, bool isWin) {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    final color = isWin ? const Color(0xFFF5B83D) : _red;

    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder:
          (dialogContext) => Dialog(
            backgroundColor: _surface,
            insetPadding: const EdgeInsets.symmetric(horizontal: 32),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: const BorderSide(color: _border),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    isWin
                        ? Icons.emoji_events_outlined
                        : Icons.sentiment_dissatisfied_outlined,
                    color: color,
                    size: 40,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isWin ? localizations.gameWon : localizations.gameOver,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 19,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'YekanBakh',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    pointsEarned == 0
                        ? localizations.noScoreEarned
                        : localizations.scoreEarned(pointsEarned),
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 15,
                      height: 1.6,
                      fontFamily: 'YekanBakh',
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: FilledButton(
                      onPressed: TapSound.withSound(() {
                        Navigator.pop(dialogContext);
                        // Fresh lobby instance so initState re-checks status.
                        Navigator.of(context).pushAndRemoveUntil(
                          MaterialPageRoute(
                            builder: (context) => const ChanceflipGameScreen(),
                          ),
                          (route) => route.isFirst,
                        );
                      }),
                      style: FilledButton.styleFrom(
                        backgroundColor: _accent,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        textStyle: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          fontFamily: 'YekanBakh',
                        ),
                      ),
                      child: Text(localizations.backToLobby),
                    ),
                  ),
                ],
              ),
            ),
          ),
    );
  }

  /// 12345678 → 12,345,678
  String _fmt(int? n) {
    if (n == null) return '';
    final s = n.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    final totalTime = levelTimes[_currentLevel - 1];
    final isLow = _timeLeft <= 3;
    final timeColor = isLow ? _red : _accent;

    // Leaving mid-game counts as ending the game, otherwise players could
    // quit whenever they're stuck and retry with no cooldown.
    return PopScope(
      canPop: !_isPlaying && !_isSubmitting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _isPlaying) _gameOver();
      },
      child: Scaffold(
        backgroundColor: const Color(0xFF020617),
        body: Stack(
          children: [
            Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // ---------- Top bar ----------
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          color: Colors.white,
                          onPressed: TapSound.withSound(
                            () =>
                                _isPlaying
                                    ? _gameOver()
                                    : Navigator.maybePop(context),
                          ),
                        ),
                        Expanded(
                          child: Text(
                            '${localizations.level} $_currentLevel',
                            textAlign: TextAlign.center,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 48,
                          child: Text(
                            '$_timeLeft',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: isLow ? _red : Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ---------- Time bar ----------
                    ClipRRect(
                      borderRadius: BorderRadius.circular(3),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(end: _timeLeft / totalTime),
                        duration: const Duration(milliseconds: 950),
                        curve: Curves.linear,
                        builder:
                            (context, value, _) => LinearProgressIndicator(
                              value: value,
                              minHeight: 5,
                              backgroundColor: _surfaceInner,
                              valueColor: AlwaysStoppedAnimation(timeColor),
                            ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ---------- Level steps ----------
                    Row(
                      children: List.generate(5, (index) {
                        final levelNum = index + 1;
                        final done = levelNum <= _lastCompletedLevel;
                        final current = levelNum == _currentLevel;
                        return Expanded(
                          child: Container(
                            margin: const EdgeInsets.symmetric(horizontal: 3),
                            height: 30,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color:
                                  done ? _accent.withOpacity(0.18) : _surface,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: current ? _accent : _border,
                              ),
                            ),
                            child:
                                done
                                    ? const Icon(
                                      Icons.check_rounded,
                                      size: 16,
                                      color: _accent,
                                    )
                                    : Text(
                                      '$levelNum',
                                      style: TextStyle(
                                        color: current ? Colors.white : _muted,
                                        fontSize: 13,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                          ),
                        );
                      }),
                    ),

                    const Spacer(),

                    // ---------- Question ----------
                    Container(
                      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
                      decoration: BoxDecoration(
                        color: _surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: _border),
                      ),
                      child: Column(
                        children: [
                          Text(
                            localizations.isRemainderZero,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: _muted, fontSize: 15),
                          ),
                          const SizedBox(height: 20),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: AnimatedSwitcher(
                              duration: const Duration(milliseconds: 200),
                              child: Column(
                                key: ValueKey('$_dividend/$_divisor'),
                                children: [
                                  _NumberText(_fmt(_dividend)),
                                  const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 6),
                                    child: Text(
                                      '÷',
                                      style: TextStyle(
                                        color: _accent,
                                        fontSize: 28,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                  _NumberText(_fmt(_divisor)),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            '${localizations.question} ${_currentQuestion + 1} / ${levelQuestions[_currentLevel - 1]}',
                            style: const TextStyle(color: _muted, fontSize: 13),
                          ),
                        ],
                      ),
                    ),

                    const Spacer(),

                    // ---------- Answers ----------
                    Row(
                      children: [
                        Expanded(
                          child: _AnswerButton(
                            label: localizations.trueBtn,
                            icon: Icons.check_rounded,
                            color: _green,
                            onTap: TapSound.withSound(
                              _isPlaying ? () => _handleAnswer(true) : null,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _AnswerButton(
                            label: localizations.falseBtn,
                            icon: Icons.close_rounded,
                            color: _red,
                            onTap: TapSound.withSound(
                              _isPlaying ? () => _handleAnswer(false) : null,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (_isSubmitting)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: SizedBox(
                    width: 28,
                    height: 28,
                    child: CircularProgressIndicator(
                      color: _accent,
                      strokeWidth: 2.5,
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _NumberText extends StatelessWidget {
  final String text;
  const _NumberText(this.text);

  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 34,
          fontWeight: FontWeight.w700,
          letterSpacing: 1,
          fontFeatures: [FontFeature.tabularFigures()],
        ),
      ),
    );
  }
}

class _AnswerButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _AnswerButton({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 56,
      child: FilledButton.icon(
        onPressed: TapSound.withSound(onTap),
        style: FilledButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          disabledBackgroundColor: color.withOpacity(0.3),
          disabledForegroundColor: Colors.white54,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        icon: Icon(icon, size: 20),
        label: Text(label),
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
