import 'package:cloud_firestore/cloud_firestore.dart';

class YogaClass {
  final String id;
  final String dayOfWeek;
  final String time;
  final int capacity;
  final int duration;
  final double price;
  final String type;
  final String description;

  YogaClass({
    required this.id,
    required this.dayOfWeek,
    required this.time,
    required this.capacity,
    required this.duration,
    required this.price,
    required this.type,
    required this.description,
  });

  // Create YogaClass from Firestore document
  factory YogaClass.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return YogaClass(
      id: doc.id,
      dayOfWeek: data['dayOfWeek'] ?? '',
      time: data['time'] ?? '',
      capacity: data['capacity'] ?? 0,
      duration: data['duration'] ?? 0,
      price: (data['price'] ?? 0.0).toDouble(),
      type: data['type'] ?? '',
      description: data['description'] ?? '',
    );
  }

  // Convert to Map for Firebase
  Map<String, dynamic> toMap() {
    return {
      'dayOfWeek': dayOfWeek,
      'time': time,
      'capacity': capacity,
      'duration': duration,
      'price': price,
      'type': type,
      'description': description,
    };
  }

  // Get formatted price string
  String get formattedPrice => '£${price.toStringAsFixed(2)}';

  // Get formatted duration string
  String get formattedDuration => '$duration min';

  // Check if class is available
  bool get isAvailable => capacity > 0;
}
