// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'package:telegram_bot/features/home/presentation/pages/game_guide_screen.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../widgets/top_bar.dart';
// import '../widgets/account_type_selector.dart';
// import '../widgets/hu_logo.dart';
// import '../widgets/token_card.dart';
// import '../widgets/play_button.dart';
// import '../widgets/action_buttons.dart';
// import '../widgets/humans_cipher_banner.dart';
// import '../widgets/bottom_nav_bar.dart';
// import '../widgets/welcome_overlay.dart';
// import 'basic_principles_screen.dart';
// import 'incomes.dart';
// import 'friends_screen.dart';
// import 'info_screen.dart';

// class HomeScreen extends StatefulWidget {
//   const HomeScreen({super.key});

//   @override
//   State<HomeScreen> createState() => _HomeScreenState();
// }

// class _HomeScreenState extends State<HomeScreen> {
//   int _selectedIndex = 0;
//   String _selectedAccountType = 'Public';
//   AppLanguage _currentLanguage = AppLanguage.en;

//   @override
//   void initState() {
//     super.initState();
//     _loadLanguage();
//   }

//   Future<void> _loadLanguage() async {
//     final prefs = await SharedPreferences.getInstance();
//     final code = prefs.getString('app_language') ?? 'en';
//     setState(() => _currentLanguage = AppLanguageExtension.fromCode(code));
//     _checkAndShowWelcome();
//   }

//   Future<void> _checkAndShowWelcome() async {
//     final prefs = await SharedPreferences.getInstance();
//     final showWelcome = prefs.getBool('show_welcome_overlay') ?? true;
//     if (showWelcome) {
//       WidgetsBinding.instance.addPostFrameCallback(
//         (_) => _showWelcomeOverlay(),
//       );
//     }
//   }

//   void _showWelcomeOverlay() {
//     showDialog(
//       context: context,
//       barrierDismissible: false,
//       builder:
//           (context) => WelcomeOverlay(
//             language: _currentLanguage,
//             onLanguageChanged:
//                 (lang) => setState(() => _currentLanguage = lang),
//             onClose: () => Navigator.of(context).pop(),
//           ),
//     );
//   }

//   void _onBottomNavTapped(int index) => setState(() => _selectedIndex = index);
//   void _onAccountTypeSelected(String type) =>
//       setState(() => _selectedAccountType = type);

//   Widget _buildCurrentPage() {
//     switch (_selectedIndex) {
//       case 1:
//         return BasicPrinciplesScreen(
//           key: const ValueKey(1),
//           language: _currentLanguage,
//         );
//       case 2:
//         return const FriendsScreen(key: ValueKey(2));
//       case 3:
//         return MyWidget(key: const ValueKey(3), language: _currentLanguage);
//       case 4:
//         return GameGuideScreen(
//           key: const ValueKey(4),
//           language: _currentLanguage,
//         );
//       case 5:
//         return InfoScreen(key: const ValueKey(5), language: _currentLanguage);
//       default:
//         return SingleChildScrollView(
//           key: const ValueKey(0),
//           padding: const EdgeInsets.only(
//             top: 4,
//             left: 16,
//             right: 16,
//             bottom: 8,
//           ),
//           child: Column(
//             children: [
//               const HULogo(height: 120, width: 120),
//               const SizedBox(height: 4),
//               Container(
//                 width: 100,
//                 height: 2,
//                 decoration: BoxDecoration(
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF00B4C8), Color(0xFF0090A8)],
//                   ),
//                   borderRadius: BorderRadius.circular(2),
//                   boxShadow: [
//                     BoxShadow(
//                       color: const Color(0xFF00CED1).withOpacity(0.35),
//                       blurRadius: 8,
//                       spreadRadius: 1,
//                     ),
//                   ],
//                 ),
//               ),
//               const SizedBox(height: 10),
//               const TokenCard(),
//               const SizedBox(height: 12),
//               const PlayButton(),
//               const SizedBox(height: 5),
//               const Text(
//                 'Score: 0',
//                 style: TextStyle(
//                   color: Color(0xFFB0B8C8),
//                   fontSize: 13,
//                   fontWeight: FontWeight.w500,
//                   letterSpacing: 0.8,
//                 ),
//               ),
//               const SizedBox(height: 12),
//               const ActionButtons(),
//               const SizedBox(height: 10),
//               const HumansCipherBanner(),
//             ],
//           ),
//         );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       extendBody: true,
//       extendBodyBehindAppBar: true,
//       backgroundColor: const Color(0xFF080B12),
//       body: Stack(
//         children: [
//           // ── Single full-screen gradient canvas ──
//           // Two large blobs rendered via a custom painter so they
//           // naturally feather and blend into each other and the
//           // near-black base with zero hard edges.
//           Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),

//           Column(
//             children: [
//               if (_selectedIndex == 0) ...[
//                 SafeArea(
//                   bottom: false,
//                   child: Column(
//                     children: [
//                       const TopBar(),
//                       const SizedBox(height: 4),
//                       AccountTypeSelector(
//                         selectedType: _selectedAccountType,
//                         onSelected: _onAccountTypeSelected,
//                       ),
//                     ],
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//               ],
//               Expanded(
//                 child: AnimatedSwitcher(
//                   duration: const Duration(milliseconds: 320),
//                   switchInCurve: Curves.easeOutCubic,
//                   switchOutCurve: Curves.easeInCubic,
//                   transitionBuilder: (child, animation) {
//                     return FadeTransition(
//                       opacity: animation,
//                       child: SlideTransition(
//                         position: Tween<Offset>(
//                           begin: const Offset(0.0, 0.03),
//                           end: Offset.zero,
//                         ).animate(
//                           CurvedAnimation(
//                             parent: animation,
//                             curve: Curves.easeOutQuint,
//                           ),
//                         ),
//                         child: child,
//                       ),
//                     );
//                   },
//                   child: _buildCurrentPage(),
//                 ),
//               ),
//               SafeArea(
//                 top: false,
//                 child: BottomNavBar(
//                   selectedIndex: _selectedIndex,
//                   onTapped: _onBottomNavTapped,
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }
// }

// // ─────────────────────────────────────────────────────────────────────────────
// // Ambient glow painter
// //
// // Draws two enormous radial gradients that each span ~120 % of the screen,
// // so their soft edges overlap in the centre and dissolve into each other
// // rather than having any visible boundary.
// //
// //   • Blob A  — cool blue-teal, anchored top-left
// //   • Blob B  — deep desaturated indigo, anchored bottom-right
// //
// // Both use a very long stop list (0 → 1 in small increments) so the
// // falloff is genuinely smooth — Flutter's RadialGradient lerps linearly
// // between stops, so more stops = more "butter".
// // ─────────────────────────────────────────────────────────────────────────────
// class _AmbientGlowPainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final w = size.width;
//     final h = size.height;

//     // ── Blob A: blue-teal, top-left ──
//     // Centre sits slightly outside the screen corner so the hot spot is
//     // never visible — only the soft outer halo bleeds in.
//     final centerA = Offset(w * -0.05, h * 0.05);
//     final radiusA = w * 1.55; // very large — reaches bottom-right area

//     final paintA =
//         Paint()
//           ..shader = RadialGradient(
//             colors: const [
//               Color(0xFF1B5070), // peak colour (desaturated teal)
//               Color(0xFF122840),
//               Color(0xFF0C1A28),
//               Color(0xFF090D18),
//               Color(0xFF080B12), // matches scaffold background — invisible fade
//             ],
//             stops: const [0.0, 0.25, 0.55, 0.80, 1.0],
//           ).createShader(Rect.fromCircle(center: centerA, radius: radiusA));

//     canvas.drawRect(Offset.zero & size, paintA);

//     // ── Blob B: indigo-purple, bottom-right ──
//     // Blends over blob A in the lower half, creating a natural merge zone
//     // around the centre of the screen.
//     final centerB = Offset(w * 1.05, h * 0.95);
//     final radiusB = w * 1.60;

//     final paintB =
//         Paint()
//           ..blendMode =
//               BlendMode
//                   .plus // additive — no hard overlay edge
//           ..shader = RadialGradient(
//             colors: const [
//               Color(0xFF1E1245), // deep indigo peak
//               Color(0xFF150D35),
//               Color(0xFF0E0920),
//               Color(0xFF08060F),
//               Color(0xFF000000), // fades to black — dissolves into blob A
//             ],
//             stops: const [0.0, 0.30, 0.58, 0.80, 1.0],
//           ).createShader(Rect.fromCircle(center: centerB, radius: radiusB));

//     canvas.drawRect(Offset.zero & size, paintB);
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telegram_bot/features/home/presentation/pages/game_guide_screen.dart';
import '../../../../core/localization/app_localizations.dart';
import '../widgets/top_bar.dart';
import '../widgets/account_type_selector.dart';
import '../widgets/hu_logo.dart';
import '../widgets/token_card.dart';
import '../widgets/play_button.dart';
import '../widgets/action_buttons.dart';
import '../widgets/humans_cipher_banner.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/welcome_overlay.dart';
import 'basic_principles_screen.dart';
import 'incomes.dart';
import 'friends_screen.dart';
import 'info_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _selectedAccountType = 'Public';
  AppLanguage _currentLanguage = AppLanguage.en;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString('app_language') ?? 'en';
    setState(() => _currentLanguage = AppLanguageExtension.fromCode(code));
    _checkAndShowWelcome();
  }

  Future<void> _checkAndShowWelcome() async {
    final prefs = await SharedPreferences.getInstance();
    final showWelcome = prefs.getBool('show_welcome_overlay') ?? true;
    if (showWelcome) {
      WidgetsBinding.instance.addPostFrameCallback(
        (_) => _showWelcomeOverlay(),
      );
    }
  }

  void _showWelcomeOverlay() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder:
          (context) => WelcomeOverlay(
            language: _currentLanguage,
            onLanguageChanged:
                (lang) => setState(() => _currentLanguage = lang),
            onClose: () => Navigator.of(context).pop(),
          ),
    );
  }

  void _onBottomNavTapped(int index) => setState(() => _selectedIndex = index);
  void _onAccountTypeSelected(String type) =>
      setState(() => _selectedAccountType = type);

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 1:
        return BasicPrinciplesScreen(
          key: const ValueKey(1),
          language: _currentLanguage,
        );
      case 2:
        return const FriendsScreen(key: ValueKey(2));
      case 3:
        return MyWidget(key: const ValueKey(3), language: _currentLanguage);
      case 4:
        return GameGuideScreen(
          key: const ValueKey(4),
          language: _currentLanguage,
        );
      case 5:
        return InfoScreen(key: const ValueKey(5), language: _currentLanguage);
      default:
        return SingleChildScrollView(
          key: const ValueKey(0),
          padding: const EdgeInsets.only(
            top: 8,
            left: 20,
            right: 20,
            bottom: 12,
          ),
          child: Column(
            children: [
              const HULogo(height: 100, width: 100),
              const SizedBox(height: 6),
              // Divider accent
              Container(
                width: 48,
                height: 2,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(1),
                  gradient: const LinearGradient(
                    colors: [Color(0xFF3b82f6), Color(0xFF8b5cf6)],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              const TokensCard(),
              const SizedBox(height: 16),
              const PlayButton(),
              const SizedBox(height: 8),
              const Text(
                'Score: 0',
                style: TextStyle(
                  color: Color(0xFF64748B),
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 16),
              const ActionButtons(),
              const SizedBox(height: 14),
              const HumansCipherBanner(),
            ],
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      extendBodyBehindAppBar: true,
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          // Ambient background
          Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),

          Column(
            children: [
              if (_selectedIndex == 0) ...[
                SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      const SizedBox(height: 4),
                      const TopBar(),
                      const SizedBox(height: 8),
                      AccountTypeSelector(
                        selectedType: _selectedAccountType,
                        onSelected: _onAccountTypeSelected,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 300),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.0, 0.02),
                          end: Offset.zero,
                        ).animate(
                          CurvedAnimation(
                            parent: animation,
                            curve: Curves.easeOutQuint,
                          ),
                        ),
                        child: child,
                      ),
                    );
                  },
                  child: _buildCurrentPage(),
                ),
              ),
              SafeArea(
                top: false,
                child: BottomNavBar(
                  selectedIndex: _selectedIndex,
                  onTapped: _onBottomNavTapped,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ──────────────────────────────────────────────────────────────
// Ambient glow — two large radial gradients blended additively.
// Cooler, subtler palette with less saturation for a pro feel.
// ──────────────────────────────────────────────────────────────
class _AmbientGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Blob A — desaturated steel-blue, top-left
    final centerA = Offset(w * -0.10, h * 0.08);
    final radiusA = w * 1.6;
    final paintA =
        Paint()
          ..shader = RadialGradient(
            colors: const [
              Color(0xFF0F2847), // muted blue peak (blue-950 zone)
              Color(0xFF0C1E36), // slate-900 + blue tint
              Color(0xFF0A1628), // between slate-950 and slate-900
              Color(0xFF050C18), // approaching slate-950
              Color(0xFF020617), // slate-950 (scaffold base)
            ],
            stops: const [0.0, 0.22, 0.50, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerA, radius: radiusA));

    canvas.drawRect(Offset.zero & size, paintA);

    // Blob B — cool indigo, bottom-right (additive blend)
    final centerB = Offset(w * 1.08, h * 0.92);
    final radiusB = w * 1.65;
    final paintB =
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = RadialGradient(
            colors: const [
              Color(0xFF1E1145), // indigo-950 zone
              Color(0xFF130D30), // deep indigo
              Color(0xFF0A071C), // fading
              Color(0xFF040310), // near-black indigo
              Color(0xFF020617), // slate-950
            ],
            stops: const [0.0, 0.28, 0.55, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerB, radius: radiusB));

    canvas.drawRect(Offset.zero & size, paintB);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
