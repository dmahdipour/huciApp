// import 'package:flutter/material.dart';

// class PlayButton extends StatelessWidget {
//   const PlayButton({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: () {
//         debugPrint("Play Button tapped");
//       },
//       child: Container(
//         width: 300,
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         decoration: BoxDecoration(
//           border: Border.all(color: const Color(0xFFFFD54F), width: 2),
//           borderRadius: BorderRadius.circular(14),
//           color: const Color(0xFF1A2332),
//           boxShadow: [
//             BoxShadow(
//               color: const Color(0xFFFFD54F).withOpacity(0.1),
//               blurRadius: 15,
//               spreadRadius: 1,
//             ),
//           ],
//         ),
//         child: const Center(
//           child: Text(
//             "Play",
//             style: TextStyle(
//               color: Color(0xFFFFD54F),
//               fontSize: 22,
//               fontWeight: FontWeight.bold,
//               letterSpacing: 1,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class PlayButton extends StatefulWidget {
  const PlayButton({super.key});

  @override
  State<PlayButton> createState() => _PlayButtonState();
}

class _PlayButtonState extends State<PlayButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2400),
    )..repeat(reverse: true);
    _glowAnimation = Tween(
      begin: 0.08,
      end: 0.22,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(context.watch<LanguageProvider>().currentLanguage);
    return AnimatedBuilder(
      animation: _glowAnimation,
      builder: (context, child) {
        return GestureDetector(
          onTap: () => debugPrint('Play Button tapped'),
          child: Container(
            width: 260,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFF59E0B), Color(0xFFD97706)],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(245, 158, 11, _glowAnimation.value),
                  blurRadius: 24,
                  spreadRadius: 0,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.play_arrow_rounded,
                  color: Color(0xFF1C1105),
                  size: 24,
                ),
                const SizedBox(width: 6),
                Text(
                  localizations.play,
                  style: const TextStyle(
                    color: Color(0xFF1C1105),
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
