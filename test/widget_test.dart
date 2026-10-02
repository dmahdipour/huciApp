import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:telegram_bot/core/localization/app_language.dart';
import 'package:telegram_bot/core/providers/language_provider.dart';
import 'package:telegram_bot/main.dart';

void main() {
  testWidgets('Persian locale uses RTL direction in the app root', (
    tester,
  ) async {
    final languageProvider = LanguageProvider();
    languageProvider.setLanguage(AppLanguage.fa);

    await tester.pumpWidget(
      MultiProvider(
        providers: [ChangeNotifierProvider.value(value: languageProvider)],
        child: const MyApp(),
      ),
    );

    final materialApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(materialApp.locale, const Locale('fa'));
    expect(
      Directionality.of(tester.element(find.byType(MaterialApp))),
      TextDirection.rtl,
    );
  });
}
