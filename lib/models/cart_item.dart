import '../models/yoga_class.dart';

class CartItem {
  final YogaClass yogaClass;
  final DateTime selectedDate;
  final String selectedTime;
  int quantity;

  CartItem({
    required this.yogaClass,
    required this.selectedDate,
    required this.selectedTime,
    this.quantity = 1,
  });

  double get totalPrice => yogaClass.price * quantity;
  
  String get formattedDate {
    return '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
  }
}
