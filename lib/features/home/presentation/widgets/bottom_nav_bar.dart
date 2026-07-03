import 'package:flutter/material.dart';

class BottomNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onTapped;

  const BottomNavBar({
    super.key,
    required this.selectedIndex,
    required this.onTapped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF162236),
        border: Border(
          top: BorderSide(color: const Color(0xFF2A3A50), width: 1),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _NavItem(
            icon: Icons.home,
            label: 'Home',
            isSelected: selectedIndex == 0,
            onTap: () => onTapped(0),
          ),
          _NavItem(
            icon: Icons.school,
            label: 'BasicPrinciple',
            isSelected: selectedIndex == 1,
            onTap: () => onTapped(1),
          ),
          _NavItem(
            icon: Icons.group,
            label: 'Friends',
            isSelected: selectedIndex == 2,
            onTap: () => onTapped(2),
          ),
          _NavItem(
            icon: Icons.trending_up,
            label: 'Incomes',
            isSelected: selectedIndex == 3,
            onTap: () => onTapped(3),
          ),
          _NavItem(
            icon: Icons.book_rounded,
            label: "Guide",
            isSelected: selectedIndex == 4,
            onTap: () => onTapped(4),
          ),
          _NavItem(
            icon: Icons.info_outline,
            label: 'Info',
            isSelected: selectedIndex == 5,
            onTap: () => onTapped(5),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isSelected ? const Color(0xFF64B5F6) : Colors.white54,
            size: 24,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              color: isSelected ? const Color(0xFF64B5F6) : Colors.white54,
              fontSize: 11,
              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
