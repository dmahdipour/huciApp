import 'app_language.dart';

class IncomeStream {
  final String title;
  final String description;

  const IncomeStream({required this.title, required this.description});
}

class IncomesData {
  final String subtitle;
  final String title;
  final String introText;
  final List<IncomeStream> revenueStreams;
  final String conclusion;
  final String callToAction;

  const IncomesData({
    required this.subtitle,
    required this.title,
    required this.introText,
    required this.revenueStreams,
    required this.conclusion,
    required this.callToAction,
  });
}

// English Data
const _englishIncomes = IncomesData(
  subtitle:
      'Get ready—because your points are about to become something much more powerful!',
  title: '💸 HUCI Game Revenue Model',
  introText:
      'HUCI leverages its interactive structure and culturally diverse user community to pursue multiple revenue streams:',
  revenueStreams: [
    IncomeStream(
      title: 'Direct Sales & Premium Subscriptions',
      description:
          'Players can purchase digital items or subscribe to premium plans that unlock exclusive storylines, advanced features, or special game levels.',
    ),
    IncomeStream(
      title: 'Targeted Advertising',
      description:
          'Given the wide cultural and age diversity of its players, HUCI offers a unique opportunity for creative, content-relevant advertising partnerships.',
    ),
    IncomeStream(
      title: 'Social Media Monetization',
      description:
          'By publishing humorous, scientific, and narrative-driven content in the form of short videos and episodic series, HUCI can attract audiences and generate income through platforms like YouTube and TikTok.',
    ),
    IncomeStream(
      title: 'Custom Artistic Collaborations',
      description:
          'Thanks to active user participation in storytelling, HUCI can collaborate with brands, artists, and cultural institutions to co-create bespoke artistic content.',
    ),
    IncomeStream(
      title: 'Sale of In-Game Cultural Creations',
      description:
          'Some user-generated stories, characters, and humorous narratives have the potential to be transformed into marketable cultural products.',
    ),
    IncomeStream(
      title: 'Real-Value Tokens',
      description:
          'Unlike many virtual tokens, HUCI\'s tokens are not limited to digital use—they can be exchanged in the real world. This enhances their value stability and reduces the risk of devaluation.',
    ),
  ],
  conclusion:
      'In essence, HUCI is more than a game—it\'s a platform for generating cultural, social, and economic value.',
  callToAction:
      'Are you ready to turn your points into powerful tokens and unlock real earning potential? The future is yours—grab it!',
);

// Get data by language
IncomesData getIncomesData(AppLanguage language) {
  switch (language) {
    case AppLanguage.en:
      return _englishIncomes;
    case AppLanguage.fr:
      return _englishIncomes; // TODO: Add French
    case AppLanguage.fa:
      return _englishIncomes; // TODO: Add Persian
  }
}
