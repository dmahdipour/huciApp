import 'package:flutter_test/flutter_test.dart';
import 'package:telegram_bot/core/localization/app_language.dart';
import 'package:telegram_bot/core/localization/app_localizations.dart';
import 'package:telegram_bot/core/models/story_model.dart';

void main() {
  test('sentence counts use the selected language and digit style', () {
    expect(AppLocalizations(AppLanguage.en).sentencesCount(2), '2 sentences');
    expect(AppLocalizations(AppLanguage.fr).sentencesCount(1), '1 phrase');
    expect(AppLocalizations(AppLanguage.fa).sentencesCount(2), '۲ جمله');
  });

  test('reads sentence_count from the story response', () {
    final story = StoryModel.fromJson({
      'id': 12,
      'name': 'Story',
      'first_sentence': 'Once upon a time',
      'sentence_count': 4,
      'status': 1,
    });

    expect(story.sentenceCount, 4);
  });

  test('reads sentence_count when the API serializes it as a string', () {
    final story = StoryModel.fromJson({
      'id': 12,
      'name': 'Story',
      'first_sentence': 'Once upon a time',
      'sentence_count': '4',
      'status': 1,
    });

    expect(story.sentenceCount, 4);
  });

  test('leaves sentence_count unset when it is missing', () {
    final story = StoryModel.fromJson({
      'id': 12,
      'name': 'Story',
      'first_sentence': 'Once upon a time',
      'status': 1,
    });

    expect(story.sentenceCount, isNull);
  });
}
