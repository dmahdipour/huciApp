import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/models/friend_model.dart';
import '../../../../core/localization/app_localizations.dart';
import '../widgets/friends_list_widget.dart';

class FriendsScreen extends StatefulWidget {
  const FriendsScreen({super.key});

  @override
  State<FriendsScreen> createState() => _FriendsScreenState();
}

class _FriendsScreenState extends State<FriendsScreen> {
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
            child: Column(
              children: [
                // Header (Fixed)
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.friendsAndReferral,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        localizations.inviteFriendsEarnRewards,
                        style: const TextStyle(
                          color: Colors.white70,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),

                // Scrollable Content (Referral Card + Friends List)
                Expanded(
                  child:
                      _isLoadingFriends
                          ? const Center(
                            child: CircularProgressIndicator(
                              color: Color(0xFF80DEEA),
                            ),
                          )
                          : SingleChildScrollView(
                            padding: const EdgeInsets.symmetric(horizontal: 16),
                            child: Column(
                              children: [
                                // Referral Code Card
                                _buildReferralCodeCard(
                                  referralCode,
                                  localizations,
                                ),
                                const SizedBox(height: 24),

                                // Friends List
                                FriendsListWidget(friends: _friends),
                                const SizedBox(
                                  height: 80,
                                ), // Space for bottom nav
                              ],
                            ),
                          ),
                ),
              ],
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
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF2D4A2D),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFF4A7C4E).withOpacity(0.5),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1B3A1B),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  localizations.myReferralCode,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              IconButton(
                icon: const Icon(
                  Icons.copy,
                  color: Color(0xFF80DEEA),
                  size: 20,
                ),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: referralCode));
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(localizations.referralCodeCopied),
                      backgroundColor: const Color(0xFF4A7C4E),
                      duration: const Duration(seconds: 2),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.share,
                  color: Color(0xFF80DEEA),
                  size: 20,
                ),
                onPressed: () {
                  Share.share(
                    '${localizations.joinHuciUsingMyReferralCode} $referralCode',
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1B3A1B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF4A7C4E).withOpacity(0.3),
              ),
            ),
            child: Text(
              referralCode,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 24,
                fontWeight: FontWeight.bold,
                letterSpacing: 2.0,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 20),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 16),
            decoration: BoxDecoration(
              color: const Color(0xFF1B3A1B).withOpacity(0.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child:
                _isLoadingPercentage
                    ? const Center(
                      child: SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          color: Color(0xFF80DEEA),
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
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
          ),
        ],
      ),
    );
  }
}
