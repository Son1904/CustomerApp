import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking.dart';
import '../models/cart_item.dart';

class BookingService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  // Submit booking to Firebase
  Future<String> submitBooking({
    required List<CartItem> cartItems,
    required String customerEmail,
    required String customerName,
    required String customerPhone,
    String? notes,
  }) async {
    try {
      // Generate simple booking ID using timestamp (similar to how SQLite AUTOINCREMENT works)
      final bookingId = DateTime.now().millisecondsSinceEpoch.toString();
      
      // Create booking document with timestamp-based ID
      final bookingRef = _firestore.collection('bookings').doc(bookingId);
      
      await bookingRef.set({
        'bookingId': bookingId,
        'customerEmail': customerEmail,
        'customerName': customerName,
        'customerPhone': customerPhone,
        'notes': notes ?? '',
        'totalAmount': cartItems.fold(0.0, (sum, item) => sum + item.totalPrice),
        'itemCount': cartItems.fold(0, (sum, item) => sum + item.quantity),
        'bookingDate': FieldValue.serverTimestamp(),
        'status': 'confirmed',
        // Store items as array in main document instead of subcollection
        'items': cartItems.map((item) => {
          'courseId': item.yogaClass.id,
          'courseType': item.yogaClass.type,
          'dayOfWeek': item.yogaClass.dayOfWeek,
          'time': item.yogaClass.time,
          'selectedDate': item.selectedDate.toIso8601String(),
          'selectedTime': item.selectedTime,
          'quantity': item.quantity,
          'unitPrice': item.yogaClass.price,
          'totalPrice': item.totalPrice,
          'duration': item.yogaClass.duration,
          'capacity': item.yogaClass.capacity,
        }).toList(),
      });
      
      print('✅ Booking submitted successfully: $bookingId');
      return bookingId;
      
    } catch (e) {
      print('❌ Error submitting booking: $e');
      throw Exception('Failed to submit booking: $e');
    }
  }
  
  // Get bookings for a specific customer email
  Stream<List<Booking>> getBookingsByEmail(String customerEmail) {
    return _firestore
        .collection('bookings')
        .where('customerEmail', isEqualTo: customerEmail)
        .snapshots()
        .map((bookingsSnapshot) {
      
      List<Booking> bookings = [];
      
      for (var bookingDoc in bookingsSnapshot.docs) {
        final bookingData = bookingDoc.data();
        
        // Get items from array in main document
        final itemsData = List<Map<String, dynamic>>.from(bookingData['items'] ?? []);
        final items = itemsData.map((itemData) => BookingItem.fromFirestore(itemData)).toList();
        
        final booking = Booking.fromFirestore(bookingDoc, items);
        bookings.add(booking);
      }
      
      // Sort by booking date in memory
      bookings.sort((a, b) => b.bookingDate.compareTo(a.bookingDate));
      
      return bookings;
    });
  }
  
  // Cancel a booking
  Future<void> cancelBooking(String bookingId) async {
    try {
      await _firestore.collection('bookings').doc(bookingId).update({
        'status': 'cancelled',
        'cancelledDate': FieldValue.serverTimestamp(),
      });
      
      print('✅ Booking cancelled successfully: $bookingId');
    } catch (e) {
      print('❌ Error cancelling booking: $e');
      throw Exception('Failed to cancel booking: $e');
    }
  }
  
  // Get total booked quantity for a specific class instance (one-time query)
  Future<int> getBookedQuantity(String courseId, String selectedDate, String selectedTime) async {
    try {
      final querySnapshot = await _firestore
          .collection('bookings')
          .where('status', isEqualTo: 'confirmed')
          .get();
      
      int totalBooked = 0;
      
      // Convert selectedDate to ISO string for comparison
      // Handle both "d/M/yyyy", "dd/MM/yyyy", and ISO string formats
      String targetDateIso;
      if (selectedDate.contains('/')) {
        final dateParts = selectedDate.split('/');
        if (dateParts.length >= 3) {
          final day = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          // Handle both yyyy and yy formats
          final yearStr = dateParts[2];
          final year = yearStr.length == 2 ? 2000 + int.parse(yearStr) : int.parse(yearStr);
          
          final targetDate = DateTime(year, month, day);
          targetDateIso = targetDate.toIso8601String();
        } else {
          // Fallback if format is unexpected
          targetDateIso = selectedDate;
        }
      } else {
        // Already in ISO format or other format
        targetDateIso = selectedDate;
      }
      
      for (var bookingDoc in querySnapshot.docs) {
        final bookingData = bookingDoc.data();
        final itemsData = List<Map<String, dynamic>>.from(bookingData['items'] ?? []);
        
        for (var itemData in itemsData) {
          if (itemData['courseId'] == courseId &&
              itemData['selectedDate'] == targetDateIso &&
              itemData['selectedTime'] == selectedTime) {
            totalBooked += (itemData['quantity'] as int? ?? 0);
          }
        }
      }
      
      return totalBooked;
    } catch (e) {
      print('❌ Error getting booked quantity: $e');
      return 0;
    }
  }
  
  // Get total booked quantity for a specific class instance (real-time stream)
  Stream<int> getBookedQuantityStream(String courseId, String selectedDate, String selectedTime) {
    return _firestore
        .collection('bookings')
        .where('status', isEqualTo: 'confirmed')
        .snapshots()
        .map((querySnapshot) {
      
      int totalBooked = 0;
      
      // Convert selectedDate to ISO string for comparison
      // Handle both "d/M/yyyy", "dd/MM/yyyy", and ISO string formats
      String targetDateIso;
      if (selectedDate.contains('/')) {
        final dateParts = selectedDate.split('/');
        if (dateParts.length >= 3) {
          final day = int.parse(dateParts[0]);
          final month = int.parse(dateParts[1]);
          // Handle both yyyy and yy formats
          final yearStr = dateParts[2];
          final year = yearStr.length == 2 ? 2000 + int.parse(yearStr) : int.parse(yearStr);
          
          final targetDate = DateTime(year, month, day);
          targetDateIso = targetDate.toIso8601String();
        } else {
          // Fallback if format is unexpected
          targetDateIso = selectedDate;
        }
      } else {
        // Already in ISO format or other format
        targetDateIso = selectedDate;
      }
      
      for (var bookingDoc in querySnapshot.docs) {
        final bookingData = bookingDoc.data();
        final itemsData = List<Map<String, dynamic>>.from(bookingData['items'] ?? []);
        
        for (var itemData in itemsData) {
          if (itemData['courseId'] == courseId &&
              itemData['selectedDate'] == targetDateIso &&
              itemData['selectedTime'] == selectedTime) {
            totalBooked += (itemData['quantity'] as int? ?? 0);
          }
        }
      }
      
      return totalBooked;
    });
  }
  
  // Get available slots for a class instance (one-time query)
  Future<int> getAvailableSlots(String courseId, String selectedDate, String selectedTime, int capacity) async {
    final bookedQuantity = await getBookedQuantity(courseId, selectedDate, selectedTime);
    return capacity - bookedQuantity;
  }
  
  // Get available slots stream (real-time)
  Stream<int> getAvailableSlotsStream(String courseId, String selectedDate, String selectedTime, int capacity) {
    return getBookedQuantityStream(courseId, selectedDate, selectedTime)
        .map((bookedQuantity) => capacity - bookedQuantity);
  }
}
