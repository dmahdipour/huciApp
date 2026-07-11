// import 'package:flutter/material.dart';

// class AccountTypeSelector extends StatelessWidget {
//   final String selectedType;
//   final ValueChanged<String> onSelected;

//   const AccountTypeSelector({
//     super.key,
//     required this.selectedType,
//     required this.onSelected,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       margin: const EdgeInsets.symmetric(horizontal: 12),
//       decoration: BoxDecoration(
//         color: const Color(0xFF1A2E2A),
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Row(
//         children: [
//           const Expanded(
//             flex: 2,
//             child: Text(
//               'Type of Account:',
//               style: TextStyle(
//                 color: Colors.white,
//                 fontSize: 14,
//                 fontWeight: FontWeight.bold,
//               ),
//             ),
//           ),
//           Expanded(
//             flex: 3,
//             child: Row(
//               children: [
//                 Expanded(
//                   child: _AccountTypeButton(
//                     label: 'Public',
//                     borderColor: const Color(0xFF00BCD4),
//                     isSelected: selectedType == 'Public',
//                     onTap: () => onSelected('Public'),
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: _AccountTypeButton(
//                     label: 'Developer',
//                     borderColor: const Color(0xFF4CAF50),
//                     isSelected: selectedType == 'Developer',
//                     onTap: () => onSelected('Developer'),
//                   ),
//                 ),
//                 const SizedBox(width: 6),
//                 Expanded(
//                   child: _AccountTypeButton(
//                     label: 'Producer',
//                     borderColor: const Color(0xFF9C27B0),
//                     isSelected: selectedType == 'Producer',
//                     onTap: () => onSelected('Producer'),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// class _AccountTypeButton extends StatelessWidget {
//   final String label;
//   final Color borderColor;
//   final bool isSelected;
//   final VoidCallback onTap;

//   const _AccountTypeButton({
//     required this.label,
//     required this.borderColor,
//     required this.isSelected,
//     required this.onTap,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return GestureDetector(
//       onTap: onTap,
//       child: AnimatedContainer(
//         duration: const Duration(milliseconds: 200),
//         padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
//         decoration: BoxDecoration(
//           border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
//           borderRadius: BorderRadius.circular(10),
//           color:
//               isSelected
//                   ? borderColor.withOpacity(0.25)
//                   : const Color(0xFF1A2E2A).withOpacity(0.5),
//           boxShadow:
//               isSelected
//                   ? [
//                     BoxShadow(
//                       color: borderColor.withOpacity(0.3),
//                       blurRadius: 8,
//                       spreadRadius: 1,
//                     ),
//                   ]
//                   : null,
//         ),
//         child: FittedBox(
//           fit: BoxFit.scaleDown,
//           child: Text(
//             label,
//             textAlign: TextAlign.center,
//             style: TextStyle(
//               color: isSelected ? Colors.white : borderColor.withOpacity(0.7),
//               fontSize: 13,
//               fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
//               letterSpacing: 0.3,
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

import 'dart:ui';
import 'package:flutter/material.dart';

class AccountTypeSelector extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String> onSelected;

  const AccountTypeSelector({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  static const _types = [
    _AccType('Public', Color(0xFF06B6D4), Icons.public_rounded),
    _AccType('Developer', Color(0xFF22C55E), Icons.code_rounded),
    _AccType('Producer', Color(0xFFA855F7), Icons.auto_awesome_rounded),
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
          child: Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: const Color(0xFF0f172a).withOpacity(0.65),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: const Color(0xFF334155).withOpacity(0.4),
              ),
            ),
            child: Row(
              children:
                  _types.map((type) {
                    final isSelected = selectedType == type.label;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => onSelected(type.label),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutCubic,
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(10),
                            color:
                                isSelected
                                    ? type.color.withOpacity(0.15)
                                    : Colors.transparent,
                            border: Border.all(
                              color:
                                  isSelected
                                      ? type.color.withOpacity(0.5)
                                      : Colors.transparent,
                              width: 1,
                            ),
                            boxShadow:
                                isSelected
                                    ? [
                                      BoxShadow(
                                        color: type.color.withOpacity(0.12),
                                        blurRadius: 12,
                                        spreadRadius: 0,
                                      ),
                                    ]
                                    : null,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                type.icon,
                                size: 14,
                                color:
                                    isSelected
                                        ? type.color
                                        : const Color(0xFF64748B),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                type.label,
                                style: TextStyle(
                                  color:
                                      isSelected
                                          ? type.color
                                          : const Color(0xFF64748B),
                                  fontSize: 12.5,
                                  fontWeight:
                                      isSelected
                                          ? FontWeight.w600
                                          : FontWeight.w400,
                                  letterSpacing: 0.1,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
            ),
          ),
        ),
      ),
    );
  }
}

class _AccType {
  final String label;
  final Color color;
  final IconData icon;
  const _AccType(this.label, this.color, this.icon);
}
