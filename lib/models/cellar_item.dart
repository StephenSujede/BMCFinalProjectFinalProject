import 'package:cloud_firestore/cloud_firestore.dart';

class CellarItem {
  final String id;
  final String productId; // Reference to the product in your shop
  final String name;
  final String type; // 'wine' or 'spirit'
  final double price; // Purchase price
  final int quantity;
  final DateTime addedDate;
  final String? vintage; // Year for wines
  final String? region;
  final String? producer;
  final String? imageUrl;
  final String? location; // Storage location in cellar (e.g., "Rack A, Shelf 2")
  final DateTime? drinkByDate; // Optimal drinking window
  final String? notes; // Personal tasting notes
  final double? rating; // Personal rating (1-5)

  CellarItem({
    required this.id,
    required this.productId,
    required this.name,
    required this.type,
    required this.price,
    required this.quantity,
    required this.addedDate,
    this.vintage,
    this.region,
    this.producer,
    this.imageUrl,
    this.location,
    this.drinkByDate,
    this.notes,
    this.rating,
  });

  // Convert to JSON for Firestore
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'productId': productId,
      'name': name,
      'type': type,
      'price': price,
      'quantity': quantity,
      'addedDate': Timestamp.fromDate(addedDate),
      'vintage': vintage,
      'region': region,
      'producer': producer,
      'imageUrl': imageUrl,
      'location': location,
      'drinkByDate': drinkByDate != null ? Timestamp.fromDate(drinkByDate!) : null,
      'notes': notes,
      'rating': rating,
    };
  }

  // Create from Firestore document
  factory CellarItem.fromJson(Map<String, dynamic> json) {
    return CellarItem(
      id: json['id'] ?? '',
      productId: json['productId'] ?? '',
      name: json['name'] ?? '',
      type: json['type'] ?? 'wine',
      price: (json['price'] ?? 0).toDouble(),
      quantity: json['quantity'] ?? 1,
      addedDate: (json['addedDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      vintage: json['vintage'],
      region: json['region'],
      producer: json['producer'],
      imageUrl: json['imageUrl'],
      location: json['location'],
      drinkByDate: (json['drinkByDate'] as Timestamp?)?.toDate(),
      notes: json['notes'],
      rating: json['rating']?.toDouble(),
    );
  }

  // Create a copy with updated fields
  CellarItem copyWith({
    String? id,
    String? productId,
    String? name,
    String? type,
    double? price,
    int? quantity,
    DateTime? addedDate,
    String? vintage,
    String? region,
    String? producer,
    String? imageUrl,
    String? location,
    DateTime? drinkByDate,
    String? notes,
    double? rating,
  }) {
    return CellarItem(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      name: name ?? this.name,
      type: type ?? this.type,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      addedDate: addedDate ?? this.addedDate,
      vintage: vintage ?? this.vintage,
      region: region ?? this.region,
      producer: producer ?? this.producer,
      imageUrl: imageUrl ?? this.imageUrl,
      location: location ?? this.location,
      drinkByDate: drinkByDate ?? this.drinkByDate,
      notes: notes ?? this.notes,
      rating: rating ?? this.rating,
    );
  }

  // Calculate total value for this item
  double get totalValue => price * quantity;

  // Check if wine is approaching optimal drinking window (within 1 year)
  bool get isApproachingPeak {
    if (drinkByDate == null) return false;
    final difference = drinkByDate!.difference(DateTime.now());
    return difference.inDays > 0 && difference.inDays <= 365;
  }

  // Check if past optimal drinking date
  bool get isPastPeak {
    if (drinkByDate == null) return false;
    return DateTime.now().isAfter(drinkByDate!);
  }
}