import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../../../entities/carrier.dart';
import '../../../../entities/client.dart';
import '../../../../entities/order.dart';
import '../../../../entities/order_item.dart';
import '../../../../entities/product.dart';
import '../../../../modules/carriers/carriers_spec.dart';
import '../../../../modules/clients/clients_spec.dart';
import '../../../../modules/orders/order_spec.dart';
import '../../../../modules/products/products_spec.dart';
import '../../../../modules/settings/store_settings/store_settings_spec.dart';

class OrderDetailItemDraft {
  final Product product;
  int quantity;
  double discountPercentage;

  OrderDetailItemDraft({
    required this.product,
    this.quantity = 1,
    this.discountPercentage = 0.0,
  });

  double get unitPrice => product.price;

  double get grossTotal => unitPrice * quantity;

  double get netTotal {
    final discountAmount = grossTotal * (discountPercentage / 100);
    return grossTotal - discountAmount;
  }
}

class OrderDetailProvider extends ChangeNotifier {
  final OrderUseCase orderUseCase;
  final CLientsUseCases clientsUseCases;
  final ProductUseCase productUseCase;
  final CarriersUseCases carriersUseCases;
  final StoreSettingsUseCase storeSettingsUseCase;

  OrderDetailProvider({
    required this.orderUseCase,
    required this.clientsUseCases,
    required this.productUseCase,
    required this.carriersUseCases,
    required this.storeSettingsUseCase,
  });

  bool _isLoading = false;

  bool get isLoading => _isLoading;

  bool _isSaving = false;

  bool get isSaving => _isSaving;

  String? _errorMessage;

  String? get errorMessage => _errorMessage;

  // Selection lists
  List<Client> _clients = [];

  List<Client> get clients => _clients;

  List<Product> _products = [];

  List<Product> get products => _products;

  List<Carrier> _carriers = [];

  List<Carrier> get carriers => _carriers;

  // Form State
  Client? _selectedClient;

  Client? get selectedClient => _selectedClient;

  Carrier? _selectedCarrier;

  Carrier? get selectedCarrier => _selectedCarrier;

  PaymentMethod _paymentMethod = PaymentMethod.cash;

  PaymentMethod get paymentMethod => _paymentMethod;

  int _installments = 1;

  int get installments => _installments;

  final List<OrderDetailItemDraft> _selectedItems = [];

  List<OrderDetailItemDraft> get selectedItems => _selectedItems;

  String _orderNotes = '';

  String get orderNotes => _orderNotes;

  String _paymentNotes = '';

  String get paymentNotes => _paymentNotes;

  String? _deliveryDate;

  String? get deliveryDate => _deliveryDate;

  // Coordinates for Map
  LatLng? storeCoordinates;
  LatLng? clientCoordinates;
  double distanceKm = 10.0; // Default or calculated distance

  // Computed Totals
  double get grossTotal =>
      _selectedItems.fold(0.0, (sum, item) => sum + item.grossTotal);

  double get itemsNetTotal =>
      _selectedItems.fold(0.0, (sum, item) => sum + item.netTotal);

  double get netTotal => itemsNetTotal;

  double get shippingCost {
    if (_selectedCarrier == null) return 0.0;
    return orderUseCase.calculateShippingCost(
      distance: distanceKm,
      costPerKm: _selectedCarrier!.costPerKm,
      minShippingCost: _selectedCarrier!.minimumPrice,
    );
  }

  double get creditCardSurcharge {
    if (_paymentMethod == PaymentMethod.creditCard) {
      return (itemsNetTotal + shippingCost) * 0.04;
    }
    return 0.0;
  }

  double get finalOrderTotal {
    return itemsNetTotal + shippingCost + creditCardSurcharge;
  }

  Future<void> loadFormData({int? orderId}) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _clients = await clientsUseCases.listClients();
      _products = await productUseCase.getAllProducts();
      _carriers = await carriersUseCases.listCarriers();

      // Load store settings for store location/coordinates
      final storeSettings = await storeSettingsUseCase.loadStoreSettings();
      if (storeSettings != null) {
        storeCoordinates = LatLng(
          storeSettings.latitude,
          storeSettings.longitude,
        ); // Example coordinates
      } else {
        storeCoordinates = LatLng(-27.2833, -48.9500);
      }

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
          distanceKm = order.distance ?? 10.0;

          _selectedItems.clear();
          if (order.items != null) {
            for (var dbItem in order.items!) {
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
        }
      } else {
        _selectedClient = null;
        _selectedCarrier = null;
        _paymentMethod = PaymentMethod.cash;
        _installments = 1;
        _selectedItems.clear();
        _orderNotes = '';
        _paymentNotes = '';
        _deliveryDate = null;
        distanceKm = 10.0;
      }
    } catch (e) {
      _errorMessage = 'Failed to load order data: ${e.toString()}';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setSelectedClient(Client? client) {
    _selectedClient = client;
    clientCoordinates = LatLng(client!.latitude, client.longitude);
    notifyListeners();
  }

  void setSelectedCarrier(Carrier? carrier) {
    _selectedCarrier = carrier;
    notifyListeners();
  }

  void setPaymentMethod(PaymentMethod method) {
    _paymentMethod = method;
    if (method != PaymentMethod.creditCard) {
      _installments = 1;
    } else {
      if (!orderUseCase.validateInstallments(
        paymentMethod: method,
        installments: _installments,
        orderSubtotal: itemsNetTotal,
      )) {
        _installments = 1;
      }
    }
    notifyListeners();
  }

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

  void setOrderNotes(String notes) {
    _orderNotes = notes;
    notifyListeners();
  }

  bool setPaymentNotes(String notes) {
    if (notes.length > 90) {
      _errorMessage = 'Payment notes cannot exceed 90 characters.';
      notifyListeners();
      return false;
    }
    _paymentNotes = notes;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  void setDeliveryDate(String? date) {
    _deliveryDate = date;
    notifyListeners();
  }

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
    if (_paymentMethod == PaymentMethod.creditCard) {
      if (!orderUseCase.validateInstallments(
        paymentMethod: _paymentMethod,
        installments: _installments,
        orderSubtotal: itemsNetTotal,
      )) {
        _installments = 1;
      }
    }
    notifyListeners();
  }

  void removeItem(int index) {
    _selectedItems.removeAt(index);
    if (_paymentMethod == PaymentMethod.creditCard) {
      if (!orderUseCase.validateInstallments(
        paymentMethod: _paymentMethod,
        installments: _installments,
        orderSubtotal: itemsNetTotal,
      )) {
        _installments = 1;
      }
    }
    notifyListeners();
  }

  Future<bool> saveOrder({int? orderId}) async {
    if (_selectedClient == null) {
      _errorMessage = 'Please select a customer.';
      notifyListeners();
      return false;
    }
    if (_selectedItems.isEmpty) {
      _errorMessage = 'Please add at least one product.';
      notifyListeners();
      return false;
    }
    if (_selectedCarrier == null) {
      _errorMessage = 'Please select a carrier.';
      notifyListeners();
      return false;
    }

    _isSaving = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final identifier = orderId == null
          ? 'ORD-${DateTime.now().millisecondsSinceEpoch.toString().substring(5)}'
          : 'ORD-$orderId';

      final order = Order(
        id: orderId,
        identifier: identifier,
        clientId: _selectedClient!.id!,
        carrierId: _selectedCarrier?.id,
        paymentMethod: _paymentMethod,
        installments: _installments,
        totalPrice: finalOrderTotal,
        deliveryDate: _deliveryDate,
        distance: distanceKm,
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
      _isSaving = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isSaving = false;
      notifyListeners();
      return false;
    }
  }
}

extension OrderDetailIterableExtension<T> on Iterable<T> {
  T? firstWhereOrNull(bool Function(T) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
