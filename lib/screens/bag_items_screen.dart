import 'package:airline_luggage_app/screens/add_item_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/luggage_provider.dart';

class BagItemsScreen extends StatefulWidget {
  final Bag bag;

  const BagItemsScreen({super.key, required this.bag});

  @override
  State<BagItemsScreen> createState() => _BagItemsScreenState();
}

class _BagItemsScreenState extends State<BagItemsScreen> {
  @override
  Widget build(BuildContext context) {
   
    final provider = Provider.of<LuggageProvider>(context);
    
  
    final liveBag = provider.bags.firstWhere(
      (b) => b.id == widget.bag.id,
      orElse: () => widget.bag,
    );

   
    double totalItemsWeight = liveBag.items.fold(0, (sum, item) => sum + (item.weight * item.quantity));
    double totalBagWeight = liveBag.emptyWeight + totalItemsWeight;

   
    bool isNearLimit = totalBagWeight >= (liveBag.weightLimit - 1.0);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        title: Text(liveBag.name, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        actions: [
          IconButton(
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => AddItemScreen(bagId: liveBag.id),
                ),
              );
            
            },
            icon: const Icon(Icons.add_circle, color: Color(0xFFFF9F43), size: 35),
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: Column(
        children: [
         
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Row(
              children: [
                _buildHeaderStat("Total Weight", "${liveBag.weightLimit.toStringAsFixed(1)} Kg", Icons.scale),
                const SizedBox(width: 15),
                _buildHeaderStat("Items Total", "${totalItemsWeight.toStringAsFixed(1)} Kg", Icons.shopping_bag_outlined),
              ],
            ),
          ),

         
          if (isNearLimit)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: _buildWarningBox(totalBagWeight, liveBag.weightLimit),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(20, 25, 20, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text("Item List", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(color: const Color(0xFFFF9F43), borderRadius: BorderRadius.circular(20)),
                  child: Text("${liveBag.items.length} Items", style: const TextStyle(color: Colors.white, fontSize: 12)),
                ),
              ],
            ),
          ),

        
          Expanded(
            child: liveBag.items.isEmpty 
              ? const Center(child: Text("No items added yet.", style: TextStyle(color: Colors.grey)))
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  itemCount: liveBag.items.length,
                  itemBuilder: (context, index) => _buildItemCard(liveBag.items[index]),
                ),
          ),
        ],
      ),
    );
  }

  Widget _buildWarningBox(double currentWeight, double limit) {
    double remaining = limit - currentWeight;
    bool isOver = remaining < 0;

    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: !isOver ? const Color(0xFFFFEBEB) : Colors.red.shade50,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.red.shade100),
      ),
      child: Row(
        children: [
          Icon(Icons.warning_rounded, color: Colors.red.shade700, size: 30),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(!isOver ? "Near Weight Limit" : "Overweight", 
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red.shade900)),
                Text(
                  isOver 
                    ? "Warning: You have exceeded the ${limit}kg limit for this bag!" 
                    : "This bag is ${remaining.toStringAsFixed(1)}kg away from its ${limit}kg limit.",
                  style: const TextStyle(fontSize: 11, color: Colors.black54),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeaderStat(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: const Color(0xFF4A69E2),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFFFF9F43).withOpacity(0.8),
              child: Icon(icon, color: Colors.white, size: 20),
            ),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white, fontSize: 14)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }

  Widget _buildItemCard(BagItem item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10)],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: const Color(0xFFFF9F43), borderRadius: BorderRadius.circular(10)),
            child: Icon(item.icon, color: Colors.white, size: 30),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                Text(item.category, style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: const Icon(Icons.delete_outline, color: Color(0xFF4A69E2), size: 22),
                onPressed: () async {
                
                  await context.read<LuggageProvider>().removeItem(item.id);
               
                },
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  border: Border.all(color: const Color(0xFFFF9F43).withOpacity(0.5)),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text("${(item.weight * item.quantity).toStringAsFixed(1)} kg", 
                  style: const TextStyle(color: Color(0xFFFF9F43), fontSize: 12, fontWeight: FontWeight.bold)),
              ),
            ],
          ),
        ],
      ),
    );
  }
}