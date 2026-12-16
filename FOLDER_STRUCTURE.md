# Kafelo Folder Structure

This document describes the reorganized folder structure of the Kafelo coffee shop application.

## Directory Overview

```
lib/
├── config/                 # Application configuration
├── theme/                  # Design system (colors, typography)
├── models/                 # Data models organized by domain
├── pages/                  # UI screens organized by feature
├── widgets/                # Reusable UI components organized by feature
├── services/               # Business logic and data services organized by domain
├── utils/                  # Pure utility functions (non-business-logic)
├── images/                 # Image assets
└── main.dart              # Application entry point
```

## Detailed Structure

### `/config`
Application configuration and initialization
- `firebase_options.dart` - Firebase configuration

### `/theme`
Design system and styling
- `app_colors.dart` - Color constants used throughout the app

### `/models`
Data models organized by domain:
- `auth/` - Authentication domain
  - `user_role.dart` - User role enum (customer/owner)
- `shop/` - Shop/Coffee domain
  - `coffee_shop.dart` - Coffee shop model
  - `menu_item.dart` - Menu item model (with availability fields)
  - `operating_hours.dart` - Shop operating hours
- `user/` - User profile domain
  - `coffee_preferences.dart` - User's coffee preferences
  - `notification_settings.dart` - Notification preferences
  - `cafe_journey.dart` - User's cafe visit tracking
- `social/` - Social/Review domain
  - `review.dart` - Customer review model
  - `shop_collection.dart` - User's collection of saved shops

### `/pages`
UI screens organized by feature:
- `auth/` - Authentication pages
  - `welcome_page.dart`
  - `choose_account_type_page.dart`
  - `sign_in_page.dart`
  - `sign_up_page.dart`
  - `business_sign_in_page.dart`
  - `business_sign_up_page.dart`
  
- `customer/` - Customer (Coffee Explorer) pages
  - `main_nav_page.dart` - Main navigation tab controller
  - `home_page.dart` - Map/discovery tab
  - `explore_page.dart` - Browse/search tab
  - `you_page.dart` - User profile tab
  
- `shop/` - Shop detail pages
  - `shop_detail_page.dart` - Shop profile page
  - `shop_list_page.dart` - List view of shops
  - `directions_page.dart` - Navigation/directions
  
- `menu/` - Menu and product pages
  - `coffee_detail_page.dart` - Single product detail
  - `all_best_sellers_page.dart` - All best-selling items
  - `best_sellers_page.dart` - Best sellers carousel
  
- `reviews/` - Review pages
  - `coffee_reviews_page.dart` - Shop reviews list
  - `coffee_review_form_page.dart` - Review input form
  - `add_review_page.dart` - Add review flow
  - `my_reviews_page.dart` - User's reviews
  
- `collections/` - Collections/favorites pages
  - `collections_page.dart` - User's collections
  - `collection_detail_page.dart` - Single collection view
  - `create_collection_page.dart` - Create new collection
  - `saved_shops_page.dart` - Saved/favorite shops
  - `save_to_collection_sheet.dart` - Save bottom sheet
  
- `user/` - User account pages
  - `account_settings_page.dart` - Account settings
  - `personal_info_page.dart` - Personal information
  - `coffee_preferences_page.dart` - Preferences setup
  - `notification_settings_page.dart` - Notification preferences
  - `location_settings_page.dart` - Location preferences
  - `visited_cafes_page.dart` - Cafe visit history
  
- `owner/` - Business owner pages
  - `owner_main_nav_page.dart` - Owner navigation
  - `owner_dashboard_page.dart` - Owner dashboard
  - `owner_menu_page.dart` - Menu management
  - `owner_coffee_form_page.dart` - Add/edit menu item
  - `owner_popular_coffee_page.dart` - Popular items
  - `owner_reviews_page.dart` - Reviews management
  - `owner_shop_profile_page.dart` - Shop profile editing
  - `owner_edit_profile_page.dart` - Profile details
  - `owner_gallery_page.dart` - Photo gallery
  - `owner_hours_page.dart` - Operating hours
  - `pick_shop_location_page.dart` - Location selection
  - `business_home_page.dart` - Business sign-in home

### `/widgets`
Reusable UI components organized by feature:
- `common/` - Shared components used across features
  - `fitted_image.dart`
  - `mobile_frame.dart`
  - `top_banner.dart`
  
- `auth/` - Authentication components
  - `auth_text_field.dart`
  
- `shop/` - Shop related components
  - `shop_mini_card.dart`
  - `shop_gallery.dart`
  - `shop_location_section.dart`
  - `shop_photo.dart`
  - `open_status.dart`
  
- `menu/` - Menu/product components
  - `menu_item_image.dart`
  - `best_seller_tile.dart`
  - `category_chip.dart`
  
- `search/` - Search components
  - `coffee_search_bar.dart`
  
- `reviews/` - Review components
  - `coffee_review_widgets.dart`
  - `review_reply_sheet.dart`
  
- `user/` - User profile components
  - `coffee_badges.dart`
  - `cafe_vibe.dart`
  - `settings_widgets.dart`
  - `favorite_heart_button.dart`
  
- `owner/` - Owner dashboard components
  - `owner_bottom_nav.dart`
  - `owner_page_widgets.dart`
  - `owner_activity_section.dart`
  - `owner_right_now_card.dart`
  - `business_permit_section.dart`
  - `schedule_editor.dart`
  - `tambay_widgets.dart`
  - `online_action_button.dart`
  
- `navigation/` - Navigation components
  - `custom_bottom_nav.dart`

### `/services`
Business logic and data services organized by domain:
- `auth/` - Authentication services
  - `auth_error_messages.dart` - Firebase auth error mapping
  
- `shop/` - Coffee shop services
  - `cafe_search.dart` - Shop search and filtering
  - `shop_lookup.dart` - Shop lookup
  - `shop_stats_service.dart` - Shop analytics
  
- `menu/` - Menu services
  - `menu_service.dart` - Menu item CRUD operations
  
- `reviews/` - Review services
  - `review_service.dart` - Base review operations
  - `coffee_review_service.dart` - Coffee shop review operations
  - `my_reviews_service.dart` - User's review management
  - `review_insights.dart` - Review analytics
  
- `collections/` - Collection/favorites services
  - `collections_service.dart` - Collection management
  - `saved_shops_service.dart` - Saved shops management
  
- `user/` - User profile services
  - `user_profile_service.dart` - User profile operations
  - `visited_shops_service.dart` - Visit tracking
  - `recommendations.dart` - Personalized recommendations
  
- `owner/` - Business owner services
  - `owner_shop_service.dart` - Shop management for owners
  - `business_permit_service.dart` - Permit verification
  - `shop_activity_service.dart` - Activity tracking
  - `tambay_check_service.dart` - Crowd status service
  
- `location/` - Location services
  - `location_service.dart` - GPS and location services
  - `address_lookup.dart` - Address geocoding
  - `route_service.dart` - Route/directions
  
- `map/` - Map services
  - `map_area_focus.dart` - Map area utilities
  - `map_pin_spread.dart` - Map pin positioning
  
- `external/` - Third-party integrations
  - `supabase_image_service.dart` - Image storage
  - `mall_service.dart` - Mall/location data
  - `online_links.dart` - Social media links

### `/utils`
Pure utility functions without business logic:
- `distance_utils.dart` - Distance calculations
- `form_validators.dart` - Form validation helpers
- `page_transitions.dart` - Page navigation animations
- `picked_image.dart` - Image picking utilities
- `web_session.dart` - Web session management

### `/assets/images`
Image assets:
- `business_owner.png`
- `coffee_background.png`
- `customer.png`
- `kafelo_logo.png`

## Migration Notes

This structure was reorganized from a flat hierarchy to improve:
- **Navigation**: Related files are now grouped together
- **Scalability**: Easy to add new features with the layer-based approach
- **Maintainability**: Clear separation of concerns
- **Team work**: Different teams can work on different features with less conflict

## Future Evolution

As the application grows, this structure can evolve to:
1. **Feature-based structure** if complexity warrants it
2. **State management layer** for Riverpod/BLoC
3. **Repository pattern** for data access
4. **Domain-driven design** with entities and use cases

## Import Path Examples

**Old structure:**
```dart
import 'models/coffee_shop.dart';
import 'utils/cafe_search.dart';
import 'widgets/coffee_search_bar.dart';
```

**New structure:**
```dart
import 'models/shop/coffee_shop.dart';
import 'services/shop/cafe_search.dart';
import 'widgets/search/coffee_search_bar.dart';
```

## Pubspec Configuration

The asset path in `pubspec.yaml` has been updated:
```yaml
flutter:
  assets:
    - assets/images/
```

Images are now referenced consistently:
```dart
Image.asset('assets/images/kafelo_logo.png')
```

---

**Last Updated**: December 2026
**Restructuring Status**: Complete (import paths may need manual updates in some files)
