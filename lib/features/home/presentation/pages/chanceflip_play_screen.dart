// import 'dart:async';
// import 'dart:math';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../core/providers/language_provider.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../../../../core/network/api_service.dart';
// import '../../../../core/providers/user_provider.dart';

// class ChanceflipPlayScreen extends StatefulWidget {
//   const ChanceflipPlayScreen({super.key});

//   @override
//   State<ChanceflipPlayScreen> createState() => _ChanceflipPlayScreenState();
// }

// class _ChanceflipPlayScreenState extends State<ChanceflipPlayScreen> {
//   // Game Configuration
//   static const List<int> levelQuestions = [1, 2, 3, 4, 7];
//   static const List<int> levelTimes = [5, 8, 12, 15, 16];

//   int _currentLevel = 1;
//   int _currentQuestion = 0;
//   int _timeLeft = 5;
//   bool _isPlaying = true;
//   bool _isSubmitting = false;

//   int? _dividend;
//   int? _divisor;
//   bool? _isRemainderZero;

//   Timer? _timer;

//   @override
//   void initState() {
//     super.initState();
//     _startLevel();
//   }

//   @override
//   void dispose() {
//     _timer?.cancel();
//     super.dispose();
//   }

//   void _startLevel() {
//     _timeLeft = levelTimes[_currentLevel - 1];
//     _currentQuestion = 0;
//     _generateQuestion();
//     _startTimer();
//   }

//   void _generateQuestion() {
//     final random = Random();

//     // 4 digit number (1,000 to 9,999)
//     _divisor = random.nextInt(9000) + 1000;

//     // 50% chance of remainder being zero
//     final shouldBeDivisible = random.nextBool();

//     if (shouldBeDivisible) {
//       // Generate a quotient (2-4 digits to ensure 6-8 digit dividend)
//       final minQuotient = 100; // Ensures at least 6 digits when multiplied
//       final maxQuotient = 9999;
//       final quotient =
//           random.nextInt(maxQuotient - minQuotient + 1) + minQuotient;

//       // Calculate dividend to ensure perfect division
//       _dividend = _divisor! * quotient;

//       // Ensure it's 6-8 digits
//       while (_dividend! < 1000000) {
//         _dividend = _divisor! * (quotient * 2);
//       }

//       _isRemainderZero = true;

//       debugPrint(
//         '✅ DIVISIBLE: $_dividend ÷ $_divisor = ${_dividend! ~/ _divisor!} (remainder: 0)',
//       );
//     } else {
//       // Generate non-divisible number
//       _dividend = random.nextInt(99000000) + 1000000;

//       // Ensure it's NOT divisible
//       while (_dividend! % _divisor! == 0) {
//         _dividend = _dividend! + 1;
//       }

//       final remainder = _dividend! % _divisor!;
//       _isRemainderZero = false;

//       debugPrint(
//         '❌ NOT DIVISIBLE: $_dividend ÷ $_divisor = ${_dividend! ~/ _divisor!} (remainder: $remainder)',
//       );
//     }
//   }

//   void _startTimer() {
//     _timer?.cancel();
//     _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
//       if (!_isPlaying) {
//         timer.cancel();
//         return;
//       }
//       if (_timeLeft > 0) {
//         setState(() => _timeLeft--);
//       } else {
//         timer.cancel();
//         debugPrint(
//           '⏰ TIME OUT at Level $_currentLevel, Question $_currentQuestion',
//         );
//         _gameOver();
//       }
//     });
//   }

//   void _handleAnswer(bool userSaysTrue) {
//     if (!_isPlaying) return;

//     debugPrint(
//       '📝 User answered: ${userSaysTrue ? "TRUE" : "FALSE"} | Correct answer: ${_isRemainderZero! ? "TRUE" : "FALSE"}',
//     );

//     if (userSaysTrue == _isRemainderZero) {
//       // Correct Answer
//       debugPrint(
//         '✅ CORRECT! Question ${_currentQuestion + 1}/${levelQuestions[_currentLevel - 1]}',
//       );

//       setState(() {
//         _currentQuestion++;
//         if (_currentQuestion >= levelQuestions[_currentLevel - 1]) {
//           if (_currentLevel == 5) {
//             debugPrint('🎉 COMPLETED ALL 5 LEVELS!');
//             _gameOver(isWin: true);
//             return;
//           } else {
//             debugPrint(
//               '✅ COMPLETED Level $_currentLevel, moving to Level ${_currentLevel + 1}',
//             );
//             _currentLevel++;
//             _currentQuestion = 0;
//           }
//         }
//       });
//       _generateQuestion();
//       _startTimer(); // Reset timer for the new question/level
//     } else {
//       // Wrong Answer
//       debugPrint('❌ WRONG ANSWER at Level $_currentLevel');
//       _gameOver();
//     }
//   }

//   Future<void> _gameOver({bool isWin = false}) async {
//     if (!_isPlaying) return;
//     setState(() {
//       _isPlaying = false;
//       _isSubmitting = true;
//     });
//     _timer?.cancel();

//     // Calculate level to submit (one less than the failed level, or 5 if won)
//     final levelToSubmit = isWin ? 5 : _currentLevel - 1;

//     debugPrint(
//       '📤 SUBMITTING SCORE: Level $levelToSubmit (isWin: $isWin, currentLevel: $_currentLevel)',
//     );

//     try {
//       final response = await ApiService.instance.submitGameScore(
//         level: levelToSubmit,
//       );

//       debugPrint('📥 API Response: ${response.data}');
//       debugPrint(
//         '📥 Success: ${response.success}, StatusCode: ${response.statusCode}',
//       );

//       if (!mounted) return;
//       setState(() => _isSubmitting = false);

//       // Try different possible field names for score
//       int score = 0;
//       if (response.data != null) {
//         score =
//             response.data!['score'] ??
//             response.data!['points'] ??
//             response.data!['data']?['score'] ??
//             0;
//       }

//       debugPrint('💰 SCORE RECEIVED: $score');

//       _showResultDialog(score, isWin);
//     } catch (e, stackTrace) {
//       debugPrint('❌ Error submitting score: $e');
//       debugPrint(' Stack trace: $stackTrace');
//       if (mounted) {
//         setState(() => _isSubmitting = false);
//         _showResultDialog(0, isWin);
//       }
//     }
//   }

//   void _showResultDialog(int score, bool isWin) {
//     final currentLanguage = context.read<LanguageProvider>().currentLanguage;
//     final localizations = AppLocalizations(currentLanguage);

//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder:
//           (context) => AlertDialog(
//             backgroundColor: const Color(0xFF0f172a),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             title: Row(
//               children: [
//                 Icon(
//                   isWin ? Icons.emoji_events : Icons.gamepad,
//                   color: isWin ? Colors.amber : Colors.redAccent,
//                 ),
//                 const SizedBox(width: 12),
//                 Text(
//                   isWin ? localizations.gameWon : localizations.gameOver,
//                   style: const TextStyle(color: Colors.white),
//                 ),
//               ],
//             ),
//             content: Text(
//               score == 0
//                   ? localizations.noScoreEarned
//                   : localizations.scoreEarned(score),
//               style: const TextStyle(color: Colors.white70, fontSize: 16),
//               textAlign: TextAlign.center,
//             ),
//             actions: [
//               ElevatedButton(
//                 onPressed: () {
//                   Navigator.pop(context); // Close dialog
//                   Navigator.pop(context); // Go back to game lobby
//                 },
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: const Color(0xFF3B82F6),
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: Text(
//                   localizations.backToLobby,
//                   style: const TextStyle(color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
//     final localizations = AppLocalizations(currentLanguage);

//     return Scaffold(
//       backgroundColor: const Color(0xFF020617),
//       body: Stack(
//         children: [
//           Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),
//           SafeArea(
//             child: Padding(
//               padding: const EdgeInsets.all(20),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.stretch,
//                 children: [
//                   // Header
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       IconButton(
//                         icon: const Icon(Icons.close, color: Colors.white),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                       Text(
//                         '${localizations.level} $_currentLevel',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 20,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 12,
//                           vertical: 6,
//                         ),
//                         decoration: BoxDecoration(
//                           color:
//                               _timeLeft <= 3
//                                   ? Colors.red.withOpacity(0.2)
//                                   : Colors.blue.withOpacity(0.2),
//                           borderRadius: BorderRadius.circular(20),
//                           border: Border.all(
//                             color: _timeLeft <= 3 ? Colors.red : Colors.blue,
//                           ),
//                         ),
//                         child: Row(
//                           mainAxisSize: MainAxisSize.min,
//                           children: [
//                             const Icon(
//                               Icons.timer,
//                               size: 16,
//                               color: Colors.white,
//                             ),
//                             const SizedBox(width: 4),
//                             Text(
//                               '$_timeLeft s',
//                               style: TextStyle(
//                                 color:
//                                     _timeLeft <= 3 ? Colors.red : Colors.white,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 32),

//                   // Progress Indicator
//                   Row(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: List.generate(5, (index) {
//                       final levelNum = index + 1;
//                       final isCompleted = levelNum < _currentLevel;
//                       final isCurrent = levelNum == _currentLevel;
//                       return Container(
//                         margin: const EdgeInsets.symmetric(horizontal: 4),
//                         width: isCurrent ? 24 : 12,
//                         height: 12,
//                         decoration: BoxDecoration(
//                           color:
//                               isCompleted || isCurrent
//                                   ? const Color(0xFF3B82F6)
//                                   : Colors.white24,
//                           borderRadius: BorderRadius.circular(6),
//                         ),
//                       );
//                     }),
//                   ),
//                   const SizedBox(height: 48),

//                   // Question Card
//                   Container(
//                     padding: const EdgeInsets.all(24),
//                     decoration: BoxDecoration(
//                       color: const Color(0xFF0f172a),
//                       borderRadius: BorderRadius.circular(20),
//                       border: Border.all(color: const Color(0xFF334155)),
//                     ),
//                     child: Column(
//                       children: [
//                         Text(
//                           localizations.isRemainderZero,
//                           style: const TextStyle(
//                             color: Colors.white70,
//                             fontSize: 16,
//                           ),
//                         ),
//                         const SizedBox(height: 24),
//                         Text(
//                           '$_dividend',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 36,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 2,
//                           ),
//                         ),
//                         const Padding(
//                           padding: EdgeInsets.symmetric(vertical: 8),
//                           child: Text(
//                             '÷',
//                             style: TextStyle(
//                               color: Color(0xFF3B82F6),
//                               fontSize: 36,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                         Text(
//                           '$_divisor',
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 36,
//                             fontWeight: FontWeight.bold,
//                             letterSpacing: 2,
//                           ),
//                         ),
//                         const SizedBox(height: 24),
//                         Text(
//                           '${localizations.question} ${_currentQuestion + 1} / ${levelQuestions[_currentLevel - 1]}',
//                           style: const TextStyle(
//                             color: Colors.white54,
//                             fontSize: 14,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),

//                   const Spacer(),

//                   // Answer Buttons
//                   Row(
//                     children: [
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed:
//                               _isPlaying ? () => _handleAnswer(true) : null,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xFF10B981),
//                             padding: const EdgeInsets.symmetric(vertical: 16),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(16),
//                             ),
//                           ),
//                           child: Text(
//                             localizations.trueBtn,
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                       const SizedBox(width: 16),
//                       Expanded(
//                         child: ElevatedButton(
//                           onPressed:
//                               _isPlaying ? () => _handleAnswer(false) : null,
//                           style: ElevatedButton.styleFrom(
//                             backgroundColor: const Color(0xFFEF4444),
//                             padding: const EdgeInsets.symmetric(vertical: 16),
//                             shape: RoundedRectangleBorder(
//                               borderRadius: BorderRadius.circular(16),
//                             ),
//                           ),
//                           child: Text(
//                             localizations.falseBtn,
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 18,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                   const SizedBox(height: 24),
//                 ],
//               ),
//             ),
//           ),
//           // Submitting Overlay
//           if (_isSubmitting)
//             Container(
//               color: Colors.black54,
//               child: const Center(
//                 child: CircularProgressIndicator(color: Color(0xFF3B82F6)),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

// class _AmbientGlowPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;
//     final centerA = Offset(w * -0.10, h * 0.08);
//     final radiusA = w * 1.6;
//     final paintA =
//         Paint()
//           ..shader = RadialGradient(
//             colors: const [
//               Color(0xFF0F2847),
//               Color(0xFF0C1E36),
//               Color(0xFF0A1628),
//               Color(0xFF050C18),
//               Color(0xFF020617),
//             ],
//             stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
//           ).createShader(Rect.fromCircle(center: centerA, radius: radiusA));
//     canvas.drawRect(Offset.zero & size, paintA);
//     final centerB = Offset(w * 1.08, h * 0.92);
//     final radiusB = w * 1.65;
//     final paintB =
//         Paint()
//           ..blendMode = BlendMode.plus
//           ..shader = RadialGradient(
//             colors: const [
//               Color(0xFF1E1145),
//               Color(0xFF130D30),
//               Color(0xFF0A071C),
//               Color(0xFF040310),
//               Color(0xFF020617),
//             ],
//             stops: const [0.0, 0.28, 0.55, 0.78, 1.0],
//           ).createShader(Rect.fromCircle(center: centerB, radius: radiusB));
//     canvas.drawRect(Offset.zero & size, paintB);
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import 'chanceflip_game_screen.dart'; // <-- Import the lobby screen

class ChanceflipPlayScreen extends StatefulWidget {
  const ChanceflipPlayScreen({super.key});

  @override
  State<ChanceflipPlayScreen> createState() => _ChanceflipPlayScreenState();
}

class _ChanceflipPlayScreenState extends State<ChanceflipPlayScreen> {
  // Game Configuration
  static const List<int> levelQuestions = [1, 2, 3, 4, 7];
  static const List<int> levelTimes = [5, 8, 12, 15, 16];

  int _currentLevel = 1;
  int _currentQuestion = 0;
  int _timeLeft = 5;
  bool _isPlaying = true;
  bool _isSubmitting = false;
  int _lastCompletedLevel = 0; // Track the last successfully completed level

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

    // 4 digit number (1,000 to 9,999)
    _divisor = random.nextInt(9000) + 1000;

    // 50% chance of remainder being zero
    final shouldBeDivisible = random.nextBool();

    if (shouldBeDivisible) {
      final minQuotient = 100;
      final maxQuotient = 9999;
      final quotient =
          random.nextInt(maxQuotient - minQuotient + 1) + minQuotient;

      // Calculate dividend to ensure perfect division
      _dividend = _divisor! * quotient;

      while (_dividend! < 1000000) {
        _dividend = _divisor! * (quotient * 2);
      }

      _isRemainderZero = true;

      debugPrint(
        'DIVISIBLE: $_dividend ÷ $_divisor = ${_dividend! ~/ _divisor!} (remainder: 0)',
      );
    } else {
      _dividend = random.nextInt(99000000) + 1000000;

      while (_dividend! % _divisor! == 0) {
        _dividend = _dividend! + 1;
      }

      final remainder = _dividend! % _divisor!;
      _isRemainderZero = false;

      debugPrint(
        'NOT DIVISIBLE: $_dividend ÷ $_divisor = ${_dividend! ~/ _divisor!} (remainder: $remainder)',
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
        debugPrint(
          '⏰ TIME OUT at Level $_currentLevel, Question $_currentQuestion',
        );
        _gameOver();
      }
    });
  }

  void _handleAnswer(bool userSaysTrue) {
    if (!_isPlaying) return;

    debugPrint(
      '📝 User answered: ${userSaysTrue ? "TRUE" : "FALSE"} | Correct answer: ${_isRemainderZero! ? "TRUE" : "FALSE"}',
    );

    if (userSaysTrue == _isRemainderZero) {
      // Correct Answer
      debugPrint(
        '✅ CORRECT! Question ${_currentQuestion + 1}/${levelQuestions[_currentLevel - 1]}',
      );

      setState(() {
        _currentQuestion++;
        if (_currentQuestion >= levelQuestions[_currentLevel - 1]) {
          _lastCompletedLevel = _currentLevel;
          debugPrint(
            '✅ Level $_currentLevel COMPLETED! Last completed: $_lastCompletedLevel',
          );

          if (_currentLevel == 5) {
            debugPrint(' COMPLETED ALL 5 LEVELS!');
            _gameOver(isWin: true);
            return;
          } else {
            debugPrint(
              '✅ COMPLETED Level $_currentLevel, moving to Level ${_currentLevel + 1}',
            );
            _currentLevel++;
            _currentQuestion = 0;
          }
        }
      });
      _generateQuestion();
      _startTimer();
    } else {
      // Wrong Answer
      debugPrint('❌ WRONG ANSWER at Level $_currentLevel');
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

    // Calculate level to submit
    // If won, submit level 5
    // If lost, submit the last completed level (which is _currentLevel - 1)
    final levelToSubmit = isWin ? 5 : _lastCompletedLevel;

    debugPrint(
      '📤 SUBMITTING SCORE: Level $levelToSubmit (isWin: $isWin, currentLevel: $_currentLevel, lastCompleted: $_lastCompletedLevel)',
    );

    try {
      final response = await ApiService.instance.submitGameScore(
        level: levelToSubmit,
      );

      debugPrint(' API Response: ${response.data}');
      debugPrint(
        '📥 Success: ${response.success}, StatusCode: ${response.statusCode}',
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      // Try different possible field names for score
      int score = 0;
      if (response.data != null) {
        // Check multiple possible locations for score
        score =
            response.data!['score'] ??
            response.data!['points'] ??
            response.data!['data']?['score'] ??
            response.data!['data']?['points'] ??
            levelToSubmit; // Fallback: use level as score
      }

      debugPrint('💰 SCORE RECEIVED: $score');

      // Update user's score in provider
      if (score > 0 && mounted) {
        final userProvider = context.read<UserProvider>();
        await userProvider.updateScore(score);
        debugPrint('✅ User score updated to: $score');
      }

      _showResultDialog(score, isWin);
    } catch (e, stackTrace) {
      debugPrint('❌ Error submitting score: $e');
      debugPrint(' Stack trace: $stackTrace');
      if (mounted) {
        setState(() => _isSubmitting = false);
        _showResultDialog(0, isWin);
      }
    }
  }

  void _showResultDialog(int score, bool isWin) {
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
                  isWin ? Icons.emoji_events : Icons.gamepad_outlined,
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
              score == 0
                  ? localizations.noScoreEarned
                  : localizations.scoreEarned(score),
              style: const TextStyle(color: Colors.white70, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            actions: [
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  // ✅ Navigate back to ChanceFlip lobby (not home screen)
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ChanceflipGameScreen(),
                    ),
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
                  // Header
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

                  // Progress Indicator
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

                  // Question Card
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

                  // Answer Buttons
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
          // Submitting Overlay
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
