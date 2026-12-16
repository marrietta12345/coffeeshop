# Design: Product Search Fixes

## Overview

This design addresses three critical blockers identified during code review of the product search feature:

1. **Missing verification** - Execute `flutter analyze` and test suite
2. **Mode detection ambiguity** - Implement fallback when product search returns empty results
3. **Race condition** - Add query tracking to prevent stale results

The fixes maintain backward compatibility with existing functionality while making the feature production-ready.

## Architecture

### Fix 1: Verification & Build Validation

**Files to Execute:**
- Run `flutter analyze` on the entire codebase
- Run test suite: `flutter test`
- Verify no new warnings or errors

**Expected Output:**
```
✓ flutter analyze: No issues found
✓ All tests: X passed, 0 failed
✓ Build: No compilation errors
```

### Fix 2: Intelligent Fallback for Mode Detection

**Current Behavior:**
```dart
// product_search_service.dart - TOO AGGRESSIVE
bool looksLikeProductQuery(String query, List<CoffeeShop> shops) {
  // ...
  return normalized.length <= 15; // Defaults to product mode
}
```

**Problem:** Typing "Cafe" (4 chars) triggers product mode, finds no products, shows empty results even though "Cafe" is a shop name.

**New Behavior:**
```dart
// New: Return both results with intelligent presentation
Future<SearchResultsMerged> _performCombinedSearch(String query) async {
  final productResults = await _productSearchService.search(query);
  final shopResults = await _performShopSearch(query);
  
  // If product search is empty but shops exist, show shops with note
  if (productResults.isEmpty && shopResults.isNotEmpty) {
    return SearchResultsMerged(
      products: [],
      shops: shopResults,
      fallbackMode: 'shops', // Show shops instead
      message: 'No matching products. Showing coffee shops instead.',
    );
  }
  
  // If both have results, show both with section headers
  if (productResults.isNotEmpty && shopResults.isNotEmpty) {
    return SearchResultsMerged(
      products: productResults,
      shops: shopResults,
      combinedMode: true, // Show both sections
      productSection: 'Matching Products',
      shopsSection: 'Matching Coffee Shops',
    );
  }
  
  // Product search only
  return SearchResultsMerged(
    products: productResults,
    shops: [],
    productMode: true,
  );
}
```

**UI Update:**
When fallback mode is active, display:
```
┌─────────────────────────────────┐
│ No matching products.           │
│ Showing coffee shops instead.   │
│ ⚠️ (warning icon)               │
│                                 │
│ [Shop 1] - 1.2 km away         │
│ [Shop 2] - 2.1 km away         │
│ [Shop 3] - 3.5 km away         │
└─────────────────────────────────┘
```

**Files to Modify:**
- `lib/utils/product_search_service.dart` - Add combined search method
- `lib/pages/home_page.dart` - Use combined results, display fallback message
- `lib/models/product_search_result.dart` - Add fallback/merged result types

### Fix 3: Query Tracking to Prevent Stale Results

**Current Problem:**
```dart
// RACE CONDITION: Multiple searches in flight
_onSearchChanged("latte") 
  → productSearch("latte") starts (300ms debounce)
  → User types "X"
  → _onSearchChanged("latteX")
  → productSearch("latteX") queued
  → productSearch("latte") completes first → updates results
  → productSearch("latteX") completes → overwrites with empty results
  → User sees flickering/wrong results
```

**Solution: Query Validation**
```dart
// Add query tracking
class ProductSearchService {
  String? _currentQuery; // Track which query is being displayed
  Timer? _debounceTimer;
  
  Future<List<ProductSearchResult>> search(String query) async {
    // Cancel previous search
    _debounceTimer?.cancel();
    
    // Set current query BEFORE async operation
    _currentQuery = query;
    final querySnapshot = query; // Capture snapshot
    
    // Debounce
    _debounceTimer = Timer(Duration(milliseconds: 300), () async {
      // Perform search
      final results = await _executeSearch(query);
      
      // CRITICAL: Only update if query hasn't changed
      if (_currentQuery == querySnapshot) {
        return results;
      }
      
      // Discard stale results
      return [];
    });
  }
}
```

**UI Update:**
```dart
// home_page.dart
_performProductSearch(String query) async {
  final capturedQuery = query; // Snapshot current query
  
  final results = await ProductSearchService.search(query);
  
  if (!mounted) return;
  
  // Only update if still searching for same query
  if (_query == capturedQuery) {
    setState(() {
      _productSearchResults = results;
    });
  } else {
    // Discard stale results, don't update UI
    debugPrint('Discarding stale results for: $query');
  }
}
```

**Files to Modify:**
- `lib/utils/product_search_service.dart` - Add query validation
- `lib/pages/home_page.dart` - Capture query snapshot before async

## Implementation Checklist

### Phase 1: Verification (Immediate)
- [ ] Run `flutter analyze` and document results
- [ ] Run full test suite
- [ ] Run `flutter build` for Android and iOS
- [ ] Fix any compilation or test errors found

### Phase 2: Mode Detection Fallback
- [ ] Create `SearchResultsMerged` model in product_search_result.dart
- [ ] Add `_performCombinedSearch()` method to home_page.dart
- [ ] Modify map pin display logic to show shop pins when in fallback mode
- [ ] Add fallback message UI component
- [ ] Test: search "Cafe" → shows shops with fallback message
- [ ] Test: search "latte" → shows products
- [ ] Test: search "coffee" → shows both sections

### Phase 3: Stale Result Prevention
- [ ] Add query tracking to ProductSearchService
- [ ] Add query snapshot capture in home_page.dart `_performProductSearch`
- [ ] Update `setState` to validate query matches before updating
- [ ] Add logging to track discarded stale results
- [ ] Test: Type rapidly, verify no flickering
- [ ] Test: Type "latte", wait, type "latteX" → only final results show

### Phase 4: Integration Testing
- [ ] Test product search with availability toggling
- [ ] Test map updates with product/shop filtering
- [ ] Test suggestions dropdown with combined results
- [ ] Test on slow network (verify no race condition)
- [ ] Test on fast device (high debounce load)

### Phase 5: Code Review & Merge
- [ ] Re-submit for code review
- [ ] Address reviewer feedback
- [ ] Merge to main branch
- [ ] Deploy to staging

## Testing Strategy

### Unit Tests (product_search_service_test.dart)
```dart
test('Combined search returns empty products + shops when product query matches no items', () {
  // Search for "Cafe X" → no products found, but shops exist
  // Expected: results.fallbackMode = 'shops'
});

test('Query validation discards stale results', () {
  // Start search("latte")
  // Start search("latteX") while first is pending
  // First completes with results for "latte"
  // Expected: results ignored, not displayed
});
```

### Widget Tests (home_page_test.dart)
```dart
testWidgets('Fallback mode shows shops when no products found', (tester) async {
  // Type "Cafe"
  // Verify map shows shops
  // Verify fallback message displayed
});

testWidgets('No flickering when typing rapidly', (tester) async {
  // Type "l", "la", "lat", "latt", "latte"
  // Verify results update smoothly
  // Verify no multiple renders
});
```

### Integration Tests
- Test on physical device with 3G network
- Test on emulator with simulated slow API
- Test with large dataset (10,000+ menu items)

## Success Criteria

1. ✅ `flutter analyze` runs with 0 errors, 0 new warnings
2. ✅ All tests pass (existing + new tests for fixes)
3. ✅ User searches "Cafe" (shop name) → sees shop results
4. ✅ User searches "latte" (product) → sees product results
5. ✅ User types "l...la...lat...latte" → no flickering, final results correct
6. ✅ Code review approved without blockers
7. ✅ Feature merges cleanly without conflicts

## Risk Mitigation

**Risk:** Breaking existing shop search functionality
**Mitigation:** Combined search only activates fallback when product search is empty; shop search continues to work normally

**Risk:** Performance impact from query tracking
**Mitigation:** Query tracking is minimal (just string comparison); no additional database queries

**Risk:** User confusion with fallback message
**Mitigation:** Clear, brief messaging; icon indicating fallback mode

## Validation & Traceability

| Bugfix Clause | Design Component |
|---------------|-----------------|
| 1.1-1.3 | Verification phase - run flutter analyze and tests |
| 2.1-2.5 | Combined search with fallback when product results empty |
| 3.1-3.5 | Query tracking to discard stale results |
| 2.1-2.3, 3.1-3.3 | Regression tests ensure existing behavior unchanged |
