// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../../../../core/models/story_model.dart';
// import '../../../../core/network/api_service.dart';
// import '../../../../core/providers/language_provider.dart';

// class StoryDetailScreen extends StatefulWidget {
//   final StoryModel story;
//   const StoryDetailScreen({super.key, required this.story});

//   @override
//   State<StoryDetailScreen> createState() => _StoryDetailScreenState();
// }

// class _StoryDetailScreenState extends State<StoryDetailScreen> {
//   bool _isLoading = true;
//   String? _errorMessage;
//   List<StorySentenceModel> _sentences = [];

//   bool get _isRtl => widget.story.language == StoryLanguage.fa;

//   @override
//   void initState() {
//     super.initState();
//     _loadSentences();
//   }

//   Future<void> _loadSentences() async {
//     final response = await ApiService.instance.getStorySentences(
//       storyId: widget.story.id,
//     );
//     if (!mounted) return;

//     if (response.success && response.data is List) {
//       setState(() {
//         _sentences =
//             (response.data as List)
//                 .map(
//                   (e) => StorySentenceModel.fromJson(e as Map<String, dynamic>),
//                 )
//                 .where((s) => s.status == 1)
//                 .toList();
//         _isLoading = false;
//       });
//     } else {
//       setState(() {
//         _errorMessage = response.message;
//         _isLoading = false;
//       });
//     }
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
//             child: Column(
//               children: [
//                 Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 12,
//                   ),
//                   child: Row(
//                     children: [
//                       IconButton(
//                         icon: const Icon(
//                           Icons.arrow_back_ios_new,
//                           color: Colors.white,
//                         ),
//                         onPressed: () => Navigator.pop(context),
//                       ),
//                       const SizedBox(width: 8),
//                       Expanded(
//                         child: Text(
//                           widget.story.name,
//                           textDirection:
//                               _isRtl ? TextDirection.rtl : TextDirection.ltr,
//                           style: const TextStyle(
//                             color: Colors.white,
//                             fontSize: 20,
//                             fontWeight: FontWeight.bold,
//                           ),
//                           maxLines: 1,
//                           overflow: TextOverflow.ellipsis,
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//                 Expanded(
//                   child:
//                       _isLoading
//                           ? const Center(
//                             child: CircularProgressIndicator(
//                               color: Color(0xFF00CED1),
//                             ),
//                           )
//                           : _errorMessage != null
//                           ? Center(
//                             child: Column(
//                               mainAxisSize: MainAxisSize.min,
//                               children: [
//                                 const Icon(
//                                   Icons.cloud_off_outlined,
//                                   color: Color(0xFF64748B),
//                                   size: 48,
//                                 ),
//                                 const SizedBox(height: 12),
//                                 Text(
//                                   localizations.failedToLoadSentences,
//                                   style: const TextStyle(
//                                     color: Color(0xFF64748B),
//                                     fontSize: 14,
//                                   ),
//                                 ),
//                                 const SizedBox(height: 16),
//                                 ElevatedButton(
//                                   onPressed: _loadSentences,
//                                   style: ElevatedButton.styleFrom(
//                                     backgroundColor: const Color(0xFF3B82F6),
//                                     shape: RoundedRectangleBorder(
//                                       borderRadius: BorderRadius.circular(10),
//                                     ),
//                                   ),
//                                   child: Text(
//                                     localizations.storiesRetry,
//                                     style: const TextStyle(color: Colors.white),
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           )
//                           : ListView.separated(
//                             padding: const EdgeInsets.all(20),
//                             itemCount: _sentences.length,
//                             separatorBuilder:
//                                 (_, __) => const SizedBox(height: 14),
//                             itemBuilder:
//                                 (context, index) =>
//                                     _buildSentenceRow(_sentences[index], index),
//                           ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildSentenceRow(StorySentenceModel sentence, int index) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
//       children: [
//         Container(
//           width: 34,
//           height: 34,
//           decoration: const BoxDecoration(
//             shape: BoxShape.circle,
//             gradient: LinearGradient(
//               colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
//             ),
//           ),
//           child: Center(
//             child: Text(
//               '${index + 1}',
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.bold,
//                 fontSize: 14,
//               ),
//             ),
//           ),
//         ),
//         const SizedBox(width: 12),
//         Expanded(
//           child: Container(
//             padding: const EdgeInsets.all(14),
//             decoration: BoxDecoration(
//               color: const Color(0xFF0f172a).withOpacity(0.8),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                 color: const Color(0xFF334155).withOpacity(0.5),
//               ),
//             ),
//             child: Text(
//               sentence.sentence,
//               textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
//               style: const TextStyle(
//                 color: Color(0xFFE2E8F0),
//                 fontSize: 15,
//                 height: 1.8,
//               ),
//             ),
//           ),
//         ),
//       ],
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
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';

class StoryDetailScreen extends StatefulWidget {
  final StoryModel story;
  const StoryDetailScreen({super.key, required this.story});

  @override
  State<StoryDetailScreen> createState() => _StoryDetailScreenState();
}

class _StoryDetailScreenState extends State<StoryDetailScreen> {
  bool _isLoading = true;
  String? _errorMessage;
  List<StorySentenceModel> _sentences = [];

  bool get _isRtl => widget.story.language == StoryLanguage.fa;

  List<Color> get _accent => switch (widget.story.language) {
    StoryLanguage.fa => const [Color(0xFF00CED1), Color(0xFF10B981)],
    StoryLanguage.en => const [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
    StoryLanguage.fr => const [Color(0xFFF59E0B), Color(0xFFEF4444)],
  };

  @override
  void initState() {
    super.initState();
    _loadSentences();
  }

  Future<void> _loadSentences() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final response = await ApiService.instance.getStorySentences(
      storyId: widget.story.id,
    );
    if (!mounted) return;

    if (response.success && response.data is List) {
      setState(() {
        _sentences =
            (response.data as List)
                .map(
                  (e) => StorySentenceModel.fromJson(e as Map<String, dynamic>),
                )
                .where((s) => s.status == 1)
                .toList();
        _isLoading = false;
      });
    } else {
      setState(() {
        _errorMessage = response.message;
        _isLoading = false;
      });
    }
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
            child: Column(
              children: [
                _buildHeader(context),
                Expanded(
                  child:
                      _isLoading
                          ? _buildSkeleton()
                          : _errorMessage != null
                          ? _buildError(localizations)
                          : _buildSentencesList(localizations),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: _accent),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.menu_book_rounded,
              color: Colors.white,
              size: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              widget.story.name,
              textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSentencesList(AppLocalizations localizations) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
      children: [
        for (int i = 0; i < _sentences.length; i++)
          _Entrance(
            index: i,
            child: _buildSentence(_sentences[i], i, i == _sentences.length - 1),
          ),
        const SizedBox(height: 8),
        _buildEndMarker(localizations),
      ],
    );
  }

  Widget _buildSentence(StorySentenceModel sentence, int index, bool isLast) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
        children: [
          Column(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  gradient: LinearGradient(colors: _accent),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: _accent[0].withOpacity(0.35),
                      blurRadius: 10,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Expanded(
                  child: Container(
                    width: 2,
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    color: const Color(0xFF334155).withOpacity(0.6),
                  ),
                ),
            ],
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0f172a).withOpacity(0.85),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF334155).withOpacity(0.5),
                ),
              ),
              child: Text(
                sentence.sentence,
                textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
                style: const TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontSize: 15,
                  height: 1.9,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEndMarker(AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 1,
              color: const Color(0xFF334155).withOpacity(0.5),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.stars_rounded, color: _accent[0], size: 14),
                const SizedBox(width: 6),
                Text(
                  localizations.endOfStory,
                  style: const TextStyle(
                    color: Color(0xFF64748B),
                    fontSize: 12,
                    letterSpacing: 1.2,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Container(
              height: 1,
              color: const Color(0xFF334155).withOpacity(0.5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildError(AppLocalizations localizations) {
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
            child: const Icon(
              Icons.cloud_off_outlined,
              color: Color(0xFF64748B),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Text(
            localizations.failedToLoadSentences,
            style: const TextStyle(color: Color(0xFF64748B), fontSize: 14),
          ),
          const SizedBox(height: 20),
          ElevatedButton(
            onPressed: _loadSentences,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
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
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: const [
        _SkeletonSentence(),
        _SkeletonSentence(),
        _SkeletonSentence(),
        _SkeletonSentence(),
      ],
    );
  }
}

class _SkeletonSentence extends StatelessWidget {
  const _SkeletonSentence();

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Color(0xFF141E33),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Container(
              margin: const EdgeInsets.only(bottom: 14),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFF0f172a).withOpacity(0.85),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: const Color(0xFF334155).withOpacity(0.4),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  _Line(),
                  SizedBox(height: 8),
                  _Line(widthFactor: 0.7),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Line extends StatelessWidget {
  final double widthFactor;
  const _Line({this.widthFactor = 1.0});

  @override
  Widget build(BuildContext context) {
    return FractionallySizedBox(
      widthFactor: widthFactor,
      child: Container(height: 12, color: const Color(0xFF1E293B)),
    );
  }
}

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
