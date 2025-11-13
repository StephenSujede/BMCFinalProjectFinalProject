import 'package:flutter/foundation.dart';
import 'dart:async';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sample_demo/models/cellar_item.dart';

class CellarProvider with ChangeNotifier {
  List<CellarItem> _items = [];
  List<CellarItem> get items => _items;

  String? _userId;
  StreamSubscription? _authSubscription;
  StreamSubscription? _cellarSubscription;

  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Statistics getters
  int get totalBottles {
    return _items.fold(0, (total, item) => total + item.quantity);
  }

  double get totalValue {
    return _items.fold(0.0, (total, item) => total + item.totalValue);
  }

  int get wineCount {
    return _items
        .where((item) => item.type.toLowerCase() == 'wine')
        .fold(0, (total, item) => total + item.quantity);
  }

  int get spiritCount {
    return _items
        .where((item) => item.type.toLowerCase() == 'spirit')
        .fold(0, (total, item) => total + item.quantity);
  }

  List<CellarItem> get approachingPeakItems {
    return _items.where((item) => item.isApproachingPeak).toList();
  }

  List<CellarItem> get pastPeakItems {
    return _items.where((item) => item.isPastPeak).toList();
  }

  // Filter items by type
  List<CellarItem> getItemsByType(String type) {
    return _items.where((item) => item.type.toLowerCase() == type.toLowerCase()).toList();
  }

  // Search items
  List<CellarItem> searchItems(String query) {
    final lowerQuery = query.toLowerCase();
    return _items.where((item) {
      return item.name.toLowerCase().contains(lowerQuery) ||
          (item.producer?.toLowerCase().contains(lowerQuery) ?? false) ||
          (item.region?.toLowerCase().contains(lowerQuery) ?? false) ||
          (item.vintage?.toLowerCase().contains(lowerQuery) ?? false);
    }).toList();
  }

  CellarProvider() {
    print('CellarProvider created.');
  }

  void initializeAuthListener() {
    print('CellarProvider auth listener initialized');
    _authSubscription = _auth.authStateChanges().listen((User? user) {
      if (user == null) {
        print('User logged out, clearing cellar.');
        _userId = null;
        _items = [];
        _cellarSubscription?.cancel();
      } else {
        print('User logged in: ${user.uid}. Setting up cellar listener...');
        _userId = user.uid;
        _setupCellarListener();
      }
      notifyListeners();
    });
  }

  // Real-time listener for cellar updates
  void _setupCellarListener() {
    if (_userId == null) return;

    _cellarSubscription?.cancel();
    _cellarSubscription = _firestore
        .collection('userCellars')
        .doc(_userId)
        .collection('items')
        .orderBy('addedDate', descending: true)
        .snapshots()
        .listen((snapshot) {
      _items = snapshot.docs.map((doc) {
        return CellarItem.fromJson(doc.data());
      }).toList();
      print('Cellar updated: ${_items.length} items');
      notifyListeners();
    }, onError: (error) {
      print('Error listening to cellar: $error');
    });
  }

  // Add item to cellar
  Future<void> addItem(CellarItem item) async {
    if (_userId == null) {
      throw Exception('User not logged in');
    }

    try {
      // Check if item already exists (same productId)
      final existingItemDoc = await _firestore
          .collection('userCellars')
          .doc(_userId)
          .collection('items')
          .where('productId', isEqualTo: item.productId)
          .limit(1)
          .get();

      if (existingItemDoc.docs.isNotEmpty) {
        // Update quantity of existing item
        final doc = existingItemDoc.docs.first;
        final existingItem = CellarItem.fromJson(doc.data());
        final updatedQuantity = existingItem.quantity + item.quantity;
        
        await doc.reference.update({
          'quantity': updatedQuantity,
        });
        print('Updated existing cellar item quantity');
      } else {
        // Add as new item
        final docRef = _firestore
            .collection('userCellars')
            .doc(_userId)
            .collection('items')
            .doc();
        
        final newItem = item.copyWith(id: docRef.id);
        await docRef.set(newItem.toJson());
        print('Added new item to cellar');
      }
    } catch (e) {
      print('Error adding item to cellar: $e');
      throw e;
    }
  }

  // Update item
  Future<void> updateItem(CellarItem item) async {
    if (_userId == null) {
      throw Exception('User not logged in');
    }

    try {
      await _firestore
          .collection('userCellars')
          .doc(_userId)
          .collection('items')
          .doc(item.id)
          .update(item.toJson());
      print('Updated cellar item');
    } catch (e) {
      print('Error updating cellar item: $e');
      throw e;
    }
  }

  // Remove item from cellar
  Future<void> removeItem(String itemId) async {
    if (_userId == null) {
      throw Exception('User not logged in');
    }

    try {
      await _firestore
          .collection('userCellars')
          .doc(_userId)
          .collection('items')
          .doc(itemId)
          .delete();
      print('Removed item from cellar');
    } catch (e) {
      print('Error removing item from cellar: $e');
      throw e;
    }
  }

  // Consume bottles (decrease quantity)
  Future<void> consumeBottles(String itemId, int quantity) async {
    if (_userId == null) {
      throw Exception('User not logged in');
    }

    try {
      final item = _items.firstWhere((item) => item.id == itemId);
      
      if (item.quantity <= quantity) {
        // Remove item if consuming all bottles
        await removeItem(itemId);
      } else {
        // Decrease quantity
        final updatedItem = item.copyWith(quantity: item.quantity - quantity);
        await updateItem(updatedItem);
      }
      print('Consumed $quantity bottle(s)');
    } catch (e) {
      print('Error consuming bottles: $e');
      throw e;
    }
  }

  // Get item by ID
  CellarItem? getItemById(String itemId) {
    try {
      return _items.firstWhere((item) => item.id == itemId);
    } catch (e) {
      return null;
    }
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _cellarSubscription?.cancel();
    super.dispose();
  }
}