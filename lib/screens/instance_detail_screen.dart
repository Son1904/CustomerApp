import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/class_instance.dart';
import '../models/yoga_class.dart';
import '../providers/cart_provider.dart';

class InstanceDetailScreen extends StatelessWidget {
  final ClassInstance instance;

  const InstanceDetailScreen({super.key, required this.instance});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(instance.courseType),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Class Instance Details
            _buildSectionTitle('Class Instance Details'),
            const SizedBox(height: 16),
            
            _buildDetailCard([
              _buildDetailRow(Icons.calendar_today, 'Date', '${instance.dayOfWeek}, ${instance.date}'),
              _buildDetailRow(Icons.access_time, 'Time', instance.time),
              _buildDetailRow(Icons.person, 'Teacher', instance.teacher),
              _buildDetailRow(Icons.timer, 'Duration', '${instance.duration} minutes'),
              _buildDetailRow(Icons.people, 'Capacity', '${instance.capacity} people'),
            ]),

            const SizedBox(height: 24),

            // Class Information
            _buildSectionTitle('About This Class'),
            const SizedBox(height: 16),
            
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (instance.comments != null && instance.comments!.isNotEmpty) ...[
                      Text(
                        'Special Notes:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        instance.comments!,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                    ] else ...[
                      Text(
                        'This ${instance.courseType} class offers a wonderful opportunity to practice yoga in a peaceful environment. Join us for a rejuvenating session with our experienced instructor.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                          height: 1.5,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 32),

            // Book Now Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bookmark_add, color: Colors.grey[600]),
                      const SizedBox(width: 8),
                      Text(
                        'Ready to Book This Class?',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'This class is scheduled for ${instance.dayOfWeek}, ${instance.date} at ${instance.time} with ${instance.teacher}.',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () async {
                        // Convert instance back to YogaClass for cart compatibility
                        final yogaClass = YogaClass(
                          id: instance.courseId,
                          type: instance.courseType,
                          dayOfWeek: instance.dayOfWeek,
                          time: instance.time,
                          capacity: instance.capacity,
                          duration: instance.duration,
                          price: instance.price,
                          description: instance.comments ?? '',
                        );
                        
                        // Parse the instance date
                        final dateParts = instance.date.split('/');
                        final selectedDate = DateTime(
                          int.parse(dateParts[2]), // year
                          int.parse(dateParts[1]), // month  
                          int.parse(dateParts[0]), // day
                        );
                        
                        final success = await Provider.of<CartProvider>(context, listen: false)
                            .addItem(yogaClass, selectedDate, instance.time);
                        
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Row(
                                children: [
                                  const Icon(Icons.check_circle, color: Colors.white),
                                  const SizedBox(width: 8),
                                  Text('${instance.courseType} added to cart!'),
                                ],
                              ),
                              backgroundColor: Colors.green,
                              duration: const Duration(seconds: 3),
                              action: SnackBarAction(
                                label: 'View Cart',
                                textColor: Colors.white,
                                onPressed: () {
                                  Navigator.pushNamed(context, '/cart');
                                },
                              ),
                            ),
                          );
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Row(
                                children: [
                                  Icon(Icons.error, color: Colors.white),
                                  SizedBox(width: 8),
                                  Text('Cannot add to cart: This class is fully booked or no slots available!'),
                                ],
                              ),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      icon: const Icon(Icons.bookmark_add),
                      label: const Text(
                        'Add to Cart',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.bold,
        color: Colors.deepPurple,
      ),
    );
  }

  Widget _buildDetailCard(List<Widget> children) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: children,
        ),
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, size: 20, color: Colors.deepPurple),
          const SizedBox(width: 12),
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w500,
                color: Colors.grey[700],
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
