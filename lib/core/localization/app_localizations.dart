enum AppLanguage { en, fr, fa }

extension AppLanguageExtension on AppLanguage {
  String get code => switch (this) {
    AppLanguage.en => 'en',
    AppLanguage.fr => 'fr',
    AppLanguage.fa => 'fa',
  };

  String get label => switch (this) {
    AppLanguage.en => 'EN',
    AppLanguage.fr => 'FR',
    AppLanguage.fa => 'FA',
  };

  String get displayName => switch (this) {
    AppLanguage.en => 'English',
    AppLanguage.fr => 'Français',
    AppLanguage.fa => 'فارسی',
  };

  static AppLanguage fromCode(String code) {
    return AppLanguage.values.firstWhere(
      (lang) => lang.code == code,
      orElse: () => AppLanguage.en,
    );
  }
}

class AppLocalizations {
  final AppLanguage language;

  const AppLocalizations(this.language);

  static AppLocalizations of(AppLanguage lang) => AppLocalizations(lang);

  String get welcomeTitle => switch (language) {
    AppLanguage.en => 'Welcome to HUCI!',
    AppLanguage.fr => 'Bienvenue sur HUCI !',
    AppLanguage.fa => 'به HUCI خوش آمدید!',
  };

  String get dontShowAgain => switch (language) {
    AppLanguage.en => "Don't show this message again",
    AppLanguage.fr => 'Ne plus afficher ce message',
    AppLanguage.fa => 'دیگر این پیام را نشان نده',
  };

  String get gotIt => switch (language) {
    AppLanguage.en => 'Got it!',
    AppLanguage.fr => 'Compris !',
    AppLanguage.fa => 'فهمیدم!',
  };

  String get guideText => switch (language) {
    AppLanguage.en => _englishGuide,
    AppLanguage.fr => _frenchGuide,
    AppLanguage.fa => _persianGuide,
  };

  String get guideImagePath => switch (language) {
    AppLanguage.en =>
      'assets/Pages/Game Guides/Game Guide English/Game Guide English.jpeg',
    AppLanguage.fr =>
      'assets/Pages/Game Guides/Game Guide French/Game Guide French.jpeg',
    AppLanguage.fa =>
      'assets/Pages/Game Guides/Game Guide Persian/Game Guide Persian.jpeg',
  };
}

const _englishGuide =
    'Here, it\'s more than just playing:\n\n'
    'You earn points (that turn into tokens and eventually real money),\n'
    'and by joining the main part of the game, you also help create unique cultural and artistic works.\n\n'
    '✨ This is not just a game, it\'s a human-centered movement.\n\n'
    '🔹 Four ways to collect points:\n'
    '1. Invite friends\n'
    '2. Lucky (Mini Games)\n'
    '3. Vote and share opinions (Media)\n'
    '4. The main game (PLAY)\n\n'
    '📌 In the main section (Play), where you earn the most points, you and your team take part in creating a story or discussing a topic together.\n'
    'Each story begins with one sentence — then, like a relay race, the seven members of each team continue writing one after another…\n'
    'And the result? A story that\'s surprising, funny, imaginative, or even philosophical — one that no one can predict the ending of! 🎬✨\n\n'
    'The symbol of this game is ZODIAC\n\n'
    'In HUCI, the ZODIAC represents the power of human imagination.\n'
    'AI can scan the stars —\n'
    'but only humans can create meaning from them.\n'
    'ZODIAC is a reminder that storytelling, symbolism, and emotional truth still belong to us. 🌌\n\n'
    'ℹ️ For more details, check the Info section.';

const _frenchGuide =
    'Ici, ce n\'est pas seulement jouer :\n\n'
    'Vous gagnez des points (qui se transforment en tokens puis en argent réel),\n'
    'et en rejoignant la partie principale du jeu, vous aidez aussi à créer des œuvres culturelles et artistiques uniques.\n\n'
    '✨ Ce n\'est pas juste un jeu, c\'est un mouvement centré sur l\'humain.\n\n'
    '🔹 Quatre façons de collecter des points :\n'
    '1. Inviter des amis\n'
    '2. Chance (Mini Jeux)\n'
    '3. Voter et partager des opinions (Média)\n'
    '4. Le jeu principal (PLAY)\n\n'
    '📌 Dans la section principale (Play), où vous gagnez le plus de points, vous et votre équipe participez à la création d\'une histoire ou à la discussion d\'un sujet ensemble.\n'
    'Chaque histoire commence par une phrase — puis, comme une course de relais, les sept membres de chaque équipe continuent d\'écrire l\'un après l\'autre…\n'
    'Et le résultat ? Une histoire surprenante, drôle, imaginative, ou même philosophique — que personne ne peut prédire la fin ! 🎬✨\n\n'
    'Le symbole de ce jeu est le ZODIAC\n\n'
    'Dans HUCI, le ZODIAC représente le pouvoir de l\'imagination humaine.\n'
    'L\'IA peut scanner les étoiles —\n'
    'mais seuls les humains peuvent créer du sens.\n'
    'ZODIAC est un rappel que la narration, le symbolisme et la vérité émotionnelle nous appartiennent encore. 🌌\n\n'
    'ℹ️ Pour plus de détails, consultez la section Info.';

const _persianGuide =
    'اینجا فقط بازی نیست:\n\n'
    'شما امتیاز کسب می‌کنید (که به توکن و در نهایت به پول واقعی تبدیل می‌شود)،\n'
    'و با پیوستن به بخش اصلی بازی، به خلق آثار فرهنگی و هنری منحصر به فرد کمک می‌کنید.\n\n'
    '✨ این فقط یک بازی نیست، یک حرکت انسان‌محور است.\n\n'
    '🔹 چهار راه برای جمع‌آوری امتیاز:\n'
    '۱. دعوت دوستان\n'
    '۲. شانس (بازی‌های کوچک)\n'
    '۳. رأی دادن و به اشتراک گذاشتن نظرات (رسانه)\n'
    '۴. بازی اصلی (بازی کن)\n\n'
    '📌 در بخش اصلی (بازی کن)، جایی که بیشترین امتیاز را کسب می‌کنید، شما و تیمتان در خلق یک داستان یا بحث درباره یک موضوع شرکت می‌کنید.\n'
    'هر داستان با یک جمله شروع می‌شود — سپس، مانند یک مسابقه امدادی، هفت عضو هر تیم یکی پس از دیگری ادامه می‌دهند…\n'
    'و نتیجه؟ داستانی غافلگیرکننده، خنده‌دار، خیال‌پردازانه یا حتی فلسفی — که هیچ‌کس نمی‌تواند پایان آن را پیش‌بینی کند! 🎬✨\n\n'
    'نماد این بازی زودیاک است\n\n'
    'در HUCI، زودیاک نمایانگر قدرت تخیل انسان است.\n'
    'هوش مصنوعی می‌تواند ستارگان را اسکن کند —\n'
    'اما فقط انسان‌ها می‌توانند معنا از آنها بسازند.\n'
    'زودیاک یادآوری است که داستان‌سرایی، نمادگرایی و حقیقت احساسی هنوز متعلق به ماست. 🌌\n\n'
    'ℹ️ برای جزئیات بیشتر، بخش اطلاعات را بررسی کنید.';
