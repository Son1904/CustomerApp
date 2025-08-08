import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/cart_provider.dart';
import '../models/cart_item.dart';
import '../services/booking_service.dart';
import 'checkout_screen.dart';

class CartScreen extends StatefulWidget {
  const CartScreen({super.key});

  @override
  State<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends State<CartScreen> {
  final BookingService _bookingService = BookingService();

  Future<bool> _validateCartCapacity(CartProvider cart) async {
    for (final item in cart.items) {
      // Convert selectedDate to the ISO string format that Firebase uses
      final dateStr = item.selectedDate.toIso8601String().split('T')[0];
      
      final availableSlots = await _bookingService.getAvailableSlots(
        item.yogaClass.id,
        dateStr,
        item.selectedTime,
        item.yogaClass.capacity,
      );
      
      // Check if current quantity exceeds available slots
      if (item.quantity > availableSlots) {
        return false;
      }
    }
    return true;
  }

  Future<bool> _isItemValid(CartItem item) async {
    // Convert selectedDate to the ISO string format that Firebase uses
    final dateStr = item.selectedDate.toIso8601String().split('T')[0];
    
    final availableSlots = await _bookingService.getAvailableSlots(
      item.yogaClass.id,
      dateStr,
      item.selectedTime,
      item.yogaClass.capacity,
    );
    
    // Check if current quantity exceeds available slots
    return item.quantity <= availableSlots;
  }

  Future<void> _proceedToCheckout(CartProvider cart) async {
    // Show loading
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(
        child: CircularProgressIndicator(),
      ),
    );

    final isValid = await _validateCartCapacity(cart);
    
    // Hide loading
    if (mounted) Navigator.of(context).pop();
    
    if (isValid) {
      // Valid - proceed to checkout
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => const CheckoutScreen(),
          ),
        );
      }
    } else {
      // Invalid - show error
      if (mounted) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Cart Validation Failed'),
            content: const Text(
              'Some items in your cart exceed the available capacity. Please adjust quantities or remove items before proceeding.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ],
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping Cart'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        actions: [
          Consumer<CartProvider>(
            builder: (context, cart, child) {
              return cart.isEmpty
                  ? const SizedBox.shrink()
                  : TextButton(
                      onPressed: () {
                        _showClearCartDialog(context, cart);
                      },
                      child: const Text(
                        'Clear All',
                        style: TextStyle(color: Colors.white),
                      ),
                    );
            },
          ),
        ],
      ),
      body: Consumer<CartProvider>(
        builder: (context, cart, child) {
          if (cart.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(
                      fontSize: 20,
                      color: Colors.grey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Add some yoga classes to get started!',
                    style: TextStyle(
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Cart Items
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cart.items.length,
                  itemBuilder: (context, index) {
                    final item = cart.items[index];
                    return Column(
                      children: [
                        CartItemCard(
                          item: item,
                          index: index,
                          onRemove: () => cart.removeItem(index),
                          onQuantityChanged: (newQuantity) async {
                            final success = await cart.updateQuantity(index, newQuantity);
                            if (!success && context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Row(
                                    children: [
                                      Icon(Icons.warning, color: Colors.white),
                                      SizedBox(width: 8),
                                      Text('Cannot increase quantity: Not enough available slots!'),
                                    ],
                                  ),
                                  backgroundColor: Colors.orange,
                                ),
                              );
                            }
                          },
                        ),
                        // Add capacity warning if item exceeds available slots
                        FutureBuilder<bool>(
                          future: _isItemValid(item),
                          builder: (context, snapshot) {
                            if (snapshot.data == false) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.red[50],
                                  border: Border.all(color: Colors.red),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  children: [
                                    Icon(Icons.warning, color: Colors.red[700], size: 20),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'This item exceeds available capacity. Please reduce quantity.',
                                        style: TextStyle(
                                          color: Colors.red[700],
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }
                            return const SizedBox.shrink();
                          },
                        ),
                      ],
                    );
                  },
                ),
              ),
              
              // Cart Summary
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withValues(alpha: 0.3),
                      spreadRadius: 1,
                      blurRadius: 5,
                      offset: const Offset(0, -3),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    children: [
                      // Summary Row
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Total (${cart.itemCount} ${cart.itemCount == 1 ? 'item' : 'items'})',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            cart.formattedTotal,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.deepPurple,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      // Checkout Button
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => _proceedToCheckout(cart),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.deepPurple,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Proceed to Checkout',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showClearCartDialog(BuildContext context, CartProvider cart) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Clear Cart'),
          content: const Text('Are you sure you want to remove all items from your cart?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                cart.clearCart();
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Cart cleared'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text(
                'Clear',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }
}

class CartItemCard extends StatefulWidget {
  final CartItem item;
  final int index;
  final VoidCallback onRemove;
  final Function(int) onQuantityChanged;

  const CartItemCard({
    super.key,
    required this.item,
    required this.index,
    required this.onRemove,
    required this.onQuantityChanged,
  });

  @override
  State<CartItemCard> createState() => _CartItemCardState();
}

class _CartItemCardState extends State<CartItemCard> {
  final BookingService _bookingService = BookingService();

  Future<bool> _canIncreaseQuantity() async {
    // Convert selectedDate to the ISO string format that Firebase uses
    final dateStr = widget.item.selectedDate.toIso8601String().split('T')[0];
    
    final availableSlots = await _bookingService.getAvailableSlots(
      widget.item.yogaClass.id,
      dateStr,
      widget.item.selectedTime,
      widget.item.yogaClass.capacity,
    );
    
    // Check if we can add one more (current quantity + 1 <= available slots + current quantity)
    // This accounts for the fact that current quantity is already "reserved" in cart
    return (widget.item.quantity + 1) <= (availableSlots + widget.item.quantity);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: _getYogaClassColor(widget.item.yogaClass.type),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    widget.item.yogaClass.type,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: _getYogaClassTextColor(widget.item.yogaClass.type),
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => _showRemoveDialog(context),
                  icon: const Icon(Icons.delete, color: Colors.red),
                ),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Order Details
            Row(
              children: [
                Icon(Icons.calendar_today, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(widget.item.formattedDate),
                const SizedBox(width: 16),
                Icon(Icons.access_time, size: 16, color: Colors.grey[600]),
                const SizedBox(width: 4),
                Text(widget.item.selectedTime),
              ],
            ),
            
            const SizedBox(height: 12),
            
            // Quantity and Price Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Quantity Controls
                Row(
                  children: [
                    const Text('Quantity: '),
                    Container(
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey[300]!),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            onPressed: widget.item.quantity > 1
                                ? () => widget.onQuantityChanged(widget.item.quantity - 1)
                                : null,
                            icon: const Icon(Icons.remove, size: 16),
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12),
                            child: Text(
                              '${widget.item.quantity}',
                              style: const TextStyle(fontWeight: FontWeight.bold),
                            ),
                          ),
                          IconButton(
                            onPressed: () async {
                              final canIncrease = await _canIncreaseQuantity();
                              if (canIncrease) {
                                widget.onQuantityChanged(widget.item.quantity + 1);
                              } else {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Row(
                                        children: [
                                          Icon(Icons.warning, color: Colors.white),
                                          SizedBox(width: 8),
                                          Text('Cannot add more: Not enough available slots!'),
                                        ],
                                      ),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                }
                              }
                            },
                            icon: const Icon(Icons.add, size: 16),
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                // Price
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (widget.item.quantity > 1)
                      Text(
                        '${widget.item.yogaClass.formattedPrice} each',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    Text(
                      '£${widget.item.totalPrice.toStringAsFixed(2)}',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showRemoveDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Remove Item'),
          content: Text('Remove "${widget.item.yogaClass.type}" from your cart?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                widget.onRemove();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Removed "${widget.item.yogaClass.type}" from cart'),
                    backgroundColor: Colors.green,
                  ),
                );
              },
              child: const Text(
                'Remove',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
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
