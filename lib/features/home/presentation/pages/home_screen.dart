import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telegram_bot/core/providers/music_provider.dart';
import 'package:telegram_bot/core/utils/page_music.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/utils/startup_gate.dart';
import '../../../../core/utils/version_checker.dart';
import '../widgets/account_type_selector.dart';
import '../widgets/action_buttons.dart';
import '../widgets/bottom_nav_bar.dart';
import '../widgets/hu_logo.dart';
import '../widgets/humans_cipher_banner.dart';
import '../widgets/play_button.dart';
import '../widgets/token_card.dart';
import '../widgets/top_bar.dart';
import '../widgets/welcome_overlay.dart';
import 'basic_principles_screen.dart';
import 'friends_screen.dart';
import 'incomes.dart';
import 'info_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver, PageMusic {
  int _selectedIndex = 0;

  // Must live in State — a local in build() resets on every rebuild,
  // so "press back twice to exit" could fail.
  DateTime? _lastBackPress;

  @override
  AppMusic get pageMusic => AppMusic.main;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (mounted) {
      Provider.of<UserProvider>(context, listen: false).fetchScoreFromApi();
    }
    _init();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      Provider.of<UserProvider>(context, listen: false).fetchScoreFromApi();
    }
  }

  Future<void> _init() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    _checkAndShowWelcome(prefs);
    await VersionChecker.checkAndShowDialog(context, waitForWelcome: true);
    _fetchInitialUnreadCount();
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

  void _checkAndShowWelcome(SharedPreferences prefs) {
    final showWelcome = prefs.getBool('show_welcome_overlay') ?? true;
    if (showWelcome) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _showWelcomeOverlay();
        // Signal AFTER the push → welcome goes in first,
        // so the version dialog lands on top.
        StartupGate.markWelcomeSettled();
      });
    } else {
      StartupGate.markWelcomeSettled();
    }
  }

  Future<void> _showWelcomeOverlay() async {
    if (!mounted) return;
    preserveMusicPositionOnNextReturn();
    keepMusicPlayingWhileCovered();
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withValues(alpha: 0.7),
      builder:
          (context) =>
              WelcomeOverlay(onClose: () => Navigator.of(context).pop()),
    );
    if (mounted) {
      await context.read<MusicProvider>().playFor(pageMusic);
    }
  }

  void _onBottomNavTapped(int index) {
    if (index == _selectedIndex) return;
    HapticFeedback.selectionClick();
    setState(() => _selectedIndex = index);
  }

  void _handleBack(AppLocalizations loc) {
    // On another tab → back goes Home first
    if (_selectedIndex != 0) {
      setState(() => _selectedIndex = 0);
      return;
    }

    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
    } else {
      _lastBackPress = now;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(loc.pressBackAgainToExit),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
            backgroundColor: const Color(0xFF1E293B),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        );
    }
  }

  Widget _buildCurrentPage() {
    switch (_selectedIndex) {
      case 1:
        return const BasicPrinciplesScreen(key: ValueKey(1));
      case 2:
        return const FriendsScreen(key: ValueKey(2));
      case 3:
        return const MyWidget(key: ValueKey(3));
      case 4:
        return const InfoScreen(key: ValueKey(4));
      default:
        return const _HomeTab(key: ValueKey(0));
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final loc = AppLocalizations(currentLanguage);
    final isHome = _selectedIndex == 0;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;
        _handleBack(loc);
      },
      child: Scaffold(
        extendBody: true,
        extendBodyBehindAppBar: true,
        backgroundColor: const Color(0xFF020617),
        body: Stack(
          children: [
            Positioned.fill(
              child: RepaintBoundary(
                child: CustomPaint(painter: _AmbientGlowPainter()),
              ),
            ),
            Column(
              children: [
                // Home-only header — collapses smoothly instead of popping
                ClipRect(
                  child: AnimatedSize(
                    duration: const Duration(milliseconds: 280),
                    curve: Curves.easeOutCubic,
                    alignment: Alignment.topCenter,
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: isHome ? 1 : 0,
                      child:
                          isHome
                              ? SafeArea(
                                bottom: false,
                                child: Padding(
                                  padding: const EdgeInsets.only(
                                    top: 4,
                                    bottom: 8,
                                  ),
                                  child: Column(
                                    children: [
                                      TopBar(),
                                      const SizedBox(height: 10),
                                      Consumer<UserProvider>(
                                        builder:
                                            (context, userProvider, _) =>
                                                AccountTypeSelector(
                                                  selectedType:
                                                      userProvider.memberType,
                                                  onSelected: (_) {},
                                                ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                              : const SizedBox(width: double.infinity),
                    ),
                  ),
                ),
                Expanded(
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 280),
                    switchInCurve: Curves.easeOutCubic,
                    switchOutCurve: Curves.easeInCubic,
                    transitionBuilder:
                        (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SlideTransition(
                            position: Tween<Offset>(
                              begin: const Offset(0, 0.015),
                              end: Offset.zero,
                            ).animate(animation),
                            child: child,
                          ),
                        ),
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

// =====================================================================
// Home tab content
// =====================================================================
class _HomeTab extends StatelessWidget {
  const _HomeTab({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
      child: Column(
        children: [
          // Logo with a soft halo
          SizedBox(
            width: 140,
            height: 120,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        const Color(0xFF3B82F6).withValues(alpha: 0.16),
                        Colors.transparent,
                      ],
                    ),
                  ),
                ),
                const HULogo(height: 100, width: 100),
              ],
            ),
          ),
          const SizedBox(height: 14),
          const TokenCard(),
          const SizedBox(height: 18),
          const PlayButton(),
          const SizedBox(height: 12),
          const _ScoreChip(),
          const SizedBox(height: 22),
          const ActionButtons(),
          const SizedBox(height: 16),
          const HumansCipherBanner(),
        ],
      ),
    );
  }
}

// =====================================================================
// Score chip — counts up smoothly when the score changes
// =====================================================================
class _ScoreChip extends StatelessWidget {
  const _ScoreChip();

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    final int score = context.watch<UserProvider>().score;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF0F172A).withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star_rounded, color: Color(0xFFF5B83D), size: 18),
          const SizedBox(width: 6),
          Text(
            localizations.score,
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.6),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          // No `begin` → first build shows the value; later changes animate.
          TweenAnimationBuilder<int>(
            tween: IntTween(end: score),
            duration: const Duration(milliseconds: 700),
            curve: Curves.easeOutCubic,
            builder:
                (context, value, _) => Text(
                  '$value',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
          ),
        ],
      ),
    );
  }
}

// =====================================================================
// Ambient background — two soft radial gradients
// =====================================================================
class _AmbientGlowPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final centerA = Offset(w * -0.10, h * 0.08);
    final radiusA = w * 1.6;
    final paintA =
        Paint()
          ..shader = const RadialGradient(
            colors: [
              Color(0xFF0F2847),
              Color(0xFF0C1E36),
              Color(0xFF0A1628),
              Color(0xFF050C18),
              Color(0xFF020617),
            ],
            stops: [0.0, 0.22, 0.50, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerA, radius: radiusA));
    canvas.drawRect(Offset.zero & size, paintA);

    final centerB = Offset(w * 1.08, h * 0.92);
    final radiusB = w * 1.65;
    final paintB =
        Paint()
          ..blendMode = BlendMode.plus
          ..shader = const RadialGradient(
            colors: [
              Color(0xFF1E1145),
              Color(0xFF130D30),
              Color(0xFF0A071C),
              Color(0xFF040310),
              Color(0xFF020617),
            ],
            stops: [0.0, 0.28, 0.55, 0.78, 1.0],
          ).createShader(Rect.fromCircle(center: centerB, radius: radiusB));
    canvas.drawRect(Offset.zero & size, paintB);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
