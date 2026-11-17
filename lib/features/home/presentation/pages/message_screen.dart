import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:telegram_bot/features/auth/presentation/pages/auth_screen.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/models/message_model.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/widgets/glass_icon_button.dart';
import '../widgets/message_card.dart';
import '../pages/message_detail_screen.dart';
import '../../../../core/utils/tap_sound.dart';

class MessagesScreen extends StatefulWidget {
  const MessagesScreen({super.key});

  @override
  State<MessagesScreen> createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> {
  List<MessageModel> _messages = [];
  bool _isLoading = true;
  bool _hasError = false;
  String _errorMessage = '';

  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 1), _loadMessages);
  }

  AppLocalizations get localizations {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    return AppLocalizations(currentLanguage);
  }

  Future<void> _loadMessages() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });

    try {
      final response = await ApiService.instance.getMessages();

      if (!mounted) return;

      if (response.statusCode == 401) {
        debugPrint('🔙 Redirecting to login due to expired token...');
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(
            builder: (context) => AuthScreen(),
          ), // Your login screen
          (route) => false,
        );
        return;
      }

      if (response.success) {
        final dataList = response.data;
        List<MessageModel> messages = [];

        if (dataList is List) {
          messages =
              (dataList as List)
                  .whereType<Map<String, dynamic>>()
                  .map((json) => MessageModel.fromJson(json))
                  .toList();
        }

        setState(() {
          _messages = messages;
          _isLoading = false;
        });

        _updateUnreadCount();
      } else {
        setState(() {
          _hasError = true;
          _errorMessage = response.message;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _errorMessage = 'Failed to load messages: $e';
        _isLoading = false;
      });
    }
  }

  Future<void> _updateUnreadCount() async {
    final response = await ApiService.instance.getUnreadMessageCount();

    if (response.success && response.data != null && mounted) {
      final count = response.data!['message_count'] ?? 0;
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      await userProvider.updateNotificationCount(count);
    }
  }

  Future<void> _markAsRead(int messageId) async {
    // Find the message
    final message = _messages.firstWhere((m) => m.id == messageId);

    // Navigate to detail screen
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MessageDetailScreen(message: message),
      ),
    );

    // Mark as read when returning from detail screen
    try {
      final response = await ApiService.instance.markMessageAsRead(
        messageId: messageId.toString(),
      );

      if (response.success && mounted) {
        setState(() {
          final index = _messages.indexWhere((m) => m.id == messageId);
          if (index != -1) {
            _messages[index] = MessageModel(
              id: _messages[index].id,
              sender: _messages[index].sender,
              subject: _messages[index].subject,
              content: _messages[index].content,
              createdAt: _messages[index].createdAt,
              isRead: true,
            );
          }
        });

        final userProvider = Provider.of<UserProvider>(context, listen: false);
        final currentUnread = _messages.where((m) => !m.isRead).length;
        await userProvider.updateNotificationCount(currentUnread);
      }
    } catch (e) {
      debugPrint('  Error marking message as read: $e');
    }
  }

  Future<void> _markAllAsRead() async {
    final unreadMessages = _messages.where((m) => !m.isRead).toList();

    for (var message in unreadMessages) {
      await _markAsRead(message.id);
    }

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.markAsRead),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    return Scaffold(
      backgroundColor: const Color(0xFF020617),
      body: Stack(
        children: [
          SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildPremiumHeader(context, localizations),
                _buildInfoBanner(localizations),
                const SizedBox(height: 24),
                Expanded(
                  child:
                      _isLoading
                          ? const Center(
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Color(0xFF00CED1),
                              ),
                            ),
                          )
                          : _hasError
                          ? _buildErrorView()
                          : _messages.isEmpty
                          ? _buildPremiumEmptyState(localizations)
                          : _buildMessagesList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumHeader(
    BuildContext context,
    AppLocalizations localizations,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          GlassIconButton(
            icon: Icons.arrow_back_ios_new,
            onTap: TapSound.withRequiredSound(() => Navigator.pop(context)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              localizations.messages,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          if (_messages.any((message) => !message.isRead))
            IconButton(
              tooltip: localizations.markAsRead,
              onPressed: TapSound.withSound(_markAllAsRead),
              icon: const Icon(
                Icons.done_all_rounded,
                color: Color(0xFF00CED1),
              ),
            ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF334155).withOpacity(0.5),
              ),
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF00CED1),
              size: 22,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBanner(AppLocalizations localizations) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            const Color(0xFF00CED1).withOpacity(0.1),
            const Color(0xFF3B82F6).withOpacity(0.05),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFF00CED1).withOpacity(0.2)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: const Color(0xFF00CED1).withOpacity(0.15),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.campaign_rounded,
              color: Color(0xFF00CED1),
              size: 20,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              localizations.messagesDescription,
              textDirection:
                  localizations.language == AppLanguage.fa
                      ? TextDirection.rtl
                      : TextDirection.ltr,
              style: const TextStyle(
                color: Color(0xFFCBD5E1),
                fontSize: 13,
                height: 1.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.error_outline, color: Colors.red, size: 64),
          const SizedBox(height: 16),
          Text(
            localizations.errorLoadingMessages,
            style: TextStyle(
              color: Colors.white.withOpacity(0.8),
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              _errorMessage,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.white.withOpacity(0.6),
                fontSize: 14,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: TapSound.withSound(_loadMessages),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00CED1),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              localizations.retry,
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPremiumEmptyState(AppLocalizations localizations) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0.8, end: 1.2),
            duration: const Duration(seconds: 2),
            curve: Curves.easeInOut,
            builder: (context, value, child) {
              return Transform.scale(scale: value, child: child);
            },
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [
                    const Color(0xFF00CED1).withOpacity(0.2),
                    const Color(0xFF00CED1).withOpacity(0),
                  ],
                ),
              ),
              child: Center(
                child: Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFF0F172A),
                    border: Border.all(
                      color: const Color(0xFF00CED1).withOpacity(0.5),
                      width: 2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF00CED1).withOpacity(0.3),
                        blurRadius: 20,
                        spreadRadius: 2,
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.mail_outline_rounded,
                    color: Color(0xFF00CED1),
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 32),
          Text(
            localizations.noMessages,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              localizations.noMessagesSubtitle,
              textAlign: TextAlign.center,
              textDirection:
                  localizations.language == AppLanguage.fa
                      ? TextDirection.rtl
                      : TextDirection.ltr,
              style: TextStyle(
                color: Colors.grey[500],
                fontSize: 13,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesList() {
    return RefreshIndicator(
      onRefresh: _loadMessages,
      color: const Color(0xFF00CED1),
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        itemCount: _messages.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final message = _messages[index];
          return MessageCard(
            message: message,
            onTap: TapSound.withRequiredSound(() => _markAsRead(message.id)),
          );
        },
      ),
    );
  }
}
