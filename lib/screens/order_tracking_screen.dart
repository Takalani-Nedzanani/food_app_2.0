import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class OrderTrackingScreen extends StatelessWidget {
  final String orderId;

  const OrderTrackingScreen({Key? key, required this.orderId})
    : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Order Tracking')),
      body: StreamBuilder<DocumentSnapshot>(
        stream: FirebaseFirestore.instance
            .collection('orders')
            .doc(orderId)
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (!snapshot.hasData || !snapshot.data!.exists) {
            return Center(child: Text('Order not found'));
          }

          final order = Order.fromFirestore(
            snapshot.data!.data() as Map<String, dynamic>,
            snapshot.data!.id,
          );

          return _buildOrderTracking(order);
        },
      ),
    );
  }

  Widget _buildOrderTracking(Order order) {
    final steps = [
      _OrderStep('Order Placed', 'Your order has been received', 1),
      _OrderStep('Order Confirmed', 'Restaurant has confirmed your order', 2),
      _OrderStep('Preparing Food', 'Chef is cooking your delicious meal', 3),
      _OrderStep('On the Way', 'Driver is delivering your order', 4),
      _OrderStep('Delivered', 'Enjoy your meal!', 5),
    ];

    final currentStep = _getCurrentStepIndex(order.status);

    return Padding(
      padding: EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Order Summary
          Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Order #${order.id.substring(0, 8)}',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text('Restaurant: ${order.restaurantName}'),
                  Text('Total: \$${order.total.toStringAsFixed(2)}'),
                  Text(
                    'Estimated Delivery: ${_formatTime(order.estimatedDelivery)}',
                  ),
                ],
              ),
            ),
          ),

          SizedBox(height: 24),

          // Tracking Steps
          ...steps.asMap().entries.map((entry) {
            final index = entry.key;
            final step = entry.value;
            final isCompleted = index < currentStep;
            final isCurrent = index == currentStep;

            return _buildStepItem(
              step,
              isCompleted,
              isCurrent,
              index,
              steps.length,
            );
          }).toList(),

          SizedBox(height: 24),

          // Driver Info (if available)
          if (order.driverName != null) ...[
            Card(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(child: Icon(Icons.person)),
                    SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Your Driver',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          Text(order.driverName!),
                          Text('Contact: +1-555-0123'),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.call),
                      onPressed: () {
                        // Implement call functionality
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],

          // Live Map (would integrate with Google Maps)
          Expanded(
            child: Card(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.map, size: 64, color: Colors.grey),
                    SizedBox(height: 16),
                    Text('Live Tracking Map'),
                    Text('(Would show real-time driver location)'),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStepItem(
    _OrderStep step,
    bool isCompleted,
    bool isCurrent,
    int index,
    int totalSteps,
  ) {
    return Container(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Step Icon
          Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: isCompleted
                  ? Colors.green
                  : (isCurrent ? Colors.orange : Colors.grey),
            ),
            child: Icon(
              isCompleted
                  ? Icons.check
                  : (isCurrent ? Icons.directions_bike : Icons.schedule),
              color: Colors.white,
              size: 16,
            ),
          ),

          // Connector Line
          if (index < totalSteps - 1) ...[
            Container(
              width: 2,
              height: 40,
              margin: EdgeInsets.only(left: 11),
              color: isCompleted ? Colors.green : Colors.grey,
            ),
          ] else ...[
            SizedBox(width: 24),
          ],

          SizedBox(width: 16),

          // Step Content
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  step.title,
                  style: TextStyle(
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.normal,
                    color: isCurrent ? Colors.orange : Colors.black,
                  ),
                ),
                Text(
                  step.description,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  int _getCurrentStepIndex(String status) {
    switch (status) {
      case 'pending':
        return 0;
      case 'confirmed':
        return 1;
      case 'preparing':
        return 2;
      case 'on_the_way':
        return 3;
      case 'delivered':
        return 4;
      default:
        return 0;
    }
  }

  String _formatTime(DateTime? time) {
    if (time == null) return 'Calculating...';
    return '${time.hour}:${time.minute.toString().padLeft(2, '0')}';
  }
}

class _OrderStep {
  final String title;
  final String description;
  final int stepNumber;

  _OrderStep(this.title, this.description, this.stepNumber);
}
