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
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/utils/startup_gate.dart';
import '../../../../core/utils/version_checker.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _checkAndShowWelcome(prefs);
    await VersionChecker.checkAndShowDialog(context, waitForWelcome: true);
    _fetchInitialUnreadCount();

    await _fetchScore();
  }

  Future<void> _fetchInitialUnreadCount() async {
    if (!mounted) return;
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (!userProvider.isLoggedIn) return;
    final response = await ApiService.instance.getUnreadMessageCount();

    if (!mounted) return;
    if (response.success && response.data != null) {
      final count = response.data!['message_count'] ?? 0;
      await userProvider.updateNotificationCount(count);
    }
  }

  Future<void> _fetchScore() async {
    if (!mounted) return;

    final response = await ApiService.instance.getScore();
    if (!mounted) return;

    if (response.success && response.data != null) {
      int? newScore;

      // 💡 Robust extraction: handles raw int OR {"score": 1500} map
      if (response.data is int) {
        newScore = response.data as int;
      } else if (response.data is Map<String, dynamic>) {
        newScore = (response.data as Map<String, dynamic>)['score'] as int?;
      }

      if (newScore != null) {
        final userProvider = Provider.of<UserProvider>(context, listen: false);
        await userProvider.updateScore(newScore);
      }
    }
  }

  void _checkAndShowWelcome(SharedPreferences prefs) {
    final showWelcome = prefs.getBool('show_welcome_overlay') ?? true;
    if (showWelcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showWelcomeOverlay();
        // 💡 Signal AFTER the push attempt → welcome goes in FIRST,
        // so the version dialog lands ON TOP. Z-order is decided here!
        StartupGate.markWelcomeSettled();
      });
    } else {
      // 💡 Skip branch — never leave the gate hanging
      StartupGate.markWelcomeSettled();
    }
  }

  void _showWelcomeOverlay() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder:
          (context) =>
              WelcomeOverlay(onClose: () => Navigator.of(context).pop()),
    );
  }

  void _onBottomNavTapped(int index) => setState(() => _selectedIndex = index);

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 1:
        return BasicPrinciplesScreen(key: const ValueKey(1));
      case 2:
        return const FriendsScreen(key: ValueKey(2));
      case 3:
        return MyWidget(key: const ValueKey(3));
      // case 4:
      //   return GameGuideScreen(key: const ValueKey(4));
      case 4:
        return InfoScreen(key: const ValueKey(4));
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
              const TokenCard(),
              const SizedBox(height: 16),
              const PlayButton(),
              const SizedBox(height: 8),

              Consumer<UserProvider>(
                builder: (context, userProvider, child) {
                  final currentLanguage =
                      context.watch<LanguageProvider>().currentLanguage;
                  final localizations = AppLocalizations(currentLanguage);
                  final currentScore = userProvider.score;

                  return Text(
                    '${localizations.score}: $currentScore',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  );
                },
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
    DateTime? _lastBackPress;
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final loc = AppLocalizations(currentLanguage);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        final now = DateTime.now();
        if (_lastBackPress != null &&
            now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
          SystemNavigator.pop(); // 💡 2nd press → bye
        } else {
          _lastBackPress = now;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(loc.pressBackAgainToExit),
              duration: const Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      child: Scaffold(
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
                        TopBar(),
                        const SizedBox(height: 8),

                        Consumer<UserProvider>(
                          builder: (context, userProvider, child) {
                            return AccountTypeSelector(
                              selectedType: userProvider.memberType,
                              onSelected: (type) {
                                // Handled internally by AccountTypeSelector
                              },
                            );
                          },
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
