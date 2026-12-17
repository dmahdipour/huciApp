class RankEntry {
  final int rank;
  final String userName;
  final String name;
  final String? avatar;
  final String memberType;
  final int score;
  final String email;
  final int referralCode;

  const RankEntry({
    required this.rank,
    required this.userName,
    required this.name,
    required this.avatar,
    required this.memberType,
    required this.score,
    required this.email,
    required this.referralCode,
  });

  factory RankEntry.fromJson(Map<String, dynamic> json, {required int rank}) {
    return RankEntry(
      rank: rank,
      userName: (json['user_name'] as String? ?? '').trim(),
      name: (json['name'] as String? ?? '').trim(),
      avatar: (json['avatar'] as String?)?.trim(),
      memberType: (json['member_type'] as String? ?? 'Public').trim(),
      score: (json['score'] as num?)?.toInt() ?? 0,
      email: (json['email'] as String? ?? '').trim(),
      referralCode: (json['referal_code'] as num?)?.toInt() ?? 0,
    );
  }

  String get displayName {
    if (name.isNotEmpty && name != '-') return name;
    if (userName.isNotEmpty && userName != '-') return userName;
    return '';
  }

  String? get avatarUrl {
    var p = (avatar ?? '').trim();
    if (p.isEmpty || p == '-') return null;
    final https = p.indexOf('https://', 8);
    if (https > 0) p = p.substring(https);
    final http = p.indexOf('http://', 7);
    if (http > 0) p = p.substring(http);
    if (p.endsWith('.svg')) return null;
    if (p.endsWith('/-') || p.endsWith('/storage/')) return null;
    if (p.startsWith('http://') || p.startsWith('https://')) return p;
    return null;
  }

  bool matchesMe({required String myEmail, required int myReferralCode}) {
    if (myEmail.isNotEmpty && myEmail != '-' && email == myEmail) return true;
    if (myReferralCode != 0 && referralCode == myReferralCode) return true;
    return false;
  }
}

class RankBoard {
  final int myRank;
  final List<RankEntry> entries;

  const RankBoard({required this.myRank, required this.entries});

  factory RankBoard.fromJson(Map<String, dynamic> json) {
    final raw = (json['data'] as List? ?? []);
    final indexed = <MapEntry<int, Map<String, dynamic>>>[];
    for (var i = 0; i < raw.length; i++) {
      final e = raw[i];
      if (e is Map<String, dynamic>) indexed.add(MapEntry(i, e));
    }
    // Score desc; ties keep the server's original order (stable).
    indexed.sort((a, b) {
      final sa = (a.value['score'] as num?)?.toInt() ?? 0;
      final sb = (b.value['score'] as num?)?.toInt() ?? 0;
      final c = sb.compareTo(sa);
      return c != 0 ? c : a.key.compareTo(b.key);
    });
    final entries = <RankEntry>[
      for (var i = 0; i < indexed.length; i++)
        RankEntry.fromJson(indexed[i].value, rank: i + 1),
    ];
    return RankBoard(
      myRank: (json['myRank'] as num?)?.toInt() ?? 0,
      entries: entries,
    );
  }
}
