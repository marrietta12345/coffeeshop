import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:latlong2/latlong.dart';
import '../models/menu_item.dart';
import '../models/coffee_shop.dart';
import '../models/product_search_result.dart';

/// Product-centric search that finds menu items across all coffee shops
/// and filters by availability and geographic proximity.
class ProductSearchService {
  ProductSearchService._();

  static final _db = FirebaseFirestore.instance;
  static const _distanceCalculator = Distance();
  static const double _searchRadiusMeters = 20000; // 20 km, matches home_page.dart

  /// Debounce timer to avoid excessive queries
  static Timer? _debounceTimer;
  static const Duration _debounceDuration = Duration(milliseconds: 300);

  /// Search for products across all coffee shops with debouncing.
  /// Returns shops that have matching available products, sorted by distance.
  static Future<List<ProductSearchResult>> searchProducts({
    required String query,
    required LatLng userLocation,
    required List<CoffeeShop> allShops,
    bool debounce = true,
  }) async {
    if (query.trim().isEmpty) return [];

    if (debounce) {
      // Cancel previous debounce timer
      _debounceTimer?.cancel();
      
      final completer = Completer<List<ProductSearchResult>>();
      _debounceTimer = Timer(_debounceDuration, () async {
        final results = await _performSearch(query, userLocation, allShops);
        completer.complete(results);
      });
      
      return completer.future;
    } else {
      return _performSearch(query, userLocation, allShops);
    }
  }

  /// Internal method that performs the actual search
  static Future<List<ProductSearchResult>> _performSearch(
    String query,
    LatLng userLocation,
    List<CoffeeShop> allShops,
  ) async {
    final normalizedQuery = _normalize(query.trim());
    if (normalizedQuery.isEmpty) return [];

    // Filter shops by distance first to reduce Firestore reads
    final nearbyShops = _filterByDistance(allShops, userLocation, _searchRadiusMeters);
    if (nearbyShops.isEmpty) return [];

    final results = <ProductSearchResult>[];

    // Search each shop's menu for matching available products
    for (final shop in nearbyShops) {
      try {
        final menuSnapshot = await _db
            .collection('shops')
            .doc(shop.id)
            .collection('menu')
            .get();

        for (final doc in menuSnapshot.docs) {
          final item = MenuItem.fromFirestore(doc);
          
          // Filter: must be available and name must match
          if (!item.isAvailable) continue;
          if (!_matchesQuery(item.name, normalizedQuery)) continue;

          final distance = _distanceCalculator.as(
            LengthUnit.Meter,
            userLocation,
            LatLng(shop.latitude, shop.longitude),
          );

          results.add(ProductSearchResult(
            item: item,
            shop: shop,
            distanceMeters: distance,
          ));
        }
      } catch (e) {
        // Skip shops with read errors
        continue;
      }
    }

    // Sort by distance (nearest first)
    results.sort((a, b) => a.compareByDistance(b));

    return results;
  }

  /// Filter shops within the search radius
  static List<CoffeeShop> _filterByDistance(
    List<CoffeeShop> shops,
    LatLng userLocation,
    double radiusMeters,
  ) {
    return shops.where((shop) {
      if (!shop.hasLocation) return false;
      
      final distance = _distanceCalculator.as(
        LengthUnit.Meter,
        userLocation,
        LatLng(shop.latitude, shop.longitude),
      );
      
      return distance <= radiusMeters;
    }).toList();
  }

  /// Check if product name matches the search query using fuzzy matching
  /// Supports partial matching and word boundaries
  static bool _matchesQuery(String productName, String normalizedQuery) {
    final normalizedName = _normalize(productName);
    
    // Exact match
    if (normalizedName == normalizedQuery) return true;
    
    // Contains match
    if (normalizedName.contains(normalizedQuery)) return true;
    
    // Word start match (e.g., "choc" matches "chocolate cake")
    final words = normalizedName.split(RegExp(r'\s+'));
    for (final word in words) {
      if (word.startsWith(normalizedQuery)) return true;
    }
    
    return false;
  }

  /// Normalize text for matching: lowercase, remove accents and special chars
  static String _normalize(String text) {
    final lower = text.toLowerCase();
    final buffer = StringBuffer();
    
    // Remove accents and keep only letters/numbers
    for (final char in lower.split('')) {
      final normalized = _accents[char] ?? char;
      if (RegExp(r'[a-z0-9]').hasMatch(normalized)) {
        buffer.write(normalized);
      } else if (char == ' ') {
        buffer.write(' ');
      }
    }
    
    return buffer.toString().trim();
  }

  static const Map<String, String> _accents = {
    'á': 'a', 'à': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a',
    'é': 'e', 'è': 'e', 'ê': 'e', 'ë': 'e',
    'í': 'i', 'ì': 'i', 'î': 'i', 'ï': 'i',
    'ó': 'o', 'ò': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
    'ú': 'u', 'ù': 'u', 'û': 'u', 'ü': 'u',
    'ñ': 'n', 'ç': 'c',
  };

  /// Detect if a query is likely searching for a product vs a shop
  /// Heuristic: if it matches common menu item words or categories
  static bool looksLikeProductQuery(String query, List<CoffeeShop> shops) {
    final normalized = _normalize(query.trim());
    if (normalized.isEmpty) return false;

    // Check if it matches coffee categories
    final categoryNames = [
      'espresso', 'latte', 'cappuccino', 'americano', 'coldbrew',
      'pourover', 'mocha', 'macchiato', 'spanish', 'iced', 'hot', 'coffee',
      'cake', 'pastry', 'chocolate', 'caramel', 'vanilla', 'hazelnut',
    ];
    
    for (final category in categoryNames) {
      if (normalized.contains(category) || category.contains(normalized)) {
        return true;
      }
    }

    // Check if it matches any existing shop names
    // If it does, it's probably a shop search
    for (final shop in shops) {
      if (_normalize(shop.name).contains(normalized)) {
        return false;
      }
    }

    // Default to product search if unsure
    return normalized.length <= 15; // Short queries are usually products
  }

  /// Cancel any pending debounced search
  static void cancelPendingSearch() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }
}
