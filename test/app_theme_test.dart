import 'package:flutter_test/flutter_test.dart';
import 'package:telegram_bot/core/theme/app_theme.dart';

void main() {
  test('dark theme applies the app font to Material text styles', () {
    final theme = AppTheme.darkTheme;

    expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
    expect(theme.textTheme.titleMedium?.fontFamily, AppTheme.fontFamily);
    expect(theme.primaryTextTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
  });
}
