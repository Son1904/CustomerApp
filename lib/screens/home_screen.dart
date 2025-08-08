import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/firebase_service.dart';
import '../services/booking_service.dart';
import '../models/class_instance.dart';
import '../providers/cart_provider.dart';
import 'instance_detail_screen.dart';
import 'cart_screen.dart';
import 'booking_history_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final FirebaseService _firebaseService = FirebaseService();
  String _selectedDay = 'All';
  String _searchQuery = '';
  bool _isConnectionTested = false;

  final List<String> _daysOfWeek = [
    'All',
    'Monday',
    'Tuesday', 
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday'
  ];

  @override
  void initState() {
    super.initState();
    _testFirebaseConnection();
  }

  Future<void> _testFirebaseConnection() async {
    final isConnected = await _firebaseService.testConnection();
    setState(() {
      _isConnectionTested = true;
    });
    
    if (!isConnected) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('⚠️ Firebase connection failed. Check your internet connection.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Stream<List<ClassInstance>> _getFilteredInstances() {
    if (_selectedDay == 'All') {
      return _firebaseService.getClassInstances();
    } else {
      return _firebaseService.getInstancesByDay(_selectedDay);
    }
  }

  List<ClassInstance> _filterInstancesBySearch(List<ClassInstance> instances) {
    if (_searchQuery.isEmpty) return instances;
    
    return instances.where((instance) {
      return instance.courseType.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             instance.courseType.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             instance.time.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             instance.teacher.toLowerCase().contains(_searchQuery.toLowerCase()) ||
             instance.dayOfWeek.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();
  }

  void _showEmailDialog() {
    final emailController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('View My Bookings'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter your email address to view your booking history:'),
              const SizedBox(height: 16),
              TextField(
                controller: emailController,
                decoration: const InputDecoration(
                  labelText: 'Email Address',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.email),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final email = emailController.text.trim();
                if (email.isNotEmpty) {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => BookingHistoryScreen(customerEmail: email),
                    ),
                  );
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
              child: const Text('View Bookings'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Universal Yoga'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return Stack(
                children: [
                  IconButton(
                    icon: const Icon(Icons.shopping_cart),
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const CartScreen()),
                      );
                    },
                  ),
                  if (cart.itemCount > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${cart.itemCount}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
          // Booking History Icon
          IconButton(
            icon: const Icon(Icons.bookmark),
            onPressed: _showEmailDialog,
            tooltip: 'My Bookings',
          ),
        ],
      ),
      body: Column(
        children: [
          // Search and Filter Section
          Container(
            padding: const EdgeInsets.all(16),
            decoration: const BoxDecoration(
              color: Colors.deepPurple,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(20),
                bottomRight: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                // Search Bar
                TextField(
                  decoration: InputDecoration(
                    hintText: 'Search by time, or day of week',
                    hintStyle: const TextStyle(fontSize: 14),
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(25),
                      borderSide: BorderSide.none,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                ),
                const SizedBox(height: 16),
                // Day Filter
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _daysOfWeek.length,
                    itemBuilder: (context, index) {
                      final day = _daysOfWeek[index];
                      final isSelected = _selectedDay == day;
                      
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          label: Text(day),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              _selectedDay = day;
                            });
                          },
                          backgroundColor: Colors.white,
                          selectedColor: Colors.amber,
                          labelStyle: TextStyle(
                            color: isSelected ? Colors.black : Colors.grey[700],
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // Classes List
          Expanded(
            child: !_isConnectionTested
                ? const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 16),
                        Text('Testing Firebase connection...'),
                      ],
                    ),
                  )
                : StreamBuilder<List<ClassInstance>>(
                    stream: _getFilteredInstances(),
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      
                      if (snapshot.hasError) {
                        return Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.error, size: 64, color: Colors.red),
                              const SizedBox(height: 16),
                              Text('Error: ${snapshot.error}'),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: () {
                                  setState(() {
                                    _isConnectionTested = false;
                                  });
                                  _testFirebaseConnection();
                                },
                                child: const Text('Retry'),
                              ),
                            ],
                          ),
                        );
                      }
                      
                      if (!snapshot.hasData || snapshot.data!.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('No class instances found'),
                              Text('Try adjusting your search or filters'),
                            ],
                          ),
                        );
                      }
                      
                      final filteredInstances = _filterInstancesBySearch(snapshot.data!);
                      
                      if (filteredInstances.isEmpty) {
                        return const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.search_off, size: 64, color: Colors.grey),
                              SizedBox(height: 16),
                              Text('No instances match your search'),
                            ],
                          ),
                        );
                      }
                      
                      return ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredInstances.length,
                        itemBuilder: (context, index) {
                          final instance = filteredInstances[index];
                          return InstanceCard(instance: instance);
                        },
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

class InstanceCard extends StatefulWidget {
  final ClassInstance instance;

  const InstanceCard({super.key, required this.instance});

  @override
  State<InstanceCard> createState() => _InstanceCardState();
}

class _InstanceCardState extends State<InstanceCard> {
  final BookingService _bookingService = BookingService();

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<int>(
      stream: _bookingService.getAvailableSlotsStream(
        widget.instance.courseId,
        widget.instance.date,
        widget.instance.time,
        widget.instance.capacity,
      ),
      builder: (context, snapshot) {
        final isLoading = !snapshot.hasData;
        final availableSlots = snapshot.data ?? widget.instance.capacity;
        final isFullyBooked = availableSlots <= 0;
        
        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Opacity(
            opacity: isFullyBooked ? 0.5 : 1.0,
            child: InkWell(
              onTap: isFullyBooked ? null : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => InstanceDetailScreen(instance: widget.instance),
                  ),
                );
              },
              borderRadius: BorderRadius.circular(12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: _getYogaClassColor(widget.instance.courseType),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Text(
                            widget.instance.courseType,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: _getYogaClassTextColor(widget.instance.courseType),
                            ),
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.deepPurple,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '£${widget.instance.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text('${widget.instance.dayOfWeek} - ${widget.instance.date}'),
                        const SizedBox(width: 16),
                        Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text(widget.instance.time),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.person, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text('Teacher: ${widget.instance.teacher}'),
                        const SizedBox(width: 16),
                        Icon(Icons.timer, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text('${widget.instance.duration} min'),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Icon(Icons.people, size: 16, color: Colors.grey[600]),
                        const SizedBox(width: 4),
                        Text('Capacity: ${widget.instance.capacity}'),
                        const Spacer(),
                        if (isLoading)
                          const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        else ...[
                          Icon(
                            isFullyBooked ? Icons.cancel : Icons.check_circle,
                            color: isFullyBooked ? Colors.red : Colors.green,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            isFullyBooked 
                                ? 'Fully Booked' 
                                : '$availableSlots slots left',
                            style: TextStyle(
                              color: isFullyBooked ? Colors.red : Colors.green,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (widget.instance.comments != null && widget.instance.comments!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        widget.instance.comments!,
                        style: TextStyle(color: Colors.grey[700]),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // Get background color for each yoga class type
  Color _getYogaClassColor(String type) {
    switch (type.toLowerCase()) {
      case 'aerial':
      case 'aerial yoga':
        return Colors.amber[100]!;
      case 'family':
      case 'family yoga':
        return Colors.green[100]!;
      case 'flow':
      case 'flow yoga':
        return Colors.blue[100]!;
      default:
        return Colors.grey[100]!;
    }
  }

  // Get text color for each yoga class type  
  Color _getYogaClassTextColor(String type) {
    switch (type.toLowerCase()) {
      case 'aerial':
      case 'aerial yoga':
        return Colors.amber[800]!;
      case 'family':
      case 'family yoga':
        return Colors.green[800]!;
      case 'flow':
      case 'flow yoga':
        return Colors.blue[800]!;
      default:
        return Colors.grey[800]!;
    }
  }
}
