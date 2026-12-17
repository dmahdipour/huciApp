import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/rank_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/widgets/glass_icon_button.dart';

class LeaderboardScreen extends StatefulWidget {
  const LeaderboardScreen({super.key});

  @override
  State<LeaderboardScreen> createState() => _LeaderboardScreenState();
}

class _LeaderboardScreenState extends State<LeaderboardScreen> {
  static const double _rowExtent = 78;

  final ScrollController _scroll = ScrollController();
  bool _isLoading = true;
  String? _error;
  RankBoard? _board;
  int _myIndex = -1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    final res = await ApiService.instance.getRank();
    if (!mounted) return;
    if (res.success && res.data is Map<String, dynamic>) {
      final board = RankBoard.fromJson(res.data as Map<String, dynamic>);
      final user = Provider.of<UserProvider>(context, listen: false);
      final idx = board.entries.indexWhere(
        (e) =>
            e.matchesMe(myEmail: user.email, myReferralCode: user.referralCode),
      );
      setState(() {
        _board = board;
        _myIndex = idx;
        _isLoading = false;
      });
    } else {
      setState(() {
        _error = res.message;
        _isLoading = false;
      });
    }
  }

  void _jumpToMe() {
    if (_myIndex < 0 || !_scroll.hasClients) return;
    final target = (_myIndex * _rowExtent - 120).clamp(
      0.0,
      _scroll.position.maxScrollExtent,
    );
    _scroll.animateTo(
      target,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>().currentLanguage;
    final loc = AppLocalizations(lang);
    final board = _board;

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(loc),
            if (board != null && !_isLoading) _buildMyRankCard(board, loc),
            Expanded(
              child:
                  _isLoading
                      ? _buildSkeleton()
                      : _error != null
                      ? _buildState(loc.failedToLoadLeaderboard, true, loc)
                      : (board == null || board.entries.isEmpty)
                      ? _buildState(loc.leaderboardEmpty, false, loc)
                      : RefreshIndicator(
                        color: const Color(0xFF00CED1),
                        backgroundColor: const Color(0xFF0f172a),
                        onRefresh: _load,
                        child: ListView.builder(
                          controller: _scroll,
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
                          itemExtent: _rowExtent,
                          itemCount: board.entries.length,
                          itemBuilder:
                              (context, i) => _RankRow(
                                entry: board.entries[i],
                                isMe: i == _myIndex,
                                loc: loc,
                              ),
                        ),
                      ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(AppLocalizations loc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              loc.leaderboardTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 22,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF59E0B), Color(0xFFEF4444)],
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.emoji_events_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMyRankCard(RankBoard board, AppLocalizations loc) {
    final me = _myIndex >= 0 ? board.entries[_myIndex] : null;
    final gap =
        (_myIndex > 0)
            ? board.entries[_myIndex - 1].score - board.entries[_myIndex].score
            : null;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00CED1).withValues(alpha: 0.14),
            const Color(0xFF3B82F6).withValues(alpha: 0.06),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: const Color(0xFF00CED1).withValues(alpha: 0.45),
        ),
      ),
      child: Row(
        children: [
          Text(
            '#${board.myRank}',
            style: const TextStyle(
              color: Color(0xFFFFD700),
              fontSize: 34,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  loc.myRankLabel,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    const Icon(
                      Icons.star_rounded,
                      color: Color(0xFFF5B83D),
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${me?.score ?? 0}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        loc.playersCount(board.entries.length),
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 11,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                if (gap != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    gap > 0
                        ? loc.pointsToNextRank(
                          gap,
                          _myIndex,
                        ) // rank above = _myIndex (1-based)
                        : loc.tiedAtRank(_myIndex),
                    style: const TextStyle(
                      color: Color(0xFF94A3B8),
                      fontSize: 11,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (_myIndex >= 0)
            IconButton(
              tooltip: loc.jumpToMe,
              onPressed: _jumpToMe,
              icon: const Icon(
                Icons.my_location_rounded,
                color: Color(0xFF00CED1),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildState(String text, bool showRetry, AppLocalizations loc) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF0f172a),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: const Icon(
              Icons.emoji_events_outlined,
              color: Color(0xFF64748B),
              size: 40,
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              text,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 14,
                height: 1.6,
              ),
            ),
          ),
          if (showRetry) ...[
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _load,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3B82F6),
                padding: const EdgeInsets.symmetric(
                  horizontal: 28,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: Text(
                loc.storiesRetry,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSkeleton() {
    return ListView.builder(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      itemExtent: _rowExtent,
      itemCount: 8,
      itemBuilder:
          (context, i) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0f172a).withValues(alpha: 0.85),
              borderRadius: BorderRadius.circular(16),
            ),
          ),
    );
  }
}

class _RankRow extends StatelessWidget {
  final RankEntry entry;
  final bool isMe;
  final AppLocalizations loc;

  const _RankRow({required this.entry, required this.isMe, required this.loc});

  Color get _typeColor => switch (entry.memberType) {
    'Developer' => const Color(0xFF8B5CF6),
    'Producer' => const Color(0xFFF59E0B),
    _ => const Color(0xFF64748B),
  };

  @override
  Widget build(BuildContext context) {
    final name =
        entry.displayName.isEmpty ? loc.anonymousPlayer : entry.displayName;
    final url = entry.avatarUrl;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color:
            isMe
                ? const Color(0xFF00CED1).withValues(alpha: 0.10)
                : const Color(0xFF0f172a).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color:
              isMe
                  ? const Color(0xFF00CED1).withValues(alpha: 0.65)
                  : const Color(0xFF334155).withValues(alpha: 0.5),
          width: isMe ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 34,
            child:
                entry.rank <= 3
                    ? Text(
                      switch (entry.rank) {
                        1 => '🥇',
                        2 => '🥈',
                        _ => '🥉',
                      },
                      style: const TextStyle(fontSize: 24),
                      textAlign: TextAlign.center,
                    )
                    : CustomPaint(
                      painter: _HexagonBadgePainter(),
                      child: SizedBox(
                        width: 30,
                        height: 30,
                        child: Center(
                          child: Text(
                            '${entry.rank}',
                            style: const TextStyle(
                              color: Color(0xFF94A3B8),
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                    ),
          ),
          const SizedBox(width: 8),
          CircleAvatar(
            radius: 21,
            backgroundColor: _typeColor.withValues(alpha: 0.25),
            backgroundImage: url != null ? NetworkImage(url) : null,
            child:
                url == null
                    ? Text(
                      name.characters.first.toUpperCase(),
                      style: TextStyle(
                        color: _typeColor,
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                      ),
                    )
                    : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: isMe ? Colors.white : Colors.white,
                          fontSize: 14,
                          fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                        ),
                      ),
                    ),
                    if (isMe) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF00CED1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          loc.youChip,
                          style: const TextStyle(
                            color: Color(0xFF020617),
                            fontSize: 9,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  entry.memberType,
                  style: TextStyle(
                    color: _typeColor,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              const Icon(
                Icons.star_rounded,
                color: Color(0xFFF5B83D),
                size: 16,
              ),
              const SizedBox(height: 2),
              Text(
                '${entry.score}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HexagonBadgePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path =
        Path()
          ..moveTo(size.width * 0.25, 0)
          ..lineTo(size.width * 0.75, 0)
          ..lineTo(size.width, size.height * 0.5)
          ..lineTo(size.width * 0.75, size.height)
          ..lineTo(size.width * 0.25, size.height)
          ..lineTo(0, size.height * 0.5)
          ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF1E293B)
        ..style = PaintingStyle.fill,
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
  }

  @override
  bool shouldRepaint(covariant _HexagonBadgePainter oldDelegate) => false;
}
