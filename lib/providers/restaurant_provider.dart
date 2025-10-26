import 'package:flutter/foundation.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/restaurant.dart';
import '../models/menu_item.dart';

class RestaurantProvider with ChangeNotifier {
  List<Restaurant> _restaurants = [];
  List<MenuItem> _menuItems = [];
  bool _isLoading = false;

  List<Restaurant> get restaurants => _restaurants;
  List<MenuItem> get menuItems => _menuItems;
  bool get isLoading => _isLoading;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> fetchRestaurants() async {
    _isLoading = true;
    notifyListeners();

    try {
      final querySnapshot = await _firestore.collection('restaurants').get();
      _restaurants = querySnapshot.docs
          .map((doc) => Restaurant.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (error) {
      print('Error fetching restaurants: $error');
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> fetchMenuItems(String restaurantId) async {
    try {
      final querySnapshot = await _firestore
          .collection('menu_items')
          .where('restaurantId', isEqualTo: restaurantId)
          .get();
      _menuItems = querySnapshot.docs
          .map((doc) => MenuItem.fromFirestore(doc.data(), doc.id))
          .toList();
    } catch (error) {
      print('Error fetching menu items: $error');
    }
    notifyListeners();
  }

  Future<void> addRestaurant(Restaurant restaurant) async {
    try {
      await _firestore.collection('restaurants').add({
        'name': restaurant.name,
        'category': restaurant.category,
        'rating': restaurant.rating,
        'ratingCount': restaurant.ratingCount,
        'distance': restaurant.distance,
        'price': restaurant.price,
        'imageUrl': restaurant.imageUrl,
      });
      await fetchRestaurants();
    } catch (error) {
      print('Error adding restaurant: $error');
    }
  }
}


// class RestaurantProvider with ChangeNotifier {
//   // ... existing code ...

//   Stream<List<Restaurant>> getRestaurantsStream() {
//     return _firestore
//         .collection('restaurants')
//         .snapshots()
//         .map((snapshot) => snapshot.docs
//             .map((doc) => Restaurant.fromFirestore(doc.data(), doc.id))
//             .toList());
//   }

//   Stream<List<MenuItem>> getMenuItemsStream(String restaurantId) {
//     return _firestore
//         .collection('menu_items')
//         .where('restaurantId', isEqualTo: restaurantId)
//         .snapshots()
//         .map((snapshot) => snapshot.docs
//             .map((doc) => MenuItem.fromFirestore(doc.data(), doc.id))
//             .toList());
//   }

//   Stream<List<Order>> getUserOrdersStream(String userId) {
//     return _firestore
//         .collection('orders')
//         .where('userId', isEqualTo: userId)
//         .orderBy('orderTime', descending: true)
//         .snapshots()
//         .map((snapshot) => snapshot.docs
//             .map((doc) => Order.fromFirestore(doc.data(), doc.id))
//             .toList());
//   }
// }