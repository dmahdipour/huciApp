enum StoryLanguage { fa, en, fr }

StoryLanguage detectStoryLanguage(String text) {
  if (RegExp('[\u0600-\u06FF]').hasMatch(text)) return StoryLanguage.fa;
  if (RegExp('[éèêëàâçîïôùûœÉÈÊËÀÂÇÎÏÔÙŒ]').hasMatch(text))
    return StoryLanguage.fr;
  return StoryLanguage.en;
}

class StoryModel {
  final int id;
  final int member;
  final String name;
  final String firstSentence;
  final int? sentenceCount;
  final int status;
  final int voteStatus;
  final String? thumbnail;

  const StoryModel({
    required this.id,
    required this.member,
    required this.name,
    required this.firstSentence,
    required this.sentenceCount,
    required this.status,
    required this.voteStatus,
    this.thumbnail,
  });

  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      member: (json['member'] as num?)?.toInt() ?? 0,
      name: (json['name'] as String? ?? '').trim(),
      firstSentence: (json['first_sentence'] as String? ?? '').trim(),
      sentenceCount: _parseSentenceCount(json['sentence_count']),
      status: (json['status'] as num?)?.toInt() ?? 0,
      voteStatus: (json['vote_status'] as num?)?.toInt() ?? 0,
      thumbnail: json['thumbnail'] as String?,
    );
  }

  StoryLanguage get language => detectStoryLanguage('$name $firstSentence');
}

int? _parseSentenceCount(dynamic value) {
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

class StorySentenceModel {
  final int id;
  final String story;
  final int memberId;
  final String memberName;
  final String avatar;
  final String sentence;
  final int status;

  const StorySentenceModel({
    required this.id,
    required this.story,
    required this.memberId,
    required this.memberName,
    required this.avatar,
    required this.sentence,
    required this.status,
  });

  factory StorySentenceModel.fromJson(Map<String, dynamic> json) {
    return StorySentenceModel(
      id: (json['id'] as num?)?.toInt() ?? 0,
      story: (json['story'] as String? ?? '').trim(),
      memberId: (json['member_id'] as num?)?.toInt() ?? 0,
      memberName: (json['member_name'] as String? ?? '').trim(),
      avatar: (json['avatar'] as String? ?? '').trim(),
      sentence: (json['sentence'] as String? ?? '').trim(),
      status: (json['status'] as num?)?.toInt() ?? 0,
    );
  }
}
