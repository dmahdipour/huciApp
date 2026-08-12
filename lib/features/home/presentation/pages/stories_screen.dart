// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../core/localization/app_language.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../../../../core/models/story_model.dart';
// import '../../../../core/network/api_service.dart';
// import '../../../../core/providers/language_provider.dart';
// import 'story_detail_screen.dart';

// class StoriesScreen extends StatefulWidget {
//   const StoriesScreen({super.key});

//   @override
//   State<StoriesScreen> createState() => _StoriesScreenState();
// }

// class _StoriesScreenState extends State<StoriesScreen> {
//   bool _isLoading = true;
//   String? _errorMessage;
//   List<StoryModel> _stories = [];

//   @override
//   void initState() {
//     super.initState();
//     _loadStories();
//   }

//   Future<void> _loadStories() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = null;
//     });

//     final response = await ApiService.instance.getStories();
//     if (!mounted) return;

//     if (response.success && response.data is List) {
//       final all =
//           (response.data as List)
//               .map((e) => StoryModel.fromJson(e as Map<String, dynamic>))
//               .where(
//                 (s) => s.status == 1,
//               ) // Only published stories (same as bot)
//               .toList();
//       setState(() {
//         _stories = all;
//         _isLoading = false;
//       });
//     } else {
//       setState(() {
//         _errorMessage = response.message;
//         _isLoading = false;
//       });
//     }
//   }

//   // ✅ Client's priority rules:
//   // fa users: fa → en → fr | en users: en → fr → fa | fr users: fr → en → fa
//   List<StoryModel> _sortedStories(AppLanguage language) {
//     final priority = switch (language) {
//       AppLanguage.fa => const [
//         StoryLanguage.fa,
//         StoryLanguage.en,
//         StoryLanguage.fr,
//       ],
//       AppLanguage.en => const [
//         StoryLanguage.en,
//         StoryLanguage.fr,
//         StoryLanguage.fa,
//       ],
//       AppLanguage.fr => const [
//         StoryLanguage.fr,
//         StoryLanguage.en,
//         StoryLanguage.fa,
//       ],
//     };

//     final result = <StoryModel>[];
//     for (final lang in priority) {
//       result.addAll(_stories.where((s) => s.language == lang));
//     }
//     return result;
//   }

//   @override
//   Widget build(BuildContext context) {
//     final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
//     final localizations = AppLocalizations(currentLanguage);
//     final stories = _sortedStories(currentLanguage);

//     return Scaffold(
//       backgroundColor: const Color(0xFF020617),
//       body: Stack(
//         children: [
//           Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),
//           SafeArea(
//             child: Column(
//               children: [
//                 _buildHeader(context, localizations),
//                 Expanded(
//                   child:
//                       _isLoading
//                           ? const Center(
//                             child: CircularProgressIndicator(
//                               color: Color(0xFF00CED1),
//                             ),
//                           )
//                           : _errorMessage != null
//                           ? _buildError(localizations)
//                           : stories.isEmpty
//                           ? Center(
//                             child: Text(
//                               localizations.noStoriesAvailable,
//                               style: const TextStyle(
//                                 color: Color(0xFF64748B),
//                                 fontSize: 14,
//                               ),
//                             ),
//                           )
//                           : ListView.separated(
//                             padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
//                             itemCount: stories.length,
//                             separatorBuilder:
//                                 (_, __) => const SizedBox(height: 12),
//                             itemBuilder:
//                                 (context, index) =>
//                                     _buildStoryCard(context, stories[index]),
//                           ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildHeader(BuildContext context, AppLocalizations localizations) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           IconButton(
//             icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
//             onPressed: () => Navigator.pop(context),
//           ),
//           const SizedBox(width: 8),
//           Text(
//             localizations.storiesTitle,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 20,
//               fontWeight: FontWeight.bold,
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildError(AppLocalizations localizations) {
//     return Center(
//       child: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const Icon(
//             Icons.cloud_off_outlined,
//             color: Color(0xFF64748B),
//             size: 48,
//           ),
//           const SizedBox(height: 12),
//           Text(
//             localizations.failedToLoadStories,
//             style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
//           ),
//           const SizedBox(height: 16),
//           ElevatedButton(
//             onPressed: _loadStories,
//             style: ElevatedButton.styleFrom(
//               backgroundColor: const Color(0xFF3B82F6),
//               shape: RoundedRectangleBorder(
//                 borderRadius: BorderRadius.circular(10),
//               ),
//             ),
//             child: Text(
//               localizations.storiesRetry,
//               style: const TextStyle(color: Colors.white),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildStoryCard(BuildContext context, StoryModel story) {
//     final isRtl = story.language == StoryLanguage.fa;
//     return InkWell(
//       onTap:
//           () => Navigator.push(
//             context,
//             MaterialPageRoute(
//               builder: (context) => StoryDetailScreen(story: story),
//             ),
//           ),
//       borderRadius: BorderRadius.circular(16),
//       child: Container(
//         padding: const EdgeInsets.all(16),
//         decoration: BoxDecoration(
//           color: const Color(0xFF0f172a).withOpacity(0.8),
//           borderRadius: BorderRadius.circular(16),
//           border: Border.all(color: const Color(0xFF334155).withOpacity(0.5)),
//         ),
//         child: Row(
//           children: [
//             Container(
//               width: 46,
//               height: 46,
//               decoration: BoxDecoration(
//                 borderRadius: BorderRadius.circular(12),
//                 gradient: const LinearGradient(
//                   colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
//                 ),
//               ),
//               child: const Icon(
//                 Icons.menu_book_rounded,
//                 color: Colors.white,
//                 size: 22,
//               ),
//             ),
//             const SizedBox(width: 14),
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     story.name,
//                     textDirection:
//                         isRtl ? TextDirection.rtl : TextDirection.ltr,
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 16,
//                       fontWeight: FontWeight.w600,
//                     ),
//                     maxLines: 1,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                   const SizedBox(height: 6),
//                   Text(
//                     story.firstSentence,
//                     textDirection:
//                         isRtl ? TextDirection.rtl : TextDirection.ltr,
//                     style: const TextStyle(
//                       color: Color(0xFF94A3B8),
//                       fontSize: 13,
//                       height: 1.6,
//                     ),
//                     maxLines: 2,
//                     overflow: TextOverflow.ellipsis,
//                   ),
//                 ],
//               ),
//             ),
//             const SizedBox(width: 8),
//             Icon(
//               isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
//               color: Colors.white38,
//             ),
//           ],
//         ),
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
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import 'story_detail_screen.dart';

class StoriesScreen extends StatefulWidget {
  const StoriesScreen({super.key});

  @override
  State<StoriesScreen> createState() => _StoriesScreenState();
}

class _StoriesScreenState extends State<StoriesScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<StoryModel> _stories = [];

  @override
  void initState() {
    super.initState();
    _loadStories();
  }

  Future<void> _loadStories() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await ApiService.instance.getStories();
    if (!mounted) return;

    if (response.success && response.data is List) {
      final all =
          (response.data as List)
              .map((e) => StoryModel.fromJson(e as Map<String, dynamic>))
              .where((s) => s.status == 1)
              .toList();
      setState(() {
        _stories = all;
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
  }

  List<StoryModel> _sortedStories(AppLanguage language) {
    final priority = switch (language) {
      AppLanguage.fa => const [
        StoryLanguage.fa,
        StoryLanguage.en,
        StoryLanguage.fr,
      ],
      AppLanguage.en => const [
        StoryLanguage.en,
        StoryLanguage.fr,
        StoryLanguage.fa,
      ],
      AppLanguage.fr => const [
        StoryLanguage.fr,
        StoryLanguage.en,
        StoryLanguage.fa,
      ],
    };
    final result = <StoryModel>[];
    for (final lang in priority) {
      result.addAll(_stories.where((s) => s.language == lang));
    }
    return result;
  }

  List<Color> _accentFor(StoryLanguage lang) => switch (lang) {
    StoryLanguage.fa => const [Color(0xFF00CED1), Color(0xFF10B981)],
    StoryLanguage.en => const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    StoryLanguage.fr => const [Color(0xFFF59E0B), Color(0xFFEF4444)],
  };

  void _openStory(StoryModel story) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StoryDetailScreen(story: story)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    final stories = _sortedStories(currentLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          Positioned.fill(child: CustomPaint(painter: _AmbientGlowPainter())),
          SafeArea(
            child: Column(
              children: [
                _buildHeader(context, localizations, stories.length),
                Expanded(
                  child:
                      _isLoading
                          ? _buildSkeleton()
                          : _errorMessage != null
                          ? _buildState(
                            icon: Icons.cloud_off_outlined,
                            text: localizations.failedToLoadStories,
                            showRetry: true,
                            localizations: localizations,
                          )
                          : stories.isEmpty
                          ? _buildState(
                            icon: Icons.menu_book_outlined,
                            text: localizations.noStoriesAvailable,
                            showRetry: false,
                            localizations: localizations,
                          )
                          : RefreshIndicator(
                            color: const Color(0xFF00CED1),
                            backgroundColor: const Color(0xFF0f172a),
                            onRefresh: _loadStories,
                            child: ListView.builder(
                              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                              itemCount: stories.length,
                              itemBuilder: (context, index) {
                                final story = stories[index];
                                return _Entrance(
                                  index: index,
                                  child:
                                      index == 0
                                          ? _buildHeroCard(story, localizations)
                                          : _buildStoryCard(story),
                                );
                              },
                            ),
                          ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    AppLocalizations localizations,
    int count,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  localizations.storiesTitle,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.3,
                  ),
                ),
                const SizedBox(height: 2),
                if (!_isLoading && _errorMessage == null)
                  Text(
                    localizations.storiesCount(count),
                    style: const TextStyle(
                      color: Color(0xFF64748B),
                      fontSize: 12,
                    ),
                  ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
              ),
              borderRadius: BorderRadius.circular(14),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF3B82F6).withOpacity(0.35),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: const Icon(
              Icons.auto_stories_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  // ── HERO CARD (first story) ─────────────────────────────────
  Widget _buildHeroCard(StoryModel story, AppLocalizations localizations) {
    final accent = _accentFor(story.language);
    final isRtl = story.language == StoryLanguage.fa;
    return GestureDetector(
      onTap: () => _openStory(story),
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent[0].withOpacity(0.22),
              const Color(0xFF0f172a).withOpacity(0.92),
              const Color(0xFF0f172a),
            ],
          ),
          border: Border.all(color: accent[0].withOpacity(0.35)),
          boxShadow: [
            BoxShadow(
              color: accent[0].withOpacity(0.15),
              blurRadius: 24,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(colors: accent),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      story.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(
                story.firstSentence,
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 14,
                  height: 1.8,
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 9,
                ),
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: accent),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      localizations.readStory,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Icon(
                      isRtl
                          ? Icons.arrow_back_rounded
                          : Icons.arrow_forward_rounded,
                      size: 14,
                      color: Colors.white,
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

  // ── REGULAR CARD ────────────────────────────────────────────
  Widget _buildStoryCard(StoryModel story) {
    final accent = _accentFor(story.language);
    final isRtl = story.language == StoryLanguage.fa;
    return GestureDetector(
      onTap: () => _openStory(story),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0f172a).withOpacity(0.85),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFF334155).withOpacity(0.5)),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: accent,
                    ),
                  ),
                ),
                Expanded(
                  child: Directionality(
                    textDirection:
                        isRtl ? TextDirection.rtl : TextDirection.ltr,
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: accent[0].withOpacity(0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: accent[0].withOpacity(0.3),
                              ),
                            ),
                            child: Icon(
                              Icons.format_quote_rounded,
                              color: accent[0],
                              size: 20,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  story.name,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  story.firstSentence,
                                  style: const TextStyle(
                                    color: Color(0xFF94A3B8),
                                    fontSize: 12.5,
                                    height: 1.6,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Icon(
                            isRtl
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            color: Colors.white24,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── STATES ──────────────────────────────────────────────────
  Widget _buildState({
    required IconData icon,
    required String text,
    required bool showRetry,
    required AppLocalizations localizations,
  }) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0f172a),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Icon(icon, color: const Color(0xFF64748B), size: 40),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
          if (showRetry) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _loadStories,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                localizations.storiesRetry,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── SKELETON LOADING ────────────────────────────────────────
  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
      itemCount: 6,
      itemBuilder: (context, index) {
        if (index == 0) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF0f172a).withOpacity(0.85),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: const Color(0xFF334155).withOpacity(0.4),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    _ShimmerBox(width: 44, height: 44, radius: 14),
                    SizedBox(width: 12),
                    Expanded(child: _ShimmerBox(height: 18)),
                  ],
                ),
                const SizedBox(height: 18),
                const _ShimmerBox(height: 12),
                const SizedBox(height: 8),
                const _ShimmerBox(height: 12),
                const SizedBox(height: 16),
                const SizedBox(
                  width: 120,
                  height: 30,
                  child: _ShimmerBox(radius: 22),
                ),
              ],
            ),
          );
        }
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: const Color(0xFF0f172a).withOpacity(0.85),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFF334155).withOpacity(0.4)),
          ),
          child: Row(
            children: const [
              _ShimmerBox(width: 40, height: 40, radius: 12),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _ShimmerBox(height: 14),
                    SizedBox(height: 8),
                    _ShimmerBox(height: 10),
                    SizedBox(height: 6),
                    _ShimmerBox(height: 10),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ── ENTRANCE ANIMATION ────────────────────────────────────────
class _Entrance extends StatefulWidget {
  final Widget child;
  final int index;
  const _Entrance({required this.child, required this.index});

  @override
  State<_Entrance> createState() => _EntranceState();
}

class _EntranceState extends State<_Entrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 420),
  );
  late final Animation<double> _curve = CurvedAnimation(
    parent: _controller,
    curve: Curves.easeOutCubic,
  );

  @override
  void initState() {
    super.initState();
    Future.delayed(Duration(milliseconds: 70 * widget.index.clamp(0, 6)), () {
      if (mounted) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _curve,
      child: SlideTransition(
        position: Tween<Offset>(
          begin: const Offset(0, 0.08),
          end: Offset.zero,
        ).animate(_curve),
        child: widget.child,
      ),
    );
  }
}

// ── SHIMMER BOX ───────────────────────────────────────────────
class _ShimmerBox extends StatefulWidget {
  final double? width;
  final double? height;
  final double radius;
  const _ShimmerBox({this.width, this.height, this.radius = 8});

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1200),
  )..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        final t = _controller.value;
        return Container(
          width: widget.width,
          height: widget.height,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(widget.radius),
            gradient: LinearGradient(
              begin: Alignment(-1.0 + 2.0 * t, 0),
              end: Alignment(1.0 + 2.0 * t, 0),
              colors: const [
                Color(0xFF141E33),
                Color(0xFF2A3B5C),
                Color(0xFF141E33),
              ],
            ),
          ),
        );
      },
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
