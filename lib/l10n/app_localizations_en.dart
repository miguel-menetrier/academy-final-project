// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get settingsTitle => 'Settings';

  @override
  String get testPageTitle => 'Test Page';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get language => 'Language';

  @override
  String get testContent =>
      'This page verifies that your theme and language settings persist globally!';

  @override
  String get homeTitle => 'Home';

  @override
  String get appSettings => 'App Settings';

  @override
  String get storeSettings => 'Store Settings';

  @override
  String get settingsTooltip => 'Settings';

  @override
  String get storeSettingsMenu => 'Store Settings';

  @override
  String get productsMenu => 'Products';

  @override
  String get clientsMenu => 'Clients';

  @override
  String get carriersMenu => 'Carriers';

  @override
  String get ordersMenu => 'Orders';

  @override
  String get storeSettingsTitle => 'Store Settings';

  @override
  String get storeSettingsSaved => 'Store settings saved successfully!';

  @override
  String get pleaseEnterCnpjFirst => 'Please enter a CNPJ first.';

  @override
  String get cnpjFetchedSuccess => 'Company data fetched successfully!';

  @override
  String get pleaseEnterCepFirst => 'Please enter a CEP first.';

  @override
  String get addressFetchedSuccess => 'Address fetched successfully!';

  @override
  String get coordinatesFetchedSuccess => 'Coordinates fetched successfully!';

  @override
  String get cnpjLabel => 'CNPJ';

  @override
  String get cnpjRequired => 'CNPJ is required';

  @override
  String get fetchCnpjTooltip => 'Fetch CNPJ Data';

  @override
  String get storeNameLabel => 'Store Name';

  @override
  String get storeNameRequired => 'Store name is required';

  @override
  String get corporateNameLabel => 'Corporate Name';

  @override
  String get corporateNameRequired => 'Corporate name is required';

  @override
  String get storeAddressSection => 'Store Address';

  @override
  String get cepLabel => 'CEP';

  @override
  String get cepRequired => 'CEP is required';

  @override
  String get fetchCepTooltip => 'Fetch Address by CEP';

  @override
  String get streetLabel => 'Street';

  @override
  String get streetRequired => 'Street is required';

  @override
  String get numberLabel => 'Number';

  @override
  String get numberRequired => 'Number is required';

  @override
  String get cityLabel => 'City';

  @override
  String get cityRequired => 'City is required';

  @override
  String get stateLabel => 'State';

  @override
  String get stateRequired => 'State is required';

  @override
  String get storeCoordinatesSection => 'Store Coordinates';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get latitudeRequired => 'Latitude required';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String get longitudeRequired => 'Longitude required';

  @override
  String get fetchCoordinatesButton => 'Fetch Coordinates';

  @override
  String get takePhotoOption => 'Take a photo';

  @override
  String get chooseFromGalleryOption => 'Choose from gallery';

  @override
  String get productsListTitle => 'Products';

  @override
  String get refreshTooltip => 'Refresh';

  @override
  String get noProductsFound => 'No products found.';

  @override
  String get addProductButton => 'Add Product';

  @override
  String productBrandLabel(String brand) {
    return 'Brand: $brand';
  }

  @override
  String productPriceLabel(String price) {
    return 'Price: \$$price';
  }

  @override
  String get newProductTitle => 'New Product';

  @override
  String get productDetailsTitle => 'Product Details';

  @override
  String get takePictureOption => 'Take a picture';

  @override
  String get productSavedSuccess => 'Product saved successfully!';

  @override
  String get deleteProductTitle => 'Delete Product';

  @override
  String get deleteProductConfirmation =>
      'Are you sure you want to delete this product?';

  @override
  String get cancelAction => 'Cancel';

  @override
  String get deleteAction => 'Delete';

  @override
  String get productDeletedSuccess => 'Product deleted successfully!';

  @override
  String get newImageBadge => 'New';

  @override
  String get productImagesSection => 'Product Images';

  @override
  String get tapToViewLabel => 'Tap to view';

  @override
  String get noImagesAvailable => 'No images available';

  @override
  String get addImageLabel => 'Add Image';

  @override
  String get saveTooltip => 'Save';

  @override
  String get deleteTooltip => 'Delete';

  @override
  String get editProductTooltip => 'Edit Product';

  @override
  String get productNameLabel => 'Product Name *';

  @override
  String get pleaseEnterProductName => 'Please enter product name';

  @override
  String get brandLabel => 'Brand *';

  @override
  String get pleaseEnterBrand => 'Please enter brand';

  @override
  String get priceLabel => 'Price *';

  @override
  String get pricePrefix => '\$ ';

  @override
  String get pleaseEnterPrice => 'Please enter price';

  @override
  String get pleaseEnterValidPrice => 'Please enter a valid positive price';

  @override
  String get barcodeLabel => 'Barcode';

  @override
  String get pleaseEnterBarcode => 'Please enter a barcode';

  @override
  String get descriptionOptionalLabel => 'Description (Optional)';

  @override
  String get removeImageTooltip => 'Remove image';

  @override
  String get newClientTitle => 'New Client';

  @override
  String get clientDetailsTitle => 'Client Details';

  @override
  String get clientSavedSuccess => 'Client saved successfully!';

  @override
  String get deleteClientTitle => 'Delete Client';

  @override
  String get deleteClientConfirmation =>
      'Are you sure you want to delete this client?';

  @override
  String get clientDeletedSuccess => 'Client deleted successfully!';

  @override
  String get clientNameLabel => 'Client Name';

  @override
  String get clientNameRequired => 'Client name is required';

  @override
  String get phoneLabel => 'Phone';

  @override
  String get pleaseEnterPhoneNumber => 'Please enter a phone number';

  @override
  String get pleaseEnterValidPhoneNumber => 'Please enter a valid phone number';

  @override
  String get emailLabel => 'Email';

  @override
  String get pleaseEnterEmail => 'Please enter an email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get businessTypeLabel => 'Business Type';

  @override
  String get businessTypeGym => 'Gym';

  @override
  String get businessTypeSchool => 'School';

  @override
  String get businessTypeOther => 'Other';

  @override
  String get pleaseSelectBusinessType => 'Please select a business type';

  @override
  String get addressInformationSection => 'Address Information';

  @override
  String get coordinatesSection => 'Coordinates';

  @override
  String get clientsListTitle => 'Clients';

  @override
  String get noClientsFound => 'No clients found.';

  @override
  String get addClientButton => 'Add Client';

  @override
  String clientCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String clientLocationLabel(String location) {
    return 'Location: $location';
  }

  @override
  String get carriersListTitle => 'Carriers';

  @override
  String get noCarriersFound => 'No carriers found.';

  @override
  String get addCarrierButton => 'Add Carrier';

  @override
  String carrierCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String carrierRatesLabel(String costPerKm, String minimumPrice) {
    return 'Cost/km: R\$ $costPerKm | Min Price: R\$ $minimumPrice';
  }

  @override
  String get newCarrierTitle => 'New Carrier';

  @override
  String get carrierDetailsTitle => 'Carrier Details';

  @override
  String get carrierSavedSuccess => 'Carrier saved successfully!';

  @override
  String get deleteCarrierTitle => 'Delete Carrier';

  @override
  String get deleteCarrierConfirmation =>
      'Are you sure you want to delete this carrier?';

  @override
  String get carrierDeletedSuccess => 'Carrier deleted successfully!';

  @override
  String get carrierNameLabel => 'Carrier Name';

  @override
  String get carrierNameRequired => 'Carrier name is required';

  @override
  String get costPerKmLabel => 'Cost per KM (R\$)';

  @override
  String get minimumPriceLabel => 'Minimum Price (R\$)';

  @override
  String get requiredField => 'Required';

  @override
  String get invalidValue => 'Invalid value';

  @override
  String get ordersListTitle => 'Orders';

  @override
  String get noOrdersFound => 'No orders found.';

  @override
  String get createOrderButton => 'Create Order';

  @override
  String orderIdentifierLabel(String identifier) {
    return 'Order #$identifier';
  }

  @override
  String orderClientLabel(String clientName) {
    return 'Client: $clientName';
  }

  @override
  String orderDeliveryDateLabel(String deliveryDate) {
    return 'Delivery Date: $deliveryDate';
  }

  @override
  String get deliveryDateNotSet => 'Not set';

  @override
  String get orderSelectClientTitle => 'Step 1: Customer';

  @override
  String get confirmCustomerTitle => 'Confirm Customer';

  @override
  String confirmCustomerMessage(String customerName) {
    return 'Do you want to select \"$customerName\" for this order?';
  }

  @override
  String get confirmAndProceedAction => 'Confirm & Proceed';

  @override
  String get noCustomersFoundMessage =>
      'No customers found. Please add a customer first.';

  @override
  String customerCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String customerCityLabel(String city) {
    return 'City: $city';
  }

  @override
  String get orderSelectProductsTitle => 'Step 2: Products';

  @override
  String unitPriceLabel(String price) {
    return 'Unit Price: R\$ $price';
  }

  @override
  String get quantityLabel => 'Quantity';

  @override
  String get discountPercentageLabel => 'Discount Percentage (%)';

  @override
  String get quantityMustBeGreaterThanZero =>
      'Quantity must be greater than zero.';

  @override
  String get discountMustBeBetweenZeroAndHundred =>
      'Discount must be between 0% and 100%.';

  @override
  String get addToOrderButton => 'Add to Order';

  @override
  String get noProductsInCatalog => 'No products found in the catalog.';

  @override
  String itemsAddedLabel(int count) {
    return 'Items Added: $count';
  }

  @override
  String subtotalLabel(String subtotal) {
    return 'Subtotal: R\$ $subtotal';
  }

  @override
  String productCatalogSubtitle(String brand, String price) {
    return 'Brand: $brand | Price: R\$ $price';
  }

  @override
  String selectedItemChipLabel(int qty, String discount) {
    return '${qty}x ($discount% off)';
  }

  @override
  String get proceedToCarrierSelectionButton => 'Proceed to Carrier Selection';

  @override
  String get orderCarrierSelectTitle => 'Step 3: Carrier';

  @override
  String get confirmCarrierTitle => 'Confirm Carrier';

  @override
  String confirmCarrierMessage(String carrierName) {
    return 'Do you want to select \"$carrierName\" for this order delivery?';
  }

  @override
  String get noCarriersAvailableMessage =>
      'No carriers available. Please register a carrier first in the Carriers module.';

  @override
  String get calculatingRouteLabel => 'Calculating route...';

  @override
  String deliveryDistanceLabel(String distance) {
    return 'Delivery Distance: $distance km';
  }

  @override
  String shippingCostLabel(String shipping) {
    return 'Shipping: R\$ $shipping';
  }

  @override
  String get storeLocationMarkerTitle => 'Store Location';

  @override
  String get customerDeliveryLocationMarkerTitle =>
      'Customer Delivery Location';

  @override
  String get selectCarrierHeader => 'Select a Carrier for Shipping:';

  @override
  String carrierCostAndMinLabel(String costPerKm, String minPrice) {
    return 'Cost per km: R\$ $costPerKm | Min: R\$ $minPrice';
  }

  @override
  String estimatedShippingLabel(String shipping) {
    return 'Estimated Shipping: R\$ $shipping';
  }

  @override
  String get proceedToPaymentAndSummaryButton => 'Proceed to Payment & Summary';

  @override
  String get orderPaymentSelectTitle => 'Step 4: Payment & Review';

  @override
  String get deliveryDateFormatError =>
      'Delivery date must be in YYYY-MM-DD format.';

  @override
  String get deliveryDateInvalidError =>
      'Delivery date is not a valid calendar date.';

  @override
  String cartItemsModalTitle(int count) {
    return 'Cart Items ($count)';
  }

  @override
  String get noItemsInCartMessage => 'No items in the cart.';

  @override
  String cartItemLineLabel(int qty, String unitPrice) {
    return '$qty x R\$ $unitPrice';
  }

  @override
  String cartItemDiscountLabel(String discount, String gross) {
    return 'Discount: $discount% (Gross: R\$ $gross)';
  }

  @override
  String get itemsNetTotalLabel => 'Items Net Total:';

  @override
  String get orderDetailsSummaryTitle => 'Order Details Summary';

  @override
  String get noneValue => 'None';

  @override
  String summaryCustomerLabel(String customerName) {
    return 'Customer: $customerName';
  }

  @override
  String summaryCarrierLabel(String carrierName, String distance) {
    return 'Carrier: $carrierName ($distance km)';
  }

  @override
  String summaryItemsCountLabel(int count) {
    return 'Items: $count products';
  }

  @override
  String get viewItemsButton => 'View Items';

  @override
  String get financialBreakdownTitle => 'Financial Breakdown';

  @override
  String get itemsGrossTotalLabel => 'Items Gross Total:';

  @override
  String get shippingCostBreakdownLabel => 'Shipping Cost:';

  @override
  String get creditCardSurchargeLabel => 'Credit Card Surcharge (4%):';

  @override
  String get finalOrderTotalLabel => 'Final Order Total:';

  @override
  String get paymentMethodAndInstallmentsTitle =>
      'Payment Method & Installments';

  @override
  String get paymentMethodLabel => 'Payment Method';

  @override
  String get paymentMethodCreditCard => 'Credit Card';

  @override
  String get paymentMethodCash => 'Cash';

  @override
  String get paymentMethodBankTransfer => 'Bank Transfer (TED/DOC)';

  @override
  String get paymentMethodPix => 'PIX';

  @override
  String get installmentsLabel => 'Installments (4% surcharge applies)';

  @override
  String installmentsOptionLabel(int count, String minNotMet) {
    return '$count installments$minNotMet';
  }

  @override
  String get minAmountNotMetSuffix => ' (Min amount not met)';

  @override
  String get deliveryDateAndNotesTitle => 'Delivery Date & Notes';

  @override
  String get deliveryDateLabel => 'Delivery Date (YYYY-MM-DD)';

  @override
  String get deliveryDateHint => 'e.g., 2025-12-31';

  @override
  String get selectDeliveryDateTooltip => 'Select Delivery Date';

  @override
  String get internalOrderNotesLabel => 'Internal Order Notes (Never in PDF)';

  @override
  String get paymentNotesLabel =>
      'Payment Notes (Max 90 chars, appears in PDF)';

  @override
  String get finalizeAndSaveOrderButton => 'Finalize & Save Order';
}
