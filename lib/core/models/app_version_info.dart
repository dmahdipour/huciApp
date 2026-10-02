class AppVersionInfo {
  final String version;
  final bool forceUpdate;
  final String message;
  final String downloadUrl;

  const AppVersionInfo({
    required this.version,
    this.forceUpdate = false,
    this.message = '',
    this.downloadUrl = '',
  });

  factory AppVersionInfo.fromJson(Map<String, dynamic> json) {
    return AppVersionInfo(
      version: (json['version'] as String?)?.trim() ?? '',
      forceUpdate: (json['force_update'] as bool?) ?? false,
      message: (json['message'] as String?)?.trim() ?? '',
      downloadUrl: (json['download_url'] as String?)?.trim() ?? '',
    );
  }

  factory AppVersionInfo.fromString(String version) {
    return AppVersionInfo(version: version);
  }
}