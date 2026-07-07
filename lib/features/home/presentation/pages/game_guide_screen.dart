import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/info_data.dart';

class GameGuideScreen extends StatelessWidget {
  final AppLanguage language;
  const GameGuideScreen({super.key, this.language = AppLanguage.en});

  Future<void> _launchURL(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = getInfoData(language);

    return Container(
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
                  const Text(
                    'Join the Heart of the Game!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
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
                    child: const Text(
                      'Game Guides',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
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
                      label: 'Game',
                      color: const Color(0xFFFFC107), // Amber
                      icon: Icons.sports_esports,
                      onTap: () => _showGameDetails(context, data.play),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildColorButton(
                      context,
                      label: 'Play',
                      color: const Color(0xFFFF5722), // Deep Orange
                      icon: Icons.play_arrow,
                      onTap: () => _showPlayDetails(context, data.play),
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
                      label: 'MiniGame',
                      color: const Color(0xFF2196F3), // Blue
                      icon: Icons.casino,
                      onTap:
                          () => _showMiniGameDetails(context, data.miniGames),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _buildColorButton(
                      context,
                      label: 'Media',
                      color: const Color(0xFF4CAF50), // Green
                      icon: Icons.movie,
                      onTap: () => _showMediaDetails(context, data.media),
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
                    const Text(
                      'This game is generally divided into three main sections:',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Overview Cards
                    _buildOverviewCard(
                      '🎮 Game & Play',
                      'Story Relay & Voting System',
                      data.play.fullContent,
                      const Color(0xFFFF5722),
                    ),
                    const SizedBox(height: 16),

                    _buildOverviewCard(
                      '🎲 Mini Games',
                      'Chance Flip - Test Your Luck',
                      data.miniGames.fullContent,
                      const Color(0xFFFFC107),
                    ),
                    const SizedBox(height: 16),

                    _buildOverviewCard(
                      '🎬 Media',
                      'Zodiac Emotion Voting',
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
                              const Text(
                                'Important Note',
                                style: TextStyle(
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
      onTap: onTap,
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
                  onPressed: () {
                    Navigator.pop(context);
                    _launchURL(section.videoUrl);
                  },
                  child: const Text(
                    'Watch Video',
                    style: TextStyle(color: Color(0xFF80DEEA)),
                  ),
                ),
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  'Close',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
            ],
          ),
    );
  }
}
