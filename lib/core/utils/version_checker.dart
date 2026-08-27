import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../network/api_service.dart';
import '../providers/language_provider.dart';

class VersionChecker {
  VersionChecker._();

  // 💡 Hardcoded current version — keep in sync with settings_screen.dart
  static const String currentVersion = '1.0.0';

  /// Call this after login OR on app cold-start (if token exists).
  /// Silently does nothing on failure — we never block the user on network errors.
  static Future<void> checkAndShowDialog(
    BuildContext context, {
    Duration delay = Duration.zero,
  }) async {
    try {
      if (delay != Duration.zero) {
        await Future.delayed(delay);
        if (!context.mounted) return;
      }

      debugPrint('🔎 VersionChecker: fetching server version...');
      final response = await ApiService.instance.getAppVersion();
      debugPrint(
        '🔎 VersionChecker: success=${response.success}, data=${response.data}',
      );
      if (!response.success || response.data is! String) return;

      final latest = response.data as String;
      final newer = _isNewerVersion(latest, currentVersion);
      if (!newer) return;

      if (!context.mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (context) => _UpdateDialog(latestVersion: latest),
      );
    } catch (e) {
      debugPrint('VersionChecker error: $e');
    }
  }

  static bool _isNewerVersion(String latest, String current) {
    final latestParts =
        latest.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final currentParts =
        current.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    for (int i = 0; i < latestParts.length; i++) {
      final l = latestParts[i];
      final c = i < currentParts.length ? currentParts[i] : 0;
      if (l > c) return true;
      if (l < c) return false;
    }
    return false;
  }
}

// ── THE DIALOG ────────────────────────────────────────────────
class _UpdateDialog extends StatelessWidget {
  final String latestVersion;
  const _UpdateDialog({required this.latestVersion});

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final loc = AppLocalizations(currentLanguage);
    final isRtl = currentLanguage == AppLanguage.fa;

    return PopScope(
      canPop: false, // 💡 blocks Android back button too
      child: AlertDialog(
        backgroundColor: const Color(0xFF0f172a),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: Color(0xFF10B981), width: 1),
        ),
        title: Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.system_update_rounded,
                  color: Color(0xFF10B981),
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  loc.updateAvailable,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        content: Directionality(
          textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                loc.updateAvailableMessage(
                  latestVersion,
                  VersionChecker.currentVersion,
                ),
                style: const TextStyle(
                  color: Color(0xFFE2E8F0),
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
            ],
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () => Navigator.of(context).pop(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'OK',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
