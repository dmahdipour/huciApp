import 'package:flutter/material.dart';
import 'app_language.dart';

class InfoSection {
  final String title;
  final String shortDesc;
  final String fullContent;
  final String videoUrl;
  final IconData icon;
  final Color accentColor;

  const InfoSection({
    required this.title,
    required this.shortDesc,
    required this.fullContent,
    required this.videoUrl,
    required this.icon,
    required this.accentColor,
  });
}

class InfoData {
  final InfoSection play;
  final InfoSection miniGames;
  final InfoSection media;
  final InfoSection messages;

  const InfoData({
    required this.play,
    required this.miniGames,
    required this.media,
    required this.messages,
  });
}

const InfoData _infoDataEn = InfoData(
  play: InfoSection(
    title: 'Play',
    shortDesc: 'Story Relay & Voting',
    icon: Icons.games_rounded,
    accentColor: Color(0xFFFF7043), // Warm Orange
    videoUrl: 'https://youtu.be/lTyE1fV0oHU',
    fullContent: '''Join the Heart of the Game!

Welcome to the Play Section! Dive into a world of creativity and competition with two thrilling features:

✨ Story Relay: Write and Win
Join a collaborative storytelling challenge based on whimsical or humorous prompts.
• Each story begins with a starter sentence.
• Players are split into two rival teams.
• Together, 7 players craft one epic, absurd, or fantastical tale—sentence by sentence.
• Once complete, each story becomes a mini film that brings the narrative to life!

🗳️ Vote and Decide
Watch the final animated stories and vote for your favorite.
• Every player can cast a vote.
• The team with the most votes wins massive bonus points and climbs the leaderboard!

Unleash your imagination, compete with style, and shape stories that might just become legendary.''',
  ),
  miniGames: InfoSection(
    title: 'Mini Games',
    shortDesc: 'Chance Flip',
    icon: Icons.casino_rounded,
    accentColor: Color(0xFFFFCA28), // Amber
    videoUrl: 'https://youtube.com/shorts/-_f0IjGKSno',
    fullContent:
        '''In the first phase, you can try a chance-based game called Chance Flip. (Don’t worry—the answer is right in front of you!) 

The philosophy behind this game in the HUCI bot is to emphasize that all humans are inherently lucky. After all, just being born means you’ve already won at least one in 1,000,000,000 odds!

Here is also a line of poetry on this subject:

"Like fish in water, unaware,
Born into luck, humans seek
Where fortune might yet flow."''',
  ),
  media: InfoSection(
    title: 'Media',
    shortDesc: 'Zodiac Emotion Vote',
    icon: Icons.movie_filter_rounded,
    accentColor: Color(0xFF26C6DA), // Cyan
    videoUrl: 'https://youtube.com/shorts/LnBq74qHXsY',
    fullContent:
        '''In these creative games, you vote based on the emotion you feel from the listed items. By collecting points—and if your choice being the most voted option during the event—you’ll receive special scores.

Symbol of Game: ZODIAC''',
  ),
  messages: InfoSection(
    title: 'Messages & Notes',
    shortDesc: 'Important Updates',
    icon: Icons.campaign_rounded,
    accentColor: Color(0xFF66BB6A), // Green
    videoUrl: '', // No specific video for this one
    fullContent:
        '''Always take the information in the “Messages” section seriously, and be sure to watch the latest update videos on our YouTube channel and Instagram page so you don’t miss out on more points!''',
  ),
);

const InfoData _infoDataFr = InfoData(
  play: InfoSection(
    title: 'Jouer',
    shortDesc: 'Relais d’histoire et vote',
    icon: Icons.games_rounded,
    accentColor: Color(0xFFFF7043),
    videoUrl: 'https://youtu.be/lTyE1fV0oHU',
    fullContent: '''Rejoignez le cœur du jeu !

Participez à un défi d’écriture collaborative : chaque histoire commence par une phrase, puis 7 joueurs la construisent ensemble, phrase après phrase. Regardez ensuite les histoires finales et votez pour votre préférée. L’équipe gagnante reçoit des points bonus et progresse au classement !''',
  ),
  miniGames: InfoSection(
    title: 'Mini-jeux',
    shortDesc: 'Pile ou Face',
    icon: Icons.casino_rounded,
    accentColor: Color(0xFFFFCA28),
    videoUrl: 'https://youtube.com/shorts/-_f0IjGKSno',
    fullContent:
        '''Dans la première phase, essayez Pile ou Face, un jeu basé sur la chance. Sa philosophie rappelle que tous les humains sont naturellement chanceux : le simple fait d’être né signifie que vous avez déjà gagné avec une probabilité d’au moins une sur un milliard !''',
  ),
  media: InfoSection(
    title: 'Médias',
    shortDesc: 'Vote d’émotion du Zodiaque',
    icon: Icons.movie_filter_rounded,
    accentColor: Color(0xFF26C6DA),
    videoUrl: 'https://youtube.com/shorts/LnBq74qHXsY',
    fullContent:
        '''Dans ces jeux créatifs, votez selon l’émotion ressentie face aux éléments proposés. En collectant des points — et si votre choix obtient le plus de votes pendant l’événement — vous recevrez des scores spéciaux.

Symbole du jeu : ZODIAC''',
  ),
  messages: InfoSection(
    title: 'Messages et notes',
    shortDesc: 'Mises à jour importantes',
    icon: Icons.campaign_rounded,
    accentColor: Color(0xFF66BB6A),
    videoUrl: '',
    fullContent:
        '''Prenez toujours au sérieux les informations de la section « Messages » et regardez les dernières vidéos sur nos chaînes YouTube et Instagram afin de ne pas manquer de points supplémentaires !''',
  ),
);

const InfoData _infoDataFa = InfoData(
  play: InfoSection(
    title: ' بازی اصلی',
    shortDesc: '  ',
    icon: Icons.games_rounded,
    accentColor: Color(0xFFFF7043),
    videoUrl: 'https://youtu.be/lTyE1fV0oHU',
    fullContent: '''به قلب بازی بپیوندید!

در یک چالش داستان‌نویسی مشارکتی شرکت کنید: و هر بازیکن ادامه داستان را از آخرین جمله‌ی بازیکن قبلی، ادامه می‌دهد و نهایتا یک داستان شگفت‌انگیز، خارق‌العاده، غیرقابل پیش‌بینی ساخته‌ می‌شود که می‌تواند مبنای خلق آثار هنری داستانی، فیلم و غیره شود. سپس داستان‌های نهایی را تماشا کنید و به داستان مورد علاقه خود رأی بدهید. تیم برنده امتیازهای ویژه دریافت می‌کند و در جدول رتبه‌بندی بالاتر می‌رود!''',
  ),
  miniGames: InfoSection(
    title: 'بازی‌های کوچک',
    shortDesc: 'چنس فلیپ  ',
    icon: Icons.casino_rounded,
    accentColor: Color(0xFFFFCA28),
    videoUrl: 'https://youtube.com/shorts/-_f0IjGKSno',
    fullContent:
        '''در مرحله اول می‌توانید بازی مبتنی بر شانس شیر یا خط را امتحان کنید. فلسفه این بازی یادآوری می‌کند که همه انسان‌ها ذاتاً خوش‌شانس هستند؛ همین که متولد شده‌اید یعنی با احتمال دست‌کم یک در یک میلیارد، از قبل برنده شده‌اید!''',
  ),
  media: InfoSection(
    title: 'ویدئوها',
    shortDesc: '  ',
    icon: Icons.movie_filter_rounded,
    accentColor: Color(0xFF26C6DA),
    videoUrl: 'https://youtube.com/shorts/LnBq74qHXsY',
    fullContent:
        '''در این بازی‌های خلاقانه، بر اساس احساسی که از موارد نمایش‌داده‌شده دریافت می‌کنید رأی می‌دهید. اگر انتخاب شما بیشترین رأی را به دست آورد، امتیاز ویژه دریافت خواهید کرد.

''',
  ),
  messages: InfoSection(
    title: 'پیام‌ها و یادداشت‌ها',
    shortDesc: 'به‌روزرسانی‌های مهم',
    icon: Icons.campaign_rounded,
    accentColor: Color(0xFF66BB6A),
    videoUrl: '',
    fullContent:
        '''همیشه اطلاعات بخش «پیام‌ها» را جدی بگیرید و آخرین ویدیوهای به‌روزرسانی را در کانال یوتیوب و صفحه اینستاگرام ما تماشا کنید تا امتیازهای بیشتری را از دست ندهید!''',
  ),
);

InfoData getInfoData(AppLanguage language) => switch (language) {
  AppLanguage.en => _infoDataEn,
  AppLanguage.fr => _infoDataFr,
  AppLanguage.fa => _infoDataFa,
};
