import 'package:cloud_firestore/cloud_firestore.dart';

class ClassInstance {
  final String id;
  final String courseId;
  final String courseType;
  final String dayOfWeek;
  final String time;
  final String teacher;
  final String date;
  final String? comments;
  final double price;
  final int duration;
  final int capacity;

  ClassInstance({
    required this.id,
    required this.courseId,
    required this.courseType,
    required this.dayOfWeek,
    required this.time,
    required this.teacher,
    required this.date,
    this.comments,
    required this.price,
    required this.duration,
    required this.capacity,
  });

  factory ClassInstance.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
    
    return ClassInstance(
      id: doc.id,
      courseId: data['courseId'] ?? '',
      courseType: data['courseType'] ?? '',
      dayOfWeek: data['dayOfWeek'] ?? '',
      time: data['time'] ?? '',
      teacher: data['teacher'] ?? '',
      date: data['date'] ?? '',
      comments: data['comments'],
      price: (data['price'] ?? 0).toDouble(),
      duration: data['duration'] ?? 0,
      capacity: data['capacity'] ?? 0,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'courseId': courseId,
      'courseType': courseType,
      'dayOfWeek': dayOfWeek,
      'time': time,
      'teacher': teacher,
      'date': date,
      'comments': comments,
      'price': price,
      'duration': duration,
      'capacity': capacity,
    };
  }
}
