import 'package:flutter/material.dart';

class AccountTypeSelector extends StatelessWidget {
  final String selectedType;
  final ValueChanged<String> onSelected;

  const AccountTypeSelector({
    super.key,
    required this.selectedType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: const Color(0xFF1A2E2A),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          const Expanded(
            flex: 2,
            child: Text(
              'Type of Account:',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Row(
              children: [
                Expanded(
                  child: _AccountTypeButton(
                    label: 'Public',
                    borderColor: const Color(0xFF00BCD4),
                    isSelected: selectedType == 'Public',
                    onTap: () => onSelected('Public'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _AccountTypeButton(
                    label: 'Developer',
                    borderColor: const Color(0xFF4CAF50),
                    isSelected: selectedType == 'Developer',
                    onTap: () => onSelected('Developer'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _AccountTypeButton(
                    label: 'Producer',
                    borderColor: const Color(0xFF9C27B0),
                    isSelected: selectedType == 'Producer',
                    onTap: () => onSelected('Producer'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AccountTypeButton extends StatelessWidget {
  final String label;
  final Color borderColor;
  final bool isSelected;
  final VoidCallback onTap;

  const _AccountTypeButton({
    required this.label,
    required this.borderColor,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          border: Border.all(color: borderColor, width: isSelected ? 2 : 1.5),
          borderRadius: BorderRadius.circular(8),
          color:
              isSelected ? borderColor.withOpacity(0.15) : Colors.transparent,
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: borderColor.withOpacity(isSelected ? 1 : 0.8),
              fontSize: 13, // Base size, will scale down if needed
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }
}
