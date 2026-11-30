// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get settingsTitle => 'Configurações';

  @override
  String get testPageTitle => 'Página de Teste';

  @override
  String get darkMode => 'Modo Escuro';

  @override
  String get language => 'Idioma';

  @override
  String get testContent =>
      'This page verifies that your theme and language settings persist globally!';

  @override
  String get homeTitle => 'Início';

  @override
  String get appSettings => 'App Settings';

  @override
  String get storeSettings => 'Store Settings';

  @override
  String get settingsTooltip => 'Configurações';

  @override
  String get storeSettingsMenu => 'Configurações da Loja';

  @override
  String get productsMenu => 'Produtos';

  @override
  String get clientsMenu => 'Clientes';

  @override
  String get carriersMenu => 'Transportadoras';

  @override
  String get ordersMenu => 'Pedidos';

  @override
  String get storeSettingsTitle => 'Configurações da Loja';

  @override
  String get storeSettingsSaved => 'Configurações da loja salvas com sucesso!';

  @override
  String get pleaseEnterCnpjFirst => 'Informe um CNPJ primeiro.';

  @override
  String get cnpjFetchedSuccess => 'Dados da empresa obtidos com sucesso!';

  @override
  String get pleaseEnterCepFirst => 'Informe um CEP primeiro.';

  @override
  String get addressFetchedSuccess => 'Endereço obtido com sucesso!';

  @override
  String get coordinatesFetchedSuccess => 'Coordenadas obtidas com sucesso!';

  @override
  String get cnpjLabel => 'CNPJ';

  @override
  String get cnpjRequired => 'O CNPJ é obrigatório';

  @override
  String get fetchCnpjTooltip => 'Buscar dados do CNPJ';

  @override
  String get storeNameLabel => 'Nome da Loja';

  @override
  String get storeNameRequired => 'O nome da loja é obrigatório';

  @override
  String get corporateNameLabel => 'Razão Social';

  @override
  String get corporateNameRequired => 'A razão social é obrigatória';

  @override
  String get storeAddressSection => 'Endereço da Loja';

  @override
  String get cepLabel => 'CEP';

  @override
  String get cepRequired => 'O CEP é obrigatório';

  @override
  String get fetchCepTooltip => 'Buscar endereço pelo CEP';

  @override
  String get streetLabel => 'Logradouro';

  @override
  String get streetRequired => 'O logradouro é obrigatório';

  @override
  String get numberLabel => 'Número';

  @override
  String get numberRequired => 'O número é obrigatório';

  @override
  String get cityLabel => 'Cidade';

  @override
  String get cityRequired => 'A cidade é obrigatória';

  @override
  String get stateLabel => 'Estado';

  @override
  String get stateRequired => 'O estado é obrigatório';

  @override
  String get storeCoordinatesSection => 'Coordenadas da Loja';

  @override
  String get latitudeLabel => 'Latitude';

  @override
  String get latitudeRequired => 'Latitude obrigatória';

  @override
  String get longitudeLabel => 'Longitude';

  @override
  String get longitudeRequired => 'Longitude obrigatória';

  @override
  String get fetchCoordinatesButton => 'Buscar Coordenadas';

  @override
  String get takePhotoOption => 'Tirar uma foto';

  @override
  String get chooseFromGalleryOption => 'Escolher da galeria';

  @override
  String get productsListTitle => 'Produtos';

  @override
  String get refreshTooltip => 'Atualizar';

  @override
  String get noProductsFound => 'Nenhum produto encontrado.';

  @override
  String get addProductButton => 'Adicionar Produto';

  @override
  String productBrandLabel(String brand) {
    return 'Marca: $brand';
  }

  @override
  String productPriceLabel(String price) {
    return 'Preço: R\$ $price';
  }

  @override
  String get newProductTitle => 'Novo Produto';

  @override
  String get productDetailsTitle => 'Detalhes do Produto';

  @override
  String get takePictureOption => 'Tirar uma foto';

  @override
  String get productSavedSuccess => 'Produto salvo com sucesso!';

  @override
  String get deleteProductTitle => 'Excluir Produto';

  @override
  String get deleteProductConfirmation =>
      'Tem certeza de que deseja excluir este produto?';

  @override
  String get cancelAction => 'Cancelar';

  @override
  String get deleteAction => 'Excluir';

  @override
  String get productDeletedSuccess => 'Produto excluído com sucesso!';

  @override
  String get newImageBadge => 'Novo';

  @override
  String get productImagesSection => 'Imagens do Produto';

  @override
  String get tapToViewLabel => 'Toque para ampliar';

  @override
  String get noImagesAvailable => 'Nenhuma imagem disponível';

  @override
  String get addImageLabel => 'Adicionar Imagem';

  @override
  String get saveTooltip => 'Salvar';

  @override
  String get deleteTooltip => 'Excluir';

  @override
  String get editProductTooltip => 'Editar Produto';

  @override
  String get productNameLabel => 'Nome do Produto *';

  @override
  String get pleaseEnterProductName => 'Informe o nome do produto';

  @override
  String get brandLabel => 'Marca *';

  @override
  String get pleaseEnterBrand => 'Informe a marca';

  @override
  String get priceLabel => 'Preço *';

  @override
  String get pricePrefix => 'R\$ ';

  @override
  String get pleaseEnterPrice => 'Informe o preço';

  @override
  String get pleaseEnterValidPrice => 'Informe um preço positivo válido';

  @override
  String get barcodeLabel => 'Código de Barras';

  @override
  String get pleaseEnterBarcode => 'Informe um código de barras';

  @override
  String get descriptionOptionalLabel => 'Descrição (Opcional)';

  @override
  String get removeImageTooltip => 'Remover imagem';

  @override
  String get newClientTitle => 'Novo Cliente';

  @override
  String get clientDetailsTitle => 'Detalhes do Cliente';

  @override
  String get clientSavedSuccess => 'Cliente salvo com sucesso!';

  @override
  String get deleteClientTitle => 'Excluir Cliente';

  @override
  String get deleteClientConfirmation =>
      'Tem certeza de que deseja excluir este cliente?';

  @override
  String get clientDeletedSuccess => 'Cliente excluído com sucesso!';

  @override
  String get clientNameLabel => 'Nome do Cliente';

  @override
  String get clientNameRequired => 'O nome do cliente é obrigatório';

  @override
  String get phoneLabel => 'Telefone';

  @override
  String get pleaseEnterPhoneNumber => 'Informe um número de telefone';

  @override
  String get pleaseEnterValidPhoneNumber =>
      'Informe um número de telefone válido';

  @override
  String get emailLabel => 'E-mail';

  @override
  String get pleaseEnterEmail => 'Informe um e-mail';

  @override
  String get pleaseEnterValidEmail => 'Informe um e-mail válido';

  @override
  String get businessTypeLabel => 'Tipo de Negócio';

  @override
  String get businessTypeGym => 'Academia';

  @override
  String get businessTypeSchool => 'Escola';

  @override
  String get businessTypeOther => 'Outro';

  @override
  String get pleaseSelectBusinessType => 'Selecione um tipo de negócio';

  @override
  String get addressInformationSection => 'Informações de Endereço';

  @override
  String get coordinatesSection => 'Coordenadas';

  @override
  String get clientsListTitle => 'Clientes';

  @override
  String get noClientsFound => 'Nenhum cliente encontrado.';

  @override
  String get addClientButton => 'Adicionar Cliente';

  @override
  String clientCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String clientLocationLabel(String location) {
    return 'Localização: $location';
  }

  @override
  String get carriersListTitle => 'Transportadoras';

  @override
  String get noCarriersFound => 'Nenhuma transportadora encontrada.';

  @override
  String get addCarrierButton => 'Adicionar Transportadora';

  @override
  String carrierCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String carrierRatesLabel(String costPerKm, String minimumPrice) {
    return 'Custo/km: R\$ $costPerKm | Preço Mín.: R\$ $minimumPrice';
  }

  @override
  String get newCarrierTitle => 'Nova Transportadora';

  @override
  String get carrierDetailsTitle => 'Detalhes da Transportadora';

  @override
  String get carrierSavedSuccess => 'Transportadora salva com sucesso!';

  @override
  String get deleteCarrierTitle => 'Excluir Transportadora';

  @override
  String get deleteCarrierConfirmation =>
      'Tem certeza de que deseja excluir esta transportadora?';

  @override
  String get carrierDeletedSuccess => 'Transportadora excluída com sucesso!';

  @override
  String get carrierNameLabel => 'Nome da Transportadora';

  @override
  String get carrierNameRequired => 'O nome da transportadora é obrigatório';

  @override
  String get costPerKmLabel => 'Custo por KM (R\$)';

  @override
  String get minimumPriceLabel => 'Preço Mínimo (R\$)';

  @override
  String get requiredField => 'Obrigatório';

  @override
  String get invalidValue => 'Valor inválido';

  @override
  String get ordersListTitle => 'Pedidos';

  @override
  String get noOrdersFound => 'Nenhum pedido encontrado.';

  @override
  String get createOrderButton => 'Criar Pedido';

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
    return 'Data de Entrega: $deliveryDate';
  }

  @override
  String get deliveryDateNotSet => 'Não definida';

  @override
  String get orderSelectClientTitle => 'Passo 1: Cliente';

  @override
  String get confirmCustomerTitle => 'Confirmar Cliente';

  @override
  String confirmCustomerMessage(String customerName) {
    return 'Deseja selecionar \"$customerName\" para este pedido?';
  }

  @override
  String get confirmAndProceedAction => 'Confirmar e Continuar';

  @override
  String get noCustomersFoundMessage =>
      'Nenhum cliente encontrado. Cadastre um cliente primeiro.';

  @override
  String customerCnpjLabel(String cnpj) {
    return 'CNPJ: $cnpj';
  }

  @override
  String customerCityLabel(String city) {
    return 'Cidade: $city';
  }

  @override
  String get orderSelectProductsTitle => 'Passo 2: Produtos';

  @override
  String unitPriceLabel(String price) {
    return 'Preço Unitário: R\$ $price';
  }

  @override
  String get quantityLabel => 'Quantidade';

  @override
  String get discountPercentageLabel => 'Percentual de Desconto (%)';

  @override
  String get quantityMustBeGreaterThanZero =>
      'A quantidade deve ser maior que zero.';

  @override
  String get discountMustBeBetweenZeroAndHundred =>
      'O desconto deve estar entre 0% e 100%.';

  @override
  String get addToOrderButton => 'Adicionar ao Pedido';

  @override
  String get noProductsInCatalog => 'Nenhum produto encontrado no catálogo.';

  @override
  String itemsAddedLabel(int count) {
    return 'Itens Adicionados: $count';
  }

  @override
  String subtotalLabel(String subtotal) {
    return 'Subtotal: R\$ $subtotal';
  }

  @override
  String productCatalogSubtitle(String brand, String price) {
    return 'Marca: $brand | Preço: R\$ $price';
  }

  @override
  String selectedItemChipLabel(int qty, String discount) {
    return '${qty}x ($discount% de desc.)';
  }

  @override
  String get proceedToCarrierSelectionButton => 'Avançar para Transportadora';

  @override
  String get orderCarrierSelectTitle => 'Passo 3: Transportadora';

  @override
  String get confirmCarrierTitle => 'Confirmar Transportadora';

  @override
  String confirmCarrierMessage(String carrierName) {
    return 'Deseja selecionar \"$carrierName\" para a entrega deste pedido?';
  }

  @override
  String get noCarriersAvailableMessage =>
      'Nenhuma transportadora disponível. Cadastre uma transportadora primeiro no módulo de Transportadoras.';

  @override
  String get calculatingRouteLabel => 'Calculando rota...';

  @override
  String deliveryDistanceLabel(String distance) {
    return 'Distância de Entrega: $distance km';
  }

  @override
  String shippingCostLabel(String shipping) {
    return 'Frete: R\$ $shipping';
  }

  @override
  String get storeLocationMarkerTitle => 'Local da Loja';

  @override
  String get customerDeliveryLocationMarkerTitle =>
      'Local de Entrega do Cliente';

  @override
  String get selectCarrierHeader =>
      'Selecione uma Transportadora para o Frete:';

  @override
  String carrierCostAndMinLabel(String costPerKm, String minPrice) {
    return 'Custo por km: R\$ $costPerKm | Mín.: R\$ $minPrice';
  }

  @override
  String estimatedShippingLabel(String shipping) {
    return 'Frete Estimado: R\$ $shipping';
  }

  @override
  String get proceedToPaymentAndSummaryButton =>
      'Avançar para Pagamento e Resumo';

  @override
  String get orderPaymentSelectTitle => 'Passo 4: Pagamento e Revisão';

  @override
  String get deliveryDateFormatError =>
      'A data de entrega deve estar no formato AAAA-MM-DD.';

  @override
  String get deliveryDateInvalidError =>
      'A data de entrega não é uma data válida no calendário.';

  @override
  String cartItemsModalTitle(int count) {
    return 'Itens do Carrinho ($count)';
  }

  @override
  String get noItemsInCartMessage => 'Nenhum item no carrinho.';

  @override
  String cartItemLineLabel(int qty, String unitPrice) {
    return '$qty x R\$ $unitPrice';
  }

  @override
  String cartItemDiscountLabel(String discount, String gross) {
    return 'Desconto: $discount% (Bruto: R\$ $gross)';
  }

  @override
  String get itemsNetTotalLabel => 'Total Líquido dos Itens:';

  @override
  String get orderDetailsSummaryTitle => 'Resumo do Pedido';

  @override
  String get noneValue => 'Nenhum';

  @override
  String summaryCustomerLabel(String customerName) {
    return 'Cliente: $customerName';
  }

  @override
  String summaryCarrierLabel(String carrierName, String distance) {
    return 'Transportadora: $carrierName ($distance km)';
  }

  @override
  String summaryItemsCountLabel(int count) {
    return 'Itens: $count produtos';
  }

  @override
  String get viewItemsButton => 'Ver Itens';

  @override
  String get financialBreakdownTitle => 'Resumo Financeiro';

  @override
  String get itemsGrossTotalLabel => 'Total Bruto dos Itens:';

  @override
  String get shippingCostBreakdownLabel => 'Valor do Frete:';

  @override
  String get creditCardSurchargeLabel => 'Acréscimo Cartão de Crédito (4%):';

  @override
  String get finalOrderTotalLabel => 'Total Final do Pedido:';

  @override
  String get paymentMethodAndInstallmentsTitle =>
      'Forma de Pagamento e Parcelamento';

  @override
  String get paymentMethodLabel => 'Forma de Pagamento';

  @override
  String get paymentMethodCreditCard => 'Cartão de Crédito';

  @override
  String get paymentMethodCash => 'Dinheiro';

  @override
  String get paymentMethodBankTransfer => 'Transferência Bancária (TED/DOC)';

  @override
  String get paymentMethodPix => 'PIX';

  @override
  String get installmentsLabel => 'Parcelas (aplica-se acréscimo de 4%)';

  @override
  String installmentsOptionLabel(int count, String minNotMet) {
    return '$count parcelas$minNotMet';
  }

  @override
  String get minAmountNotMetSuffix => ' (Valor mínimo não atingido)';

  @override
  String get deliveryDateAndNotesTitle => 'Data de Entrega e Observações';

  @override
  String get deliveryDateLabel => 'Data de Entrega (AAAA-MM-DD)';

  @override
  String get deliveryDateHint => 'ex.: 2025-12-31';

  @override
  String get selectDeliveryDateTooltip => 'Selecionar Data de Entrega';

  @override
  String get internalOrderNotesLabel =>
      'Observações Internas do Pedido (Nunca no PDF)';

  @override
  String get paymentNotesLabel =>
      'Observações de Pagamento (Máx. 90 caracteres, aparece no PDF)';

  @override
  String get finalizeAndSaveOrderButton => 'Finalizar e Salvar Pedido';
}
