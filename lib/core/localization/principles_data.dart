import 'app_language.dart';

class BasicPrinciplesData {
  final String title;
  final List<String> introParagraphs;
  final List<PrincipleSection> sections;
  final String finalThought;

  const BasicPrinciplesData({
    required this.title,
    required this.introParagraphs,
    required this.sections,
    required this.finalThought,
  });
}

class PrincipleSection {
  final String title;
  final List<String> points;

  const PrincipleSection({required this.title, required this.points});
}

// Select principles data based on the provided language
BasicPrinciplesData basicPrinciplesData(AppLanguage language) {
  switch (language) {
    case AppLanguage.en:
      return _englishPrinciples;
    case AppLanguage.fr:
      return _frenchPrinciples;
    case AppLanguage.fa:
      return _persianPrinciples;
  }
}

// --- ENGLISH CONTENT ---
const _englishPrinciples = BasicPrinciplesData(
  title: 'Respect Comes First – Community Rules',
  introParagraphs: [
    'Since the Play section of the game involves text-based interactions, we maintain a strict zero-tolerance policy regarding harmful content.',
    'To ensure a fun, respectful, and meaningful experience for everyone, please follow these principles:',
  ],
  sections: [
    PrincipleSection(
      title: 'Respect Others',
      points: [
        'Treat all participants with kindness and empathy.',
        'Avoid offensive, discriminatory, or demeaning language.',
        'Differences in opinion are natural — disagree without being disagreeable.',
      ],
    ),
    PrincipleSection(
      title: 'Stay on Topic',
      points: [
        'Contribute meaningfully to the story or discussion.',
        'Avoid spamming, trolling, or derailing conversations.',
        'Respect the flow of collaborative storytelling.',
      ],
    ),
    PrincipleSection(
      title: 'No Hate, No Harassment',
      points: [
        'Absolutely no racism, sexism, or any form of hate speech.',
        'Do not harass, bully, or personally attack other players — even as a joke.',
      ],
    ),
    PrincipleSection(
      title: 'Think Before You Share',
      points: [
        'Avoid sharing graphic, violent, or NSFW content.',
        'Be mindful when discussing philosophical or sensitive topics.',
        'Use language that welcomes all ages and backgrounds.',
      ],
    ),
    PrincipleSection(
      title: 'Be Honest, Be Fair',
      points: [
        'Don\'t cheat or manipulate the game mechanics.',
        'Give others space to participate — don\'t dominate conversations or votes.',
      ],
    ),
    PrincipleSection(
      title: 'English Only (for Now)',
      points: ['Please use English to keep the game accessible for everyone.'],
    ),
    PrincipleSection(
      title: 'We Reserve the Right to Moderate',
      points: [
        'Violating these guidelines may lead to warnings, muting, or removal from the game.',
        'Repeated or serious violations may result in a permanent ban.',
      ],
    ),
  ],
  finalThought:
      '💬 Final Thought:\nWe\'re building a unique space for fun, thought, and creativity.\nLet\'s make it enjoyable and inclusive for everyone.',
);

// --- FRENCH CONTENT ---
const _frenchPrinciples = BasicPrinciplesData(
  title: 'Le Respect Avant Tout – Règles de la Communauté',
  introParagraphs: [
    'Étant donné que la section Jeu implique des interactions textuelles, nous appliquons une politique de tolérance zéro stricte concernant les contenus nuisibles.',
    'Pour garantir une expérience amusante, respectueuse et enrichissante pour tous, veuillez suivre ces principes :',
  ],
  sections: [
    PrincipleSection(
      title: 'Respecter les Autres',
      points: [
        'Traitez tous les participants avec gentillesse et empathie.',
        'Évitez tout langage offensant, discriminatoire ou dégradant.',
        'Les différences d\'opinion sont naturelles — exprimez votre désaccord sans être blessant.',
      ],
    ),
    PrincipleSection(
      title: 'Restez dans le Sujet',
      points: [
        'Contribuez de manière significative à l\'histoire ou à la discussion.',
        'Évitez le spam, le trolling ou de dérailler les conversations.',
        'Respectez le fil de la narration collaborative.',
      ],
    ),
    PrincipleSection(
      title: 'Ni Haine, Ni Harcèlement',
      points: [
        'Absolument aucun racisme, sexisme ou toute autre forme de discours haineux.',
        'Ne harcelez pas, n\'intimidez pas et n\'attaquez pas personnellement les autres joueurs — même pour plaisanter.',
      ],
    ),
    PrincipleSection(
      title: 'Réfléchissez Avant de Partager',
      points: [
        'Évitez de partager des contenus graphiques, violents ou inappropriés.',
        'Soyez prudent lorsque vous abordez des sujets philosophiques ou sensibles.',
        'Utilisez un langage accessible à tous les âges et à tous les milieux.',
      ],
    ),
    PrincipleSection(
      title: 'Soyez Honnête et Équitable',
      points: [
        'Ne trichez pas et ne manipulez pas les mécanismes du jeu.',
        'Laissez aux autres l\'espace pour participer — ne monopolisez pas les conversations ou les votes.',
      ],
    ),
    PrincipleSection(
      title: 'Anglais Uniquement (pour l\'instant)',
      points: [
        'Veuillez utiliser l\'anglais pour que le jeu reste accessible à tous.',
      ],
    ),
    PrincipleSection(
      title: 'Nous Nous Réservons le Droit de Modérer',
      points: [
        'Le non-respect de ces règles peut entraîner des avertissements, une mise en sourdine ou une exclusion du jeu.',
        'Les violations répétées ou graves peuvent entraîner un bannissement permanent.',
      ],
    ),
  ],
  finalThought:
      '💬 Réflexion Finale :\nNous construisons un espace unique pour le plaisir, la réflexion et la créativité.\nRendons-le agréable et inclusif pour tous.',
);

// --- PERSIAN CONTENT ---
const _persianPrinciples = BasicPrinciplesData(
  title: 'احترام در اولویت است – قوانین جامعه',
  introParagraphs: [
    'از آنجایی که بخش بازی شامل تعاملات متنی است، ما سیاست عدم تحمل صفر سختگیرانه‌ای در قبال محتوای مضر داریم.',
    'برای اطمینان از یک تجربه‌ی سرگرم‌کننده، محترمانه و معنادار برای همه، لطفاً این اصول را رعایت کنید:',
  ],
  sections: [
    PrincipleSection(
      title: 'به دیگران احترام بگذارید',
      points: [
        'با همه‌ی شرکت‌کنندگان با مهربانی و همدلی رفتار کنید.',
        'از به‌کارگیری زبان توهین‌آمیز، تبعیض‌آمیز یا تحقیرآمیز خودداری کنید.',
        'اختلاف نظر طبیعی است — مخالفت کنید بدون اینکه بی‌احترامی کنید.',
      ],
    ),
    PrincipleSection(
      title: 'در موضوع بمانید',
      points: [
        'به داستان یا بحث به شکل معناداری کمک کنید.',
        'از اسپم، ترول‌بازی یا منحرف کردن مکالمات پرهیز کنید.',
        'به جریان داستان‌سرایی مشترک احترام بگذارید.',
      ],
    ),
    PrincipleSection(
      title: 'نه به نفرت، نه به آزار',
      points: [
        'هیچ‌گونه نژادپرستی، تبعیض جنسیتی یا سخن نفرت‌انگیزی مجاز نیست.',
        'از آزار، قلدری یا حمله‌ی شخصی به دیگران — حتی به شوخی — خودداری کنید.',
      ],
    ),
    PrincipleSection(
      title: 'قبل از اشتراک‌گذاری فکر کنید',
      points: [
        'از اشتراک‌گذاری محتوای گرافیکی، خشونت‌آمیز یا نامناسب خودداری کنید.',
        'هنگام بحث درباره‌ی موضوعات فلسفی یا حساس احتیاط کنید.',
        'از زبانی استفاده کنید که برای همه‌ی سنین و پیشینه‌ها مناسب باشد.',
      ],
    ),
    PrincipleSection(
      title: 'صادق و منصف باشید',
      points: [
        'تقلب نکنید یا مکانیک بازی را دستکاری نکنید.',
        'به دیگران فضا بدهید تا مشارکت کنند — مکالمات یا رأی‌گیری‌ها را تحت سلطه نگیرید.',
      ],
    ),
    PrincipleSection(
      title: 'فقط انگلیسی (فعلاً)',
      points: [
        'لطفاً از زبان انگلیسی استفاده کنید تا بازی برای همه قابل دسترس باشد.',
      ],
    ),
    PrincipleSection(
      title: 'ما حق مدیریت محتوا را برای خود محفوظ می‌داریم',
      points: [
        'نقض این دستورالعمل‌ها ممکن است منجر به اخطار، بی‌صدا شدن یا حذف از بازی شود.',
        'تخلفات مکرر یا شدید ممکن است به مسدود شدن دائمی بینجامد.',
      ],
    ),
  ],
  finalThought:
      '💬 فکر پایانی:\nما در حال ساختن فضایی منحصربه‌فرد برای سرگرمی، تفکر و خلاقیت هستیم.\nبیایید آن را برای همه لذت‌بخش و فراگیر کنیم.',
);
