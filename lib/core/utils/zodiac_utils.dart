enum ZodiacSign {
  aries,
  taurus,
  gemini,
  cancer,
  leo,
  virgo,
  libra,
  scorpio,
  sagittarius,
  capricorn,
  aquarius,
  pisces;

  String get en => switch (this) {
    aries => 'Aries',
    taurus => 'Taurus',
    gemini => 'Gemini',
    cancer => 'Cancer',
    leo => 'Leo',
    virgo => 'Virgo',
    libra => 'Libra',
    scorpio => 'Scorpio',
    sagittarius => 'Sagittarius',
    capricorn => 'Capricorn',
    aquarius => 'Aquarius',
    pisces => 'Pisces',
  };

  String get fa => switch (this) {
    aries => 'حمل',
    taurus => 'ثور',
    gemini => 'جوزا',
    cancer => 'سرطان',
    leo => 'اسد',
    virgo => 'سنبله',
    libra => 'میزان',
    scorpio => 'عقرب',
    sagittarius => 'قوس',
    capricorn => 'جدی',
    aquarius => 'دلو',
    pisces => 'حوت',
  };

  String get gifAsset =>
      'assets/Zodiac/zodiac-${(index + 1).toString().padLeft(2, '0')}.gif';
}

class ZodiacUtil {
  // 💡 Gregorian START boundaries, encoded as month*100+day
  static const List<(int, ZodiacSign)> _gregorian = [
    (120, ZodiacSign.aquarius), // Jan 20
    (219, ZodiacSign.pisces), // Feb 19
    (321, ZodiacSign.aries), // Mar 21
    (420, ZodiacSign.taurus), // Apr 20
    (521, ZodiacSign.gemini), // May 21
    (621, ZodiacSign.cancer), // Jun 21
    (723, ZodiacSign.leo), // Jul 23
    (823, ZodiacSign.virgo), // Aug 23
    (923, ZodiacSign.libra), // Sep 23
    (1023, ZodiacSign.scorpio), // Oct 23
    (1122, ZodiacSign.sagittarius), // Nov 22
    (1222, ZodiacSign.capricorn), // Dec 22
  ];

  // 💡 Solar Hijri (Jalali) START boundaries — same sky, different calendar
  static const List<(int, ZodiacSign)> _jalali = [
    (101, ZodiacSign.aries), // 1 Farvardin
    (131, ZodiacSign.taurus), // 31 Farvardin
    (231, ZodiacSign.gemini), // 31 Ordibehesht
    (331, ZodiacSign.cancer), // 31 Khordad
    (501, ZodiacSign.leo), // 1 Mordad
    (601, ZodiacSign.virgo), // 1 Shahrivar
    (701, ZodiacSign.libra), // 1 Mehr
    (801, ZodiacSign.scorpio), // 1 Aban
    (901, ZodiacSign.sagittarius), // 1 Azar
    (1001, ZodiacSign.capricorn), // 1 Dey
    (1030, ZodiacSign.aquarius), // 30 Dey
    (1130, ZodiacSign.pisces), // 30 Bahman
  ];

  static ZodiacSign fromGregorian(int month, int day) {
    final code = month * 100 + day;
    ZodiacSign sign = ZodiacSign.capricorn;
    for (final (start, s) in _gregorian) {
      if (code >= start) {
        sign = s;
      } else {
        break;
      }
    }
    return sign;
  }

  static ZodiacSign fromJalali(int month, int day) {
    final code = month * 100 + day;
    ZodiacSign sign = ZodiacSign.pisces;
    for (final (start, s) in _jalali) {
      if (code >= start) {
        sign = s;
      } else {
        break;
      }
    }
    return sign;
  }

  static ZodiacSign fromDateTime(DateTime d) => fromGregorian(d.month, d.day);
}
