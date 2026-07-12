// // import 'dart:ui';
// // import 'package:flutter/material.dart';
// // import 'package:shared_preferences/shared_preferences.dart';
// // import '../../../auth/presentation/pages/auth_screen.dart';

// // class TopBar extends StatefulWidget {
// //   const TopBar({super.key});

// //   @override
// //   State<TopBar> createState() => _TopBarState();
// // }

// // class _TopBarState extends State<TopBar> {
// //   String _displayName = 'User';

// //   @override
// //   void initState() {
// //     super.initState();
// //     _loadUserData();
// //   }

// //   // Fetch the username or email from SharedPreferences
// //   Future<void> _loadUserData() async {
// //     final prefs = await SharedPreferences.getInstance();
// //     final username = prefs.getString('user_username') ?? '';
// //     final email = prefs.getString('user_email') ?? '';

// //     if (mounted) {
// //       setState(() {
// //         if (username.isNotEmpty && username != '-') {
// //           _displayName = username;
// //         } else if (email.isNotEmpty) {
// //           // Use email prefix if username is not available
// //           _displayName = email.split('@')[0];
// //         } else {
// //           _displayName = 'User';
// //         }
// //       });
// //     }
// //   }

// //   // Handle Logout
// //   // Show Logout Confirmation Dialog
// //   Future<void> _logout() async {
// //     // Show confirmation dialog
// //     final shouldLogout = await showDialog<bool>(
// //       context: context,
// //       builder:
// //           (context) => AlertDialog(
// //             backgroundColor: const Color(0xFF0f172a),
// //             shape: RoundedRectangleBorder(
// //               borderRadius: BorderRadius.circular(16),
// //             ),
// //             title: const Row(
// //               children: [
// //                 Icon(Icons.logout, color: Colors.redAccent),
// //                 SizedBox(width: 12),
// //                 Text('Logout', style: TextStyle(color: Colors.white)),
// //               ],
// //             ),
// //             content: const Text(
// //               'Are you sure you want to logout?',
// //               style: TextStyle(color: Colors.white70),
// //             ),
// //             actions: [
// //               TextButton(
// //                 onPressed: () => Navigator.pop(context, false),
// //                 child: const Text(
// //                   'Cancel',
// //                   style: TextStyle(color: Colors.white70),
// //                 ),
// //               ),
// //               ElevatedButton(
// //                 onPressed: () => Navigator.pop(context, true),
// //                 style: ElevatedButton.styleFrom(
// //                   backgroundColor: Colors.redAccent,
// //                   shape: RoundedRectangleBorder(
// //                     borderRadius: BorderRadius.circular(8),
// //                   ),
// //                 ),
// //                 child: const Text(
// //                   'Logout',
// //                   style: TextStyle(color: Colors.white),
// //                 ),
// //               ),
// //             ],
// //           ),
// //     );

// //     // If user confirmed, proceed with logout
// //     if (shouldLogout == true) {
// //       final prefs = await SharedPreferences.getInstance();

// //       // Save the user's language preference before clearing everything
// //       final savedLanguage = prefs.getString('app_language');

// //       await prefs.clear(); // Clears login status, user ID, etc.

// //       // Restore the language preference
// //       if (savedLanguage != null) {
// //         await prefs.setString('app_language', savedLanguage);
// //       }

// //       if (mounted) {
// //         // Navigate back to AuthScreen and clear the navigation stack
// //         Navigator.of(context).pushAndRemoveUntil(
// //           MaterialPageRoute(builder: (context) => const AuthScreen()),
// //           (route) => false,
// //         );
// //       }
// //     }
// //   }

// //   // Show the Profile Bottom Sheet
// //   void _showProfileSheet(BuildContext context) {
// //     showModalBottomSheet(
// //       context: context,
// //       backgroundColor: Colors.transparent,
// //       builder: (context) {
// //         return Container(
// //           padding: const EdgeInsets.all(24),
// //           decoration: const BoxDecoration(
// //             color: Color(0xFF0f172a),
// //             borderRadius: BorderRadius.only(
// //               topLeft: Radius.circular(24),
// //               topRight: Radius.circular(24),
// //             ),
// //             border: Border(top: BorderSide(color: Color(0xFF334155), width: 1)),
// //           ),
// //           child: Column(
// //             mainAxisSize: MainAxisSize.min,
// //             children: [
// //               // Large Avatar
// //               Container(
// //                 width: 70,
// //                 height: 70,
// //                 decoration: BoxDecoration(
// //                   shape: BoxShape.circle,
// //                   gradient: const LinearGradient(
// //                     colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
// //                   ),
// //                   border: Border.all(
// //                     color: Colors.white.withOpacity(0.2),
// //                     width: 2,
// //                   ),
// //                 ),
// //                 child: Center(
// //                   child: Text(
// //                     _displayName.isNotEmpty
// //                         ? _displayName[0].toUpperCase()
// //                         : 'U',
// //                     style: const TextStyle(
// //                       color: Colors.white,
// //                       fontSize: 28,
// //                       fontWeight: FontWeight.bold,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //               const SizedBox(height: 16),

// //               // Username
// //               Text(
// //                 _displayName,
// //                 style: const TextStyle(
// //                   color: Colors.white,
// //                   fontSize: 22,
// //                   fontWeight: FontWeight.bold,
// //                 ),
// //               ),
// //               const SizedBox(height: 24),

// //               // Menu Items
// //               _buildSheetItem(Icons.person_outline, 'Edit Profile'),
// //               _buildSheetItem(Icons.settings_outlined, 'Settings'),

// //               const Divider(color: Color(0xFF334155), height: 32),

// //               // Logout Button (Red)
// //               _buildSheetItem(Icons.logout, 'Logout', isLogout: true),
// //               const SizedBox(height: 16),
// //             ],
// //           ),
// //         );
// //       },
// //     );
// //   }

// //   Widget _buildSheetItem(IconData icon, String title, {bool isLogout = false}) {
// //     return InkWell(
// //       onTap: () {
// //         Navigator.pop(context); // Close the bottom sheet
// //         if (isLogout) {
// //           _logout();
// //         } else {
// //           debugPrint('$title tapped'); // Add your logic here later
// //         }
// //       },
// //       child: Padding(
// //         padding: const EdgeInsets.symmetric(vertical: 12),
// //         child: Row(
// //           children: [
// //             Icon(
// //               icon,
// //               color: isLogout ? Colors.redAccent : Colors.white70,
// //               size: 22,
// //             ),
// //             const SizedBox(width: 16),
// //             Text(
// //               title,
// //               style: TextStyle(
// //                 color: isLogout ? Colors.redAccent : Colors.white,
// //                 fontSize: 16,
// //                 fontWeight: FontWeight.w500,
// //               ),
// //             ),
// //           ],
// //         ),
// //       ),
// //     );
// //   }

// //   @override
// //   Widget build(BuildContext context) {
// //     return Container(
// //       margin: const EdgeInsets.symmetric(horizontal: 16),
// //       child: ClipRRect(
// //         borderRadius: BorderRadius.circular(14),
// //         child: BackdropFilter(
// //           filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
// //           child: Container(
// //             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
// //             decoration: BoxDecoration(
// //               color: const Color(0xFF0f172a).withOpacity(0.80),
// //               borderRadius: BorderRadius.circular(14),
// //               border: Border.all(
// //                 color: const Color(0xFF334155).withOpacity(0.45),
// //               ),
// //             ),
// //             child: Row(
// //               children: [
// //                 // Clickable Avatar
// //                 GestureDetector(
// //                   onTap: () => _showProfileSheet(context),
// //                   child: Container(
// //                     width: 34,
// //                     height: 34,
// //                     decoration: BoxDecoration(
// //                       shape: BoxShape.circle,
// //                       gradient: const LinearGradient(
// //                         begin: Alignment.topLeft,
// //                         end: Alignment.bottomRight,
// //                         colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
// //                       ),
// //                       border: Border.all(color: Colors.white.withOpacity(0.15)),
// //                     ),
// //                     child: Center(
// //                       // Shows the first letter of their username!
// //                       child: Text(
// //                         _displayName.isNotEmpty
// //                             ? _displayName[0].toUpperCase()
// //                             : 'U',
// //                         style: const TextStyle(
// //                           color: Colors.white,
// //                           fontSize: 16,
// //                           fontWeight: FontWeight.bold,
// //                         ),
// //                       ),
// //                     ),
// //                   ),
// //                 ),
// //                 const SizedBox(width: 10),
// //                 Expanded(
// //                   child: Column(
// //                     crossAxisAlignment: CrossAxisAlignment.start,
// //                     mainAxisSize: MainAxisSize.min,
// //                     children: [
// //                       // Dynamic Username instead of "loading..."
// //                       Text(
// //                         _displayName,
// //                         style: const TextStyle(
// //                           color: Color(0xFFF1F5F9),
// //                           fontSize: 14,
// //                           fontWeight: FontWeight.w600,
// //                           letterSpacing: -0.2,
// //                         ),
// //                         overflow: TextOverflow.ellipsis,
// //                       ),
// //                       const SizedBox(height: 2),
// //                       Row(
// //                         children: [
// //                           Container(
// //                             width: 6,
// //                             height: 6,
// //                             decoration: BoxDecoration(
// //                               shape: BoxShape.circle,
// //                               color: const Color(0xFF34D399),
// //                               boxShadow: [
// //                                 BoxShadow(
// //                                   color: const Color(
// //                                     0xFF34D399,
// //                                   ).withOpacity(0.4),
// //                                   blurRadius: 4,
// //                                 ),
// //                               ],
// //                             ),
// //                           ),
// //                           const SizedBox(width: 5),
// //                           const Text(
// //                             'Online',
// //                             style: TextStyle(
// //                               color: Color(0xFF64748B),
// //                               fontSize: 12,
// //                               fontWeight: FontWeight.w400,
// //                             ),
// //                           ),
// //                         ],
// //                       ),
// //                     ],
// //                   ),
// //                 ),
// //                 // Mail button
// //                 _TopBarIconButton(
// //                   icon: Icons.mail_rounded,
// //                   badgeCount: 1,
// //                   onTap: () => debugPrint('Mail tapped'),
// //                 ),
// //               ],
// //             ),
// //           ),
// //         ),
// //       ),
// //     );
// //   }
// // }

// // class _TopBarIconButton extends StatelessWidget {
// //   final IconData icon;
// //   final int badgeCount;
// //   final VoidCallback onTap;

// //   const _TopBarIconButton({
// //     required this.icon,
// //     required this.badgeCount,
// //     required this.onTap,
// //   });

// //   @override
// //   Widget build(BuildContext context) {
// //     return GestureDetector(
// //       onTap: onTap,
// //       child: Stack(
// //         clipBehavior: Clip.none,
// //         children: [
// //           Container(
// //             width: 40,
// //             height: 40,
// //             decoration: BoxDecoration(
// //               color: const Color(0xFF1e293b).withOpacity(0.8),
// //               borderRadius: BorderRadius.circular(12),
// //               border: Border.all(
// //                 color: const Color(0xFF334155).withOpacity(0.4),
// //               ),
// //             ),
// //             child: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
// //           ),
// //           if (badgeCount > 0)
// //             Positioned(
// //               right: -3,
// //               top: -3,
// //               child: Container(
// //                 width: 16,
// //                 height: 16,
// //                 decoration: BoxDecoration(
// //                   color: const Color(0xFFEF4444),
// //                   shape: BoxShape.circle,
// //                   border: Border.all(
// //                     color: const Color(0xFF0f172a),
// //                     width: 1.5,
// //                   ),
// //                   boxShadow: [
// //                     BoxShadow(
// //                       color: const Color(0xFFEF4444).withOpacity(0.4),
// //                       blurRadius: 6,
// //                     ),
// //                   ],
// //                 ),
// //                 child: Center(
// //                   child: Text(
// //                     '$badgeCount',
// //                     style: const TextStyle(
// //                       color: Colors.white,
// //                       fontSize: 9,
// //                       fontWeight: FontWeight.w700,
// //                     ),
// //                   ),
// //                 ),
// //               ),
// //             ),
// //         ],
// //       ),
// //     );
// //   }
// // }

// import 'dart:ui';
// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../auth/presentation/pages/auth_screen.dart';

// class TopBar extends StatefulWidget {
//   const TopBar({super.key});

//   @override
//   State<TopBar> createState() => _TopBarState();
// }

// class _TopBarState extends State<TopBar> {
//   String _displayName = 'User';
//   String _memberType = 'Public';
//   String _registerDate = '';
//   int _daysSinceSignup = 0;

//   @override
//   void initState() {
//     super.initState();
//     _loadUserData();
//   }

//   Future<void> _loadUserData() async {
//     final prefs = await SharedPreferences.getInstance();

//     final username = prefs.getString('user_username') ?? '';
//     final email = prefs.getString('user_email') ?? '';
//     final memberType = prefs.getString('user_member_type') ?? 'Public';
//     final registerDate = prefs.getString('user_register_date') ?? '';

//     // Calculate days since signup
//     int daysSince = 0;
//     if (registerDate.isNotEmpty) {
//       try {
//         // Parse date like "10 July 2026"
//         final parts = registerDate.split(' ');
//         if (parts.length == 3) {
//           final day = int.parse(parts[0]);
//           final month = _getMonthNumber(parts[1]);
//           final year = int.parse(parts[2]);

//           final signupDate = DateTime(year, month, day);
//           final now = DateTime.now();
//           final difference = now.difference(signupDate).inDays;
//           daysSince = difference.abs();
//         }
//       } catch (e) {
//         print('Error parsing date: $e');
//       }
//     }

//     if (mounted) {
//       setState(() {
//         // Priority: username > name > email prefix
//         if (username.isNotEmpty && username != '-') {
//           _displayName = username;
//         } else if (email.isNotEmpty) {
//           _displayName = email.split('@')[0];
//         } else {
//           _displayName = 'User';
//         }

//         _memberType = memberType;
//         _registerDate = registerDate;
//         _daysSinceSignup = daysSince;
//       });
//     }
//   }

//   int _getMonthNumber(String monthName) {
//     final months = {
//       'January': 1, 'February': 2, 'March': 3, 'April': 4,
//       'May': 5, 'June': 6, 'July': 7, 'August': 8,
//       'September': 9, 'October': 10, 'November': 11, 'December': 12,
//       'Jul': 7, // Short form
//     };
//     return months[monthName] ?? 1;
//   }

//   Future<void> _logout() async {
//     final shouldLogout = await showDialog<bool>(
//       context: context,
//       builder:
//           (context) => AlertDialog(
//             backgroundColor: const Color(0xFF0f172a),
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(16),
//             ),
//             title: const Row(
//               children: [
//                 Icon(Icons.logout, color: Colors.redAccent),
//                 SizedBox(width: 12),
//                 Text('Logout', style: TextStyle(color: Colors.white)),
//               ],
//             ),
//             content: const Text(
//               'Are you sure you want to logout?',
//               style: TextStyle(color: Colors.white70),
//             ),
//             actions: [
//               TextButton(
//                 onPressed: () => Navigator.pop(context, false),
//                 child: const Text(
//                   'Cancel',
//                   style: TextStyle(color: Colors.white70),
//                 ),
//               ),
//               ElevatedButton(
//                 onPressed: () => Navigator.pop(context, true),
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.redAccent,
//                   shape: RoundedRectangleBorder(
//                     borderRadius: BorderRadius.circular(8),
//                   ),
//                 ),
//                 child: const Text(
//                   'Logout',
//                   style: TextStyle(color: Colors.white),
//                 ),
//               ),
//             ],
//           ),
//     );

//     if (shouldLogout == true) {
//       final prefs = await SharedPreferences.getInstance();
//       final savedLanguage = prefs.getString('app_language');
//       await prefs.clear();
//       if (savedLanguage != null) {
//         await prefs.setString('app_language', savedLanguage);
//       }

//       if (mounted) {
//         Navigator.of(context).pushAndRemoveUntil(
//           MaterialPageRoute(builder: (context) => const AuthScreen()),
//           (route) => false,
//         );
//       }
//     }
//   }

//   void _showProfileSheet(BuildContext context) {
//     showModalBottomSheet(
//       context: context,
//       backgroundColor: Colors.transparent,
//       builder: (context) {
//         return Container(
//           padding: const EdgeInsets.all(24),
//           decoration: const BoxDecoration(
//             color: Color(0xFF0f172a),
//             borderRadius: BorderRadius.only(
//               topLeft: Radius.circular(24),
//               topRight: Radius.circular(24),
//             ),
//             border: Border(top: BorderSide(color: Color(0xFF334155), width: 1)),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               // Avatar
//               Container(
//                 width: 70,
//                 height: 70,
//                 decoration: BoxDecoration(
//                   shape: BoxShape.circle,
//                   gradient: const LinearGradient(
//                     colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
//                   ),
//                   border: Border.all(
//                     color: Colors.white.withOpacity(0.2),
//                     width: 2,
//                   ),
//                 ),
//                 child: Center(
//                   child: Text(
//                     _displayName.isNotEmpty
//                         ? _displayName[0].toUpperCase()
//                         : 'U',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 28,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 16),

//               // Username
//               Text(
//                 _displayName,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 22,
//                   fontWeight: FontWeight.bold,
//                 ),
//               ),
//               const SizedBox(height: 4),

//               // Member Type Badge
//               Container(
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 12,
//                   vertical: 4,
//                 ),
//                 decoration: BoxDecoration(
//                   color:
//                       _memberType == 'Public'
//                           ? const Color(0xFF00CED1).withOpacity(0.2)
//                           : _memberType == 'Developer'
//                           ? const Color(0xFFFF7043).withOpacity(0.2)
//                           : const Color(0xFFFFCA28).withOpacity(0.2),
//                   borderRadius: BorderRadius.circular(12),
//                   border: Border.all(
//                     color:
//                         _memberType == 'Public'
//                             ? const Color(0xFF00CED1)
//                             : _memberType == 'Developer'
//                             ? const Color(0xFFFF7043)
//                             : const Color(0xFFFFCA28),
//                   ),
//                 ),
//                 child: Text(
//                   _memberType,
//                   style: TextStyle(
//                     color:
//                         _memberType == 'Public'
//                             ? const Color(0xFF00CED1)
//                             : _memberType == 'Developer'
//                             ? const Color(0xFFFF7043)
//                             : const Color(0xFFFFCA28),
//                     fontSize: 12,
//                     fontWeight: FontWeight.w600,
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),

//               // Join Date & Days
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.center,
//                 children: [
//                   Icon(Icons.calendar_today, size: 12, color: Colors.white60),
//                   SizedBox(width: 4),
//                   Text(
//                     'Joined $_registerDate • $_daysSinceSignup days ago',
//                     style: TextStyle(color: Colors.white60, fontSize: 12),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 24),

//               // Menu Items
//               _buildSheetItem(Icons.person_outline, 'Edit Profile'),
//               _buildSheetItem(Icons.settings_outlined, 'Settings'),
//               const Divider(color: Color(0xFF334155), height: 32),
//               _buildSheetItem(Icons.logout, 'Logout', isLogout: true),
//               const SizedBox(height: 16),
//             ],
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildSheetItem(IconData icon, String title, {bool isLogout = false}) {
//     return InkWell(
//       onTap: () {
//         Navigator.pop(context);
//         if (isLogout) {
//           _logout();
//         }
//       },
//       child: Padding(
//         padding: const EdgeInsets.symmetric(vertical: 12),
//         child: Row(
//           children: [
//             Icon(
//               icon,
//               color: isLogout ? Colors.redAccent : Colors.white70,
//               size: 22,
//             ),
//             const SizedBox(width: 16),
//             Text(
//               title,
//               style: TextStyle(
//                 color: isLogout ? Colors.redAccent : Colors.white,
//                 fontSize: 16,
//                 fontWeight: FontWeight.w500,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(14),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//           child: Container(
//             padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//             decoration: BoxDecoration(
//               color: const Color(0xFF0f172a).withOpacity(0.80),
//               borderRadius: BorderRadius.circular(14),
//               border: Border.all(
//                 color: const Color(0xFF334155).withOpacity(0.45),
//               ),
//             ),
//             child: Row(
//               children: [
//                 GestureDetector(
//                   onTap: () => _showProfileSheet(context),
//                   child: Container(
//                     width: 34,
//                     height: 34,
//                     decoration: BoxDecoration(
//                       shape: BoxShape.circle,
//                       gradient: const LinearGradient(
//                         colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
//                       ),
//                       border: Border.all(color: Colors.white.withOpacity(0.15)),
//                     ),
//                     child: Center(
//                       child: Text(
//                         _displayName.isNotEmpty
//                             ? _displayName[0].toUpperCase()
//                             : 'U',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 16,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 10),
//                 Expanded(
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     mainAxisSize: MainAxisSize.min,
//                     children: [
//                       Text(
//                         _displayName,
//                         style: const TextStyle(
//                           color: Color(0xFFF1F5F9),
//                           fontSize: 14,
//                           fontWeight: FontWeight.w600,
//                         ),
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 2),
//                       Row(
//                         children: [
//                           Container(
//                             width: 6,
//                             height: 6,
//                             decoration: BoxDecoration(
//                               shape: BoxShape.circle,
//                               color: const Color(0xFF34D399),
//                               boxShadow: [
//                                 BoxShadow(
//                                   color: const Color(
//                                     0xFF34D399,
//                                   ).withOpacity(0.4),
//                                   blurRadius: 4,
//                                 ),
//                               ],
//                             ),
//                           ),
//                           const SizedBox(width: 5),
//                           Text(
//                             '$_daysSinceSignup days member',
//                             style: const TextStyle(
//                               color: Color(0xFF64748B),
//                               fontSize: 11,
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//                 _TopBarIconButton(
//                   icon: Icons.mail_rounded,
//                   badgeCount: 1,
//                   onTap: () => debugPrint('Mail tapped'),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _TopBarIconButton extends StatelessWidget {
//   final IconData icon;
//   final int badgeCount;
//   final VoidCallback onTap;

//   const _TopBarIconButton({
//     required this.icon,
//     required this.badgeCount,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: Stack(
//         clipBehavior: Clip.none,
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: const Color(0xFF1e293b).withOpacity(0.8),
//               borderRadius: BorderRadius.circular(12),
//               border: Border.all(
//                 color: const Color(0xFF334155).withOpacity(0.4),
//               ),
//             ),
//             child: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
//           ),
//           if (badgeCount > 0)
//             Positioned(
//               right: -3,
//               top: -3,
//               child: Container(
//                 width: 16,
//                 height: 16,
//                 decoration: BoxDecoration(
//                   color: const Color(0xFFEF4444),
//                   shape: BoxShape.circle,
//                   border: Border.all(
//                     color: const Color(0xFF0f172a),
//                     width: 1.5,
//                   ),
//                   boxShadow: [
//                     BoxShadow(
//                       color: const Color(0xFFEF4444).withOpacity(0.4),
//                       blurRadius: 6,
//                     ),
//                   ],
//                 ),
//                 child: Center(
//                   child: Text(
//                     '$badgeCount',
//                     style: const TextStyle(
//                       color: Colors.white,
//                       fontSize: 9,
//                       fontWeight: FontWeight.w700,
//                     ),
//                   ),
//                 ),
//               ),
//             ),
//         ],
//       ),
//     );
//   }
// }

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../auth/presentation/pages/auth_screen.dart';

class TopBar extends StatefulWidget {
  const TopBar({super.key});

  @override
  State<TopBar> createState() => _TopBarState();
}

class _TopBarState extends State<TopBar> {
  @override
  Widget build(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final displayName = userProvider.displayName;
        final daysMember = userProvider.daysSinceRegistration;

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
                      onTap: () => _showProfileSheet(context, userProvider),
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
                              Text(
                                '$daysMember days member',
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
                    _TopBarIconButton(
                      icon: Icons.mail_rounded,
                      badgeCount: userProvider.notificationCount,
                      onTap: () => debugPrint('Mail tapped'),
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

  void _showProfileSheet(BuildContext context, UserProvider userProvider) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildProfileSheet(userProvider),
    );
  }

  Widget _buildProfileSheet(UserProvider userProvider) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        color: Color(0xFF0f172a),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        border: Border(top: BorderSide(color: Color(0xFF334155), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Avatar
          Container(
            width: 70,
            height: 70,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
              ),
              border: Border.all(
                color: Colors.white.withOpacity(0.2),
                width: 2,
              ),
            ),
            child: Center(
              child: Text(
                userProvider.displayName.isNotEmpty
                    ? userProvider.displayName[0].toUpperCase()
                    : 'U',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Username
          Text(
            userProvider.displayName,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),

          // Member Type Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: _getMemberTypeColor(
                userProvider.memberType,
              ).withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: _getMemberTypeColor(userProvider.memberType),
              ),
            ),
            child: Text(
              userProvider.memberType,
              style: TextStyle(
                color: _getMemberTypeColor(userProvider.memberType),
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(height: 8),

          // Join Date
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_today, size: 12, color: Colors.white60),
              SizedBox(width: 4),
              Text(
                'Joined ${userProvider.daysSinceRegistration} days ago',
                style: TextStyle(color: Colors.white60, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Menu Items
          _buildSheetItem(Icons.person_outline, 'Edit Profile'),
          _buildSheetItem(Icons.settings_outlined, 'Settings'),
          const Divider(color: Color(0xFF334155), height: 32),
          _buildSheetItem(
            Icons.logout,
            'Logout',
            isLogout: true,
            userProvider: userProvider,
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Color _getMemberTypeColor(String memberType) {
    switch (memberType.toLowerCase()) {
      case 'public':
        return const Color(0xFF00CED1);
      case 'developer':
        return const Color(0xFFFF7043);
      case 'producer':
        return const Color(0xFFFFCA28);
      default:
        return const Color(0xFF00CED1);
    }
  }

  Widget _buildSheetItem(
    IconData icon,
    String title, {
    bool isLogout = false,
    UserProvider? userProvider,
  }) {
    return InkWell(
      onTap: () {
        Navigator.pop(context);
        if (isLogout && userProvider != null) {
          _logout(userProvider);
        }
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            Icon(
              icon,
              color: isLogout ? Colors.redAccent : Colors.white70,
              size: 22,
            ),
            const SizedBox(width: 16),
            Text(
              title,
              style: TextStyle(
                color: isLogout ? Colors.redAccent : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _logout(UserProvider userProvider) async {
    final shouldLogout = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF0f172a),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Row(
              children: [
                Icon(Icons.logout, color: Colors.redAccent),
                SizedBox(width: 12),
                Text('Logout', style: TextStyle(color: Colors.white)),
              ],
            ),
            content: const Text(
              'Are you sure you want to logout?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white70),
                ),
              ),
              ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.redAccent,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                child: const Text(
                  'Logout',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
    );

    if (shouldLogout == true) {
      await userProvider.logout();
      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthScreen()),
          (route) => false,
        );
      }
    }
  }
}

class _TopBarIconButton extends StatelessWidget {
  final IconData icon;
  final int badgeCount;
  final VoidCallback onTap;

  const _TopBarIconButton({
    required this.icon,
    required this.badgeCount,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF1e293b).withOpacity(0.8),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF334155).withOpacity(0.4),
              ),
            ),
            child: Icon(icon, color: const Color(0xFF94A3B8), size: 20),
          ),
          if (badgeCount > 0)
            Positioned(
              right: -3,
              top: -3,
              child: Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444),
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: const Color(0xFF0f172a),
                    width: 1.5,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFFEF4444).withOpacity(0.4),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: Center(
                  child: Text(
                    '$badgeCount',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
