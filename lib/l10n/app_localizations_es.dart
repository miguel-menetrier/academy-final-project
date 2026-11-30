// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get settingsTitle => 'Configuración';

  @override
  String get testPageTitle => 'Página de Prueba';

  @override
  String get darkMode => 'Modo Oscuro';

  @override
  String get language => 'Idioma';

  @override
  String get testContent =>
      'This page verifies that your theme and language settings persist globally!';

  @override
  String get homeTitle => 'Inicio';

  @override
  String get appSettings => 'App Settings';

  @override
  String get storeSettings => 'Store Settings';

  @override
  String get settingsTooltip => 'Configuración';

  @override
  String get storeSettingsMenu => 'Configuración de la Tienda';

  @override
  String get productsMenu => 'Productos';

  @override
  String get clientsMenu => 'Clientes';

  @override
  String get carriersMenu => 'Transportistas';

  @override
  String get ordersMenu => 'Pedidos';

  @override
  String get storeSettingsTitle => 'Configuración de la Tienda';

  @override
  String get storeSettingsSaved =>
      '¡Configuración de la tienda guardada con éxito!';

  @override
  String get pleaseEnterCnpjFirst => 'Ingresa un CNPJ primero.';

  @override
  String get cnpjFetchedSuccess => '¡Datos de la empresa obtenidos con éxito!';

  @override
  String get pleaseEnterCepFirst => 'Ingresa un CEP primero.';

  @override
  String get addressFetchedSuccess => '¡Dirección obtenida con éxito!';

  @override
  String get coordinatesFetchedSuccess => '¡Coordenadas obtenidas con éxito!';

  @override
  String get cnpjLabel => 'CNPJ';

  @override
  String get cnpjRequired => 'El CNPJ es obligatorio';

  @override
  String get fetchCnpjTooltip => 'Buscar datos del CNPJ';

  @override
  String get storeNameLabel => 'Nombre de la Tienda';

  @override
  String get storeNameRequired => 'El nombre de la tienda es obligatorio';

  @override
  String get corporateNameLabel => 'Razón Social';

  @override
  String get corporateNameRequired => 'La razón social es obligatoria';

  @override
  String get storeAddressSection => 'Dirección de la Tienda';

  @override
  String get cepLabel => 'CEP';

  @override
  String get cepRequired => 'El CEP es obligatorio';

  @override
  String get fetchCepTooltip => 'Buscar dirección por CEP';

  @override
  String get streetLabel => 'Calle';

  @override
  String get streetRequired => 'La calle es obligatoria';

  @override
  String get numberLabel => 'Número';

  @override
  String get numberRequired => 'El número es obligatorio';

  @override
  String get cityLabel => 'Ciudad';

  @override
  String get cityRequired => 'La ciudad es obligatoria';

  @override
  String get stateLabel => 'Estado';

  @override
  String get stateRequired => 'El estado es obligatorio';

  @override
  String get storeCoordinatesSection => 'Coordenadas de la Tienda';

  @override
  String get latitudeLabel => 'Latitud';

  @override
  String get latitudeRequired => 'Latitud obligatoria';

  @override
  String get longitudeLabel => 'Longitud';

  @override
  String get longitudeRequired => 'Longitud obligatoria';

  @override
  String get fetchCoordinatesButton => 'Buscar Coordenadas';

  @override
  String get takePhotoOption => 'Tomar una foto';

  @override
  String get chooseFromGalleryOption => 'Elegir de la galería';

  @override
  String get productsListTitle => 'Productos';

  @override
  String get refreshTooltip => 'Actualizar';

  @override
  String get noProductsFound => 'No se encontraron productos.';

  @override
  String get addProductButton => 'Agregar Producto';

  @override
  String productBrandLabel(String brand) {
    return 'Marca: $brand';
  }

  @override
  String productPriceLabel(String price) {
    return 'Precio: \$$price';
  }

  @override
  String get newProductTitle => 'Nuevo Producto';

  @override
  String get productDetailsTitle => 'Detalles del Producto';

  @override
  String get takePictureOption => 'Tomar una foto';

  @override
  String get productSavedSuccess => '¡Producto guardado con éxito!';

  @override
  String get deleteProductTitle => 'Eliminar Producto';

  @override
  String get deleteProductConfirmation =>
      '¿Estás seguro de que deseas eliminar este producto?';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get deleteAction => 'Eliminar';

  @override
  String get productDeletedSuccess => '¡Producto eliminado con éxito!';

  @override
  String get newImageBadge => 'Nuevo';

  @override
  String get productImagesSection => 'Imágenes del Producto';

  @override
  String get tapToViewLabel => 'Toca para ver';

  @override
  String get noImagesAvailable => 'No hay imágenes disponibles';

  @override
  String get addImageLabel => 'Agregar Imagen';

  @override
  String get saveTooltip => 'Guardar';

  @override
  String get deleteTooltip => 'Eliminar';

  @override
  String get editProductTooltip => 'Editar Producto';

  @override
  String get productNameLabel => 'Nombre del Producto *';

  @override
  String get pleaseEnterProductName => 'Ingresa el nombre del producto';

  @override
  String get brandLabel => 'Marca *';

  @override
  String get pleaseEnterBrand => 'Ingresa la marca';

  @override
  String get priceLabel => 'Precio *';

  @override
  String get pricePrefix => '\$ ';

  @override
  String get pleaseEnterPrice => 'Ingresa el precio';

  @override
  String get pleaseEnterValidPrice => 'Ingresa un precio positivo válido';

  @override
  String get barcodeLabel => 'Código de Barras';

  @override
  String get pleaseEnterBarcode => 'Ingresa un código de barras';

  @override
  String get descriptionOptionalLabel => 'Descripción (Opcional)';

  @override
  String get removeImageTooltip => 'Eliminar imagen';

  @override
  String get newClientTitle => 'Nuevo Cliente';

  @override
  String get clientDetailsTitle => 'Detalles del Cliente';

  @override
  String get clientSavedSuccess => '¡Cliente guardado con éxito!';

  @override
  String get deleteClientTitle => 'Eliminar Cliente';

  @override
  String get deleteClientConfirmation =>
      '¿Estás seguro de que deseas eliminar este cliente?';

  @override
  String get clientDeletedSuccess => '¡Cliente eliminado con éxito!';

  @override
  String get clientNameLabel => 'Nombre del Cliente';

  @override
  String get clientNameRequired => 'El nombre del cliente es obligatorio';

  @override
  String get phoneLabel => 'Teléfono';

  @override
  String get pleaseEnterPhoneNumber => 'Ingresa un número de teléfono';

  @override
  String get pleaseEnterValidPhoneNumber =>
      'Ingresa un número de teléfono válido';

  @override
  String get emailLabel => 'Correo electrónico';

  @override
  String get pleaseEnterEmail => 'Ingresa un correo electrónico';

  @override
  String get pleaseEnterValidEmail => 'Ingresa un correo electrónico válido';

  @override
  String get businessTypeLabel => 'Tipo de Negocio';

  @override
  String get businessTypeGym => 'Gimnasio';

  @override
  String get businessTypeSchool => 'Escuela';

  @override
  String get businessTypeOther => 'Otro';

  @override
  String get pleaseSelectBusinessType => 'Selecciona un tipo de negocio';

  @override
  String get addressInformationSection => 'Información de Dirección';

  @override
  String get coordinatesSection => 'Coordenadas';

  @override
  String get clientsListTitle => 'Clientes';

  @override
  String get noClientsFound => 'No se encontraron clientes.';

  @override
  String get addClientButton => 'Agregar Cliente';

  @override
  String clientCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String clientLocationLabel(String location) {
    return 'Ubicación: $location';
  }

  @override
  String get carriersListTitle => 'Transportistas';

  @override
  String get noCarriersFound => 'No se encontraron transportistas.';

  @override
  String get addCarrierButton => 'Agregar Transportista';

  @override
  String carrierCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String carrierRatesLabel(String costPerKm, String minimumPrice) {
    return 'Costo/km: R\$ $costPerKm | Precio Mín.: R\$ $minimumPrice';
  }

  @override
  String get newCarrierTitle => 'Nueva Transportista';

  @override
  String get carrierDetailsTitle => 'Detalles de la Transportista';

  @override
  String get carrierSavedSuccess => '¡Transportista guardada con éxito!';

  @override
  String get deleteCarrierTitle => 'Eliminar Transportista';

  @override
  String get deleteCarrierConfirmation =>
      '¿Estás seguro de que deseas eliminar esta transportista?';

  @override
  String get carrierDeletedSuccess => '¡Transportista eliminada con éxito!';

  @override
  String get carrierNameLabel => 'Nombre de la Transportista';

  @override
  String get carrierNameRequired =>
      'El nombre de la transportista es obligatorio';

  @override
  String get costPerKmLabel => 'Costo por KM (R\$)';

  @override
  String get minimumPriceLabel => 'Precio Mínimo (R\$)';

  @override
  String get requiredField => 'Obligatorio';

  @override
  String get invalidValue => 'Valor inválido';

  @override
  String get ordersListTitle => 'Pedidos';

  @override
  String get noOrdersFound => 'No se encontraron pedidos.';

  @override
  String get createOrderButton => 'Crear Pedido';

  @override
  String orderIdentifierLabel(String identifier) {
    return 'Pedido #$identifier';
  }

  @override
  String orderClientLabel(String clientName) {
    return 'Cliente: $clientName';
  }

  @override
  String orderDeliveryDateLabel(String deliveryDate) {
    return 'Fecha de Entrega: $deliveryDate';
  }

  @override
  String get deliveryDateNotSet => 'No definida';

  @override
  String get orderSelectClientTitle => 'Paso 1: Cliente';

  @override
  String get confirmCustomerTitle => 'Confirmar Cliente';

  @override
  String confirmCustomerMessage(String customerName) {
    return '¿Deseas seleccionar \"$customerName\" para este pedido?';
  }

  @override
  String get confirmAndProceedAction => 'Confirmar y Continuar';

  @override
  String get noCustomersFoundMessage =>
      'No se encontraron clientes. Agrega un cliente primero.';

  @override
  String customerCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String customerCityLabel(String city) {
    return 'Ciudad: $city';
  }

  @override
  String get orderSelectProductsTitle => 'Paso 2: Productos';

  @override
  String unitPriceLabel(String price) {
    return 'Precio Unitario: R\$ $price';
  }

  @override
  String get quantityLabel => 'Cantidad';

  @override
  String get discountPercentageLabel => 'Porcentaje de Descuento (%)';

  @override
  String get quantityMustBeGreaterThanZero =>
      'La cantidad debe ser mayor que cero.';

  @override
  String get discountMustBeBetweenZeroAndHundred =>
      'El descuento debe estar entre 0% y 100%.';

  @override
  String get addToOrderButton => 'Agregar al Pedido';

  @override
  String get noProductsInCatalog =>
      'No se encontraron productos en el catálogo.';

  @override
  String itemsAddedLabel(int count) {
    return 'Artículos Agregados: $count';
  }

  @override
  String subtotalLabel(String subtotal) {
    return 'Subtotal: R\$ $subtotal';
  }

  @override
  String productCatalogSubtitle(String brand, String price) {
    return 'Marca: $brand | Precio: R\$ $price';
  }

  @override
  String selectedItemChipLabel(int qty, String discount) {
    return '${qty}x ($discount% de desc.)';
  }

  @override
  String get proceedToCarrierSelectionButton =>
      'Continuar a Selección de Transportista';

  @override
  String get orderCarrierSelectTitle => 'Paso 3: Transportista';

  @override
  String get confirmCarrierTitle => 'Confirmar Transportista';

  @override
  String confirmCarrierMessage(String carrierName) {
    return '¿Deseas seleccionar \"$carrierName\" para la entrega de este pedido?';
  }

  @override
  String get noCarriersAvailableMessage =>
      'No hay transportistas disponibles. Registra una transportista primero en el módulo de Transportistas.';

  @override
  String get calculatingRouteLabel => 'Calculando ruta...';

  @override
  String deliveryDistanceLabel(String distance) {
    return 'Distancia de Entrega: $distance km';
  }

  @override
  String shippingCostLabel(String shipping) {
    return 'Envío: R\$ $shipping';
  }

  @override
  String get storeLocationMarkerTitle => 'Ubicación de la Tienda';

  @override
  String get customerDeliveryLocationMarkerTitle =>
      'Ubicación de Entrega del Cliente';

  @override
  String get selectCarrierHeader =>
      'Selecciona una Transportista para el Envío:';

  @override
  String carrierCostAndMinLabel(String costPerKm, String minPrice) {
    return 'Costo por km: R\$ $costPerKm | Mín.: R\$ $minPrice';
  }

  @override
  String estimatedShippingLabel(String shipping) {
    return 'Envío Estimado: R\$ $shipping';
  }

  @override
  String get proceedToPaymentAndSummaryButton => 'Continuar a Pago y Resumen';

  @override
  String get orderPaymentSelectTitle => 'Paso 4: Pago y Revisión';

  @override
  String get deliveryDateFormatError =>
      'La fecha de entrega debe tener el formato AAAA-MM-DD.';

  @override
  String get deliveryDateInvalidError =>
      'La fecha de entrega no es una fecha de calendario válida.';

  @override
  String cartItemsModalTitle(int count) {
    return 'Artículos del Carrito ($count)';
  }

  @override
  String get noItemsInCartMessage => 'No hay artículos en el carrito.';

  @override
  String cartItemLineLabel(int qty, String unitPrice) {
    return '$qty x R\$ $unitPrice';
  }

  @override
  String cartItemDiscountLabel(String discount, String gross) {
    return 'Descuento: $discount% (Bruto: R\$ $gross)';
  }

  @override
  String get itemsNetTotalLabel => 'Total Neto de Artículos:';

  @override
  String get orderDetailsSummaryTitle => 'Resumen de Detalles del Pedido';

  @override
  String get noneValue => 'Ninguno';

  @override
  String summaryCustomerLabel(String customerName) {
    return 'Cliente: $customerName';
  }

  @override
  String summaryCarrierLabel(String carrierName, String distance) {
    return 'Transportista: $carrierName ($distance km)';
  }

  @override
  String summaryItemsCountLabel(int count) {
    return 'Artículos: $count productos';
  }

  @override
  String get viewItemsButton => 'Ver Artículos';

  @override
  String get financialBreakdownTitle => 'Desglose Financiero';

  @override
  String get itemsGrossTotalLabel => 'Total Bruto de Artículos:';

  @override
  String get shippingCostBreakdownLabel => 'Costo de Envío:';

  @override
  String get creditCardSurchargeLabel => 'Recargo Tarjeta de Crédito (4%):';

  @override
  String get finalOrderTotalLabel => 'Total Final del Pedido:';

  @override
  String get paymentMethodAndInstallmentsTitle => 'Método de Pago y Cuotas';

  @override
  String get paymentMethodLabel => 'Método de Pago';

  @override
  String get paymentMethodCreditCard => 'Tarjeta de Crédito';

  @override
  String get paymentMethodCash => 'Efectivo';

  @override
  String get paymentMethodBankTransfer => 'Transferencia Bancaria (TED/DOC)';

  @override
  String get paymentMethodPix => 'PIX';

  @override
  String get installmentsLabel => 'Cuotas (aplica recargo del 4%)';

  @override
  String installmentsOptionLabel(int count, String minNotMet) {
    return '$count cuotas$minNotMet';
  }

  @override
  String get minAmountNotMetSuffix => ' (Monto mínimo no alcanzado)';

  @override
  String get deliveryDateAndNotesTitle => 'Fecha de Entrega y Notas';

  @override
  String get deliveryDateLabel => 'Fecha de Entrega (AAAA-MM-DD)';

  @override
  String get deliveryDateHint => 'ej.: 2025-12-31';

  @override
  String get selectDeliveryDateTooltip => 'Seleccionar Fecha de Entrega';

  @override
  String get internalOrderNotesLabel =>
      'Notas Internas del Pedido (Nunca en el PDF)';

  @override
  String get paymentNotesLabel =>
      'Notas de Pago (Máx. 90 caracteres, aparece en el PDF)';

  @override
  String get finalizeAndSaveOrderButton => 'Finalizar y Guardar Pedido';
}
