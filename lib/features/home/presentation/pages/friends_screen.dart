import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/models/friend_model.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/theme/app_theme.dart';
import '../widgets/friends_list_widget.dart';
import '../../../../core/utils/tap_sound.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
  // Palette — one accent, flat surfaces
  static const _accent = Color(0xFF80DEEA);
  static const _surface = Color(0xFF111C2E);
  static const _surfaceInner = Color(0xFF0B1424);
  static const _border = Color(0x1AFFFFFF); // ~10% white
  static const _muted = Color(0x99FFFFFF); // ~60% white

  String? _referralPercentage;
  bool _isLoadingPercentage = true;
  List<FriendModel> _friends = [];
  bool _isLoadingFriends = true;

  @override
  void initState() {
    super.initState();
    _fetchReferralPercentage();
    _fetchFriends();
  }

  Future<void> _fetchReferralPercentage() async {
    try {
      final response = await ApiService.instance.getReferralScore();
      if (mounted && response.success && response.data != null) {
        setState(() {
          _referralPercentage = response.data!['value']?.toString();
          _isLoadingPercentage = false;
        });
      } else {
        if (mounted) setState(() => _isLoadingPercentage = false);
      }
    } catch (e) {
      debugPrint('Error fetching referral percentage: $e');
      if (mounted) setState(() => _isLoadingPercentage = false);
    }
  }

  Future<void> _fetchFriends() async {
    try {
      final response = await ApiService.instance.getReferrals();
      if (mounted && response.success && response.data != null) {
        final List<dynamic> dataList = response.data;
        final friends =
            dataList.map((json) => FriendModel.fromJson(json)).toList();
        setState(() {
          _friends = friends;
          _isLoadingFriends = false;
        });
      } else {
        if (mounted) setState(() => _isLoadingFriends = false);
      }
    } catch (e) {
      debugPrint('Error fetching friends: $e');
      if (mounted) setState(() => _isLoadingFriends = false);
    }
  }

  Future<void> _refresh() =>
      Future.wait([_fetchReferralPercentage(), _fetchFriends()]);

  void _copyCode(String code, AppLocalizations localizations) {
    HapticFeedback.lightImpact();
    Clipboard.setData(ClipboardData(text: code));
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(localizations.referralCodeCopied),
          behavior: SnackBarBehavior.floating,
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 90),
          backgroundColor: const Color(0xFF1E2B40),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final referralCode = userProvider.referralCode.toString();

        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFF07101E), Color(0xFF0A1628), Color(0xFF0F1D32)],
              stops: [0.0, 0.45, 1.0],
            ),
          ),
          child: SafeArea(
            bottom: false,
            child: RefreshIndicator(
              onRefresh: _refresh,
              color: _accent,
              backgroundColor: _surface,
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 100),
                children: [
                  // Header
                  Text(
                    localizations.friendsAndReferral,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    localizations.inviteFriendsEarnRewards,
                    style: const TextStyle(
                      color: _muted,
                      fontSize: 14,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 20),

                  _buildReferralCodeCard(referralCode, localizations),
                  const SizedBox(height: 28),

                  // Friends
                  _isLoadingFriends
                      ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 48),
                        child: Center(
                          child: SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(
                              color: _accent,
                              strokeWidth: 2,
                            ),
                          ),
                        ),
                      )
                      : FriendsListWidget(friends: _friends),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildReferralCodeCard(
    String referralCode,
    AppLocalizations localizations,
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            localizations.myReferralCode,
            style: const TextStyle(
              color: _muted,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 10),

          // Code + copy (the only copy action)
          Material(
            color: _surfaceInner,
            borderRadius: BorderRadius.circular(12),
            child: InkWell(
              borderRadius: BorderRadius.circular(12),
              onTap: TapSound.withSound(
                () => _copyCode(referralCode, localizations),
              ),
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _border),
                ),
                child: Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          referralCode,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 3,
                          ),
                        ),
                      ),
                      const Icon(
                        Icons.content_copy_outlined,
                        color: _accent,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Reward info
          SizedBox(
            height: 22,
            child:
                _isLoadingPercentage
                    ? const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: _accent,
                          strokeWidth: 2,
                        ),
                      ),
                    )
                    : Text(
                      _referralPercentage != null
                          ? localizations.getPercentFromScore(
                            _referralPercentage!,
                          )
                          : localizations.referralBenefitUnavailable,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
          ),
          const SizedBox(height: 16),

          // Share
          SizedBox(
            height: 46,
            child: FilledButton.icon(
              onPressed: TapSound.withSound(
                () => Share.share(
                  '${localizations.joinHuciUsingMyReferralCode} $referralCode',
                ),
              ),
              style: FilledButton.styleFrom(
                backgroundColor: _accent,
                foregroundColor: const Color(0xFF07101E),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                textStyle: const TextStyle(
                  fontFamily: AppTheme.fontFamily,
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                ),
              ),
              icon: const Icon(Icons.share_outlined, size: 18),
              label: Text(localizations.share),
            ),
          ),
        ],
      ),
    );
  }
}
