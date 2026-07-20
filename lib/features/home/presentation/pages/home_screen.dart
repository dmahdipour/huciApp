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
import 'package:provider/provider.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/localization/app_localizations.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _selectedIndex = 0;
  AppLanguage _currentLanguage = AppLanguage.fa;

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
    _applyLanguage(prefs);
    _checkAndShowWelcome(prefs);
    _fetchInitialUnreadCount();
  }

  void _applyLanguage(SharedPreferences prefs) {
    final code = prefs.getString('app_language') ?? 'fa';
    if (!mounted) return;
    setState(() => _currentLanguage = AppLanguageExtension.fromCode(code));
  }

  void _handleLanguageChanged(AppLanguage newLanguage) {
    setState(() {
      _currentLanguage = newLanguage;
    });
  }

  Future<void> _fetchInitialUnreadCount() async {
    final userProvider = Provider.of<UserProvider>(context, listen: false);

    if (!userProvider.isLoggedIn) return;
    final response = await ApiService.instance.getUnreadMessageCount();

    if (response.success && response.data != null) {
      final count = response.data!['message_count'] ?? 0;
      await userProvider.updateNotificationCount(count);
    }
  }

  void _checkAndShowWelcome(SharedPreferences prefs) {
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
      barrierColor: Colors.black.withValues(alpha: 0.7),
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
              const TokenCard(),
              const SizedBox(height: 16),
              const PlayButton(),
              const SizedBox(height: 8),

              // ✅ RESTORED SCORE DISPLAY
              Consumer<UserProvider>(
                builder: (context, userProvider, child) {
                  final localizations = AppLocalizations(_currentLanguage);
                  final currentScore = userProvider.score;

                  return Text(
                    '${localizations.score}: $currentScore',
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 13,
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
                      TopBar(
                        language: _currentLanguage,
                        onLanguageChanged: _handleLanguageChanged,
                      ),
                      const SizedBox(height: 8),

                      // ✅ FIXED: Wrapped in Consumer to use the real API memberType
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
