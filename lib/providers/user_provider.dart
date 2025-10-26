class UserProvider with ChangeNotifier {
  UserModel? _user;
  List<Order> _orders = [];
  List<Restaurant> _favorites = [];
  LoyaltyReward? _appliedReward;

  UserModel? get user => _user;
  List<Order> get orders => _orders;
  List<Restaurant> get favorites => _favorites;
  LoyaltyReward? get appliedReward => _appliedReward;
  int get loyaltyPoints => _user?.loyaltyPoints ?? 0;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> initializeUser(String userId) async {
    await _loadUserData(userId);
    await _loadUserOrders(userId);
    await _loadUserFavorites(userId);
  }

  Future<void> _loadUserData(String userId) async {
    final doc = await _firestore.collection('users').doc(userId).get();
    if (doc.exists) {
      _user = UserModel.fromFirestore(doc.data()!, doc.id);
      notifyListeners();
    }
  }

  Future<void> _loadUserOrders(String userId) async {
    _firestore
        .collection('orders')
        .where('userId', isEqualTo: userId)
        .orderBy('orderTime', descending: true)
        .snapshots()
        .listen((snapshot) {
      _orders = snapshot.docs
          .map((doc) => Order.fromFirestore(doc.data(), doc.id))
          .toList();
      notifyListeners();
    });
  }

  Future<void> _loadUserFavorites(String userId) async {
    _firestore
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .listen((snapshot) {
      // Load favorite restaurants
      // Implementation depends on your data structure
    });
  }

  void toggleFavorite(Restaurant restaurant) {
    // Implement favorite toggling
    notifyListeners();
  }

  void applyReward(LoyaltyReward reward) {
    _appliedReward = reward;
    notifyListeners();
  }

  void clearAppliedReward() {
    _appliedReward = null;
    notifyListeners();
  }

  List<LoyaltyReward> get availableRewards {
    // Return rewards based on user's tier and points
    return [];
  }
}