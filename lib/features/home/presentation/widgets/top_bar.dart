// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../../../../core/localization/app_language.dart';
// import '../../../../core/localization/app_localizations.dart';
// import '../../../../core/providers/user_provider.dart';
// import 'profile_bottom_sheet.dart';
// import 'top_bar_icon_button.dart';
// import '../pages/message_screen.dart';

// class TopBar extends StatelessWidget {
//   final AppLanguage language;

//   const TopBar({super.key, this.language = AppLanguage.en});

//   @override
//   Widget build(BuildContext context) {
//     final localizations = AppLocalizations(language);

//     return Consumer<UserProvider>(
//       builder: (context, userProvider, child) {
//         final displayName = userProvider.displayName;
//         final registerDate = userProvider.registerDateTime;

//         return Container(
//           margin: const EdgeInsets.symmetric(horizontal: 16),
//           child: ClipRRect(
//             borderRadius: BorderRadius.circular(14),
//             child: BackdropFilter(
//               filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//               child: Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 12,
//                 ),
//                 decoration: BoxDecoration(
//                   color: const Color(0xFF0f172a).withOpacity(0.80),
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(
//                     color: const Color(0xFF334155).withOpacity(0.45),
//                   ),
//                 ),
//                 child: Row(
//                   children: [
//                     GestureDetector(
//                       onTap: () => ProfileBottomSheet.show(context),
//                       child: Container(
//                         width: 34,
//                         height: 34,
//                         decoration: BoxDecoration(
//                           shape: BoxShape.circle,
//                           gradient: const LinearGradient(
//                             colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
//                           ),
//                           border: Border.all(
//                             color: Colors.white.withOpacity(0.15),
//                           ),
//                         ),
//                         child: Center(
//                           child: Text(
//                             displayName.isNotEmpty
//                                 ? displayName[0].toUpperCase()
//                                 : 'U',
//                             style: const TextStyle(
//                               color: Colors.white,
//                               fontSize: 16,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                       ),
//                     ),
//                     const SizedBox(width: 10),
//                     Expanded(
//                       child: Column(
//                         crossAxisAlignment: CrossAxisAlignment.start,
//                         mainAxisSize: MainAxisSize.min,
//                         children: [
//                           Text(
//                             localizations.memberSinceDate(registerDate),
//                             style: const TextStyle(
//                               color: Color(0xFF64748B),
//                               fontSize: 11,
//                             ),
//                           ),
//                           const SizedBox(height: 2),
//                           Row(
//                             children: [
//                               Container(
//                                 width: 6,
//                                 height: 6,
//                                 decoration: BoxDecoration(
//                                   shape: BoxShape.circle,
//                                   color: const Color(0xFF34D399),
//                                   boxShadow: [
//                                     BoxShadow(
//                                       color: const Color(
//                                         0xFF34D399,
//                                       ).withOpacity(0.4),
//                                       blurRadius: 4,
//                                     ),
//                                   ],
//                                 ),
//                               ),
//                               const SizedBox(width: 5),
//                               Text(
//                                 localizations.memberSinceDate(registerDate),
//                                 style: const TextStyle(
//                                   color: Color(0xFF64748B),
//                                   fontSize: 11,
//                                 ),
//                               ),
//                             ],
//                           ),
//                         ],
//                       ),
//                     ),
//                     TopBarIconButton(
//                       icon: Icons.mail_rounded,
//                       badgeCount: userProvider.notificationCount,
//                       onTap: () {
//                         Navigator.push(
//                           context,
//                           MaterialPageRoute(
//                             builder:
//                                 (context) => MessagesScreen(language: language),
//                           ),
//                         );
//                       },
//                     ),
//                   ],
//                 ),
//               ),
//             ),
//           ),
//         );
//       },
//     );
//   }
// }

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/localization/app_language.dart';
import '../../../../core/localization/app_localizations.dart';
import '../../../../core/providers/user_provider.dart';
import 'profile_bottom_sheet.dart';
import 'top_bar_icon_button.dart';
import '../pages/message_screen.dart';

class TopBar extends StatelessWidget {
  final AppLanguage language;

  const TopBar({super.key, this.language = AppLanguage.en});

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations(language);

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final displayName = userProvider.displayName;
        final registerDate = userProvider.registerDateTime;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF0f172a).withOpacity(0.80),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF334155).withOpacity(0.45),
                  ),
                ),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => ProfileBottomSheet.show(context),
                      child: Container(
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                          ),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.15),
                          ),
                        ),
                        child: Center(
                          child: Text(
                            displayName.isNotEmpty
                                ? displayName[0].toUpperCase()
                                : 'U',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // FIX: Show username here, not date
                          Text(
                            displayName,
                            style: const TextStyle(
                              color: Color(0xFFF1F5F9),
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: const Color(0xFF34D399),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(
                                        0xFF34D399,
                                      ).withOpacity(0.4),
                                      blurRadius: 4,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 5),
                              // FIX: Show registration date here
                              Text(
                                registerDate != null
                                    ? _formatDate(registerDate)
                                    : '',
                                style: const TextStyle(
                                  color: Color(0xFF64748B),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    TopBarIconButton(
                      icon: Icons.mail_rounded,
                      badgeCount: userProvider.notificationCount,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder:
                                (context) => MessagesScreen(language: language),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return 'Member since ${date.day} ${months[date.month - 1]} ${date.year}';
  }
}
