import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../entities/carrier.dart';
import '../../../../entities/client.dart';
import '../../../../entities/order.dart';
import '../../../../entities/order_item.dart';
import '../../../../entities/product.dart';
import '../../../../entities/store_settings.dart';
import '../../../../modules/carriers/carriers_spec.dart';
import '../../../../modules/clients/clients_spec.dart';
import '../../../../modules/delivery_route/directions_use_cases.dart';
import '../../../../modules/orders/order_spec.dart';
import '../../../../modules/products/products_spec.dart';
import '../../../../modules/settings/store_settings/store_settings_spec.dart';

/// Draft line item representing a product, quantity, and discount in an order.
class OrderDetailItemDraft {
  /// Product associated with this line item.
  final Product product;

  /// Ordered quantity of [product].
  int quantity;

  /// Percentage discount applied to this line item.
  double discountPercentage;

  /// Creates an [OrderDetailItemDraft].
  OrderDetailItemDraft({
    required this.product,
    this.quantity = 1,
    this.discountPercentage = 0.0,
  });

  /// Unit price of the underlying product.
  double get unitPrice => product.price;

  /// Total price before applying [discountPercentage].
  double get grossTotal => unitPrice * quantity;

  /// Total price after applying [discountPercentage].
  double get netTotal {
    final discountAmount = grossTotal * (discountPercentage / 100);
    return grossTotal - discountAmount;
  }
}

/// State provider managing order creation and editing, line items, payment
/// terms, and delivery route calculation.
class OrderDetailProvider extends ChangeNotifier {
  static const int _maxPaymentNotesLength = 90;
  static const double _creditCardSurchargeRate = 0.04;
  static const LatLng _fallbackStoreCoordinates = LatLng(-27.2833, -48.9500);

  /// Use case for reading and persisting orders.
  final OrderUseCase orderUseCase;

  /// Use case for loading client records.
  final ClientsUseCases clientsUseCases;

  /// Use case for loading available products.
  final ProductUseCase productUseCase;

  /// Use case for loading shipping carriers.
  final CarriersUseCases carriersUseCases;

  /// Use case for loading store configuration and origin coordinates.
  final StoreSettingsUseCase storeSettingsUseCase;

  /// Use case for computing driving routes and distances.
  final GetDrivingRoute getDrivingRoute;

  /// Creates an [OrderDetailProvider] with all required use cases.
  OrderDetailProvider({
    required this.orderUseCase,
    required this.clientsUseCases,
    required this.productUseCase,
    required this.carriersUseCases,
    required this.storeSettingsUseCase,
    required this.getDrivingRoute,
  });

  bool _isLoading = false;
  bool _isSaving = false;
  String? _errorMessage;

  StoreSettings? _storeSettings;
  List<Client> _clients = [];
  List<Product> _products = [];
  List<Carrier> _carriers = [];

  Client? _selectedClient;
  Carrier? _selectedCarrier;
  PaymentMethod _paymentMethod = PaymentMethod.cash;
  int _installments = 1;
  final List<OrderDetailItemDraft> _selectedItems = [];
  String _orderNotes = '';
  String _paymentNotes = '';
  String? _deliveryDate;

  /// Origin coordinates resolved from store settings or fallback defaults.
  LatLng? storeCoordinates;

  /// Destination coordinates resolved from the selected client.
  LatLng? clientCoordinates;

  List<LatLng> _routePoints = [];
  double _distanceKm = 0.0;
  int? _estimatedDurationSeconds;
  bool _isLoadingRoute = false;
  bool _hasValidRoute = false;
  String? _routeError;
  int _routeRequestId = 0;

  /// Whether initial form data is loading.
  bool get isLoading => _isLoading;

  /// Whether saving the order is in progress.
  bool get isSaving => _isSaving;

  /// Latest validation or operation error message, if any.
  String? get errorMessage => _errorMessage;

  /// Loaded store configuration, if available.
  StoreSettings? get storeSettings => _storeSettings;

  /// Available clients for selection.
  List<Client> get clients => List.unmodifiable(_clients);

  /// Available products for selection.
  List<Product> get products => List.unmodifiable(_products);

  /// Available carriers for selection.
  List<Carrier> get carriers => List.unmodifiable(_carriers);

  /// Currently selected client.
  Client? get selectedClient => _selectedClient;

  /// Currently selected carrier.
  Carrier? get selectedCarrier => _selectedCarrier;

  /// Selected payment method.
  PaymentMethod get paymentMethod => _paymentMethod;

  /// Number of payment installments.
  int get installments => _installments;

  /// Draft line items currently in the order.
  List<OrderDetailItemDraft> get selectedItems =>
      List.unmodifiable(_selectedItems);

  /// General notes attached to the order.
  String get orderNotes => _orderNotes;

  /// Notes specific to payment terms.
  String get paymentNotes => _paymentNotes;

  /// Requested delivery date string, if set.
  String? get deliveryDate => _deliveryDate;

  /// Polyline coordinates for the calculated delivery route.
  List<LatLng> get routePoints => List.unmodifiable(_routePoints);

  /// Calculated route distance in kilometers.
  double get distanceKm => _distanceKm;

  /// Estimated route travel duration in seconds, if available.
  int? get estimatedDurationSeconds => _estimatedDurationSeconds;

  /// Whether a route calculation is currently in progress.
  bool get isLoadingRoute => _isLoadingRoute;

  /// Whether a valid route and distance have been computed.
  bool get hasValidRoute => _hasValidRoute;

  /// Error message from the most recent route lookup, if any.
  String? get routeError => _routeError;

  /// Gross subtotal across all selected items before discounts.
  double get grossTotal =>
      _selectedItems.fold(0.0, (sum, item) => sum + item.grossTotal);

  /// Net subtotal across all selected items after item discounts.
  double get itemsNetTotal =>
      _selectedItems.fold(0.0, (sum, item) => sum + item.netTotal);

  /// Alias for [itemsNetTotal].
  double get netTotal => itemsNetTotal;

  /// Calculated shipping fee based on route distance and selected carrier rates
  double get shippingCost {
    if (_selectedCarrier == null || !_hasValidRoute) {
      return 0.0;
    }

    return orderUseCase.calculateShippingCost(
      distance: _distanceKm,
      costPerKm: _selectedCarrier!.costPerKm,
      minShippingCost: _selectedCarrier!.minimumPrice,
    );
  }

  /// Surcharge applied when paying by credit card.
  double get creditCardSurcharge {
    if (_paymentMethod == PaymentMethod.creditCard) {
      return (itemsNetTotal + shippingCost) * _creditCardSurchargeRate;
    }

    return 0.0;
  }

  /// Final order total including items, shipping, and applicable surcharges.
  double get finalOrderTotal {
    return itemsNetTotal + shippingCost + creditCardSurcharge;
  }

  /// Loads and caches [StoreSettings] if not already loaded.
  Future<StoreSettings?> ensureStoreSettings() async {
    if (_storeSettings != null) return _storeSettings;
    _storeSettings = await storeSettingsUseCase.loadStoreSettings();
    return _storeSettings;
  }

  /// Loads reference collections, store settings, and—when [orderId] is
  /// provided—an existing order to edit.
  Future<void> loadFormData({int? orderId}) async {
    _isLoading = true;
    _errorMessage = null;

    _invalidateRoute();

    notifyListeners();

    try {
      _clients = await clientsUseCases.listClients();
      _products = await productUseCase.getAllProducts();
      _carriers = await carriersUseCases.listCarriers();

      _storeSettings = await storeSettingsUseCase.loadStoreSettings();

      storeCoordinates = _storeSettings != null
          ? LatLng(_storeSettings!.latitude, _storeSettings!.longitude)
          : _fallbackStoreCoordinates;

      if (orderId != null) {
        final order = await orderUseCase.getOrderById(orderId);

        if (order != null) {
          _selectedClient = _clients.firstWhereOrNull(
            (c) => c.id == order.clientId,
          );
          _selectedCarrier = _carriers.firstWhereOrNull(
            (c) => c.id == order.carrierId,
          );

          _paymentMethod = order.paymentMethod;
          _installments = order.installments;
          _orderNotes = order.orderNotes ?? '';
          _paymentNotes = order.paymentNotes ?? '';
          _deliveryDate = order.deliveryDate;
          _distanceKm = order.distance ?? 0.0;

          _selectedItems.clear();
          if (order.items != null) {
            for (final dbItem in order.items!) {
              final product = _products.firstWhereOrNull(
                (p) => p.id == dbItem.productId,
              );

              if (product != null) {
                _selectedItems.add(
                  OrderDetailItemDraft(
                    product: product,
                    quantity: dbItem.quantity,
                    discountPercentage: dbItem.discountPercentage,
                  ),
                );
              }
            }
          }

          if (_selectedClient != null) {
            clientCoordinates = LatLng(
              _selectedClient!.latitude,
              _selectedClient!.longitude,
            );
          }

          _validateCurrentInstallments();
        }
      } else {
        _resetFormState();
      }
    } catch (e) {
      _errorMessage = 'Failed to load order data: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }

    if (storeCoordinates != null && clientCoordinates != null) {
      await calculateDeliveryRoute();
    }
  }

  void _resetFormState() {
    _selectedClient = null;
    _selectedCarrier = null;
    _paymentMethod = PaymentMethod.cash;
    _installments = 1;
    _selectedItems.clear();
    _orderNotes = '';
    _paymentNotes = '';
    _deliveryDate = null;
    _distanceKm = 0.0;
    clientCoordinates = null;
  }

  void _invalidateRoute() {
    _routeRequestId++;
    _isLoadingRoute = false;
    _hasValidRoute = false;
    _routePoints = [];
    _estimatedDurationSeconds = null;
    _routeError = null;
    _distanceKm = 0.0;
  }

  /// Calculates the driving route between [storeCoordinates] and
  /// [clientCoordinates], guarding against stale responses.
  Future<void> calculateDeliveryRoute() async {
    if (storeCoordinates == null || clientCoordinates == null) {
      _invalidateRoute();
      notifyListeners();
      return;
    }

    final requestId = ++_routeRequestId;

    _isLoadingRoute = true;
    _hasValidRoute = false;
    _routeError = null;
    _routePoints = [];
    _estimatedDurationSeconds = null;
    _distanceKm = 0.0;

    notifyListeners();

    try {
      final route = await getDrivingRoute(
        originLatitude: storeCoordinates!.latitude,
        originLongitude: storeCoordinates!.longitude,
        destinationLatitude: clientCoordinates!.latitude,
        destinationLongitude: clientCoordinates!.longitude,
      );

      if (requestId != _routeRequestId) return;

      if (route.points.isEmpty || route.distanceKm <= 0) {
        throw Exception('Google returned an invalid route.');
      }

      _distanceKm = route.distanceKm;
      _estimatedDurationSeconds = route.durationSeconds;
      _routePoints = route.points
          .map((point) => LatLng(point.latitude, point.longitude))
          .toList();
      _hasValidRoute = true;
    } catch (e) {
      if (requestId != _routeRequestId) return;

      _routeError = 'Could not calculate delivery route: $e';
      debugPrint('Route calculation error: $e');
      _routePoints = [];
      _distanceKm = 0.0;
      _hasValidRoute = false;
    } finally {
      if (requestId == _routeRequestId) {
        _isLoadingRoute = false;
        notifyListeners();
      }
    }
  }

  /// Updates the selected [client] and recalculates the delivery route.
  void setSelectedClient(Client? client) {
    _selectedClient = client;
    _invalidateRoute();

    if (client == null) {
      clientCoordinates = null;
      notifyListeners();
      return;
    }

    clientCoordinates = LatLng(client.latitude, client.longitude);
    notifyListeners();
    calculateDeliveryRoute();
  }

  /// Updates the selected shipping [carrier].
  void setSelectedCarrier(Carrier? carrier) {
    _selectedCarrier = carrier;
    notifyListeners();
  }

  /// Updates the payment [method] and revalidates installment count.
  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;

    if (method != PaymentMethod.creditCard) {
      _installments = 1;
    } else {
      _validateCurrentInstallments();
    }

    notifyListeners();
  }

  /// Sets the number of installments if valid for the current subtotal and
  /// payment method, returning `true` when accepted.
  bool setInstallments(int count) {
    if (!orderUseCase.validateInstallments(
      paymentMethod: _paymentMethod,
      installments: count,
      orderSubtotal: itemsNetTotal,
    )) {
      return false;
    }

    _installments = count;
    notifyListeners();
    return true;
  }

  /// Updates general order [notes].
  void setOrderNotes(String notes) {
    _orderNotes = notes;
    notifyListeners();
  }

  /// Updates payment [notes] if within the maximum character limit, returning
  /// `false` if too long.
  bool setPaymentNotes(String notes) {
    if (notes.length > _maxPaymentNotesLength) {
      _errorMessage =
          'Payment notes cannot exceed $_maxPaymentNotesLength characters.';
      notifyListeners();
      return false;
    }

    _paymentNotes = notes;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  /// Updates the requested delivery [date].
  void setDeliveryDate(String? date) {
    _deliveryDate = date;
    notifyListeners();
  }

  /// Adds a new line item or updates an existing item for [product].
  void addOrUpdateItem(
    Product product,
    int quantity,
    double discountPercentage,
  ) {
    final existingIndex = _selectedItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex >= 0) {
      _selectedItems[existingIndex].quantity = quantity;
      _selectedItems[existingIndex].discountPercentage = discountPercentage;
    } else {
      _selectedItems.add(
        OrderDetailItemDraft(
          product: product,
          quantity: quantity,
          discountPercentage: discountPercentage,
        ),
      );
    }

    _validateCurrentInstallments();
    notifyListeners();
  }

  /// Removes the line item at [index] and revalidates installments.
  void removeItem(int index) {
    _selectedItems.removeAt(index);
    _validateCurrentInstallments();
    notifyListeners();
  }

  void _validateCurrentInstallments() {
    if (_paymentMethod != PaymentMethod.creditCard) {
      _installments = 1;
      return;
    }

    if (!orderUseCase.validateInstallments(
      paymentMethod: _paymentMethod,
      installments: _installments,
      orderSubtotal: itemsNetTotal,
    )) {
      _installments = 1;
    }
  }

  String? _validateBeforeSave() {
    if (_selectedClient == null) {
      return 'Please select a customer.';
    }
    if (_selectedItems.isEmpty) {
      return 'Please add at least one product.';
    }
    if (_selectedCarrier == null) {
      return 'Please select a carrier.';
    }
    if (!orderUseCase.validateInstallments(
      paymentMethod: _paymentMethod,
      installments: _installments,
      orderSubtotal: itemsNetTotal,
    )) {
      _installments = 1;
      return 'Invalid installment count for the current order amount.';
    }
    if (_isLoadingRoute) {
      return 'Please wait while the delivery route is calculated.';
    }
    if (!_hasValidRoute || _distanceKm <= 0) {
      return 'A valid delivery route is required.';
    }
    return null;
  }

  /// Validates and persists the order and its line items, returning `true` on
  /// success.
  Future<bool> saveOrder({int? orderId}) async {
    final validationError = _validateBeforeSave();
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final identifier = orderId == null
          ? 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().
      substring(5)}'
          : 'ORD-$orderId';

      final order = Order(
        id: orderId,
        identifier: identifier,
        clientId: _selectedClient!.id!,
        carrierId: _selectedCarrier!.id,
        paymentMethod: _paymentMethod,
        installments: _installments,
        totalPrice: finalOrderTotal,
        deliveryDate: _deliveryDate,
        distance: _distanceKm,
        orderNotes: _orderNotes.isEmpty ? null : _orderNotes,
        paymentNotes: _paymentNotes.isEmpty ? null : _paymentNotes,
        isDeleted: 0,
      );

      final orderItems = _selectedItems.map((draft) {
        return OrderItem(
          orderId: orderId ?? 0,
          productId: draft.product.id!,
          quantity: draft.quantity,
          unitPrice: draft.unitPrice,
          discountPercentage: draft.discountPercentage,
          totalPrice: draft.netTotal,
          isDeleted: 0,
        );
      }).toList();

      await orderUseCase.saveOrder(order, orderItems);
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      return false;
    } finally {
      _isSaving = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _routeRequestId++;
    super.dispose();
  }
}

/// Iterable lookup helper returning `null` when no element matches [test].
extension OrderDetailIterableExtension<T> on Iterable<T> {
  /// Returns the first element matching [test], or `null` if none matches.
  T? firstWhereOrNull(bool Function(T) test) {
    for (final element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
