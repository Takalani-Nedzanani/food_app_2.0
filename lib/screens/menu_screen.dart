import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/restaurant_provider.dart';
import '../providers/cart_provider.dart';
import '../models/restaurant.dart';
import '../models/menu_item.dart';

class MenuScreen extends StatefulWidget {
  final Restaurant restaurant;

  const MenuScreen({Key? key, required this.restaurant}) : super(key: key);

  @override
  _MenuScreenState createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RestaurantProvider>(context, listen: false)
          .fetchMenuItems(widget.restaurant.id);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.restaurant.name),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(text: 'Menu'),
            Tab(text: 'Reviews'),
            Tab(text: 'Location'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          MenuTab(restaurantId: widget.restaurant.id),
          ReviewsTab(restaurantId: widget.restaurant.id),
          LocationTab(restaurant: widget.restaurant),
        ],
      ),
    );
  }
}

class MenuTab extends StatelessWidget {
  final String restaurantId;

  const MenuTab({Key? key, required this.restaurantId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final restaurantProvider = Provider.of<RestaurantProvider>(context);
    final menuItems = restaurantProvider.menuItems;

    final appetizers = menuItems.where((item) => item.category == 'Appetizer').toList();
    final mainCourses = menuItems.where((item) => item.category == 'Main Course').toList();
    final desserts = menuItems.where((item) => item.category == 'Dessert').toList();

    return ListView(
      children: [
        SectionHeader(title: 'Appetizers'),
        ...appetizers.map((item) => MenuItemCard(menuItem: item)),
        SectionHeader(title: 'Main Courses'),
        ...mainCourses.map((item) => MenuItemCard(menuItem: item)),
        SectionHeader(title: 'Desserts'),
        ...desserts.map((item) => MenuItemCard(menuItem: item)),
      ],
    );
  }
}

class SectionHeader extends StatelessWidget {
  final String title;

  const SectionHeader({Key? key, required this.title}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Text(
        title,
        style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
      ),
    );
  }
}

class MenuItemCard extends StatelessWidget {
  final MenuItem menuItem;

  const MenuItemCard({Key? key, required this.menuItem}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Padding(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              menuItem.name,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 8),
            Text(
              menuItem.description,
              style: TextStyle(color: Colors.grey[600]),
            ),
            SizedBox(height: 8),
            Text(
              '\$${menuItem.price.toStringAsFixed(2)}',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.green),
            ),
            SizedBox(height: 8),
            ElevatedButton(
              onPressed: () {
                _showCustomizeDialog(context);
              },
              child: Text('Add to Cart'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCustomizeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Customize ${menuItem.name}'),
        content: CustomizeDialog(menuItem: menuItem),
      ),
    );
  }
}

class CustomizeDialog extends StatefulWidget {
  final MenuItem menuItem;

  const CustomizeDialog({Key? key, required this.menuItem}) : super(key: key);

  @override
  _CustomizeDialogState createState() => _CustomizeDialogState();
}

class _CustomizeDialogState extends State<CustomizeDialog> {
  String? _selectedSize;
  final List<AddOn> _selectedAddOns = [];

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.menuItem.description),
          SizedBox(height: 16),
          
          if (widget.menuItem.sizes.isNotEmpty) ...[
            Text('Size', style: TextStyle(fontWeight: FontWeight.bold)),
            ...widget.menuItem.sizes.map((size) => RadioListTile<String>(
              title: Text(size),
              value: size,
              groupValue: _selectedSize,
              onChanged: (value) => setState(() => _selectedSize = value),
            )),
          ],
          
          if (widget.menuItem.addOns.isNotEmpty) ...[
            Text('Add-ons', style: TextStyle(fontWeight: FontWeight.bold)),
            ...widget.menuItem.addOns.map((addOn) => CheckboxListTile(
              title: Text('${addOn.name} - \$${addOn.price.toStringAsFixed(2)}'),
              value: _selectedAddOns.contains(addOn),
              onChanged: (value) {
                setState(() {
                  if (value == true) {
                    _selectedAddOns.add(addOn);
                  } else {
                    _selectedAddOns.remove(addOn);
                  }
                });
              },
            )),
          ],
          
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () {
              final cartProvider = Provider.of<CartProvider>(context, listen: false);
              cartProvider.addToCart(CartItem(
                menuItem: widget.menuItem,
                size: _selectedSize ?? 'Medium',
                selectedAddOns: _selectedAddOns,
              ));
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Added to cart!')),
              );
            },
            child: Text('Add to Cart'),
          ),
        ],
      ),
    );
  }
}

class ReviewsTab extends StatelessWidget {
  final String restaurantId;

  const ReviewsTab({Key? key, required this.restaurantId}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Reviews will be displayed here'));
  }
}

class LocationTab extends StatelessWidget {
  final Restaurant restaurant;

  const LocationTab({Key? key, required this.restaurant}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Center(child: Text('Location: ${restaurant.distance} km away'));
  }
}