import 'package:airline_luggage_app/providers/luggage_provider.dart';
import 'package:airline_luggage_app/screens/bag_items_screen.dart';
import 'package:airline_luggage_app/screens/add_bag_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class MyBagsScreen extends StatelessWidget {
  const MyBagsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LuggageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("My Bags", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
        leading: const BackButton(color: Colors.black),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle, color: Color(0xFFFF9F43), size: 30),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AddBagScreen()),
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: provider.isLoading 
              ? const Center(child: CircularProgressIndicator())
              : provider.bags.isEmpty 
                  ? _buildEmptyState()
                  : ListView.builder(
                      padding: const EdgeInsets.all(20),
                      itemCount: provider.bags.length,
                      itemBuilder: (context, index) {
                        final bag = provider.bags[index];
                        return _buildBagCard(context, bag);
                      },
                    ),
          ),
          _buildAllowanceFooter(provider),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.inventory_2_outlined, size: 60, color: Colors.grey),
          SizedBox(height: 10),
          Text("No bags registered yet.", style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildBagCard(BuildContext context, Bag bag) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BagItemsScreen(bag: bag),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 15),
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF9F43),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.luggage, color: Colors.white, size: 35),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(bag.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.bold, fontSize: 18)),
                      Text("Limit: ${bag.weightLimit} ${bag.weightUnit}",
                          style: const TextStyle(color: Colors.grey, fontSize: 13)),
                    ],
                  ),
                ),
                // Dynamic Weight Display: Shows current total relative to the bag's capacity
                Text("${bag.totalWeight.toStringAsFixed(1)} / ${bag.weightLimit} ${bag.weightUnit}",
                    style: const TextStyle(
                        color: Color(0xFFFF9F43),
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ],
            ),
            const Divider(height: 25),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.ios_share, color: Color(0xFF4A69E2), size: 20),
                const SizedBox(width: 25),
                GestureDetector(
                  onTap: () => _showDeleteDialog(context, bag),
                  child: const Icon(Icons.delete_outline, color: Color(0xFF4A69E2), size: 22),
                ),
              ],
            )
          ],
        ),
      ),
    );
  }

  void _showDeleteDialog(BuildContext context, Bag bag) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text("Remove Bag"),
        content: Text("Delete '${bag.name}'? This will also remove all items inside."),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await context.read<LuggageProvider>().removeBag(bag.id);
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text("Remove", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildAllowanceFooter(LuggageProvider provider) {
    double progress = provider.totalCheckedWeight / provider.allowance;
    return Container(
      padding: const EdgeInsets.all(20),
      margin: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      decoration: BoxDecoration(
          color: const Color(0xFFF0F4FF),
          borderRadius: BorderRadius.circular(25)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total Checked Weight",
                  style: TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF4A4A4A))),
              Text("${provider.totalCheckedWeight.toStringAsFixed(1)} kg",
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, color: Color(0xFFFF9F43), fontSize: 16)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress.clamp(0.0, 1.0),
              minHeight: 10,
              backgroundColor: Colors.white,
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF9F43)),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Global Allowance: ${provider.allowance} kg", style: const TextStyle(fontSize: 12, color: Colors.grey)),
              Text("${(progress * 100).toInt()}% Used", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF4A69E2))),
            ],
          )
        ],
      ),
    );
  }
}