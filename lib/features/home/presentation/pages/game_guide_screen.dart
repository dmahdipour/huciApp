import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/info_data.dart';
import '../../../../core/utils/tap_sound.dart';

class GameGuideScreen extends StatelessWidget {
  const GameGuideScreen({super.key});

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    // TODO: Re-enable app settings language selection when translations are ready.
    // final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    const currentLanguage = AppLanguage.fa;
    final localizations = AppLocalizations(currentLanguage);
    final data = getInfoData(currentLanguage);

    return Directionality(
      textDirection: TextDirection.rtl,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1A1A2E), Color(0xFF16213E), Color(0xFF0F3460)],
            stops: [0.0, 0.5, 1.0],
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Column(
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Text(
                      localizations.joinHeartOfGame,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 8,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        localizations.gameGuides,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Colorful Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildColorButton(
                        context,
                        label: localizations.game,
                        color: const Color(0xFFFFC107), // Amber
                        icon: Icons.sports_esports,
                        onTap: TapSound.withRequiredSound(
                          () => _showGameDetails(context, data.play),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildColorButton(
                        context,
                        label: localizations.play,
                        color: const Color(0xFFFF5722), // Deep Orange
                        icon: Icons.play_arrow_outlined,
                        onTap: TapSound.withRequiredSound(
                          () => _showPlayDetails(context, data.play),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildColorButton(
                        context,
                        label: localizations.miniGame,
                        color: const Color(0xFF2196F3), // Blue
                        icon: Icons.casino,
                        onTap: TapSound.withRequiredSound(
                          () => _showMiniGameDetails(context, data.miniGames),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildColorButton(
                        context,
                        label: localizations.mediaLabel,
                        color: const Color(0xFF4CAF50), // Green
                        icon: Icons.movie,
                        onTap: TapSound.withRequiredSound(
                          () => _showMediaDetails(context, data.media),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Content Area
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.gameDividedIntoThree,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Overview Cards
                      _buildOverviewCard(
                        '🎮 ${localizations.gameAndPlay}',
                        localizations.storyRelayVoting,
                        data.play.fullContent,
                        const Color(0xFFFF5722),
                      ),
                      const SizedBox(height: 16),

                      _buildOverviewCard(
                        '🎲 ${localizations.miniGamesLabel}',
                        localizations.chanceFlipTestLuck,
                        data.miniGames.fullContent,
                        const Color(0xFFFFC107),
                      ),
                      const SizedBox(height: 16),

                      _buildOverviewCard(
                        '🎬 ${localizations.mediaLabel}',
                        localizations.zodiacEmotionVoting,
                        data.media.fullContent,
                        const Color(0xFF26C6DA),
                      ),
                      const SizedBox(height: 16),

                      // Messages Note
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              const Color(0xFF66BB6A).withOpacity(0.2),
                              const Color(0xFF66BB6A).withOpacity(0.1),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: const Color(0xFF66BB6A).withOpacity(0.3),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF66BB6A),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.campaign,
                                    color: Colors.white,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  localizations.importantNote,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Text(
                              data.messages.fullContent,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.9),
                                fontSize: 14,
                                height: 1.6,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 80),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildColorButton(
    BuildContext context, {
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: TapSound.withSound(onTap),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [color, color.withOpacity(0.8)]),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 28),
            const SizedBox(height: 6),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOverviewCard(
    String title,
    String subtitle,
    String content,
    Color accentColor,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: accentColor.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: accentColor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            content,
            style: TextStyle(
              color: Colors.white.withOpacity(0.85),
              fontSize: 13,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }

  void _showGameDetails(BuildContext context, InfoSection section) {
    _showDetailsDialog(context, section);
  }

  void _showPlayDetails(BuildContext context, InfoSection section) {
    _showDetailsDialog(context, section);
  }

  void _showMiniGameDetails(BuildContext context, InfoSection section) {
    _showDetailsDialog(context, section);
  }

  void _showMediaDetails(BuildContext context, InfoSection section) {
    _showDetailsDialog(context, section);
  }

  void _showDetailsDialog(BuildContext context, InfoSection section) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF1A1A2E),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Row(
              children: [
                Icon(section.icon, color: section.accentColor),
                const SizedBox(width: 12),
                Text(
                  section.title,
                  style: const TextStyle(color: Colors.white),
                ),
              ],
            ),
            content: SingleChildScrollView(
              child: Text(
                section.fullContent,
                style: TextStyle(color: Colors.white.withOpacity(0.9)),
              ),
            ),
            actions: [
              if (section.videoUrl.isNotEmpty)
                TextButton(
                  onPressed: TapSound.withSound(() {
                    Navigator.pop(context);
                    _launchURL(section.videoUrl);
                  }),
                  child: Text(
                    AppLocalizations.of(
                      context.read<LanguageProvider>().currentLanguage,
                    ).watchVideo,
                    style: const TextStyle(color: Color(0xFF80DEEA)),
                  ),
                ),
              TextButton(
                onPressed: TapSound.withSound(() => Navigator.pop(context)),
                child: Text(
                  AppLocalizations.of(
                    context.read<LanguageProvider>().currentLanguage,
                  ).close,
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
    );
  }
}
