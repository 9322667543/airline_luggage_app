import 'package:flutter/material.dart';
import '../services/database_service.dart';

class BagItem {
  final String id;
  final String name;
  final String category;
  final double weight;
  final int quantity;
  final IconData icon;

  BagItem({required this.id, required this.name, required this.category, required this.weight, this.quantity = 1, required this.icon});
}

class Bag {
  final String id;
  final String name;
  final String? model;
  final double weightLimit; 
  final double emptyWeight;
  final String weightUnit;
  final String? place;
  final DateTime start;
  final DateTime end;
  final List<BagItem> items = [];

  Bag({
    required this.id, 
    required this.name, 
    this.model, 
    required this.weightLimit, 
    required this.weightUnit, 
    this.emptyWeight = 0.0,
    this.place, 
    required this.start, 
    required this.end
  });

 
  double get totalWeight => emptyWeight + items.fold(0, (sum, item) => sum + (item.weight * item.quantity));
}

class LuggageProvider extends ChangeNotifier {
  List<Bag> _bags = [];
  bool isLoading = true;

  List<Bag> get bags => _bags;
  int get totalBags => _bags.length;
  int get activeItems => _bags.fold(0, (sum, bag) => sum + bag.items.length);
  double get totalCheckedWeight => _bags.fold(0, (sum, item) => sum + item.totalWeight);
  double get allowance => 69.0;

  LuggageProvider() { refresh(); }

  Future<void> refresh() async {
    isLoading = true;
    notifyListeners();
    _bags = await DatabaseService.instance.fetchBags();
    isLoading = false;
    notifyListeners();
  }

  Future<void> addBag(Bag bag) async {
    await DatabaseService.instance.insertBag(bag);
    await refresh();
  }

  Future<void> removeBag(String id) async {
    await DatabaseService.instance.deleteBag(id);
    await refresh();
  }

  Future<void> addItemToBag(String bagId, BagItem item) async {
    await DatabaseService.instance.insertItem(bagId, item);
    await refresh();
  }

  Future<void> removeItem(String itemId) async {
    await DatabaseService.instance.deleteItem(itemId);
    await refresh();
  }


  List<Map<String, dynamic>> get suggestions {
    List<Map<String, dynamic>> results = [];
    for (var bag in _bags) {
      if (bag.totalWeight > bag.weightLimit) {
        var target = _bags.firstWhere((b) => b.totalWeight < b.weightLimit, orElse: () => bag);
        if (target.id != bag.id && bag.items.isNotEmpty) {
          results.add({
            "itemId": bag.items.first.id,
            "itemName": bag.items.first.name,
            "itemWeight": bag.items.first.weight,
            "fromBagId": bag.id,
            "toBagId": target.id,
            "fromName": bag.name,
            "toName": target.name,
            "savings": 50.0
          });
        }
      }
    }
    return results;
  }
}