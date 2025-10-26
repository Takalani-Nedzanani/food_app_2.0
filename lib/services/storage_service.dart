import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';

class StorageService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  Future<String> uploadRestaurantImage(XFile image, String restaurantId) async {
    try {
      final ref = _storage.ref('restaurants/$restaurantId/${DateTime.now().millisecondsSinceEpoch}');
      await ref.putData(await image.readAsBytes());
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<String> uploadMenuItemImage(XFile image, String menuItemId) async {
    try {
      final ref = _storage.ref('menu_items/$menuItemId/${DateTime.now().millisecondsSinceEpoch}');
      await ref.putData(await image.readAsBytes());
      return await ref.getDownloadURL();
    } catch (e) {
      throw Exception('Failed to upload image: $e');
    }
  }

  Future<void> deleteImage(String url) async {
    try {
      await _storage.refFromURL(url).delete();
    } catch (e) {
      throw Exception('Failed to delete image: $e');
    }
  }
}