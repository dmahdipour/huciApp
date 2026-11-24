import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import 'report_bottom_sheet.dart';
import '../../../../core/utils/tap_sound.dart';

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
  int _sentenceCount = 0;
  bool _writeAccess = false;
  bool _showedNoAccessToast = false;

  static final Set<int> _writtenStoryIds = {};

  // Sentence length limits (trimmed characters)
  static const int _minChars = 25;
  static const int _maxChars = 150;

  bool get _isRtl => widget.story.language == StoryLanguage.fa;

  String get _writeAccessKey => 'write_access_${widget.story.id}';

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

    if (response.success && response.data is Map) {
      final map = response.data as Map<String, dynamic>;
      final list = (map['data'] as List?) ?? [];
      final serverWriteAccess = (map['write_access'] as bool?) ?? false;

      setState(() {
        _sentences =
            list
                .map(
                  (e) => StorySentenceModel.fromJson(e as Map<String, dynamic>),
                )
                .where((s) => s.status == 1)
                .toList();
        _sentenceCount =
            (map['sentence_count'] as num?)?.toInt() ?? _sentences.length;

        _writeAccess = serverWriteAccess;
        _isLoading = false;
      });

      if (!serverWriteAccess && !_showedNoAccessToast) {
        _showedNoAccessToast = true;
        final localizations = AppLocalizations(
          Provider.of<LanguageProvider>(context, listen: false).currentLanguage,
        );

        // Did they write in this story during this app session?
        final alreadyWritten = _writtenStoryIds.contains(widget.story.id);

        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Row(
                children: [
                  const Icon(
                    Icons.lock_outline_rounded,
                    color: Color(0xFFF59E0B),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      alreadyWritten
                          ? localizations.alreadyWritten
                          : localizations.noWritePermission,
                      style: const TextStyle(
                        color: Color(0xFFE2E8F0),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
              backgroundColor: const Color(0xFF1e293b),
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 3),
              margin: const EdgeInsets.all(16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          );
      }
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

          if (!_isLoading && _errorMessage == null && _writeAccess)
            Positioned(
              left: 16,
              right: 16,
              // Sit above the system gesture bar
              bottom: 16 + MediaQuery.of(context).padding.bottom,
              child: SizedBox(
                height: 50,
                child: FilledButton.icon(
                  onPressed: TapSound.withSound(
                    () => _openWriteSheet(localizations),
                  ),
                  icon: const Icon(Icons.edit_outlined, size: 18),
                  label: Text(localizations.writeSentence),
                  style: FilledButton.styleFrom(
                    backgroundColor: _accent[0],
                    foregroundColor: const Color(0xFF020617),
                    textStyle: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      fontFamily: 'YekanBakh',
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 12),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: TapSound.withRequiredSound(() => Navigator.pop(context)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.story.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                if (!_isLoading && _sentenceCount > 0) ...[
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: _accent[0],
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        localizations.sentencesCount(_sentenceCount),
                        style: const TextStyle(
                          color: Color(0x99FFFFFF),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _openWriteSheet(AppLocalizations localizations) {
    final controller = TextEditingController();
    final focus = FocusNode();
    TextDirection dir = _isRtl ? TextDirection.rtl : TextDirection.ltr;
    bool isSubmitting = false;
    String? submitError;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (!focus.hasFocus) focus.requestFocus();
            });
            final length = controller.text.trim().length;
            final isLengthValid = length >= _minChars && length <= _maxChars;
            final accent = _accent[0];
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: Color(0xFF0f172a),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(24),
                    topRight: Radius.circular(24),
                  ),
                  border: Border(top: BorderSide(color: Color(0xFF334155))),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: const Color(0xFF334155),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      localizations.writeNewSentence,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Directionality(
                      textDirection: dir,
                      child: TextField(
                        controller: controller,
                        focusNode: focus,
                        maxLength: _maxChars,
                        // Under the minimum: shows "12 / 25" in amber.
                        // In range: shows "40 / 150" in the accent colour.
                        buildCounter: (
                          context, {
                          required currentLength,
                          required isFocused,
                          maxLength,
                        }) {
                          final underMin = length < _minChars;
                          return Directionality(
                            textDirection: TextDirection.ltr,
                            child: Text(
                              underMin
                                  ? '$length / $_minChars'
                                  : '$length / $_maxChars',
                              style: TextStyle(
                                color:
                                    underMin ? const Color(0xFFF59E0B) : accent,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        },
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          height: 1.8,
                        ),
                        onChanged: (v) {
                          final rtl = RegExp('[\u0590-\u05FF\u0600-\u06FF]');
                          final ltr = RegExp('[A-Za-z]');
                          final rtlM = rtl.firstMatch(v);
                          final ltrM = ltr.firstMatch(v);
                          TextDirection newDir;
                          if (rtlM == null && ltrM == null)
                            newDir = dir;
                          else if (rtlM == null)
                            newDir = TextDirection.ltr;
                          else if (ltrM == null)
                            newDir = TextDirection.rtl;
                          else
                            newDir =
                                rtlM.start <= ltrM.start
                                    ? TextDirection.rtl
                                    : TextDirection.ltr;
                          if (newDir != dir) dir = newDir;
                          if (submitError != null)
                            submitError = null; // clear error while typing
                          setSheetState(() {});
                        },
                        decoration: InputDecoration(
                          hintText: localizations.writeSentenceHint,
                          hintStyle: const TextStyle(color: Color(0xFF64748B)),
                          filled: true,
                          fillColor: const Color(0xFF1e293b),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide(color: accent),
                          ),
                          contentPadding: const EdgeInsets.all(14),
                        ),
                      ),
                    ),
                    if (submitError != null) ...[
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Icon(
                            Icons.error_outline_rounded,
                            color: Color(0xFFEF4444),
                            size: 16,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              submitError!,
                              style: const TextStyle(
                                color: Color(0xFFEF4444),
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: TapSound.withSound(
                          isLengthValid && !isSubmitting
                              ? () async {
                                setSheetState(() {
                                  isSubmitting = true;
                                  submitError = null;
                                });
                                final text = controller.text.trim();

                                final response = await ApiService.instance
                                    .addNewSentence(
                                      storyId: widget.story.id,
                                      sentence: text,
                                    );

                                if (!mounted) return;

                                if (response.success) {
                                  _writtenStoryIds.add(widget.story.id);

                                  final scoreData = response.data;
                                  final addedScoreStr =
                                      scoreData is Map
                                          ? scoreData['addedScore'] as String?
                                          : null;
                                  final addedScore =
                                      addedScoreStr != null
                                          ? int.tryParse(addedScoreStr)
                                          : null;

                                  if (addedScore != null) {
                                    final userProvider =
                                        Provider.of<UserProvider>(
                                          context,
                                          listen: false,
                                        );
                                    final currentScore = userProvider.score;
                                    await userProvider.updateScore(
                                      currentScore + addedScore,
                                    );
                                  }

                                  Navigator.pop(sheetCtx);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          const Icon(
                                            Icons.check_circle_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 8),
                                          Expanded(
                                            child: Text(
                                              addedScore != null
                                                  ? '${localizations.sentenceSubmitted} (+$addedScore ${localizations.points})'
                                                  : localizations
                                                      .sentenceSubmitted,
                                            ),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: const Color(0xFF10B981),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                  await _loadSentences();
                                } else {
                                  setSheetState(() {
                                    isSubmitting = false;
                                    submitError =
                                        response.message.isNotEmpty
                                            ? response.message
                                            : localizations.reportError;
                                  });
                                }
                              }
                              : null,
                        ),
                        style: ElevatedButton.styleFrom(
                          elevation: 0,
                          backgroundColor: accent,
                          foregroundColor: const Color(0xFF020617),
                          disabledBackgroundColor: const Color(0xFF1E293B),
                          disabledForegroundColor: const Color(0x66FFFFFF),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child:
                            isSubmitting
                                ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Color(0xFF020617),
                                  ),
                                )
                                : Text(
                                  localizations.submitSentence,
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildSentencesList(AppLocalizations localizations) {
    return ListView(
      // Leaves room for the floating write button
      padding: EdgeInsets.fromLTRB(
        16,
        8,
        16,
        _writeAccess ? 96 + MediaQuery.of(context).padding.bottom : 24,
      ),
      children: [
        for (int i = 0; i < _sentences.length; i++)
          _Entrance(
            index: i,
            child: _buildSentence(_sentences[i], localizations),
          ),
        const SizedBox(height: 8),
        _buildEndMarker(localizations),
      ],
    );
  }

  Widget _buildSentence(
    StorySentenceModel sentence,
    AppLocalizations localizations,
  ) {
    // 💡 DERIVED STATE: original text = written by the story's owner.
    final bool isOriginal = sentence.memberId == widget.story.member;

    final avatar = _WriterAvatar(
      avatarPath: sentence.avatar,
      name: sentence.memberName,
      accent: _accent,
    );

    final radius = BorderRadius.circular(14);
    final hasName =
        sentence.memberName.isNotEmpty && sentence.memberName != '-';

    final bubble = Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
      decoration: BoxDecoration(
        color:
            isOriginal ? const Color(0xFF0F172A) : _accent[0].withOpacity(0.10),
        borderRadius: radius,
        border: Border.all(
          color:
              isOriginal
                  ? const Color(0x1AFFFFFF)
                  : _accent[0].withOpacity(0.3),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (hasName)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                sentence.memberName,
                style: TextStyle(
                  color: _accent[0],
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          _ExpandableStoryMessage(
            text: sentence.sentence,
            localizations: localizations,
          ),
        ],
      ),
    );

    // Per-sentence report flag — each sentence can be by a different writer.
    final flag = Padding(
      padding: const EdgeInsets.only(top: 6),
      child: ReportFlagButton(
        onTap: TapSound.withRequiredSound(
          () => ReportBottomSheet.show(context, sentenceId: sentence.id),
        ),
      ),
    );

    // Story owner on the start side, other writers on the end side.
    // The Directionality follows the story language, so it mirrors in Persian.
    return Directionality(
      textDirection: _isRtl ? TextDirection.rtl : TextDirection.ltr,
      child: Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment:
              isOriginal ? MainAxisAlignment.start : MainAxisAlignment.end,
          children: [
            if (isOriginal) ...[avatar, const SizedBox(width: 10)],
            // Flag sits right beside the bubble, on its outer side
            if (!isOriginal) ...[flag, const SizedBox(width: 4)],
            Flexible(
              child: ConstrainedBox(
                // Bubbles never stretch full-width → chat feel
                constraints: BoxConstraints(
                  maxWidth: MediaQuery.of(context).size.width * 0.68,
                ),
                child: bubble,
              ),
            ),
            if (isOriginal) ...[const SizedBox(width: 4), flag],
            if (!isOriginal) ...[const SizedBox(width: 10), avatar],
          ],
        ),
      ),
    );
  }

  Widget _buildEndMarker(AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          const Expanded(child: Divider(color: Color(0x1AFFFFFF), height: 1)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              localizations.endOfStory,
              style: const TextStyle(
                color: Color(0x80FFFFFF),
                fontSize: 12,
                letterSpacing: 0.8,
              ),
            ),
          ),
          const Expanded(child: Divider(color: Color(0x1AFFFFFF), height: 1)),
        ],
      ),
    );
  }

  Widget _buildError(AppLocalizations localizations) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.cloud_off_outlined,
            color: Color(0x99FFFFFF),
            size: 44,
          ),
          const SizedBox(height: 14),
          Text(
            localizations.failedToLoadSentences,
            textAlign: TextAlign.center,
            style: const TextStyle(color: Color(0x99FFFFFF), fontSize: 14),
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: TapSound.withSound(_loadSentences),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF3B82F6),
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              localizations.storiesRetry,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 100),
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

class _ExpandableStoryMessage extends StatefulWidget {
  final String text;
  final AppLocalizations localizations;

  const _ExpandableStoryMessage({
    required this.text,
    required this.localizations,
  });

  @override
  State<_ExpandableStoryMessage> createState() =>
      _ExpandableStoryMessageState();
}

class _ExpandableStoryMessageState extends State<_ExpandableStoryMessage> {
  static const int _previewLines = 4;
  static const TextStyle _textStyle = TextStyle(
    color: Color(0xFFE2E8F0),
    fontSize: 15,
    height: 1.8,
  );

  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final availableWidth =
            constraints.maxWidth.isFinite
                ? constraints.maxWidth
                : MediaQuery.sizeOf(context).width * 0.68 - 28;
        final layoutWidth = availableWidth.clamp(1.0, double.infinity);
        final messageLayout = TextPainter(
          text: TextSpan(text: widget.text, style: _textStyle),
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: layoutWidth);
        final isLong =
            messageLayout.computeLineMetrics().length > _previewLines;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AnimatedSize(
              alignment: AlignmentDirectional.topStart,
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: Text(
                widget.text,
                style: _textStyle,
                maxLines: isLong && !_isExpanded ? _previewLines : null,
                overflow:
                    isLong && !_isExpanded
                        ? TextOverflow.ellipsis
                        : TextOverflow.clip,
              ),
            ),
            if (isLong)
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: TextButton.icon(
                  onPressed: () => setState(() => _isExpanded = !_isExpanded),
                  style: TextButton.styleFrom(
                    foregroundColor: const Color(0xFF94A3B8),
                    padding: EdgeInsets.zero,
                    minimumSize: const Size(0, 32),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: Icon(
                    _isExpanded ? Icons.expand_less : Icons.expand_more,
                    size: 18,
                  ),
                  label: Text(
                    _isExpanded
                        ? widget.localizations.showLess
                        : widget.localizations.showMore,
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _WriterAvatar extends StatelessWidget {
  final String avatarPath;
  final String name;
  final List<Color> accent;
  const _WriterAvatar({
    required this.avatarPath,
    required this.name,
    required this.accent,
  });

  String get _initials {
    final clean = name.trim();
    if (clean.isEmpty || clean == '-') return '';
    final words = clean.split(RegExp(r'\s+'));
    if (words.length >= 2) return '${words[0][0]}${words[1][0]}'.toUpperCase();
    return (clean.length >= 2 ? clean.substring(0, 2) : clean).toUpperCase();
  }

  Widget _fallback() {
    final ini = _initials;
    return Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: LinearGradient(
          colors: [accent[0].withOpacity(0.7), accent[1].withOpacity(0.7)],
        ),
      ),
      child: Center(
        child:
            ini.isEmpty
                ? Icon(Icons.person_rounded, color: Colors.white, size: 20)
                : Text(
                  ini,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    String path = avatarPath;
    if (path.isNotEmpty &&
        !path.startsWith('http') &&
        !path.startsWith('storage/')) {
      path = 'storage/$path';
    }
    final url = ApiService.instance.getFullAvatarUrl(path);
    if (url.isEmpty) return _fallback();
    debugPrint('🖼️ Avatar URL: $url');
    return ClipOval(
      child: Image.network(
        url,
        width: 38,
        height: 38,
        fit: BoxFit.cover,
        loadingBuilder:
            (context, child, progress) =>
                progress == null ? child : _fallback(),
        errorBuilder: (context, error, stackTrace) => _fallback(),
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
