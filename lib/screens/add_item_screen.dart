import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/luggage_provider.dart';

class AddItemScreen extends StatefulWidget {
  final String bagId; 

  const AddItemScreen({super.key, required this.bagId});

  @override
  State<AddItemScreen> createState() => _AddItemScreenState();
}

class _AddItemScreenState extends State<AddItemScreen> {
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  final _descController = TextEditingController();
  
  int _quantity = 1;
  String _selectedCategory = "Electronics";
  final List<String> _categories = ["Clothing", "Electronics", "Toiletries", "Documents"];

 
  IconData _getIconForCategory(String category) {
    switch (category) {
      case "Clothing": return Icons.checkroom;
      case "Electronics": return Icons.laptop;
      case "Toiletries": return Icons.sanitizer;
      case "Documents": return Icons.description;
      default: return Icons.inventory_2_outlined;
    }
  }

  void _fillFromSuggestion(String name, double weight, String category) {
    setState(() {
      _nameController.text = name;
      _weightController.text = weight.toString();
      _selectedCategory = category;
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _weightController.dispose();
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        title: const Text("Add New Item", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildLabel("Item Name"),
            _buildNameField(),
            const SizedBox(height: 20),
            _buildAiSection(),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(child: _buildWeightSection()),
                const SizedBox(width: 20),
                _buildQuantitySection(),
              ],
            ),
            const SizedBox(height: 20),
            _buildLabel("Description (Optional)"),
            _buildDescriptionField(),
            const SizedBox(height: 20),
            _buildLabel("Category"),
            _buildCategoryChips(),
            const SizedBox(height: 30),
            _buildAddButton(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- UI Components with Dynamic Logic ---

  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
  );

  Widget _buildNameField() => TextField(
    controller: _nameController,
    decoration: InputDecoration(
      hintText: "e.g. Laptop, Jacket",
      prefixIcon: const Icon(Icons.label, color: Color(0xFFFF9F43)),
      suffixIcon: const Icon(Icons.search),
      filled: true,
      fillColor: const Color(0xFFF0F4FF),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
    ),
  );

  Widget _buildAiSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text("AI Suggestion", style: TextStyle(fontWeight: FontWeight.bold)),
          _badge("Aito-detected"),
        ],
      ),
      const SizedBox(height: 10),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _aiCard("Laptop", Icons.laptop, 2.0, "Electronics"),
          _aiCard("Shoes", Icons.directions_walk, 0.8, "Clothing"),
          _aiCard("Camera", Icons.camera_alt, 1.2, "Electronics"),
          _aiCard("Toiletries", Icons.sanitizer, 0.5, "Toiletries"),
        ],
      ),
    ],
  );

  Widget _aiCard(String label, IconData icon, double weight, String cat) => GestureDetector(
    onTap: () => _fillFromSuggestion(label, weight, cat),
    child: Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(15)),
          child: Icon(icon, color: const Color(0xFF4A69E2), size: 30),
        ),
        const SizedBox(height: 5),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    ),
  );

  Widget _buildWeightSection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text("Weight (kg)", style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      TextField(
        controller: _weightController,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          prefixIcon: const Icon(Icons.scale, color: Color(0xFFFF9F43)),
          hintText: "0.0",
          suffixText: "kg",
          filled: true,
          fillColor: const Color(0xFFF0F4FF),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(30), borderSide: BorderSide.none),
        ),
      ),
    ],
  );

  Widget _buildQuantitySection() => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const Text("Quantity", style: TextStyle(fontWeight: FontWeight.bold)),
      const SizedBox(height: 10),
      Container(
        decoration: BoxDecoration(color: const Color(0xFFF0F4FF), borderRadius: BorderRadius.circular(30)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(onPressed: () => setState(() => _quantity > 1 ? _quantity-- : null), icon: const Icon(Icons.remove, color: Colors.orange)),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
              decoration: const BoxDecoration(color: Color(0xFFFF9F43)),
              child: Text("$_quantity", style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
            IconButton(onPressed: () => setState(() => _quantity++), icon: const Icon(Icons.add, color: Colors.orange)),
          ],
        ),
      ),
    ],
  );

  Widget _buildDescriptionField() => TextField(
    controller: _descController,
    maxLines: 4,
    decoration: InputDecoration(
      hintText: "Add details about contents...",
      suffixIcon: const Icon(Icons.mic, color: Colors.orange),
      filled: true,
      fillColor: const Color(0xFFF0F4FF),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: BorderSide.none),
    ),
  );

  Widget _buildCategoryChips() => Wrap(
    spacing: 10,
    children: _categories.map((cat) {
      bool isSelected = _selectedCategory == cat;
      return ChoiceChip(
        label: Text(cat),
        selected: isSelected,
        onSelected: (selected) => setState(() => _selectedCategory = cat),
        selectedColor: const Color(0xFFFF9F43),
        labelStyle: TextStyle(color: isSelected ? Colors.white : Colors.black),
        backgroundColor: const Color(0xFFF0F4FF),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20), side: BorderSide.none),
      );
    }).toList(),
  );

  Widget _buildAddButton(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4A69E2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
      onPressed: () async {
        if(_nameController.text.trim().isNotEmpty) {
           final newItem = BagItem(
            id: DateTime.now().millisecondsSinceEpoch.toString(), // Persistent ID
            name: _nameController.text.trim(),
            weight: double.tryParse(_weightController.text) ?? 0.0,
            quantity: _quantity,
            category: _selectedCategory,
            icon: _getIconForCategory(_selectedCategory), // Dynamic Icon Mapping
          );
          
          // Persistence: Save to SQLite through Provider
          await context.read<LuggageProvider>().addItemToBag(widget.bagId, newItem);
          if (mounted) Navigator.pop(context);
        } else {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter an item name")));
        }
      },
      child: const Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text("Add Item to Bag", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
          SizedBox(width: 10),
          Icon(Icons.luggage, color: Colors.white),
        ],
      ),
    ),
  );

  Widget _badge(String text) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
    decoration: BoxDecoration(color: const Color(0xFFFF9F43), borderRadius: BorderRadius.circular(20)),
    child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 10)),
  );
}