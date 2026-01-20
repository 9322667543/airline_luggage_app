import 'package:flutter/material.dart';

Widget _buildBottomNav(int index) {
  return Container(
    height: 85,
    decoration: const BoxDecoration(color: Color(0xFF4A69E2), borderRadius: BorderRadius.vertical(top: Radius.circular(30))),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        const Icon(Icons.auto_awesome, color: Colors.white70),
        Container(padding: const EdgeInsets.all(12), decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle), child: const Icon(Icons.home, color: Color(0xFFFF9F43), size: 30)),
        const Icon(Icons.person, color: Colors.white70),
      ],
    ),
  );
}