import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/report_type_model.dart';
import '../../../../core/models/story_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/utils/tap_sound.dart';

// ── EYE-CATCHING REPORT FLAG BUTTON ───────────────────────────
class ReportFlagButton extends StatelessWidget {
  final VoidCallback onTap;
  final double size;
  const ReportFlagButton({super.key, required this.onTap, this.size = 34});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: TapSound.withSound(onTap),
      borderRadius: BorderRadius.circular(size / 2),
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        child: const Icon(
          Icons.flag_rounded,
          color: Color(0xFFEF4444),
          size: 16,
        ),
      ),
    );
  }
}

// ── SHARED REPORT BOTTOM SHEET ────────────────────────────────
class ReportBottomSheet extends StatefulWidget {
  final int? storyId;
  final int? sentenceId;
  const ReportBottomSheet({super.key, this.storyId, this.sentenceId});

  static void show(BuildContext context, {int? storyId, int? sentenceId}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: Colors.transparent,
      builder:
          (_) => ReportBottomSheet(storyId: storyId, sentenceId: sentenceId),
    );
  }

  @override
  State<ReportBottomSheet> createState() => _ReportBottomSheetState();
}

class _ReportBottomSheetState extends State<ReportBottomSheet> {
  bool _isLoading = true;
  bool _isSubmitting = false;
  List<ReportTypeModel> _types = [];
  int? _selectedId;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final currentLang =
        Provider.of<LanguageProvider>(context, listen: false).currentLanguage;
    final langCode = switch (currentLang) {
      AppLanguage.fa => 'farsi',
      AppLanguage.en => 'en',
      AppLanguage.fr => 'fr',
    };
    final types = await ReportTypesCache.load(langCode);
    if (!mounted) return;
    setState(() {
      _types = types;
      _isLoading = false;
    });
  }

  Future<void> _submit(AppLocalizations localizations) async {
    if (_selectedId == null || _isSubmitting) return;
    setState(() => _isSubmitting = true);

    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    final response = await ApiService.instance.submitReport(
      sentenceId: widget.sentenceId,
      storyId: widget.storyId,
      reportTypeId: _selectedId!,
    );

    navigator.pop();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          response.success
              ? localizations.reportSuccess
              : localizations.reportError,
        ),
        backgroundColor:
            response.success
                ? const Color(0xFF10B981)
                : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Scaffold(
      backgroundColor: Colors.transparent,
      resizeToAvoidBottomInset: true,
      body: Align(
        alignment: Alignment.bottomCenter,
        child: SingleChildScrollView(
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
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: const Color(0xFFEF4444).withOpacity(0.15),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(
                        Icons.flag_rounded,
                        color: Color(0xFFEF4444),
                        size: 10,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            localizations.reportTitle,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            localizations.reportHint,
                            style: const TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _isLoading
                    ? const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: Color(0xFF00CED1),
                          strokeWidth: 2,
                        ),
                      ),
                    )
                    : _types.isEmpty
                    ? Padding(
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      child: Center(
                        child: Text(
                          localizations.reportError,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 13,
                          ),
                        ),
                      ),
                    )
                    : ListView.separated(
                      shrinkWrap: true,
                      itemCount: _types.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final type = _types[index];
                        final selected = _selectedId == type.id;
                        final isFa =
                            detectStoryLanguage(type.title) == StoryLanguage.fa;
                        return InkWell(
                          onTap: TapSound.withSound(
                            () => setState(() => _selectedId = type.id),
                          ),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 12,
                            ),
                            decoration: BoxDecoration(
                              color:
                                  selected
                                      ? const Color(
                                        0xFFEF4444,
                                      ).withOpacity(0.12)
                                      : const Color(0xFF1e293b),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color:
                                    selected
                                        ? const Color(0xFFEF4444)
                                        : const Color(
                                          0xFF334155,
                                        ).withOpacity(0.5),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  selected
                                      ? Icons.radio_button_checked
                                      : Icons.radio_button_off,
                                  color:
                                      selected
                                          ? const Color(0xFFEF4444)
                                          : Colors.white38,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    type.title,
                                    textDirection:
                                        isFa
                                            ? TextDirection.rtl
                                            : TextDirection.ltr,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    // CANCEL button
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: TapSound.withSound(
                            () => Navigator.pop(context),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF334155)),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(
                            localizations.cancel,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // SUBMIT button
                    Expanded(
                      child: SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: TapSound.withSound(
                            _selectedId != null && !_isSubmitting
                                ? () => _submit(localizations)
                                : null,
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEF4444),
                            disabledBackgroundColor: const Color(0xFF334155),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child:
                              _isSubmitting
                                  ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        Colors.white,
                                      ),
                                    ),
                                  )
                                  : Text(
                                    localizations.submitReport,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
