import 'package:flutter/material.dart';

class TopBar extends StatelessWidget {
  const TopBar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFF162236),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF2A3A50), width: 1),
      ),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              const Text(
                "loading...",
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(width: 20),
              const Text(
                "Joined",
                style: TextStyle(color: Colors.white54, fontSize: 14),
              ),
            ],
          ),
          Row(
            children: [
              // muted sound icon
              // Container(
              //   width: 40,
              //   height: 40,
              //   decoration: BoxDecoration(
              //     shape: BoxShape.circle,
              //     border: Border.all(color: Colors.redAccent, width: 2),
              //   ),
              //   child: const Icon(
              //     Icons.volume_off,
              //     color: Colors.redAccent,
              //     size: 20,
              //   ),
              // ),
              const SizedBox(width: 16),
              Stack(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFF1A3A6A),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: const Icon(
                      Icons.mail,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  Positioned(
                    right: -4,
                    top: -4,
                    child: Container(
                      width: 18,
                      height: 18,
                      decoration: const BoxDecoration(
                        color: Colors.red,
                        shape: BoxShape.circle,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
