import 'package:cloud_firestore/cloud_firestore.dart';

class BookingItem {
  final String courseId;
  final String courseType;
  final String dayOfWeek;
  final String time;
  final DateTime selectedDate;
  final String selectedTime;
  final int quantity;
  final double unitPrice;
  final double totalPrice;
  final int duration;
  final int capacity;

  BookingItem({
    required this.courseId,
    required this.courseType,
    required this.dayOfWeek,
    required this.time,
    required this.selectedDate,
    required this.selectedTime,
    required this.quantity,
    required this.unitPrice,
    required this.totalPrice,
    required this.duration,
    required this.capacity,
  });

  factory BookingItem.fromFirestore(Map<String, dynamic> data) {
    return BookingItem(
      courseId: data['courseId'] ?? '',
      courseType: data['courseType'] ?? '',
      dayOfWeek: data['dayOfWeek'] ?? '',
      time: data['time'] ?? '',
      selectedDate: DateTime.parse(data['selectedDate'] ?? DateTime.now().toIso8601String()),
      selectedTime: data['selectedTime'] ?? '',
      quantity: data['quantity'] ?? 1,
      unitPrice: (data['unitPrice'] ?? 0).toDouble(),
      totalPrice: (data['totalPrice'] ?? 0).toDouble(),
      duration: data['duration'] ?? 0,
      capacity: data['capacity'] ?? 0,
    );
  }

  String get formattedDate {
    return '${selectedDate.day}/${selectedDate.month}/${selectedDate.year}';
  }
}

class Booking {
  final String id;
  final String customerEmail;
  final String customerName;
  final String customerPhone;
  final String? notes;
  final double totalAmount;
  final int itemCount;
  final DateTime bookingDate;
  final String status;
  final DateTime? cancelledDate;
  final List<BookingItem> items;

  Booking({
    required this.id,
    required this.customerEmail,
    required this.customerName,
    required this.customerPhone,
    this.notes,
    required this.totalAmount,
    required this.itemCount,
    required this.bookingDate,
    required this.status,
    this.cancelledDate,
    required this.items,
  });

  factory Booking.fromFirestore(DocumentSnapshot doc, List<BookingItem> items) {
    final data = doc.data() as Map<String, dynamic>;
    
    return Booking(
      id: data['bookingId'] ?? doc.id, // Use bookingId from data, fallback to doc.id
      customerEmail: data['customerEmail'] ?? '',
      customerName: data['customerName'] ?? '',
      customerPhone: data['customerPhone'] ?? '',
      notes: data['notes'],
      totalAmount: (data['totalAmount'] ?? 0).toDouble(),
      itemCount: data['itemCount'] ?? 0,
      bookingDate: (data['bookingDate'] as Timestamp?)?.toDate() ?? DateTime.now(),
      status: data['status'] ?? 'confirmed',
      cancelledDate: (data['cancelledDate'] as Timestamp?)?.toDate(),
      items: items,
    );
  }

  String get formattedBookingDate {
    return '${bookingDate.day}/${bookingDate.month}/${bookingDate.year}';
  }

  String get formattedTotal => '£${totalAmount.toStringAsFixed(2)}';

  bool get isCancelled => status == 'cancelled';
  bool get isConfirmed => status == 'confirmed';
}
