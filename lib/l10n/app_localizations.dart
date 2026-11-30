import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_pt.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
    Locale('pt'),
  ];

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @testPageTitle.
  ///
  /// In en, this message translates to:
  /// **'Test Page'**
  String get testPageTitle;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @testContent.
  ///
  /// In en, this message translates to:
  /// **'This page verifies that your theme and language settings persist globally!'**
  String get testContent;

  /// No description provided for @homeTitle.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get homeTitle;

  /// No description provided for @appSettings.
  ///
  /// In en, this message translates to:
  /// **'App Settings'**
  String get appSettings;

  /// No description provided for @storeSettings.
  ///
  /// In en, this message translates to:
  /// **'Store Settings'**
  String get storeSettings;

  /// No description provided for @settingsTooltip.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTooltip;

  /// No description provided for @storeSettingsMenu.
  ///
  /// In en, this message translates to:
  /// **'Store Settings'**
  String get storeSettingsMenu;

  /// No description provided for @productsMenu.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsMenu;

  /// No description provided for @clientsMenu.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clientsMenu;

  /// No description provided for @carriersMenu.
  ///
  /// In en, this message translates to:
  /// **'Carriers'**
  String get carriersMenu;

  /// No description provided for @ordersMenu.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersMenu;

  /// No description provided for @storeSettingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Settings'**
  String get storeSettingsTitle;

  /// No description provided for @storeSettingsSaved.
  ///
  /// In en, this message translates to:
  /// **'Store settings saved successfully!'**
  String get storeSettingsSaved;

  /// No description provided for @pleaseEnterCnpjFirst.
  ///
  /// In en, this message translates to:
  /// **'Please enter a CNPJ first.'**
  String get pleaseEnterCnpjFirst;

  /// No description provided for @cnpjFetchedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Company data fetched successfully!'**
  String get cnpjFetchedSuccess;

  /// No description provided for @pleaseEnterCepFirst.
  ///
  /// In en, this message translates to:
  /// **'Please enter a CEP first.'**
  String get pleaseEnterCepFirst;

  /// No description provided for @addressFetchedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Address fetched successfully!'**
  String get addressFetchedSuccess;

  /// No description provided for @coordinatesFetchedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Coordinates fetched successfully!'**
  String get coordinatesFetchedSuccess;

  /// No description provided for @cnpjLabel.
  ///
  /// In en, this message translates to:
  /// **'CNPJ'**
  String get cnpjLabel;

  /// No description provided for @cnpjRequired.
  ///
  /// In en, this message translates to:
  /// **'CNPJ is required'**
  String get cnpjRequired;

  /// No description provided for @fetchCnpjTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fetch CNPJ Data'**
  String get fetchCnpjTooltip;

  /// No description provided for @storeNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Store Name'**
  String get storeNameLabel;

  /// No description provided for @storeNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Store name is required'**
  String get storeNameRequired;

  /// No description provided for @corporateNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Corporate Name'**
  String get corporateNameLabel;

  /// No description provided for @corporateNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Corporate name is required'**
  String get corporateNameRequired;

  /// No description provided for @storeAddressSection.
  ///
  /// In en, this message translates to:
  /// **'Store Address'**
  String get storeAddressSection;

  /// No description provided for @cepLabel.
  ///
  /// In en, this message translates to:
  /// **'CEP'**
  String get cepLabel;

  /// No description provided for @cepRequired.
  ///
  /// In en, this message translates to:
  /// **'CEP is required'**
  String get cepRequired;

  /// No description provided for @fetchCepTooltip.
  ///
  /// In en, this message translates to:
  /// **'Fetch Address by CEP'**
  String get fetchCepTooltip;

  /// No description provided for @streetLabel.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get streetLabel;

  /// No description provided for @streetRequired.
  ///
  /// In en, this message translates to:
  /// **'Street is required'**
  String get streetRequired;

  /// No description provided for @numberLabel.
  ///
  /// In en, this message translates to:
  /// **'Number'**
  String get numberLabel;

  /// No description provided for @numberRequired.
  ///
  /// In en, this message translates to:
  /// **'Number is required'**
  String get numberRequired;

  /// No description provided for @cityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get cityLabel;

  /// No description provided for @cityRequired.
  ///
  /// In en, this message translates to:
  /// **'City is required'**
  String get cityRequired;

  /// No description provided for @stateLabel.
  ///
  /// In en, this message translates to:
  /// **'State'**
  String get stateLabel;

  /// No description provided for @stateRequired.
  ///
  /// In en, this message translates to:
  /// **'State is required'**
  String get stateRequired;

  /// No description provided for @storeCoordinatesSection.
  ///
  /// In en, this message translates to:
  /// **'Store Coordinates'**
  String get storeCoordinatesSection;

  /// No description provided for @latitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Latitude'**
  String get latitudeLabel;

  /// No description provided for @latitudeRequired.
  ///
  /// In en, this message translates to:
  /// **'Latitude required'**
  String get latitudeRequired;

  /// No description provided for @longitudeLabel.
  ///
  /// In en, this message translates to:
  /// **'Longitude'**
  String get longitudeLabel;

  /// No description provided for @longitudeRequired.
  ///
  /// In en, this message translates to:
  /// **'Longitude required'**
  String get longitudeRequired;

  /// No description provided for @fetchCoordinatesButton.
  ///
  /// In en, this message translates to:
  /// **'Fetch Coordinates'**
  String get fetchCoordinatesButton;

  /// No description provided for @takePhotoOption.
  ///
  /// In en, this message translates to:
  /// **'Take a photo'**
  String get takePhotoOption;

  /// No description provided for @chooseFromGalleryOption.
  ///
  /// In en, this message translates to:
  /// **'Choose from gallery'**
  String get chooseFromGalleryOption;

  /// No description provided for @productsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Products'**
  String get productsListTitle;

  /// No description provided for @refreshTooltip.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refreshTooltip;

  /// No description provided for @noProductsFound.
  ///
  /// In en, this message translates to:
  /// **'No products found.'**
  String get noProductsFound;

  /// No description provided for @addProductButton.
  ///
  /// In en, this message translates to:
  /// **'Add Product'**
  String get addProductButton;

  /// No description provided for @productBrandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand: {brand}'**
  String productBrandLabel(String brand);

  /// No description provided for @productPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price: \${price}'**
  String productPriceLabel(String price);

  /// No description provided for @newProductTitle.
  ///
  /// In en, this message translates to:
  /// **'New Product'**
  String get newProductTitle;

  /// No description provided for @productDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Product Details'**
  String get productDetailsTitle;

  /// No description provided for @takePictureOption.
  ///
  /// In en, this message translates to:
  /// **'Take a picture'**
  String get takePictureOption;

  /// No description provided for @productSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product saved successfully!'**
  String get productSavedSuccess;

  /// No description provided for @deleteProductTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Product'**
  String get deleteProductTitle;

  /// No description provided for @deleteProductConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this product?'**
  String get deleteProductConfirmation;

  /// No description provided for @cancelAction.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelAction;

  /// No description provided for @deleteAction.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteAction;

  /// No description provided for @productDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Product deleted successfully!'**
  String get productDeletedSuccess;

  /// No description provided for @newImageBadge.
  ///
  /// In en, this message translates to:
  /// **'New'**
  String get newImageBadge;

  /// No description provided for @productImagesSection.
  ///
  /// In en, this message translates to:
  /// **'Product Images'**
  String get productImagesSection;

  /// No description provided for @tapToViewLabel.
  ///
  /// In en, this message translates to:
  /// **'Tap to view'**
  String get tapToViewLabel;

  /// No description provided for @noImagesAvailable.
  ///
  /// In en, this message translates to:
  /// **'No images available'**
  String get noImagesAvailable;

  /// No description provided for @addImageLabel.
  ///
  /// In en, this message translates to:
  /// **'Add Image'**
  String get addImageLabel;

  /// No description provided for @saveTooltip.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get saveTooltip;

  /// No description provided for @deleteTooltip.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteTooltip;

  /// No description provided for @editProductTooltip.
  ///
  /// In en, this message translates to:
  /// **'Edit Product'**
  String get editProductTooltip;

  /// No description provided for @productNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Product Name *'**
  String get productNameLabel;

  /// No description provided for @pleaseEnterProductName.
  ///
  /// In en, this message translates to:
  /// **'Please enter product name'**
  String get pleaseEnterProductName;

  /// No description provided for @brandLabel.
  ///
  /// In en, this message translates to:
  /// **'Brand *'**
  String get brandLabel;

  /// No description provided for @pleaseEnterBrand.
  ///
  /// In en, this message translates to:
  /// **'Please enter brand'**
  String get pleaseEnterBrand;

  /// No description provided for @priceLabel.
  ///
  /// In en, this message translates to:
  /// **'Price *'**
  String get priceLabel;

  /// No description provided for @pricePrefix.
  ///
  /// In en, this message translates to:
  /// **'\$ '**
  String get pricePrefix;

  /// No description provided for @pleaseEnterPrice.
  ///
  /// In en, this message translates to:
  /// **'Please enter price'**
  String get pleaseEnterPrice;

  /// No description provided for @pleaseEnterValidPrice.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid positive price'**
  String get pleaseEnterValidPrice;

  /// No description provided for @barcodeLabel.
  ///
  /// In en, this message translates to:
  /// **'Barcode'**
  String get barcodeLabel;

  /// No description provided for @pleaseEnterBarcode.
  ///
  /// In en, this message translates to:
  /// **'Please enter a barcode'**
  String get pleaseEnterBarcode;

  /// No description provided for @descriptionOptionalLabel.
  ///
  /// In en, this message translates to:
  /// **'Description (Optional)'**
  String get descriptionOptionalLabel;

  /// No description provided for @removeImageTooltip.
  ///
  /// In en, this message translates to:
  /// **'Remove image'**
  String get removeImageTooltip;

  /// No description provided for @newClientTitle.
  ///
  /// In en, this message translates to:
  /// **'New Client'**
  String get newClientTitle;

  /// No description provided for @clientDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Client Details'**
  String get clientDetailsTitle;

  /// No description provided for @clientSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Client saved successfully!'**
  String get clientSavedSuccess;

  /// No description provided for @deleteClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Client'**
  String get deleteClientTitle;

  /// No description provided for @deleteClientConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this client?'**
  String get deleteClientConfirmation;

  /// No description provided for @clientDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Client deleted successfully!'**
  String get clientDeletedSuccess;

  /// No description provided for @clientNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Client Name'**
  String get clientNameLabel;

  /// No description provided for @clientNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Client name is required'**
  String get clientNameRequired;

  /// No description provided for @phoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phoneLabel;

  /// No description provided for @pleaseEnterPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a phone number'**
  String get pleaseEnterPhoneNumber;

  /// No description provided for @pleaseEnterValidPhoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone number'**
  String get pleaseEnterValidPhoneNumber;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter an email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// No description provided for @businessTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Business Type'**
  String get businessTypeLabel;

  /// No description provided for @businessTypeGym.
  ///
  /// In en, this message translates to:
  /// **'Gym'**
  String get businessTypeGym;

  /// No description provided for @businessTypeSchool.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get businessTypeSchool;

  /// No description provided for @businessTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get businessTypeOther;

  /// No description provided for @pleaseSelectBusinessType.
  ///
  /// In en, this message translates to:
  /// **'Please select a business type'**
  String get pleaseSelectBusinessType;

  /// No description provided for @addressInformationSection.
  ///
  /// In en, this message translates to:
  /// **'Address Information'**
  String get addressInformationSection;

  /// No description provided for @coordinatesSection.
  ///
  /// In en, this message translates to:
  /// **'Coordinates'**
  String get coordinatesSection;

  /// No description provided for @clientsListTitle.
  ///
  /// In en, this message translates to:
  /// **'Clients'**
  String get clientsListTitle;

  /// No description provided for @noClientsFound.
  ///
  /// In en, this message translates to:
  /// **'No clients found.'**
  String get noClientsFound;

  /// No description provided for @addClientButton.
  ///
  /// In en, this message translates to:
  /// **'Add Client'**
  String get addClientButton;

  /// No description provided for @clientCnpjLabel.
  ///
  /// In en, this message translates to:
  /// **'CNPJ: {cnpj}'**
  String clientCnpjLabel(String cnpj);

  /// No description provided for @clientLocationLabel.
  ///
  /// In en, this message translates to:
  /// **'Location: {location}'**
  String clientLocationLabel(String location);

  /// No description provided for @carriersListTitle.
  ///
  /// In en, this message translates to:
  /// **'Carriers'**
  String get carriersListTitle;

  /// No description provided for @noCarriersFound.
  ///
  /// In en, this message translates to:
  /// **'No carriers found.'**
  String get noCarriersFound;

  /// No description provided for @addCarrierButton.
  ///
  /// In en, this message translates to:
  /// **'Add Carrier'**
  String get addCarrierButton;

  /// No description provided for @carrierCnpjLabel.
  ///
  /// In en, this message translates to:
  /// **'CNPJ: {cnpj}'**
  String carrierCnpjLabel(String cnpj);

  /// No description provided for @carrierRatesLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost/km: R\$ {costPerKm} | Min Price: R\$ {minimumPrice}'**
  String carrierRatesLabel(String costPerKm, String minimumPrice);

  /// No description provided for @newCarrierTitle.
  ///
  /// In en, this message translates to:
  /// **'New Carrier'**
  String get newCarrierTitle;

  /// No description provided for @carrierDetailsTitle.
  ///
  /// In en, this message translates to:
  /// **'Carrier Details'**
  String get carrierDetailsTitle;

  /// No description provided for @carrierSavedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Carrier saved successfully!'**
  String get carrierSavedSuccess;

  /// No description provided for @deleteCarrierTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete Carrier'**
  String get deleteCarrierTitle;

  /// No description provided for @deleteCarrierConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this carrier?'**
  String get deleteCarrierConfirmation;

  /// No description provided for @carrierDeletedSuccess.
  ///
  /// In en, this message translates to:
  /// **'Carrier deleted successfully!'**
  String get carrierDeletedSuccess;

  /// No description provided for @carrierNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Carrier Name'**
  String get carrierNameLabel;

  /// No description provided for @carrierNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Carrier name is required'**
  String get carrierNameRequired;

  /// No description provided for @costPerKmLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost per KM (R\$)'**
  String get costPerKmLabel;

  /// No description provided for @minimumPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Minimum Price (R\$)'**
  String get minimumPriceLabel;

  /// No description provided for @requiredField.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get requiredField;

  /// No description provided for @invalidValue.
  ///
  /// In en, this message translates to:
  /// **'Invalid value'**
  String get invalidValue;

  /// No description provided for @ordersListTitle.
  ///
  /// In en, this message translates to:
  /// **'Orders'**
  String get ordersListTitle;

  /// No description provided for @noOrdersFound.
  ///
  /// In en, this message translates to:
  /// **'No orders found.'**
  String get noOrdersFound;

  /// No description provided for @createOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Create Order'**
  String get createOrderButton;

  /// No description provided for @orderIdentifierLabel.
  ///
  /// In en, this message translates to:
  /// **'Order #{identifier}'**
  String orderIdentifierLabel(String identifier);

  /// No description provided for @orderClientLabel.
  ///
  /// In en, this message translates to:
  /// **'Client: {clientName}'**
  String orderClientLabel(String clientName);

  /// No description provided for @orderDeliveryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date: {deliveryDate}'**
  String orderDeliveryDateLabel(String deliveryDate);

  /// No description provided for @deliveryDateNotSet.
  ///
  /// In en, this message translates to:
  /// **'Not set'**
  String get deliveryDateNotSet;

  /// No description provided for @orderSelectClientTitle.
  ///
  /// In en, this message translates to:
  /// **'Step 1: Customer'**
  String get orderSelectClientTitle;

  /// No description provided for @confirmCustomerTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Customer'**
  String get confirmCustomerTitle;

  /// No description provided for @confirmCustomerMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to select \"{customerName}\" for this order?'**
  String confirmCustomerMessage(String customerName);

  /// No description provided for @confirmAndProceedAction.
  ///
  /// In en, this message translates to:
  /// **'Confirm & Proceed'**
  String get confirmAndProceedAction;

  /// No description provided for @noCustomersFoundMessage.
  ///
  /// In en, this message translates to:
  /// **'No customers found. Please add a customer first.'**
  String get noCustomersFoundMessage;

  /// No description provided for @customerCnpjLabel.
  ///
  /// In en, this message translates to:
  /// **'CNPJ: {cnpj}'**
  String customerCnpjLabel(String cnpj);

  /// No description provided for @customerCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City: {city}'**
  String customerCityLabel(String city);

  /// No description provided for @orderSelectProductsTitle.
  ///
  /// In en, this message translates to:
  /// **'Step 2: Products'**
  String get orderSelectProductsTitle;

  /// No description provided for @unitPriceLabel.
  ///
  /// In en, this message translates to:
  /// **'Unit Price: R\$ {price}'**
  String unitPriceLabel(String price);

  /// No description provided for @quantityLabel.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantityLabel;

  /// No description provided for @discountPercentageLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount Percentage (%)'**
  String get discountPercentageLabel;

  /// No description provided for @quantityMustBeGreaterThanZero.
  ///
  /// In en, this message translates to:
  /// **'Quantity must be greater than zero.'**
  String get quantityMustBeGreaterThanZero;

  /// No description provided for @discountMustBeBetweenZeroAndHundred.
  ///
  /// In en, this message translates to:
  /// **'Discount must be between 0% and 100%.'**
  String get discountMustBeBetweenZeroAndHundred;

  /// No description provided for @addToOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Add to Order'**
  String get addToOrderButton;

  /// No description provided for @noProductsInCatalog.
  ///
  /// In en, this message translates to:
  /// **'No products found in the catalog.'**
  String get noProductsInCatalog;

  /// No description provided for @itemsAddedLabel.
  ///
  /// In en, this message translates to:
  /// **'Items Added: {count}'**
  String itemsAddedLabel(int count);

  /// No description provided for @subtotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Subtotal: R\$ {subtotal}'**
  String subtotalLabel(String subtotal);

  /// No description provided for @productCatalogSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Brand: {brand} | Price: R\$ {price}'**
  String productCatalogSubtitle(String brand, String price);

  /// No description provided for @selectedItemChipLabel.
  ///
  /// In en, this message translates to:
  /// **'{qty}x ({discount}% off)'**
  String selectedItemChipLabel(int qty, String discount);

  /// No description provided for @proceedToCarrierSelectionButton.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Carrier Selection'**
  String get proceedToCarrierSelectionButton;

  /// No description provided for @orderCarrierSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Step 3: Carrier'**
  String get orderCarrierSelectTitle;

  /// No description provided for @confirmCarrierTitle.
  ///
  /// In en, this message translates to:
  /// **'Confirm Carrier'**
  String get confirmCarrierTitle;

  /// No description provided for @confirmCarrierMessage.
  ///
  /// In en, this message translates to:
  /// **'Do you want to select \"{carrierName}\" for this order delivery?'**
  String confirmCarrierMessage(String carrierName);

  /// No description provided for @noCarriersAvailableMessage.
  ///
  /// In en, this message translates to:
  /// **'No carriers available. Please register a carrier first in the Carriers module.'**
  String get noCarriersAvailableMessage;

  /// No description provided for @calculatingRouteLabel.
  ///
  /// In en, this message translates to:
  /// **'Calculating route...'**
  String get calculatingRouteLabel;

  /// No description provided for @deliveryDistanceLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Distance: {distance} km'**
  String deliveryDistanceLabel(String distance);

  /// No description provided for @shippingCostLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping: R\$ {shipping}'**
  String shippingCostLabel(String shipping);

  /// No description provided for @storeLocationMarkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Store Location'**
  String get storeLocationMarkerTitle;

  /// No description provided for @customerDeliveryLocationMarkerTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Delivery Location'**
  String get customerDeliveryLocationMarkerTitle;

  /// No description provided for @selectCarrierHeader.
  ///
  /// In en, this message translates to:
  /// **'Select a Carrier for Shipping:'**
  String get selectCarrierHeader;

  /// No description provided for @carrierCostAndMinLabel.
  ///
  /// In en, this message translates to:
  /// **'Cost per km: R\$ {costPerKm} | Min: R\$ {minPrice}'**
  String carrierCostAndMinLabel(String costPerKm, String minPrice);

  /// No description provided for @estimatedShippingLabel.
  ///
  /// In en, this message translates to:
  /// **'Estimated Shipping: R\$ {shipping}'**
  String estimatedShippingLabel(String shipping);

  /// No description provided for @proceedToPaymentAndSummaryButton.
  ///
  /// In en, this message translates to:
  /// **'Proceed to Payment & Summary'**
  String get proceedToPaymentAndSummaryButton;

  /// No description provided for @orderPaymentSelectTitle.
  ///
  /// In en, this message translates to:
  /// **'Step 4: Payment & Review'**
  String get orderPaymentSelectTitle;

  /// No description provided for @deliveryDateFormatError.
  ///
  /// In en, this message translates to:
  /// **'Delivery date must be in YYYY-MM-DD format.'**
  String get deliveryDateFormatError;

  /// No description provided for @deliveryDateInvalidError.
  ///
  /// In en, this message translates to:
  /// **'Delivery date is not a valid calendar date.'**
  String get deliveryDateInvalidError;

  /// No description provided for @cartItemsModalTitle.
  ///
  /// In en, this message translates to:
  /// **'Cart Items ({count})'**
  String cartItemsModalTitle(int count);

  /// No description provided for @noItemsInCartMessage.
  ///
  /// In en, this message translates to:
  /// **'No items in the cart.'**
  String get noItemsInCartMessage;

  /// No description provided for @cartItemLineLabel.
  ///
  /// In en, this message translates to:
  /// **'{qty} x R\$ {unitPrice}'**
  String cartItemLineLabel(int qty, String unitPrice);

  /// No description provided for @cartItemDiscountLabel.
  ///
  /// In en, this message translates to:
  /// **'Discount: {discount}% (Gross: R\$ {gross})'**
  String cartItemDiscountLabel(String discount, String gross);

  /// No description provided for @itemsNetTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Items Net Total:'**
  String get itemsNetTotalLabel;

  /// No description provided for @orderDetailsSummaryTitle.
  ///
  /// In en, this message translates to:
  /// **'Order Details Summary'**
  String get orderDetailsSummaryTitle;

  /// No description provided for @noneValue.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get noneValue;

  /// No description provided for @summaryCustomerLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer: {customerName}'**
  String summaryCustomerLabel(String customerName);

  /// No description provided for @summaryCarrierLabel.
  ///
  /// In en, this message translates to:
  /// **'Carrier: {carrierName} ({distance} km)'**
  String summaryCarrierLabel(String carrierName, String distance);

  /// No description provided for @summaryItemsCountLabel.
  ///
  /// In en, this message translates to:
  /// **'Items: {count} products'**
  String summaryItemsCountLabel(int count);

  /// No description provided for @viewItemsButton.
  ///
  /// In en, this message translates to:
  /// **'View Items'**
  String get viewItemsButton;

  /// No description provided for @financialBreakdownTitle.
  ///
  /// In en, this message translates to:
  /// **'Financial Breakdown'**
  String get financialBreakdownTitle;

  /// No description provided for @itemsGrossTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Items Gross Total:'**
  String get itemsGrossTotalLabel;

  /// No description provided for @shippingCostBreakdownLabel.
  ///
  /// In en, this message translates to:
  /// **'Shipping Cost:'**
  String get shippingCostBreakdownLabel;

  /// No description provided for @creditCardSurchargeLabel.
  ///
  /// In en, this message translates to:
  /// **'Credit Card Surcharge (4%):'**
  String get creditCardSurchargeLabel;

  /// No description provided for @finalOrderTotalLabel.
  ///
  /// In en, this message translates to:
  /// **'Final Order Total:'**
  String get finalOrderTotalLabel;

  /// No description provided for @paymentMethodAndInstallmentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payment Method & Installments'**
  String get paymentMethodAndInstallmentsTitle;

  /// No description provided for @paymentMethodLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Method'**
  String get paymentMethodLabel;

  /// No description provided for @paymentMethodCreditCard.
  ///
  /// In en, this message translates to:
  /// **'Credit Card'**
  String get paymentMethodCreditCard;

  /// No description provided for @paymentMethodCash.
  ///
  /// In en, this message translates to:
  /// **'Cash'**
  String get paymentMethodCash;

  /// No description provided for @paymentMethodBankTransfer.
  ///
  /// In en, this message translates to:
  /// **'Bank Transfer (TED/DOC)'**
  String get paymentMethodBankTransfer;

  /// No description provided for @paymentMethodPix.
  ///
  /// In en, this message translates to:
  /// **'PIX'**
  String get paymentMethodPix;

  /// No description provided for @installmentsLabel.
  ///
  /// In en, this message translates to:
  /// **'Installments (4% surcharge applies)'**
  String get installmentsLabel;

  /// No description provided for @installmentsOptionLabel.
  ///
  /// In en, this message translates to:
  /// **'{count} installments{minNotMet}'**
  String installmentsOptionLabel(int count, String minNotMet);

  /// No description provided for @minAmountNotMetSuffix.
  ///
  /// In en, this message translates to:
  /// **' (Min amount not met)'**
  String get minAmountNotMetSuffix;

  /// No description provided for @deliveryDateAndNotesTitle.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date & Notes'**
  String get deliveryDateAndNotesTitle;

  /// No description provided for @deliveryDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery Date (YYYY-MM-DD)'**
  String get deliveryDateLabel;

  /// No description provided for @deliveryDateHint.
  ///
  /// In en, this message translates to:
  /// **'e.g., 2025-12-31'**
  String get deliveryDateHint;

  /// No description provided for @selectDeliveryDateTooltip.
  ///
  /// In en, this message translates to:
  /// **'Select Delivery Date'**
  String get selectDeliveryDateTooltip;

  /// No description provided for @internalOrderNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Internal Order Notes (Never in PDF)'**
  String get internalOrderNotesLabel;

  /// No description provided for @paymentNotesLabel.
  ///
  /// In en, this message translates to:
  /// **'Payment Notes (Max 90 chars, appears in PDF)'**
  String get paymentNotesLabel;

  /// No description provided for @finalizeAndSaveOrderButton.
  ///
  /// In en, this message translates to:
  /// **'Finalize & Save Order'**
  String get finalizeAndSaveOrderButton;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es', 'pt'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'pt':
      return AppLocalizationsPt();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
