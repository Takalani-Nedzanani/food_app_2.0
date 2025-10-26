import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class PaymentService {
  static const String _stripeSecretKey = 'your_stripe_secret_key';
  static const String _stripePublishableKey = 'your_stripe_publishable_key';

  static void configureStripe() {
    Stripe.publishableKey = _stripePublishableKey;
  }

  static Future<Map<String, dynamic>?> createPaymentIntent(double amount, String currency) async {
    try {
      final response = await http.post(
        Uri.parse('https://api.stripe.com/v1/payment_intents'),
        headers: {
          'Authorization': 'Bearer $_stripeSecretKey',
          'Content-Type': 'application/x-www-form-urlencoded',
        },
        body: {
          'amount': (amount * 100).toStringAsFixed(0), // Convert to cents
          'currency': currency,
          'payment_method_types[]': 'card',
        },
      );

      return json.decode(response.body);
    } catch (e) {
      print('Error creating payment intent: $e');
      return null;
    }
  }

  static Future<bool> confirmPayment(String paymentIntentId, String paymentMethodId) async {
    try {
      await Stripe.instance.confirmPayment(
        paymentIntentClientSecret: paymentIntentId,
        data: PaymentMethodParams.card(
          paymentMethodData: PaymentMethodData(
            billingDetails: BillingDetails(
              email: 'customer@example.com', // Get from user profile
            ),
          ),
        ),
      );
      return true;
    } on StripeException catch (e) {
      print('Payment failed: ${e.error.localizedMessage}');
      return false;
    }
  }

  static Future<void> savePaymentMethod(String userId, Map<String, dynamic> paymentMethod) async {
    // Save payment method to Firestore for future use
    // Implement based on your Firestore structure
  }
}