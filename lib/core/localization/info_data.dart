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

InfoData getInfoData(AppLanguage language) {
  // Currently only supporting English as requested
  return _infoDataEn;
}
