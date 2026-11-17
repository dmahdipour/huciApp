import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';
import '../localization/app_localizations.dart';
import '../network/api_service.dart';
import '../providers/language_provider.dart';
import 'startup_gate.dart';
import 'tap_sound.dart';

class VersionChecker {
  VersionChecker._();

  // 💡 "Who am I?" — the BUILD answers, not a human-maintained constant.
  // Reads the version baked into the binary from pubspec.yaml at compile time.
  static Future<String> getCurrentVersion() async {
    try {
      final info = await PackageInfo.fromPlatform();
      return info.version;
    } catch (_) {
      return '0.0.0';
    }
  }

  /// [waitForWelcome] = true on COLD START (wait for the welcome overlay to
  /// settle, then land ON TOP of it). false on LOGIN (no welcome exists yet).
  static Future<void> checkAndShowDialog(
    BuildContext context, {
    bool waitForWelcome = false,
  }) async {
    try {
      // 💡 PRO TRICK: start the network work NOW, await it LATER = free parallelism
      final versionFuture = ApiService.instance.getAppVersion();

      if (waitForWelcome) {
        // 💡 DETERMINISTIC ordering: wait for HomeScreen's signal,
        // then push our dialog LAST = on top. No magic delay!
        await StartupGate.welcomeSettled.future.timeout(
          const Duration(
            seconds: 3,
          ), // 🛡️ safety net: never deadlock if a path forgets to signal
          onTimeout: () {},
        );
        if (!context.mounted) return;
      }

      final current = await getCurrentVersion();
      final response =
          await versionFuture; // 💡 probably already finished by now
      debugPrint(
        '🔎 VersionChecker: me=$current, success=${response.success}, data=${response.data}',
      );

      if (!response.success || response.data is! String) return;

      final latest = response.data as String;
      if (!_isNewerVersion(latest, current)) return;
      if (!context.mounted) return;

      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder:
            (ctx) =>
                _UpdateDialog(latestVersion: latest, currentVersion: current),
      );
    } catch (e) {
      debugPrint('❌ VersionChecker error: $e');
    }
  }
}

bool _isNewerVersion(String latest, String current) {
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

// ── THE DIALOG ────────────────────────────────────────────────
class _UpdateDialog extends StatelessWidget {
  final String latestVersion;
  final String currentVersion;
  const _UpdateDialog({
    required this.latestVersion,
    required this.currentVersion,
  });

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
          child: Text(
            loc.updateAvailableMessage(latestVersion, currentVersion),
            style: const TextStyle(
              color: Color(0xFFE2E8F0),
              fontSize: 14,
              height: 1.7,
            ),
          ),
        ),
        actions: [
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: TapSound.withSound(() => Navigator.of(context).pop()),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'OK',
                style: TextStyle(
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
