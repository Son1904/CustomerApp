import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/yoga_class.dart';
import '../models/class_instance.dart';

class FirebaseService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Test connection to Firebase
  Future<bool> testConnection() async {
    try {
      // Try to read a simple document to test connection
      await _firestore.collection('courses').limit(1).get();
      print('✅ Firebase connection successful');
      return true;
    } catch (e) {
      print('❌ Firebase connection failed: $e');
      return false;
    }
  }

  // Get all yoga classes from Firebase (for basic course info)
  Stream<List<YogaClass>> getYogaClasses() {
    return _firestore
        .collection('courses')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        return YogaClass.fromFirestore(doc);
      }).toList();
    });
  }

  // Get all class instances from Firebase (from subcollections)
  Stream<List<ClassInstance>> getClassInstances() {
    return _firestore
        .collection('courses')
        .snapshots()
        .asyncMap((courseSnapshot) async {
      List<ClassInstance> allInstances = [];
      
      for (var courseDoc in courseSnapshot.docs) {
        final courseData = courseDoc.data();
        
        final instancesSnapshot = await courseDoc.reference
            .collection('instances')
            .get();
            
        for (var instanceDoc in instancesSnapshot.docs) {
          final instanceData = instanceDoc.data();
          
          final instance = ClassInstance(
            id: instanceDoc.id,
            courseId: courseDoc.id,
            courseType: courseData['type'] ?? '',
            dayOfWeek: courseData['dayOfWeek'] ?? '',
            time: courseData['time'] ?? '',
            date: instanceData['date'] ?? '',
            teacher: instanceData['teacher'] ?? '',
            comments: instanceData['comments'],
            price: (courseData['price'] ?? 0).toDouble(),
            duration: courseData['duration'] ?? 0,
            capacity: courseData['capacity'] ?? 0,
          );
          
          allInstances.add(instance);
        }
      }
      
      return allInstances;
    });
  }

  // Search class instances by day of week
  Stream<List<ClassInstance>> getInstancesByDay(String dayOfWeek) {
    return _firestore
        .collection('courses')
        .where('dayOfWeek', isEqualTo: dayOfWeek)
        .snapshots()
        .asyncMap((courseSnapshot) async {
      List<ClassInstance> filteredInstances = [];
      
      for (var courseDoc in courseSnapshot.docs) {
        final courseData = courseDoc.data();
        
        final instancesSnapshot = await courseDoc.reference
            .collection('instances')
            .get();
            
        for (var instanceDoc in instancesSnapshot.docs) {
          final instanceData = instanceDoc.data();
          
          final instance = ClassInstance(
            id: instanceDoc.id,
            courseId: courseDoc.id,
            courseType: courseData['type'] ?? '',
            dayOfWeek: courseData['dayOfWeek'] ?? '',
            time: courseData['time'] ?? '',
            date: instanceData['date'] ?? '',
            teacher: instanceData['teacher'] ?? '',
            comments: instanceData['comments'],
            price: (courseData['price'] ?? 0).toDouble(),
            duration: courseData['duration'] ?? 0,
            capacity: courseData['capacity'] ?? 0,
          );
          
          filteredInstances.add(instance);
        }
      }
      
      return filteredInstances;
    });
  }

  // Search class instances by time
  Stream<List<ClassInstance>> getInstancesByTime(String time) {
    return _firestore
        .collection('courses')
        .where('time', isEqualTo: time)
        .snapshots()
        .asyncMap((courseSnapshot) async {
      List<ClassInstance> filteredInstances = [];
      
      for (var courseDoc in courseSnapshot.docs) {
        final courseData = courseDoc.data();
        
        final instancesSnapshot = await courseDoc.reference
            .collection('instances')
            .get();
            
        for (var instanceDoc in instancesSnapshot.docs) {
          final instanceData = instanceDoc.data();
          
          final instance = ClassInstance(
            id: instanceDoc.id,
            courseId: courseDoc.id,
            courseType: courseData['type'] ?? '',
            dayOfWeek: courseData['dayOfWeek'] ?? '',
            time: courseData['time'] ?? '',
            date: instanceData['date'] ?? '',
            teacher: instanceData['teacher'] ?? '',
            comments: instanceData['comments'],
            price: (courseData['price'] ?? 0).toDouble(),
            duration: courseData['duration'] ?? 0,
            capacity: courseData['capacity'] ?? 0,
          );
          
          filteredInstances.add(instance);
        }
      }
      
      return filteredInstances;
    });
  }

  // Search class instances by both day and time
  Stream<List<ClassInstance>> getInstancesByDayAndTime(String dayOfWeek, String time) {
    return _firestore
        .collection('courses')
        .where('dayOfWeek', isEqualTo: dayOfWeek)
        .where('time', isEqualTo: time)
        .snapshots()
        .asyncMap((courseSnapshot) async {
      List<ClassInstance> filteredInstances = [];
      
      for (var courseDoc in courseSnapshot.docs) {
        final courseData = courseDoc.data();
        
        final instancesSnapshot = await courseDoc.reference
            .collection('instances')
            .get();
            
        for (var instanceDoc in instancesSnapshot.docs) {
          final instanceData = instanceDoc.data();
          
          final instance = ClassInstance(
            id: instanceDoc.id,
            courseId: courseDoc.id,
            courseType: courseData['type'] ?? '',
            dayOfWeek: courseData['dayOfWeek'] ?? '',
            time: courseData['time'] ?? '',
            date: instanceData['date'] ?? '',
            teacher: instanceData['teacher'] ?? '',
            comments: instanceData['comments'],
            price: (courseData['price'] ?? 0).toDouble(),
            duration: courseData['duration'] ?? 0,
            capacity: courseData['capacity'] ?? 0,
          );
          
          filteredInstances.add(instance);
        }
      }
      
      return filteredInstances;
    });
  }
}
