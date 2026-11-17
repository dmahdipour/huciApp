import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/network/api_service.dart';
import 'package:package_info_plus/package_info_plus.dart';
import '../../../../core/utils/tap_sound.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _currentVersion = '…';
  String _buildNumber = '…';

  late AppLanguage _pendingLanguage;
  String? _latestVersion;
  bool _checkingVersion = false;
  bool _updateAvailable = false;

  @override
  void initState() {
    super.initState();
    _pendingLanguage = context.read<LanguageProvider>().currentLanguage;
    _loadVersionAndCheck();
  }

  Future<void> _loadVersionAndCheck() async {
    // 💡 "Who am I?" — from the build itself
    final info = await PackageInfo.fromPlatform();
    if (!mounted) return;
    setState(() {
      _currentVersion = info.version;
      _buildNumber = info.buildNumber;
    });
    await _checkForUpdates(); // then "what's out there?"
  }

  Future<void> _changeLanguage(AppLanguage language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('app_language', language.code);

    setState(() {
      _pendingLanguage = language;
    });

    context.read<LanguageProvider>().setLanguage(language);
  }

  Future<void> _checkForUpdates() async {
    setState(() => _checkingVersion = true);

    final response = await ApiService.instance.getAppVersion();
    if (!mounted) return;

    if (response.success && response.data is String) {
      final latest = response.data as String;
      setState(() {
        _latestVersion = latest;
        _updateAvailable = _isNewerVersion(latest, _currentVersion);
        _checkingVersion = false;
      });
    } else {
      setState(() => _checkingVersion = false);
    }
  }

  // 💡 Simple version comparison: "1.2.3" > "1.2.2"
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

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          localizations.settings,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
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
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 20),

                      // Language Section
                      // _buildSectionTitle(localizations.selectLanguage),
                      // const SizedBox(height: 16),
                      // _buildLanguageRow(),

                      // const SizedBox(height: 32),

                      // ✅ Version Check Section
                      _buildSectionTitle(localizations.appVersion),
                      const SizedBox(height: 16),
                      _buildVersionCheckCard(localizations),
                    ],
                  ),
                ),
              ),

              // Cancel / Apply
              /*Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          setState(() => _pendingLanguage = currentLanguage);
                          Navigator.pop(context);
                        },
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(
                            color: Colors.white.withOpacity(0.2),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(
                          localizations.cancel,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.55),
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed:
                            _pendingLanguage != currentLanguage
                                ? () => _changeLanguage(_pendingLanguage)
                                : null,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF00CED1),
                          disabledBackgroundColor: const Color(
                            0xFF00CED1,
                          ).withOpacity(0.25),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 0,
                        ),
                        child: Text(
                          localizations.apply,
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
*/
              //  Build number at the bottom
              Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: Text(
                  'Build $_buildNumber • v$_currentVersion',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.3),
                    fontSize: 11,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Row(
      children: [
        Container(
          width: 3,
          height: 18,
          decoration: BoxDecoration(
            color: const Color(0xFF00CED1),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 10),
        Text(
          title,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

  Widget _buildLanguageRow() {
    final langs = [
      (AppLanguage.en, 'EN'),
      (AppLanguage.fr, 'FR'),
      (AppLanguage.fa, 'FA'),
    ];

    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b).withOpacity(0.5),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF334155).withOpacity(0.4)),
      ),
      child: Row(
        children:
            langs.asMap().entries.map((entry) {
              final i = entry.key;
              final (lang, label) = entry.value;
              final isSelected = _pendingLanguage == lang;
              final isFirst = i == 0;
              final isLast = i == langs.length - 1;

              return Expanded(
                child: GestureDetector(
                  onTap: TapSound.withSound(
                    () => setState(() => _pendingLanguage = lang),
                  ),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? const Color(0xFF00CED1)
                              : Colors.transparent,
                      borderRadius: BorderRadius.horizontal(
                        left: isFirst ? const Radius.circular(9) : Radius.zero,
                        right: isLast ? const Radius.circular(9) : Radius.zero,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      label,
                      style: TextStyle(
                        color:
                            isSelected
                                ? Colors.black
                                : Colors.white.withOpacity(0.45),
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.bold : FontWeight.w500,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildVersionCheckCard(AppLocalizations localizations) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF1e293b).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155).withOpacity(0.4)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.system_update_rounded,
                color:
                    _updateAvailable ? const Color(0xFF10B981) : Colors.white54,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  localizations.currentVersion(_currentVersion),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          if (_checkingVersion)
            const Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFF00CED1),
              ),
            )
          else if (_latestVersion != null) ...[
            Text(
              '${localizations.latestVersion}: $_latestVersion',
              style: TextStyle(
                color: Colors.white.withOpacity(0.7),
                fontSize: 12,
              ),
            ),
            const SizedBox(height: 12),
            if (_updateAvailable)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF10B981).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.download_rounded,
                      color: Color(0xFF10B981),
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        localizations.updateAvailable,
                        style: const TextStyle(
                          color: Color(0xFF10B981),
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle_outline_rounded,
                      color: Colors.white38,
                      size: 18,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        localizations.upToDate,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.5),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: TapSound.withSound(_checkForUpdates),
                icon: const Icon(Icons.refresh_rounded, size: 16),
                label: Text(localizations.checkForUpdates),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF00CED1)),
                  foregroundColor: const Color(0xFF00CED1),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
