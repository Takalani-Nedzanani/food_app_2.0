// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import '../providers/cart_provider.dart';
// import '../providers/user_provider.dart';

// class CheckoutScreen extends StatelessWidget {
//   @override
//   Widget build(BuildContext context) {
//     final cartProvider = Provider.of<CartProvider>(context);
//     final userProvider = Provider.of<UserProvider>(context);

//     return Scaffold(
//       appBar: AppBar(title: Text('Checkout')),
//       body: Padding(
//         padding: EdgeInsets.all(16),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             Text('Your Order', style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
//             SizedBox(height: 16),
//             Expanded(
//               child: ListView.builder(
//                 itemCount: cartProvider.cartItems.length,
//                 itemBuilder: (context, index) {
//                   final item = cartProvider.cartItems[index];
//                   return ListTile(
//                     title: Text(item.menuItem.name),
//                     subtitle: Text('Size: ${item.size}'),
//                     trailing: Text('\$${item.totalPrice.toStringAsFixed(2)}'),
//                   );
//                 },
//               ),
//             ),
//             Divider(),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Subtotal'),
//                 Text('\$${cartProvider.subtotal.toStringAsFixed(2)}'),
//               ],
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Taxes & Fees'),
//                 Text('\$${cartProvider.taxes.toStringAsFixed(2)}'),
//               ],
//             ),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Delivery Fee'),
//                 Text('\$${cartProvider.deliveryFee.toStringAsFixed(2)}'),
//               ],
//             ),
//             Divider(),
//             Row(
//               mainAxisAlignment: MainAxisAlignment.spaceBetween,
//               children: [
//                 Text('Total', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//                 Text('\$${cartProvider.total.toStringAsFixed(2)}', 
//                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
//               ],
//             ),
//             SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 // Process payment
//                 _processPayment(context);
//               },
//               child: Text('Proceed to Checkout'),
//               style: ElevatedButton.styleFrom(
//                 minimumSize: Size(double.infinity, 50),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   void _processPayment(BuildContext context) {
//     // Implement payment processing logic
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Payment'),
//         content: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             TextField(
//               decoration: InputDecoration(labelText: 'Card Number'),
//             ),
//             Row(
//               children: [
//                 Expanded(
//                   child: TextField(decoration: InputDecoration(labelText: 'MM/YY')),
//                 ),
//                 SizedBox(width: 16),
//                 Expanded(
//                   child: TextField(decoration: InputDecoration(labelText: 'CVV')),
//                 ),
//               ],
//             ),
//             CheckboxListTile(
//               title: Text('Save card for future use'),
//               value: false,
//               onChanged: (value) {},
//             ),
//           ],
//         ),
//         actions: [
//           TextButton(
//             onPressed: () => Navigator.pop(context),
//             child: Text('Cancel'),
//           ),
//           ElevatedButton(
//             onPressed: () {
//               Navigator.pop(context);
//               _showOrderConfirmation(context);
//             },
//             child: Text('Pay'),
//           ),
//         ],
//       ),
//     );
//   }

//   void _showOrderConfirmation(BuildContext context) {
//     final cartProvider = Provider.of<CartProvider>(context, listen: false);
    
//     showDialog(
//       context: context,
//       builder: (context) => AlertDialog(
//         title: Text('Order Confirmed!'),
//         content: Text('Your order has been placed successfully.'),
//         actions: [
//           TextButton(
//             onPressed: () {
//               cartProvider.clearCart();
//               Navigator.popUntil(context, (route) => route.isFirst);
//             },
//             child: Text('OK'),
//           ),
//         ],
//       ),
//     );
//   }
// }



import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:food_app_version2/providers/cart_provider.dart';
import 'package:food_app_version2/providers/user_provider.dart';
import 'package:provider/provider.dart';
class EnhancedCheckoutScreen extends StatefulWidget {
  @override
  _EnhancedCheckoutScreenState createState() => _EnhancedCheckoutScreenState();
}

class _EnhancedCheckoutScreenState extends State<EnhancedCheckoutScreen> {
  final _cardController = CardEditController();
  bool _isProcessing = false;
  bool _saveCard = false;

  @override
  Widget build(BuildContext context) {
    final cartProvider = Provider.of<CartProvider>(context);
    final userProvider = Provider.of<UserProvider>(context);

    return Scaffold(
      appBar: AppBar(title: Text('Checkout & Pay')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          children: [
            // Order Summary
            Expanded(
              child: ListView(
                children: [
                  _buildOrderSummary(cartProvider),
                  SizedBox(height: 24),
                  _buildPaymentSection(),
                  SizedBox(height: 24),
                  _buildLoyaltyPoints(userProvider),
                ],
              ),
            ),
            
            // Checkout Button
            _buildCheckoutButton(cartProvider, userProvider),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderSummary(CartProvider cartProvider) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Your Order', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            ...cartProvider.cartItems.map((item) => ListTile(
              title: Text(item.menuItem.name),
              subtitle: Text('Size: ${item.size}'),
              trailing: Text('\$${item.totalPrice.toStringAsFixed(2)}'),
            )).toList(),
            Divider(),
            _buildPriceRow('Subtotal', cartProvider.subtotal),
            _buildPriceRow('Taxes & Fees', cartProvider.taxes),
            _buildPriceRow('Delivery Fee', cartProvider.deliveryFee),
            if (userProvider.appliedReward != null)
              _buildPriceRow('Reward Applied', -userProvider.appliedReward!.pointsValue),
            Divider(),
            _buildPriceRow('Total', cartProvider.total - (userProvider.appliedReward?.pointsValue ?? 0), isTotal: true),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentSection() {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Payment Method', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 16),
            CardField(
              controller: _cardController,
              decoration: InputDecoration(
                border: OutlineInputBorder(),
                labelText: 'Card Details',
              ),
            ),
            SizedBox(height: 16),
            CheckboxListTile(
              title: Text('Save card for future use'),
              value: _saveCard,
              onChanged: (value) => setState(() => _saveCard = value!),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLoyaltyPoints(UserProvider userProvider) {
    return Card(
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Loyalty Points', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            SizedBox(height: 8),
            Text('Available: ${userProvider.loyaltyPoints} points'),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () => _showRewardsDialog(userProvider),
              child: Text('Use Points'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckoutButton(CartProvider cartProvider, UserProvider userProvider) {
    final total = cartProvider.total - (userProvider.appliedReward?.pointsValue ?? 0);
    
    return ElevatedButton(
      onPressed: _isProcessing ? null : () => _processPayment(total, userProvider),
      child: _isProcessing 
          ? CircularProgressIndicator(color: Colors.white)
          : Text('Pay \$${total.toStringAsFixed(2)}'),
      style: ElevatedButton.styleFrom(
        minimumSize: Size(double.infinity, 50),
      ),
    );
  }

  Widget _buildPriceRow(String label, double amount, {bool isTotal = false}) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            '\$${amount.toStringAsFixed(2)}',
            style: isTotal ? TextStyle(fontWeight: FontWeight.bold, fontSize: 16) : null,
          ),
        ],
      ),
    );
  }

  Future<void> _processPayment(double amount, UserProvider userProvider) async {
    setState(() => _isProcessing = true);

    try {
      final paymentIntent = await PaymentService.createPaymentIntent(amount, 'USD');
      
      if (paymentIntent != null) {
        final success = await PaymentService.confirmPayment(
          paymentIntent['client_secret'],
          _cardController.details.id, // You'll need to get the payment method ID
        );

        if (success) {
          // Create order in Firestore
          await _createOrder(userProvider);
          
          // Clear cart and applied rewards
          Provider.of<CartProvider>(context, listen: false).clearCart();
          userProvider.clearAppliedReward();
          
          // Navigate to order tracking
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => OrderTrackingScreen(orderId: 'new_order_id'), // You'll need to get the actual order ID
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Payment failed. Please try again.')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Payment error: $e')),
      );
    }

    setState(() => _isProcessing = false);
  }

  Future<void> _createOrder(UserProvider userProvider) async {
    final cartProvider = Provider.of<CartProvider>(context, listen: false);
    final orderData = {
      // Order data to save to Firestore
    };
    
    // Save order to Firestore
    // Update user loyalty points
    // Send notification to restaurant
  }

  void _showRewardsDialog(UserProvider userProvider) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Use Loyalty Points'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: userProvider.availableRewards.map((reward) => ListTile(
            title: Text(reward.name),
            subtitle: Text('${reward.pointsRequired} points'),
            trailing: ElevatedButton(
              onPressed: () {
                userProvider.applyReward(reward);
                Navigator.pop(context);
              },
              child: Text('Apply'),
            ),
          )).toList(),
        ),
      ),
    );
  }
}