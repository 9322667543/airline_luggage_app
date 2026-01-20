import 'package:airline_luggage_app/providers/luggage_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'add_bag_screen.dart';
import 'my_bags_screen.dart';
import 'ai_optimizer_screen.dart'; // Ensure this is imported for the sparkle icon

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Access the provider to get dynamic bag and item counts
    final provider = Provider.of<LuggageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      body: provider.isLoading 
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF4A69E2)))
          : SingleChildScrollView(
              child: Column(
                children: [
                  _buildHeader(),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      children: [
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            // Dynamically displays the count of bags from the local database
                            _statCard("Total Bags", provider.totalBags.toString(), Icons.luggage),
                            const SizedBox(width: 15),
                            // Dynamically displays the sum of items across all bags
                            _statCard("Active Items", provider.activeItems.toString(), Icons.list_alt),
                          ],
                        ),
                        const SizedBox(height: 30),
                        _buildOvalHero(),
                        const SizedBox(height: 30),
                        _actionTile("Add New Bag", "Register a new item to track", Icons.add, () {
                          Navigator.push(context, MaterialPageRoute(builder: (c) => const AddBagScreen()));
                        }),
                        const SizedBox(height: 15),
                        _actionTile("View All Bags", "Manage your inventory", null, () {
                          Navigator.push(context, MaterialPageRoute(builder: (c) => const MyBagsScreen()));
                        }, iconLeading: Icons.list),
                      ],
                    ),
                  ),
                ],
              ),
            ),
      bottomNavigationBar: _buildBottomNav(context),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 30),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(40)),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 10)],
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Hello, Traveler", style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF4A4A4A))),
          Text("Good Morning", style: TextStyle(fontSize: 18, color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _statCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF4A69E2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            CircleAvatar(backgroundColor: const Color(0xFFFF9F43), child: Icon(icon, color: Colors.white)),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 16)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildOvalHero() {
    return Image.asset(
      'assets/images/airline.png',
      fit: BoxFit.cover,
    );
  }

  Widget _actionTile(String title, String sub, IconData? icon, VoidCallback onTap, {IconData? iconLeading}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: Row(
          children: [
            if (iconLeading != null) ...[
              Icon(iconLeading, color: const Color(0xFFFF9F43), size: 30),
              const SizedBox(width: 15),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                  Text(sub, style: const TextStyle(color: Colors.grey)),
                ],
              ),
            ),
            if (icon != null) CircleAvatar(backgroundColor: const Color(0xFFFF9F43), child: Icon(icon, color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context) {
    return Container(
      height: 85,
      decoration: const BoxDecoration(
        color: Color(0xFF4A69E2),
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          // Sparkle Icon: Integrated with AI Weight Optimizer
          IconButton(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const AiWeightOptimizerScreen())),
            icon: const Icon(Icons.auto_awesome, color: Colors.white70),
          ),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: const Icon(Icons.home, color: Color(0xFFFF9F43), size: 30),
          ),
          const Icon(Icons.person, color: Colors.white70),
        ],
      ),
    );
  }
}