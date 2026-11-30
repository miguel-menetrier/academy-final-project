/// Centralized route path constants used across navigation flows in the app.
abstract final class AppRoutes {
  /// Initial home route.
  static const String home = '/';

  /// Application preferences route (theme and locale).
  static const String appSettings = '/app-settings';

  /// Store business profile, address, and geocoding settings route.
  static const String storeSettings = '/store-settings';

  /// Route displaying all registered clients.
  static const String clientsListPage = '/clients-list';

  /// Route displaying client details or creation form.
  static const String clientDetail = '/client-detail';

  /// Route displaying all registered carriers.
  static const String carriersListPage = '/carriers-list';

  /// Route displaying carrier details or creation form.
  static const String carrierDetail = '/carrier-detail';

  /// Route displaying the product catalog.
  static const String productsListPage = '/products-list';

  /// Route displaying product details or creation form.
  static const String productDetail = '/product-detail';

  /// Route displaying recorded sales orders.
  static const String ordersListPage = '/orders-list';

  /// Route displaying order details or order checkout flow.
  static const String orderDetail = '/order-detail';
}