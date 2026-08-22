import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../network/api_service.dart';

class ReportTypeModel {
  final int id;
  final String title;

  const ReportTypeModel({required this.id, required this.title});

  factory ReportTypeModel.fromJson(Map<String, dynamic> json) {
    return ReportTypeModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      title:
          (json['name'] ?? json['title'] ?? json['text'] ?? json['label'] ?? '')
              .toString()
              .trim(),
    );
  }

  Map<String, dynamic> toJson() => {'id': id, 'title': title};
}

/// Caches report types: memory → SharedPreferences → API (fetch once only)
class ReportTypesCache {
  static final Map<String, List<ReportTypeModel>> _memory = {};

  static Future<List<ReportTypeModel>> load(String lang) async {
    if (_memory.containsKey(lang) && _memory[lang]!.isNotEmpty) {
      return _memory[lang]!;
    }

    final prefs = await SharedPreferences.getInstance();
    final cacheKey = '${lang}_report_types_cache';
    final raw = prefs.getString(cacheKey);
    if (raw != null) {
      try {
        final list =
            (jsonDecode(raw) as List)
                .map((e) => ReportTypeModel.fromJson(e as Map<String, dynamic>))
                .toList();
        if (list.isNotEmpty) {
          _memory[lang] = list;
          return list;
        }
      } catch (_) {}
    }
    final response = await ApiService.instance.getReportTypes(lang: lang);
    if (response.success && response.data is List) {
      final list =
          (response.data as List)
              .map((e) => ReportTypeModel.fromJson(e as Map<String, dynamic>))
              .toList();
      if (list.isNotEmpty) {
        _memory[lang] = list;
        await prefs.setString(
          cacheKey,
          jsonEncode(list.map((e) => e.toJson()).toList()),
        );
      }
      return list;
    }
    return [];
  }
}
