import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:telegram_bot/core/models/membership_type.dart';
import 'package:telegram_bot/features/home/presentation/pages/membership_page.dart';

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

  void handleTap(BuildContext context, String label) {
    if (label == 'Developer') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => const MembershipPage(
                membershipType: MembershipType.developer,
              ),
        ),
      );
    } else if (label == 'Producer') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) =>
                  const MembershipPage(membershipType: MembershipType.producer),
        ),
      );
    } else {
      onSelected(label);
    }
  }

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
                        onTap: () => handleTap(context, type.label),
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
