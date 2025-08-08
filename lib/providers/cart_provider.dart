import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/yoga_class.dart';
import '../services/booking_service.dart';

class CartProvider with ChangeNotifier {
  final List<CartItem> _items = [];
  final BookingService _bookingService = BookingService();

  List<CartItem> get items => List.unmodifiable(_items);

  int get itemCount => _items.fold(0, (total, item) => total + item.quantity);

  double get totalAmount => _items.fold(0.0, (total, item) => total + item.totalPrice);

  String get formattedTotal => '£${totalAmount.toStringAsFixed(2)}';

  bool get isEmpty => _items.isEmpty;

  // Add item to cart with capacity validation
  Future<bool> addItem(YogaClass yogaClass, DateTime selectedDate, String selectedTime) async {
    try {
      // Check current availability
      final dateString = '${selectedDate.day.toString().padLeft(2, '0')}/${selectedDate.month.toString().padLeft(2, '0')}/${selectedDate.year}';
      final availableSlots = await _bookingService.getAvailableSlots(
        yogaClass.id,
        dateString,
        selectedTime,
        yogaClass.capacity,
      );

      // Check if same class with same date/time already exists
      final existingIndex = _items.indexWhere((item) =>
          item.yogaClass.id == yogaClass.id &&
          item.selectedDate.isAtSameMomentAs(selectedDate) &&
          item.selectedTime == selectedTime);

      int currentQuantityInCart = 0;
      if (existingIndex >= 0) {
        currentQuantityInCart = _items[existingIndex].quantity;
      }

      // Check if adding one more would exceed capacity
      if (availableSlots <= currentQuantityInCart) {
        print('❌ Cannot add to cart: No available slots (available: $availableSlots, in cart: $currentQuantityInCart)');
        return false;
      }

      if (existingIndex >= 0) {
        // Increase quantity if item already exists
        _items[existingIndex].quantity++;
      } else {
        // Add new item
        _items.add(CartItem(
          yogaClass: yogaClass,
          selectedDate: selectedDate,
          selectedTime: selectedTime,
        ));
      }
      
      notifyListeners();
      
      // Debug print
      print('✅ Added to cart: ${yogaClass.type} on ${selectedDate.day}/${selectedDate.month}');
      return true;
    } catch (e) {
      print('❌ Error adding to cart: $e');
      return false;
    }
  }

  // Remove item from cart
  void removeItem(int index) {
    if (index >= 0 && index < _items.length) {
      final removedItem = _items.removeAt(index);
      notifyListeners();
      
      print('🗑️ Removed from cart: ${removedItem.yogaClass.type}');
    }
  }

  // Update item quantity with capacity validation
  Future<bool> updateQuantity(int index, int newQuantity) async {
    if (index < 0 || index >= _items.length || newQuantity <= 0) {
      return false;
    }

    final item = _items[index];
    
    try {
      // Check current availability
      final dateString = '${item.selectedDate.day.toString().padLeft(2, '0')}/${item.selectedDate.month.toString().padLeft(2, '0')}/${item.selectedDate.year}';
      final availableSlots = await _bookingService.getAvailableSlots(
        item.yogaClass.id,
        dateString,
        item.selectedTime,
        item.yogaClass.capacity,
      );

      // Calculate how many slots would be used with new quantity
      final currentQuantity = item.quantity;
      final quantityDifference = newQuantity - currentQuantity;
      
      // If increasing quantity, check if there are enough available slots
      if (quantityDifference > 0 && quantityDifference > availableSlots) {
        print('❌ Cannot update quantity: Not enough available slots (available: $availableSlots, requested increase: $quantityDifference)');
        return false;
      }

      // Update quantity
      _items[index].quantity = newQuantity;
      notifyListeners();
      
      print('✅ Updated quantity: ${item.yogaClass.type} to $newQuantity');
      return true;
    } catch (e) {
      print('❌ Error updating quantity: $e');
      return false;
    }
  }

  // Clear entire cart
  void clearCart() {
    _items.clear();
    notifyListeners();
    print('🛒 Cart cleared');
  }

  // Get cart summary for order
  Map<String, dynamic> getCartSummary() {
    return {
      'items': _items.map((item) => {
        'courseId': item.yogaClass.id,
        'courseType': item.yogaClass.type,
        'selectedDate': item.selectedDate,
        'selectedTime': item.selectedTime,
        'quantity': item.quantity,
        'unitPrice': item.yogaClass.price,
        'totalPrice': item.totalPrice,
      }).toList(),
      'totalItems': itemCount,
      'totalAmount': totalAmount,
    };
  }

  // Check if specific class is in cart
  bool isInCart(String classId, DateTime date, String time) {
    return _items.any((item) =>
        item.yogaClass.id == classId &&
        item.selectedDate.isAtSameMomentAs(date) &&
        item.selectedTime == time);
  }

  // Get quantity of specific item in cart
  int getItemQuantity(String classId, DateTime date, String time) {
    final item = _items.firstWhere(
      (item) =>
          item.yogaClass.id == classId &&
          item.selectedDate.isAtSameMomentAs(date) &&
          item.selectedTime == time,
      orElse: () => CartItem(
        yogaClass: YogaClass(
          id: '',
          dayOfWeek: '',
          time: '',
          capacity: 0,
          duration: 0,
          price: 0.0,
          type: '',
          description: '',
        ),
        selectedDate: DateTime.now(),
        selectedTime: '',
        quantity: 0,
      ),
    );
    return item.quantity;
  }
}
