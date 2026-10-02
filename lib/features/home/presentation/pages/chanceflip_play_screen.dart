import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import 'chanceflip_game_screen.dart';

class ChanceflipPlayScreen extends StatefulWidget {
  const ChanceflipPlayScreen({super.key});

  @override
  State<ChanceflipPlayScreen> createState() => _ChanceflipPlayScreenState();
}

class _ChanceflipPlayScreenState extends State<ChanceflipPlayScreen> {
  static const List<int> levelQuestions = [1, 2, 3, 4, 7];
  static const List<int> levelTimes = [5, 8, 12, 15, 16];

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

  void _generateQuestion() {
    final random = Random();
    _divisor = random.nextInt(9000) + 1000;
    final shouldBeDivisible = random.nextBool();

    if (shouldBeDivisible) {
      final minQuotient = 100;
      final maxQuotient = 9999;
      final quotient =
          random.nextInt(maxQuotient - minQuotient + 1) + minQuotient;
      _dividend = _divisor! * quotient;
      while (_dividend! < 1000000) {
        _dividend = _divisor! * (quotient * 2);
      }
      _isRemainderZero = true;
      debugPrint(
        '✅ DIVISIBLE: $_dividend ÷ $_divisor = ${_dividend! ~/ _divisor!} (remainder: 0)',
      );
    } else {
      _dividend = random.nextInt(99000000) + 1000000;
      while (_dividend! % _divisor! == 0) {
        _dividend = _dividend! + 1;
      }
      _isRemainderZero = false;
      debugPrint(
        '  NOT DIVISIBLE: $_dividend ÷ $_divisor = ${_dividend! ~/ _divisor!} (remainder: ${_dividend! % _divisor!})',
      );
    }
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
        });
        _generateQuestion();
        _startTimer();
      } else {
        setState(() => _currentQuestion = nextQuestion);
        _generateQuestion();
      }
    } else {
      debugPrint('  WRONG ANSWER at Level $_currentLevel');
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

    final displayPoints = isWin ? 5 : _lastCompletedLevel;
    final levelToSubmit =
        isWin ? 5 : (_lastCompletedLevel == 0 ? 1 : _lastCompletedLevel);

    debugPrint(
      '📤 SUBMITTING SCORE: Level $levelToSubmit (display: $displayPoints)',
    );

    try {
      // 1. Submit the level to backend
      final submitResponse = await ApiService.instance.submitGameScore(
        level: levelToSubmit,
      );
      debugPrint('📥 Submit Response: ${submitResponse.data}');

      if (!mounted) return;

      // 2. Fetch the updated total score from backend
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

      // 3. Update UserProvider with the fresh total score instantly
      if (mounted && newTotalScore > 0) {
        final userProvider = context.read<UserProvider>();
        await userProvider.updateScore(newTotalScore);
        debugPrint('✅ UserProvider updated with total score: $newTotalScore');
      }

      setState(() => _isSubmitting = false);

      // Show the points earned in THIS session (which is levelToSubmit)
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
                Icon(
                  isWin ? Icons.emoji_events : Icons.gamepad,
                  color: isWin ? Colors.amber : Colors.redAccent,
                ),
                const SizedBox(width: 12),
                Text(
                  isWin ? localizations.gameWon : localizations.gameOver,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            content: Text(
              pointsEarned == 0
                  ? localizations.noScoreEarned
                  : localizations.scoreEarned(pointsEarned),
              style: const TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  // 1. Close the dialog
                  Navigator.pop(context);
                  // 2. Replace the Play Screen with a FRESH instance of the Lobby Screen.
                  // This guarantees initState runs and fetches the latest API status (grayscale + wait message).
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(
                      builder: (context) => const ChanceflipGameScreen(),
                    ),
                    (route) =>
                        route
                            .isFirst, // Keeps the Home screen, replaces everything above it
                  );
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF3B82F6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: Text(
                  localizations.backToLobby,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );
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
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.close, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Text(
                        '${localizations.level} $_currentLevel',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color:
                              _timeLeft <= 3
                                  ? Colors.red.withOpacity(0.2)
                                  : Colors.blue.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: _timeLeft <= 3 ? Colors.red : Colors.blue,
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.timer,
                              size: 16,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '$_timeLeft s',
                              style: TextStyle(
                                color:
                                    _timeLeft <= 3 ? Colors.red : Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(5, (index) {
                      final levelNum = index + 1;
                      final isCompleted = levelNum <= _lastCompletedLevel;
                      final isCurrent = levelNum == _currentLevel;
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: isCurrent ? 24 : 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color:
                              isCompleted || isCurrent
                                  ? const Color(0xFF3B82F6)
                                  : Colors.white24,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 48),
                  Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0f172a),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFF334155)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          localizations.isRemainderZero,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '$_dividend',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            '÷',
                            style: TextStyle(
                              color: Color(0xFF3B82F6),
                              fontSize: 36,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        Text(
                          '$_divisor',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 36,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 2,
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(
                          '${localizations.question} ${_currentQuestion + 1} / ${levelQuestions[_currentLevel - 1]}',
                          style: const TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _isPlaying ? () => _handleAnswer(true) : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF10B981),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            localizations.trueBtn,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton(
                          onPressed:
                              _isPlaying ? () => _handleAnswer(false) : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: Text(
                            localizations.falseBtn,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
          if (_isSubmitting)
            Container(
              color: Colors.black54,
              child: const Center(
                child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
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
