import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:food_app_version2/providers/cart_provider.dart';

class Order {
  final String id;
  final String userId;
  final String restaurantId;
  final String restaurantName;
  final List<CartItem> items;
  final double subtotal;
  final double deliveryFee;
  final double taxes;
  final double total;
  final String status; // pending, confirmed, preparing, on_the_way, delivered, cancelled
  final String? driverId;
  final String? driverName;
  final DateTime orderTime;
  final DateTime? estimatedDelivery;
  final String paymentMethod;
  final String paymentStatus;
  final String deliveryAddress;
  final String? specialInstructions;

  Order({
    required this.id,
    required this.userId,
    required this.restaurantId,
    required this.restaurantName,
    required this.items,
    required this.subtotal,
    required this.deliveryFee,
    required this.taxes,
    required this.total,
    required this.status,
    this.driverId,
    this.driverName,
    required this.orderTime,
    this.estimatedDelivery,
    required this.paymentMethod,
    required this.paymentStatus,
    required this.deliveryAddress,
    this.specialInstructions,
  });

  factory Order.fromFirestore(Map<String, dynamic> data, String id) {
    return Order(
      id: id,
      userId: data['userId'],
      restaurantId: data['restaurantId'],
      restaurantName: data['restaurantName'],
      items: (data['items'] as List<dynamic>)
          .map((item) => CartItem.fromMap(item))
          .toList(),
      subtotal: (data['subtotal'] ?? 0).toDouble(),
      deliveryFee: (data['deliveryFee'] ?? 0).toDouble(),
      taxes: (data['taxes'] ?? 0).toDouble(),
      total: (data['total'] ?? 0).toDouble(),
      status: data['status'] ?? 'pending',
      driverId: data['driverId'],
      driverName: data['driverName'],
      orderTime: (data['orderTime'] as Timestamp).toDate(),
      estimatedDelivery: data['estimatedDelivery'] != null 
          ? (data['estimatedDelivery'] as Timestamp).toDate() 
          : null,
      paymentMethod: data['paymentMethod'] ?? '',
      paymentStatus: data['paymentStatus'] ?? 'pending',
      deliveryAddress: data['deliveryAddress'] ?? '',
      specialInstructions: data['specialInstructions'],
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'userId': userId,
      'restaurantId': restaurantId,
      'restaurantName': restaurantName,
      'items': items.map((item) => item.toMap()).toList(),
      'subtotal': subtotal,
      'deliveryFee': deliveryFee,
      'taxes': taxes,
      'total': total,
      'status': status,
      'driverId': driverId,
      'driverName': driverName,
      'orderTime': Timestamp.fromDate(orderTime),
      'estimatedDelivery': estimatedDelivery != null 
          ? Timestamp.fromDate(estimatedDelivery!) 
          : null,
      'paymentMethod': paymentMethod,
      'paymentStatus': paymentStatus,
      'deliveryAddress': deliveryAddress,
      'specialInstructions': specialInstructions,
    };
  }
}e