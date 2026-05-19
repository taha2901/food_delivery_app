import 'package:flutter/foundation.dart';
import 'package:food_delivery/data/models/restaurant_models.dart';

class RestaurantViewModel extends ChangeNotifier {
  bool isLoading = true;
  bool hasError = false;
  String selectedCategoryId = '';
  List<MenuCategory> categories = [];
  List<MenuCategory> visibleCategories = [];

  void loadMenu(String restaurantId) {
    isLoading = true;
    hasError = false;
    notifyListeners();

    Future.delayed(const Duration(milliseconds: 250), () {
      categories = [
        MenuCategory(
          id: 'mcat1',
          name: 'Popular',
          items: [
            MenuItem(
              id: 'menu1',
              categoryId: 'mcat1',
              name: 'Chicken Teriyaki',
              description: 'Grilled chicken with teriyaki sauce',
              imageUrl: 'https://images.pexels.com/photos/315755/pexels-photo-315755.jpeg',
              price: 14.99,
              isAvailable: true,
            ),
            MenuItem(
              id: 'menu2',
              categoryId: 'mcat1',
              name: 'Spicy Tuna Roll',
              description: 'Fresh tuna roll with spicy mayo',
              imageUrl: 'https://images.pexels.com/photos/357756/pexels-photo-357756.jpeg',
              price: 11.99,
              isAvailable: true,
            ),
          ],
        ),
        MenuCategory(
          id: 'mcat2',
          name: 'Drinks',
          items: [
            MenuItem(
              id: 'menu3',
              categoryId: 'mcat2',
              name: 'Japanese Tea',
              description: 'Green tea served cold',
              imageUrl: 'https://images.pexels.com/photos/434213/pexels-photo-434213.jpeg',
              price: 3.99,
              isAvailable: true,
            ),
          ],
        ),
      ];

      selectedCategoryId = categories.first.id;
      visibleCategories = List.of(categories);
      isLoading = false;
      notifyListeners();
    });
  }

  void selectCategory(String categoryId) {
    selectedCategoryId = categoryId;
    visibleCategories = categories
        .where((category) => category.id == categoryId)
        .toList();
    if (visibleCategories.isEmpty) {
      visibleCategories = List.of(categories);
    }
    notifyListeners();
  }
}
