import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/restaurant_provider.dart';
import '../models/restaurant.dart';
import 'menu_screen.dart';

class RestaurantListScreen extends StatefulWidget {
  @override
  _RestaurantListScreenState createState() => _RestaurantListScreenState();
}

class _RestaurantListScreenState extends State<RestaurantListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<RestaurantProvider>(context, listen: false).fetchRestaurants();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Restaurant List'),
        actions: [
          IconButton(
            icon: Icon(Icons.shopping_cart),
            onPressed: () {
              // Navigate to cart screen
            },
          ),
        ],
      ),
      body: Consumer<RestaurantProvider>(
        builder: (context, restaurantProvider, child) {
          if (restaurantProvider.isLoading) {
            return Center(child: CircularProgressIndicator());
          }

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: TextField(
                  decoration: InputDecoration(
                    hintText: 'Search for restaurants...',
                    prefixIcon: Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    FilterChip(
                      label: Text('Sort by'),
                      onSelected: (bool value) {},
                    ),
                    SizedBox(width: 8),
                    FilterChip(
                      label: Text('Price'),
                      onSelected: (bool value) {},
                    ),
                    SizedBox(width: 8),
                    FilterChip(
                      label: Text('Offers'),
                      onSelected: (bool value) {},
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: restaurantProvider.restaurants.length,
                  itemBuilder: (context, index) {
                    final restaurant = restaurantProvider.restaurants[index];
                    return RestaurantCard(restaurant: restaurant);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class RestaurantCard extends StatelessWidget {
  final Restaurant restaurant;

  const RestaurantCard({Key? key, required this.restaurant}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.all(8),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(restaurant.imageUrl),
        ),
        title: Text(restaurant.name),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('${restaurant.category} • ${restaurant.price}'),
            Row(
              children: [
                Icon(Icons.star, color: Colors.orange, size: 16),
                Text(' ${restaurant.rating} (${restaurant.ratingCount} ratings)'),
              ],
            ),
            Text('${restaurant.distance} km away'),
          ],
        ),
        trailing: Icon(Icons.arrow_forward_ios),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => MenuScreen(restaurant: restaurant),
            ),
          );
        },
      ),
    );
  }
}




// class EnhancedRestaurantListScreen extends StatefulWidget {
//   @override
//   _EnhancedRestaurantListScreenState createState() => _EnhancedRestaurantListScreenState();
// }

// class _EnhancedRestaurantListScreenState extends State<EnhancedRestaurantListScreen> {
//   final TextEditingController _searchController = TextEditingController();
//   String _selectedCategory = 'All';
//   String _selectedPrice = 'Any';
//   double _selectedRating = 0.0;
//   double _maxDistance = 20.0;

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text('Restaurants'),
//         actions: [
//           IconButton(
//             icon: Icon(Icons.filter_list),
//             onPressed: _showFilterDialog,
//           ),
//         ],
//       ),
//       body: Column(
//         children: [
//           Padding(
//             padding: EdgeInsets.all(16),
//             child: TextField(
//               controller: _searchController,
//               decoration: InputDecoration(
//                 hintText: 'Search for restaurants...',
//                 prefixIcon: Icon(Icons.search),
//                 border: OutlineInputBorder(),
//                 suffixIcon: IconButton(
//                   icon: Icon(Icons.clear),
//                   onPressed: () => _searchController.clear(),
//                 ),
//               ),
//               onChanged: (value) => setState(() {}),
//             ),
//           ),
//           Expanded(
//             child: StreamBuilder<List<Restaurant>>(
//               stream: Provider.of<RestaurantProvider>(context).getRestaurantsStream(),
//               builder: (context, snapshot) {
//                 if (snapshot.hasError) {
//                   return Center(child: Text('Error: ${snapshot.error}'));
//                 }

//                 if (snapshot.connectionState == ConnectionState.waiting) {
//                   return Center(child: CircularProgressIndicator());
//                 }

//                 final restaurants = snapshot.data ?? [];
//                 final filteredRestaurants = _applyFilters(restaurants);

//                 return ListView.builder(
//                   itemCount: filteredRestaurants.length,
//                   itemBuilder: (context, index) {
//                     final restaurant = filteredRestaurants[index];
//                     return RestaurantCard(restaurant: restaurant);
//                   },
//                 );
//               },
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   List<Restaurant> _applyFilters(List<Restaurant> restaurants) {
//     return restaurants.where((restaurant) {
//       // Search filter
//       final searchQuery = _searchController.text.toLowerCase();
//       if (searchQuery.isNotEmpty) {
//         if (!restaurant.name.toLowerCase().contains(searchQuery) &&
//             !restaurant.category.toLowerCase().contains(searchQuery)) {
//           return false;
//         }
//       }

//       // Category filter
//       if (_selectedCategory != 'All' && restaurant.category != _selectedCategory) {
//         return false;
//       }

//       // Price filter
//       if (_selectedPrice != 'Any') {
//         final priceLevels = {'$': 1, '$$': 2, '$$$': 3, '$$$$': 4};
//         final selectedPriceLevel = priceLevels[_selectedPrice] ?? 0;
//         final restaurantPriceLevel = priceLevels[restaurant.price] ?? 0;
//         if (restaurantPriceLevel != selectedPriceLevel) {
//           return false;
//         }
//       }

//       // Rating filter
//       if (restaurant.rating < _selectedRating) {
//         return false;
//       }

//       // Distance filter
//       if (restaurant.distance > _maxDistance) {
//         return false;
//       }

//       return true;
//     }).toList();
//   }

//   void _showFilterDialog() {
//     showDialog(
//       context: context,
//       builder: (context) => StatefulBuilder(
//         builder: (context, setState) => AlertDialog(
//           title: Text('Filter Restaurants'),
//           content: SingleChildScrollView(
//             child: Column(
//               mainAxisSize: MainAxisSize.min,
//               children: [
//                 // Category Filter
//                 _buildFilterSection('Category', [
//                   'All', 'Café', 'Pizza', 'Burger', 'Sushi', 'Italian', 'Chinese'
//                 ], _selectedCategory, (value) => setState(() => _selectedCategory = value)),
                
//                 // Price Filter
//                 _buildFilterSection('Price', ['Any', '\$', '\$\$', '\$\$\$', '\$\$\$\$'], 
//                     _selectedPrice, (value) => setState(() => _selectedPrice = value)),
                
//                 // Rating Filter
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('Minimum Rating: ${_selectedRating.toStringAsFixed(1)}'),
//                     Slider(
//                       value: _selectedRating,
//                       min: 0,
//                       max: 5,
//                       divisions: 10,
//                       onChanged: (value) => setState(() => _selectedRating = value),
//                     ),
//                   ],
//                 ),
                
//                 // Distance Filter
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text('Max Distance: ${_maxDistance.toStringAsFixed(1)} km'),
//                     Slider(
//                       value: _maxDistance,
//                       min: 1,
//                       max: 50,
//                       divisions: 49,
//                       onChanged: (value) => setState(() => _maxDistance = value),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           ),
//           actions: [
//             TextButton(
//               onPressed: () => Navigator.pop(context),
//               child: Text('Cancel'),
//             ),
//             ElevatedButton(
//               onPressed: () {
//                 Navigator.pop(context);
//                 setState(() {});
//               },
//               child: Text('Apply Filters'),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildFilterSection(String title, List<String> options, String selected, ValueChanged<String> onChanged) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
//         Wrap(
//           children: options.map((option) => Padding(
//             padding: EdgeInsets.all(4),
//             child: FilterChip(
//               label: Text(option),
//               selected: selected == option,
//               onSelected: (selected) => onChanged(option),
//             ),
//           )).toList(),
//         ),
//         SizedBox(height: 16),
//       ],
//     );
//   }
// }