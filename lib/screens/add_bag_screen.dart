import 'package:airline_luggage_app/providers/luggage_provider.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

class AddBagScreen extends StatefulWidget {
  const AddBagScreen({super.key});

  @override
  State<AddBagScreen> createState() => _AddBagScreenState();
}

class _AddBagScreenState extends State<AddBagScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _modelController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  final TextEditingController _placeController = TextEditingController();
  
  final TextEditingController _widthController = TextEditingController(text: "0.0");
  final TextEditingController _heightController = TextEditingController(text: "0.0");
  final TextEditingController _depthController = TextEditingController(text: "0.0");

  bool isKg = true;
  bool isCm = true;
  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 14));

  @override
  void dispose() {
    _nameController.dispose();
    _modelController.dispose();
    _weightController.dispose();
    _placeController.dispose();
    _widthController.dispose();
    _heightController.dispose();
    _depthController.dispose();
    super.dispose();
  }

  Future<void> _pickDate(BuildContext context, bool isStart) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStart ? startDate : endDate,
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 3650)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF4A69E2),
              onPrimary: Colors.white,
              onSurface: Colors.black,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        if (isStart) {
          startDate = picked;
          if (endDate.isBefore(startDate)) {
            endDate = startDate.add(const Duration(days: 1));
          }
        } else {
          endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        leading: const BackButton(color: Colors.black),
        title: const Text("Add New Bag", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        child: Column(
          children: [
            const SizedBox(height: 10),
            const CircleAvatar(
              radius: 50,
              backgroundColor: Color(0xFFFF9F43),
              child: Icon(Icons.luggage, color: Colors.white, size: 50),
            ),
            const SizedBox(height: 15),
            const Text(
              "Enter the details of your luggage to\ntrack its weight and location",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 25),
            
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFFF0F4FF),
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLabel("Bag Name"),
                  _buildTextField(_nameController, "e.g. Blue Samsonite", Icons.label_important),
                  
                  _buildLabel("Model Number (Optional)"),
                  _buildTextField(_modelController, "e.g. 123-X", Icons.label_important),
                  
                  _buildToggleHeader("Bag Empty Weight", isKg, ["kg", "lbs"], (val) => setState(() => isKg = val)),
                  _buildTextField(_weightController, "0.0", Icons.scale, isNumber: true),
                  
                  _buildToggleHeader("Dimensions (Optional)", isCm, ["cm", "in"], (val) => setState(() => isCm = val)),
                  _buildDimensionsRow(),
                  
                  const SizedBox(height: 20),
                  _buildLabel("Place of Travel (Optional)"),
                  _buildTextField(_placeController, "e.g. Paris, France", Icons.location_on),
                  
                  const SizedBox(height: 10),
                  _buildDateRow(),
                ],
              ),
            ),
            const SizedBox(height: 25),
            _buildSaveButton(context),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }


  Widget _buildLabel(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 8, top: 10),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF4A4A4A))),
  );

  Widget _buildToggleHeader(String title, bool state, List<String> options, Function(bool) onChanged) => Padding(
    padding: const EdgeInsets.only(top: 10, bottom: 8),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Color(0xFF4A4A4A))),
        Container(
          decoration: BoxDecoration(color: const Color(0xFF4A69E2), borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              _toggleBtn(options[0], state, () => onChanged(true)),
              _toggleBtn(options[1], !state, () => onChanged(false)),
            ],
          ),
        )
      ],
    ),
  );

  Widget _toggleBtn(String text, bool active, VoidCallback onTap) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: active ? const Color(0xFF5C78FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
    ),
  );

  Widget _buildTextField(TextEditingController controller, String hint, IconData icon, {bool isNumber = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: TextField(
      controller: controller,
      keyboardType: isNumber ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      decoration: InputDecoration(
        prefixIcon: Icon(icon, color: const Color(0xFFFF9F43), size: 22),
        hintText: hint,
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(25), borderSide: BorderSide.none),
      ),
    ),
  );

  Widget _buildDimensionsRow() => Row(
    mainAxisAlignment: MainAxisAlignment.spaceBetween,
    children: [
      _dimItem("Width", _widthController),
      _dimItem("Height", _heightController),
      _dimItem("Depth", _depthController),
    ],
  );

  Widget _dimItem(String label, TextEditingController controller) => Column(
    children: [
      Text(label, style: const TextStyle(color: Colors.black45, fontSize: 12)),
      const SizedBox(height: 6),
      Container(
        width: 80,
        decoration: BoxDecoration(color: const Color(0xFFFFEBD6), borderRadius: BorderRadius.circular(12)),
        child: TextField(
          controller: controller,
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          style: const TextStyle(color: Color(0xFFFF9F43), fontWeight: FontWeight.bold),
          decoration: const InputDecoration(border: InputBorder.none),
        ),
      )
    ],
  );

  Widget _buildDateRow() => Row(
    children: [
      Expanded(child: _datePickerBox("Start", startDate, true)),
      const SizedBox(width: 15),
      Expanded(child: _datePickerBox("End", endDate, false)),
    ],
  );

  Widget _datePickerBox(String label, DateTime date, bool isStart) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: () => _pickDate(context, isStart),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20)),
          child: Row(
            children: [
              const Icon(Icons.calendar_today, color: Color(0xFFFF9F43), size: 18),
              const SizedBox(width: 8),
              Text(DateFormat('MMM dd, yyyy').format(date), style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
            ],
          ),
        ),
      )
    ],
  );

  Widget _buildSaveButton(BuildContext context) => SizedBox(
    width: double.infinity,
    height: 55,
    child: ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF4A69E2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      ),
 
onPressed: () {
  if (_nameController.text.trim().isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please enter a bag name")));
    return;
  }

  final capacity = double.tryParse(_weightController.text) ?? 23.0; 
  final provider = Provider.of<LuggageProvider>(context, listen: false);
  
  provider.addBag(Bag(
    id: DateTime.now().millisecondsSinceEpoch.toString(),
    name: _nameController.text.trim(),
    model: _modelController.text.trim(),
    weightLimit: capacity,
    emptyWeight: 0.0, 
    weightUnit: isKg ? 'kg' : 'lbs',
    place: _placeController.text.trim(),
    start: startDate,
    end: endDate,
  ));
  
  Navigator.pop(context);
},
      child: const Text("Save Bag", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
    ),
  );
}