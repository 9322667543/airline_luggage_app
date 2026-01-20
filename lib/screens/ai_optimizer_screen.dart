import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/luggage_provider.dart';

class AiWeightOptimizerScreen extends StatelessWidget {
  const AiWeightOptimizerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<LuggageProvider>(context);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text("AI Weight Optimizer", style: TextStyle(fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.white,
        elevation: 0,
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(30),
          child: _buildIssueBadge(provider.suggestions.length),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _sectionHeader("Bag Status", "${provider.totalBags} Bags Checked"),
        
            ...provider.bags.map((bag) => _buildStatusCard(bag)),
            
            const SizedBox(height: 30),
            _sectionHeader("AI Suggestions", null),
          
            if (provider.suggestions.isEmpty)
              const Center(child: Text("All bags are within limits! ✨"))
            else
              ...provider.suggestions.map((s) => _buildSuggestionCard(context, s)),
            
            const SizedBox(height: 30),
            _buildProjectedSummary(provider),
          ],
        ),
      ),
    );
  }

  Widget _buildIssueBadge(int count) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: const Color(0xFFFFEBEB), borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.warning_amber_rounded, color: Colors.red, size: 16),
          const SizedBox(width: 6),
          Text("$count Issues Detected", style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 12)),
        ],
      ),
    );
  }


Widget _buildStatusCard(Bag bag) {
  double limit = bag.weightLimit; 
  double progress = (bag.totalWeight / limit).clamp(0.0, 1.0);
  bool isOver = bag.totalWeight > limit;

  return Column(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(bag.name, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text("${bag.totalWeight.toStringAsFixed(1)} / ${limit}kg", 
               style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
      const SizedBox(height: 12),
      LinearProgressIndicator(
        value: progress,
        color: isOver ? Colors.red : const Color(0xFF4A69E2),
        backgroundColor: Colors.grey.shade100,
        minHeight: 8,
      ),
    ],
  );
}

  Widget _buildSuggestionCard(BuildContext context, Map<String, dynamic> s) {
    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Row(
            children: [
              const CircleAvatar(backgroundColor: Color(0xFFFF9F43), child: Icon(Icons.swap_horiz, color: Colors.white)),
              const SizedBox(width: 12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  const Text("Redistribute Weight", style: TextStyle(fontWeight: FontWeight.bold)),
                  Text("Move ${s['itemName']} (${s['itemWeight']}kg) from ${s['from']} to ${s['to']}",
                      style: const TextStyle(fontSize: 11, color: Colors.black54)),
                ]),
              ),
              _badge("Save \$${s['savings']} Fees", Colors.green),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _actionButton("Move Item", const Color(0xFF4A69E2), Colors.white),
              _actionButton("Ignore", Colors.white, const Color(0xFF4A69E2)),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildProjectedSummary(LuggageProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: const Color(0xFFFFEBD6), borderRadius: BorderRadius.circular(20)),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text("Projected Weight", style: TextStyle(fontWeight: FontWeight.bold)),
                Text("${(provider.totalCheckedWeight - 1.7).toStringAsFixed(1)}kg (-1.7kg)", style: const TextStyle(color: Colors.green, fontSize: 12)),
              ]),
              const Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
                Text("EST. Fees", style: TextStyle(color: Colors.grey, fontSize: 10)),
                Text("\$0.00", style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
              ]),
            ],
          ),
          const SizedBox(height: 15),
          SizedBox(
            width: double.infinity,
            height: 55,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF4A69E2), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
              onPressed: () {},
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 10),
                  Text("Apply All Changes", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                ],
              ),
            ),
          )
        ],
      ),
    );
  }

 
  Widget _sectionHeader(String title, String? sub) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
      Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      if (sub != null) _badge(sub, const Color(0xFFFF9F43)),
    ]),
  );

  Widget _badge(String text, Color color) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(15), border: Border.all(color: color.withOpacity(0.5))),
    child: Text(text, style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
  );

  Widget _actionButton(String text, Color bg, Color textCol) => Expanded(
    child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 5),
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFF4A69E2))),
      child: Center(child: Text(text, style: TextStyle(color: textCol, fontWeight: FontWeight.bold))),
    ),
  );
}