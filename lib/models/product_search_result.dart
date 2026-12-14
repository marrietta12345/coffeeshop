import 'menu_item.dart';
import 'coffee_shop.dart';

/// A product search result combining a matched menu item with its shop
/// info and distance from the user's location.
class ProductSearchResult {
  final MenuItem item;
  final CoffeeShop shop;
  final double distanceMeters;

  const ProductSearchResult({
    required this.item,
    required this.shop,
    required this.distanceMeters,
  });

  /// Distance formatted as "1.2 km" or "350 m".
  String get distanceLabel {
    if (distanceMeters < 1000) {
      return '${distanceMeters.round()} m';
    }
    return '${(distanceMeters / 1000).toStringAsFixed(1)} km';
  }

  /// Compare by distance for sorting
  int compareByDistance(ProductSearchResult other) {
    return distanceMeters.compareTo(other.distanceMeters);
  }

  /// Compare by price for sorting
  int compareByPrice(ProductSearchResult other) {
    return item.price.compareTo(other.item.price);
  }

  /// Compare by shop rating for sorting
  int compareByRating(ProductSearchResult other) {
    return other.shop.rating.compareTo(shop.rating);
  }
}
