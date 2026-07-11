// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import '../../../../core/localization/app_localizations.dart';

// class WelcomeOverlay extends StatefulWidget {
//   final AppLanguage language;
//   final ValueChanged<AppLanguage> onLanguageChanged;
//   final VoidCallback onClose;

//   const WelcomeOverlay({
//     super.key,
//     required this.language,
//     required this.onLanguageChanged,
//     required this.onClose,
//   });

//   @override
//   State<WelcomeOverlay> createState() => _WelcomeOverlayState();
// }

// class _WelcomeOverlayState extends State<WelcomeOverlay> {
//   bool _dontShowAgain = false;
//   late AppLanguage _currentLanguage;

//   @override
//   void initState() {
//     super.initState();
//     _currentLanguage = widget.language;
//   }

//   AppLocalizations get _loc => AppLocalizations.of(_currentLanguage);

//   bool get _isRtl => _currentLanguage == AppLanguage.fa;

//   TextDirection get _textDirection =>
//       _isRtl ? TextDirection.rtl : TextDirection.ltr;

//   CrossAxisAlignment get _crossAlign =>
//       _isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start;

//   @override
//   Widget build(BuildContext context) {
//     return Directionality(
//       textDirection: _textDirection,
//       child: Dialog(
//         backgroundColor: Colors.transparent,
//         insetPadding: const EdgeInsets.all(16),
//         child: Container(
//           constraints: const BoxConstraints(maxHeight: 650),
//           decoration: BoxDecoration(
//             gradient: const LinearGradient(
//               begin: Alignment.topLeft,
//               end: Alignment.bottomRight,
//               colors: [Color(0xFF0A1628), Color(0xFF0D1B2A), Color(0xFF1A1040)],
//             ),
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: const Color(0xFF2979FF), width: 2),
//           ),
//           child: Column(
//             mainAxisSize: MainAxisSize.min,
//             children: [
//               _buildHeader(),
//               _buildLanguageToggle(),
//               _buildImage(),
//               _buildContent(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Widget _buildHeader() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(16),
//       decoration: const BoxDecoration(
//         gradient: LinearGradient(
//           colors: [Color(0xFF2979FF), Color(0xFF7C4DFF)],
//         ),
//         borderRadius: BorderRadius.only(
//           topLeft: Radius.circular(18),
//           topRight: Radius.circular(18),
//         ),
//       ),
//       child: Row(
//         children: [
//           const Icon(Icons.celebration, color: Colors.white, size: 28),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Text(
//               _loc.welcomeTitle,
//               style: const TextStyle(
//                 color: Colors.white,
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.close, color: Colors.white),
//             onPressed: _handleClose,
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildLanguageToggle() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.center,
//         textDirection: TextDirection.ltr,
//         children: AppLanguage.values.map((lang) {
//           final isSelected = _currentLanguage == lang;
//           return Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 4),
//             child: GestureDetector(
//               onTap: () async {
//                 setState(() => _currentLanguage = lang);
//                 widget.onLanguageChanged(lang);
//                 final prefs = await SharedPreferences.getInstance();
//                 await prefs.setString('app_language', lang.code);
//               },
//               child: AnimatedContainer(
//                 duration: const Duration(milliseconds: 200),
//                 padding: const EdgeInsets.symmetric(
//                   horizontal: 16,
//                   vertical: 8,
//                 ),
//                 decoration: BoxDecoration(
//                   color:
//                       isSelected
//                           ? const Color(0xFF2979FF)
//                           : const Color(0xFF162236),
//                   borderRadius: BorderRadius.circular(8),
//                   border: Border.all(
//                     color:
//                         isSelected
//                             ? const Color(0xFF2979FF)
//                             : const Color(0xFF2A3A50),
//                   ),
//                 ),
//                 child: Text(
//                   lang.label,
//                   style: TextStyle(
//                     color: isSelected ? Colors.white : Colors.white54,
//                     fontSize: 13,
//                     fontWeight:
//                         isSelected ? FontWeight.bold : FontWeight.normal,
//                   ),
//                 ),
//               ),
//             ),
//           );
//         }).toList(),
//       ),
//     );
//   }

//   Widget _buildImage() {
//     return Container(
//       height: 200,
//       width: double.infinity,
//       margin: const EdgeInsets.symmetric(horizontal: 16),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         boxShadow: [
//           BoxShadow(
//             color: const Color(0xFF2979FF).withOpacity(0.3),
//             blurRadius: 15,
//             spreadRadius: 2,
//           ),
//         ],
//       ),
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(12),
//         child: Image.asset(
//           _loc.guideImagePath,
//           fit: BoxFit.cover,
//           errorBuilder: (context, error, stackTrace) {
//             return Container(
//               color: const Color(0xFF162236),
//               child: const Center(
//                 child: Icon(
//                   Icons.image_not_supported,
//                   color: Colors.white54,
//                   size: 60,
//                 ),
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }

//   Widget _buildContent() {
//     return Expanded(
//       child: Container(
//         width: double.infinity,
//         padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
//         decoration: const BoxDecoration(
//           color: Color(0xFF162236),
//           borderRadius: BorderRadius.only(
//             bottomLeft: Radius.circular(18),
//             bottomRight: Radius.circular(18),
//           ),
//         ),
//         child: SingleChildScrollView(
//           child: Column(
//             crossAxisAlignment: _crossAlign,
//             children: [
//               Text(
//                 _loc.guideText,
//                 style: const TextStyle(
//                   color: Colors.white,
//                   fontSize: 13,
//                   height: 1.6,
//                 ),
//               ),
//               const SizedBox(height: 16),
//               Row(
//                 children: [
//                   Checkbox(
//                     value: _dontShowAgain,
//                     onChanged: (value) {
//                       setState(() => _dontShowAgain = value ?? false);
//                     },
//                     activeColor: const Color(0xFF2979FF),
//                   ),
//                   Expanded(
//                     child: Text(
//                       _loc.dontShowAgain,
//                       style: const TextStyle(
//                         color: Colors.white70,
//                         fontSize: 13,
//                       ),
//                     ),
//                   ),
//                 ],
//               ),
//               const SizedBox(height: 8),
//               SizedBox(
//                 width: double.infinity,
//                 child: ElevatedButton(
//                   onPressed: _handleClose,
//                   style: ElevatedButton.styleFrom(
//                     backgroundColor: const Color(0xFF2979FF),
//                     foregroundColor: Colors.white,
//                     padding: const EdgeInsets.symmetric(vertical: 12),
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(10),
//                     ),
//                   ),
//                   child: Text(
//                     _loc.gotIt,
//                     style: const TextStyle(
//                       fontSize: 16,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//               ),
//               const SizedBox(height: 8),
//             ],
//           ),
//         ),
//       ),
//     );
//   }

//   Future<void> _handleClose() async {
//     if (_dontShowAgain) {
//       final prefs = await SharedPreferences.getInstance();
//       await prefs.setBool('show_welcome_overlay', false);
//     }
//     widget.onClose();
//   }
// }

import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/localization/app_localizations.dart';

class WelcomeOverlay extends StatefulWidget {
  final AppLanguage language;
  final ValueChanged<AppLanguage> onLanguageChanged;
  final VoidCallback onClose;

  const WelcomeOverlay({
    super.key,
    required this.language,
    required this.onLanguageChanged,
    required this.onClose,
  });

  @override
  State<WelcomeOverlay> createState() => _WelcomeOverlayState();
}

class _WelcomeOverlayState extends State<WelcomeOverlay>
    with SingleTickerProviderStateMixin {
  bool _dontShowAgain = false;
  late AppLanguage _currentLanguage;
  late final AnimationController _animController;
  late final Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _currentLanguage = widget.language;
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    _scaleAnim = CurvedAnimation(
      parent: _animController,
      curve: Curves.easeOutBack,
    );
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  AppLocalizations get _loc => AppLocalizations.of(_currentLanguage);
  bool get _isRtl => _currentLanguage == AppLanguage.fa;
  TextDirection get _textDirection =>
      _isRtl ? TextDirection.rtl : TextDirection.ltr;
  CrossAxisAlignment get _crossAlign =>
      _isRtl ? CrossAxisAlignment.end : CrossAxisAlignment.start;

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: _textDirection,
      child: Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(20),
        child: ScaleTransition(
          scale: _scaleAnim,
          child: Container(
            constraints: const BoxConstraints(maxHeight: 620),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFF0E1628), Color(0xFF0A1020)],
              ),
              borderRadius: BorderRadius.circular(22),
              border: Border.all(
                color: const Color(0xFF2A3A5C).withOpacity(0.6),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.5),
                  blurRadius: 40,
                  spreadRadius: 8,
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildHeader(),
                  _buildLanguageToggle(),
                  _buildImage(),
                  _buildContent(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.3),
            blurRadius: 16,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.celebration_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _loc.welcomeTitle,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.3,
              ),
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: _handleClose,
              child: Container(
                padding: const EdgeInsets.all(6),
                child: Icon(
                  Icons.close_rounded,
                  color: Colors.white.withOpacity(0.7),
                  size: 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLanguageToggle() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        textDirection: TextDirection.ltr,
        children:
            AppLanguage.values.map((lang) {
              final isSelected = _currentLanguage == lang;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: GestureDetector(
                  onTap: () async {
                    setState(() => _currentLanguage = lang);
                    widget.onLanguageChanged(lang);
                    final prefs = await SharedPreferences.getInstance();
                    await prefs.setString('app_language', lang.code);
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? const Color(0xFF2563EB).withOpacity(0.2)
                              : const Color(0xFF131B2E),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color:
                            isSelected
                                ? const Color(0xFF3B82F6).withOpacity(0.5)
                                : const Color(0xFF1E293B),
                      ),
                    ),
                    child: Text(
                      lang.label,
                      style: TextStyle(
                        color:
                            isSelected
                                ? const Color(0xFF93C5FD)
                                : const Color(0xFF64748B),
                        fontSize: 13,
                        fontWeight:
                            isSelected ? FontWeight.w600 : FontWeight.w400,
                      ),
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildImage() {
    return Container(
      height: 190,
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF1E293B)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF2563EB).withOpacity(0.1),
            blurRadius: 20,
            spreadRadius: 0,
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(13),
        child: Image.asset(
          _loc.guideImagePath,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return Container(
              color: const Color(0xFF131B2E),
              child: Center(
                child: Icon(
                  Icons.image_not_supported_rounded,
                  color: const Color(0xFF334155),
                  size: 48,
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildContent() {
    return Expanded(
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.only(top: 12),
        padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
        decoration: BoxDecoration(
          color: const Color(0xFF0C1424).withOpacity(0.8),
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(22),
            bottomRight: Radius.circular(22),
          ),
          border: Border(
            top: BorderSide(color: const Color(0xFF1E293B).withOpacity(0.5)),
          ),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: _crossAlign,
            children: [
              Text(
                _loc.guideText,
                style: const TextStyle(
                  color: Color(0xFFCBD5E1),
                  fontSize: 13.5,
                  height: 1.65,
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 16),
              // Don't show again
              GestureDetector(
                onTap: () => setState(() => _dontShowAgain = !_dontShowAgain),
                child: Row(
                  children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      width: 20,
                      height: 20,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(5),
                        color:
                            _dontShowAgain
                                ? const Color(0xFF2563EB)
                                : Colors.transparent,
                        border: Border.all(
                          color:
                              _dontShowAgain
                                  ? const Color(0xFF3B82F6)
                                  : const Color(0xFF475569),
                          width: 1.5,
                        ),
                      ),
                      child:
                          _dontShowAgain
                              ? const Icon(
                                Icons.check_rounded,
                                size: 14,
                                color: Colors.white,
                              )
                              : null,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        _loc.dontShowAgain,
                        style: const TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              // CTA button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _handleClose,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 13),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(11),
                    ),
                  ),
                  child: Text(
                    _loc.gotIt,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.2,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 6),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _handleClose() async {
    if (_dontShowAgain) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('show_welcome_overlay', false);
    }
    await _animController.reverse();
    widget.onClose();
  }
}
