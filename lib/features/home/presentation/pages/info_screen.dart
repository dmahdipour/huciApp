import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/localization/info_data.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/utils/tap_sound.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    final data = getInfoData(currentLanguage);
    final sections = [data.play, data.miniGames, data.media, data.messages];

    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF07101E), Color(0xFF0A1628), Color(0xFF0F1D32)],
          stops: [0.0, 0.45, 1.0],
        ),
      ),
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 26, 20, 100),
          children: [
            Text(
              localizations.informationHub,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              localizations.exploreWorldOfHuci,
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            for (final section in sections) ...[
              _SectionCard(
                section: section,
                onTap: TapSound.withRequiredSound(
                  () => _showSectionSheet(context, section, localizations),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    );
  }
}

// =====================================================================
// Bottom sheet
// =====================================================================
void _showSectionSheet(
  BuildContext context,
  InfoSection section,
  AppLocalizations localizations,
) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.6),
    builder:
        (_) => _SectionSheet(section: section, localizations: localizations),
  );
}

class _SectionSheet extends StatelessWidget {
  final InfoSection section;
  final AppLocalizations localizations;

  const _SectionSheet({required this.section, required this.localizations});

  Future<void> _openVideo(BuildContext context) async {
    final uri = Uri.parse(section.videoUrl);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.openingYouTubeTutorial),
          behavior: SnackBarBehavior.floating,
          backgroundColor: const Color(0xFFEF4444),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final accent = section.accentColor;
    final hasVideo = section.videoUrl.trim().isNotEmpty;

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.62,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder:
          (context, scrollController) => Container(
            decoration: BoxDecoration(
              color: const Color(0xFF0F1A2C),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
              border: Border(
                top: BorderSide(color: accent.withOpacity(0.5), width: 1.5),
              ),
            ),
            child: Column(
              children: [
                // Drag handle
                Padding(
                  padding: const EdgeInsets.only(top: 10, bottom: 6),
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),

                // Scrollable content
                Expanded(
                  child: ListView(
                    controller: scrollController,
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    children: [
                      // Header
                      Row(
                        children: [
                          Container(
                            width: 56,
                            height: 56,
                            decoration: BoxDecoration(
                              color: accent.withOpacity(0.15),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Icon(section.icon, color: accent, size: 32),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  section.title,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  section.shortDesc,
                                  style: TextStyle(
                                    color: accent,
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Divider(color: Colors.white.withOpacity(0.08), height: 1),
                      const SizedBox(height: 20),

                      // Full content
                      Text(
                        section.fullContent,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.86),
                          fontSize: 15,
                          height: 1.85,
                        ),
                      ),
                    ],
                  ),
                ),

                // Video button (pinned at bottom, only if there's a video)
                // if (hasVideo)
                //   SafeArea(
                //     top: false,
                //     child: Padding(
                //       padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                //       child: SizedBox(
                //         width: double.infinity,
                //         height: 50,
                //         child: FilledButton.icon(
                //           onPressed: TapSound.withSound(
                //             () => _openVideo(context),
                //           ),
                //           style: FilledButton.styleFrom(
                //             backgroundColor: accent,
                //             foregroundColor: const Color(0xFF0A1628),
                //             shape: RoundedRectangleBorder(
                //               borderRadius: BorderRadius.circular(14),
                //             ),
                //             textStyle: const TextStyle(
                //               fontSize: 15,
                //               fontWeight: FontWeight.w700,
                //             ),
                //           ),
                //           icon: const Icon(
                //             Icons.play_circle_fill_rounded,
                //             size: 22,
                //           ),
                //           label: Text(localizations.viewVideoIn),
                //         ),
                //       ),
                //     ),
                //   ),
              ],
            ),
          ),
    );
  }
}

// =====================================================================
// Card
// =====================================================================
class _SectionCard extends StatelessWidget {
  final InfoSection section;
  final VoidCallback onTap;
  const _SectionCard({required this.section, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final accent = section.accentColor;
    final radius = BorderRadius.circular(20);

    return Material(
      color: const Color(0xFF111C2E),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: TapSound.withSound(onTap),
        splashColor: accent.withOpacity(0.12),
        highlightColor: accent.withOpacity(0.06),
        child: Container(
          constraints: const BoxConstraints(minHeight: 112),
          decoration: BoxDecoration(
            borderRadius: radius,
            border: Border.all(color: accent.withOpacity(0.25)),
          ),
          child: Stack(
            children: [
              // Large faded icon (end-bottom corner, flips in RTL)
              PositionedDirectional(
                end: -14,
                bottom: -18,
                child: Icon(
                  section.icon,
                  size: 112,
                  color: accent.withOpacity(0.08),
                ),
              ),

              // Accent line on the start edge (flips in RTL)
              PositionedDirectional(
                start: 0,
                top: 0,
                bottom: 0,
                child: Container(width: 5, color: accent),
              ),

              // Content
              Padding(
                padding: const EdgeInsetsDirectional.fromSTEB(24, 20, 16, 20),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Row(
                            children: [
                              Icon(section.icon, color: accent, size: 30),
                              const SizedBox(width: 12),
                              Flexible(
                                child: Text(
                                  section.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 19,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            section.shortDesc,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.72),
                              fontSize: 14,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Arrow in an accent-tinted circle (flips in RTL)
                    Container(
                      width: 34,
                      height: 34,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(Icons.chevron_right, color: accent, size: 22),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
