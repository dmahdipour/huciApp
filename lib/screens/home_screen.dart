import 'package:flutter/material.dart';
import '../widgets/top_bar.dart';
import '../widgets/account_type_selector.dart';
import '../widgets/hu_logo.dart';
import '../widgets/token_card.dart';
import '../widgets/play_button.dart';
import '../widgets/action_buttons.dart';
import '../widgets/humans_cipher_banner.dart';
import '../widgets/bottom_nav_bar.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _selectedAccountType = 'Public';

  void _onBottomNavTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _onAccountTypeSelected(String type) {
    setState(() => _selectedAccountType = type);
  }

  @override
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0A1628), Color(0xFF0D1B2A), Color(0xFF1A1040)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              const TopBar(),
              const SizedBox(height: 6), // Reduced
              AccountTypeSelector(
                selectedType: _selectedAccountType,
                onSelected: _onAccountTypeSelected,
              ),
              const SizedBox(height: 8), // Reduced
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    mainAxisAlignment:
                        MainAxisAlignment.center, // Centers content vertically
                    children: [
                      const HULogo(),
                      const SizedBox(height: 8),
                      Container(
                        height: 3,
                        width: 80,
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFF00E5FF), Color(0xFF2979FF)],
                          ),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const TokenCard(), // Now smaller (see below)
                      const SizedBox(height: 12),
                      const PlayButton(), // Now smaller (see below)
                      const SizedBox(height: 8),
                      const Text(
                        'Score:',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const ActionButtons(),
                      const SizedBox(height: 10),
                      const HumansCipherBanner(), // Now smaller (see below)
                    ],
                  ),
                ),
              ),
              BottomNavBar(
                selectedIndex: _selectedIndex,
                onTapped: _onBottomNavTapped,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
