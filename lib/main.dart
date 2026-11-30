import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'database/cep_datasource.dart';
import 'database/cnpj_datasource.dart';
import 'database/database_helper.dart';
import 'database/directions_datasource.dart';
import 'database/geocoding_datasource.dart';
import 'database/image_picker_datasource.dart';
import 'l10n/app_localizations.dart';
import 'modules/carriers/carriers_repository.dart';
import 'modules/carriers/carriers_use_cases.dart';
import 'modules/cep/cep_repository.dart';
import 'modules/cep/cep_use_cases.dart';
import 'modules/clients/clients_repository.dart';
import 'modules/clients/clients_use_cases.dart';
import 'modules/cnpj/cnpj_repository.dart';
import 'modules/cnpj/cnpj_use_cases.dart';
import 'modules/delivery_route/delivery_route_repository.dart';
import 'modules/delivery_route/directions_repository_impl.dart';
import 'modules/delivery_route/directions_use_cases.dart';
import 'modules/geocoding/geolocating_repository.dart';
import 'modules/geocoding/geolocating_use_cases.dart';
import 'modules/orders/order_repository.dart';
import 'modules/orders/order_use_cases.dart';
import 'modules/products/products_repository.dart';
import 'modules/products/products_use_cases.dart';
import 'modules/settings/app_settings/app_settings_controller.dart';
import 'modules/settings/store_settings/store_settings_repository.dart';
import 'modules/settings/store_settings/store_settings_use_cases.dart';
import 'ui/pages/carriers/carrier_details_page.dart';
import 'ui/pages/carriers/carriers_list_page.dart';
import 'ui/pages/carriers/provider/carrier_details_provider.dart';
import 'ui/pages/carriers/provider/carriers_provider.dart';
import 'ui/pages/clients/clients_details.dart';
import 'ui/pages/clients/clients_list_page.dart';
import 'ui/pages/clients/provider/clients_details_provider.dart';
import 'ui/pages/clients/provider/clients_provider.dart';
import 'ui/pages/home/home.dart';
import 'ui/pages/orders/order_client_select_page.dart';
import 'ui/pages/orders/order_detail_page.dart';
import 'ui/pages/orders/order_list_page.dart';
import 'ui/pages/orders/providers/order_detail_provider.dart';
import 'ui/pages/orders/providers/orders_provider.dart';
import 'ui/pages/products/products_details_page.dart';
import 'ui/pages/products/products_list_page.dart';
import 'ui/pages/products/provider/products_provider.dart';
import 'ui/pages/products/provider/produtcs_detail_provider.dart';
import 'ui/pages/settings/app_settings_page.dart';
import 'ui/pages/settings/provider/store_settings_provider.dart';
import 'ui/pages/settings/store_settings_page.dart';
import 'ui/routes/routes.dart';
import 'ui/theme/app_theme.dart';

const String _googleMapsApiKey = String.fromEnvironment('MAPS_API_KEY');

const List<LocalizationsDelegate<dynamic>> _localizationsDelegates = [
  AppLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
];

const List<Locale> _supportedLocales = [
  Locale('en'),
  Locale('pt', 'BR'),
  Locale('es'),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final httpClient = http.Client();
  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database;

  final fileRepository = ImageFileRepository();
  final cepRemoteDataSource = CepRemoteDataSource(client: httpClient);
  final cnpjRemoteDataSource = CnpjRemoteDataSource(client: httpClient);
  final geocodingPackageDataSource = GeocodingPackageDataSource();

  final googleDirectionsService = GoogleDirectionsService(
    apiKey: _googleMapsApiKey,
    client: httpClient,
  );

  final storeSettingsRepository = StoreSettingsSqliteRepository(
    databaseHelper: dbHelper,
  );
  final cepRepository = CepRepositoryImpl(cepRemoteDataSource);
  final cnpjRepository = CnpjRepositoryImpl(cnpjRemoteDataSource);
  final geocodingRepository = GeocodingRepositoryImpl(
    geocodingPackageDataSource,
  );
  final clientsRepository = ClientsRepositoryImpl(databaseHelper: dbHelper);
  final carriersRepository = CarriersRepositoryImpl(databaseHelper: dbHelper);
  final productRepository = ProductSqliteRepository(databaseHelper: dbHelper);
  final orderRepository = OrderRepositoryImpl(databaseHelper: dbHelper);
  final DirectionsRepository directionsRepository = DirectionsRepositoryImpl(
    service: googleDirectionsService,
  );

  final storeSettingsUseCase = StoreSettingsUseCaseImpl(
    storeSettingsRepository,
  );
  final cepUseCases = CepUseCasesImpl(cepRepository);
  final cnpjUseCases = CnpjUseCasesImpl(cnpjRepository);
  final geocodingUseCases = GeocodingUseCasesImpl(geocodingRepository);
  final clientsUseCases = ClientsUseCasesImpl(clientsRepository);
  final carriersUseCases = CarriersUseCasesImpl(carriersRepository);
  final productUseCase = ProductUseCases(
    productRepository: productRepository,
    fileRepository: fileRepository,
  );
  final orderUseCase = OrderUseCasesImpl(
    orderRepository: orderRepository,
    databaseHelper: dbHelper,
  );
  final getDrivingRouteUseCase = GetDrivingRoute(directionsRepository);

  final settingsController = SettingsController();
  await settingsController.loadSettings();

  runApp(
    MultiProvider(
      providers: [
        Provider<http.Client>.value(value: httpClient),
        Provider<DatabaseHelper>.value(value: dbHelper),
        Provider<FileRepository>.value(value: fileRepository),
        Provider<DirectionsRepository>.value(value: directionsRepository),
        Provider<GetDrivingRoute>.value(value: getDrivingRouteUseCase),
        ChangeNotifierProvider.value(value: settingsController),
        ChangeNotifierProvider(
          create: (_) => StoreSettingsProvider(
            storeSettingsUseCase: storeSettingsUseCase,
            cepUseCases: cepUseCases,
            cnpjUseCases: cnpjUseCases,
            geocodingUseCases: geocodingUseCases,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ClientsProvider(clientsUseCases: clientsUseCases),
        ),
        ChangeNotifierProvider(
          create: (_) => ClientDetailProvider(
            clientsUseCases: clientsUseCases,
            cepUseCases: cepUseCases,
            cnpjUseCases: cnpjUseCases,
            geocodingUseCases: geocodingUseCases,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CarriersProvider(carriersUseCases: carriersUseCases),
        ),
        ChangeNotifierProvider(
          create: (_) => CarrierDetailProvider(
            carriersUseCases: carriersUseCases,
            cnpjUseCases: cnpjUseCases,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) =>
          ProductsProvider(productUseCase: productUseCase)..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductDetailProvider(productUseCase: productUseCase),
        ),
        ChangeNotifierProvider(
          create: (_) => OrdersProvider(
            orderUseCase: orderUseCase,
            clientsUseCases: clientsUseCases,
          )..loadOrders(),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderDetailProvider(
            orderUseCase: orderUseCase,
            clientsUseCases: clientsUseCases,
            productUseCase: productUseCase,
            carriersUseCases: carriersUseCases,
            storeSettingsUseCase: storeSettingsUseCase,
            getDrivingRoute: getDrivingRouteUseCase,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

/// Root application widget configuring theme mode, locale, delegates, and
/// named routes for the sales app.
class MyApp extends StatelessWidget {
  /// Creates the root [MyApp] widget.
  const MyApp({super.key});

  Map<String, WidgetBuilder> _buildRoutes() {
    return {
      AppRoutes.home: (context) =>
          HomePage(controller: context.read<SettingsController>()),
      AppRoutes.appSettings: (context) =>
          AppSettingsPage(controller: context.read<SettingsController>()),
      AppRoutes.storeSettings: (_) => const StoreSettingsPage(),
      AppRoutes.clientsListPage: (_) => const ClientsListPage(),
      AppRoutes.clientDetail: (context) {
        final rawArgs = ModalRoute.of(context)?.settings.arguments;
        final clientId = rawArgs is int ? rawArgs : null;
        return ClientDetailPage(clientId: clientId);
      },
      AppRoutes.carriersListPage: (_) => const CarriersListPage(),
      AppRoutes.carrierDetail: (context) {
        final rawArgs = ModalRoute.of(context)?.settings.arguments;
        final carrierId = rawArgs is int ? rawArgs : null;
        return CarrierDetailPage(carrierId: carrierId);
      },
      AppRoutes.productsListPage: (_) => const ProductsListPage(),
      AppRoutes.productDetail: (context) {
        final rawArgs = ModalRoute.of(context)?.settings.arguments;
        final productId = rawArgs is int ? rawArgs : null;
        return ProductDetailPage(productId: productId);
      },
      AppRoutes.ordersListPage: (_) => const OrdersListPage(),
      AppRoutes.orderDetail: (context) {
        final rawArgs = ModalRoute.of(context)?.settings.arguments;
        final orderId = rawArgs is int ? rawArgs : null;
        if (orderId == null) {
          return const OrderSelectClientPage();
        }
        return OrderDetailPage(orderId: orderId);
      },
    };
  }

  @override
  Widget build(BuildContext context) {
    final isDarkMode = context.select<SettingsController, bool>(
          (controller) => controller.isDarkMode,
    );
    final locale = context.select<SettingsController, Locale>(
          (controller) => controller.locale,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: locale,
      localizationsDelegates: _localizationsDelegates,
      supportedLocales: _supportedLocales,
      routes: _buildRoutes(),
    );
  }
}