import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';

import 'database/cep_datasource.dart';
import 'database/cnpj_datasource.dart';
import 'database/database_helper.dart';
import 'database/geocoding_datasource.dart';
import 'database/image_picker_datasource.dart';
import 'l10n/app_localizations.dart';
// Repositories & Use Cases
import 'modules/carriers/carriers_repository.dart';
import 'modules/carriers/carriers_use_cases.dart';
import 'modules/cep/cep_repository.dart';
import 'modules/cep/cep_use_cases.dart';
import 'modules/clients/clients_repository.dart';
import 'modules/clients/clients_use_cases.dart';
import 'modules/cnpj/cnpj_repository.dart';
import 'modules/cnpj/cnpj_use_cases.dart';
import 'modules/geocoding/geolocating_repository.dart';
import 'modules/geocoding/geolocating_use_cases.dart';
import 'modules/orders/order_repository.dart';
import 'modules/orders/order_use_cases.dart';
import 'modules/products/products_repository.dart';
import 'modules/products/products_use_cases.dart';
import 'modules/settings/app_settings/app_settings_controller.dart';
import 'modules/settings/store_settings/store_settings_repository.dart';
import 'modules/settings/store_settings/store_settings_use_cases.dart';
// Pages & Providers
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

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Core Services & Database
  final httpClient = http.Client();
  final dbHelper = DatabaseHelper.instance;
  await dbHelper.database; // Ensure SQLite is ready

  final fileRepository = ImageFileRepository();
  final cepRemoteDataSource = CepRemoteDataSource(client: httpClient);
  final cnpjRemoteDataSource = CnpjRemoteDataSource(client: httpClient);
  final geocodingPackageDataSource = GeocodingPackageDataSource();

  // 2. Repositories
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

  // 3. Use Cases
  final storeSettingsUseCase = StoreSettingsUseCaseImpl(
    storeSettingsRepository,
  );
  final cepUseCases = CepUseCasesImpl(cepRepository);
  final cnpjUseCases = CnpjUseCasesImpl(cnpjRepository);
  final geocodingUseCases = GeocodignUseCasesImpl(geocodingRepository);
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

  // 4. App Settings Controller
  final settingsController = SettingsController();
  await settingsController.loadSettings();

  runApp(
    MultiProvider(
      providers: [
        // Core / Services
        Provider<http.Client>.value(value: httpClient),
        Provider<DatabaseHelper>.value(value: dbHelper),
        Provider<FileRepository>.value(value: fileRepository),

        // Settings Controller
        ChangeNotifierProvider.value(value: settingsController),

        // Store Settings Provider
        ChangeNotifierProvider(
          create: (_) => StoreSettingsProvider(
            storeSettingsUseCase: storeSettingsUseCase,
            cepUseCases: cepUseCases,
            cnpjUseCases: cnpjUseCases,
            geocodingUseCases: geocodingUseCases,
          ),
        ),

        // Clients Providers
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

        // Carriers Providers
        ChangeNotifierProvider(
          create: (_) => CarriersProvider(carriersUseCases: carriersUseCases),
        ),
        ChangeNotifierProvider(
          create: (_) => CarrierDetailProvider(
            carriersUseCases: carriersUseCases,
            cnpjUseCases: cnpjUseCases,
          ),
        ),

        // Products Providers
        ChangeNotifierProvider(
          create: (_) =>
              ProductsProvider(productUseCase: productUseCase)..loadProducts(),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductDetailProvider(productUseCase: productUseCase),
        ),

        // Orders Providers
        ChangeNotifierProvider(
          create: (_) =>
              OrdersProvider(orderUseCase: orderUseCase)..loadOrders(),
        ),
        ChangeNotifierProvider(
          create: (_) => OrderDetailProvider(
            orderUseCase: orderUseCase,
            clientsUseCases: clientsUseCases,
            productUseCase: productUseCase,
            carriersUseCases: carriersUseCases,
            storeSettingsUseCase: storeSettingsUseCase,
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = context.watch<SettingsController>();

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.isDarkMode ? ThemeMode.dark : ThemeMode.light,
      locale: settings.locale,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en'), Locale('pt', 'BR'), Locale('es')],
      routes: {
        AppRoutes.home: (_) =>
            HomePage(controller: context.read<SettingsController>()),
        AppRoutes.appSettings: (_) =>
            AppSettingsPage(controller: context.read<SettingsController>()),
        AppRoutes.storeSettings: (_) => const StoreSettingsPage(),
        AppRoutes.clientsListPage: (_) => const ClientsListPage(),
        AppRoutes.clientDetail: (context) {
          final clientId = ModalRoute.of(context)?.settings.arguments as int?;
          return ClientDetailPage(clientId: clientId);
        },
        AppRoutes.carriersListPage: (_) => const CarriersListPage(),
        AppRoutes.carrierDetail: (context) {
          final carrierId = ModalRoute.of(context)?.settings.arguments as int?;
          return CarrierDetailPage(carrierId: carrierId);
        },
        AppRoutes.productsListPage: (_) => const ProductsListPage(),
        AppRoutes.productDetail: (context) {
          final productId = ModalRoute.of(context)?.settings.arguments as int?;
          return ProductDetailPage(productId: productId);
        },
        AppRoutes.ordersListPage: (_) => const OrdersListPage(),
        AppRoutes.orderDetail: (context) {
          final orderId = ModalRoute.of(context)?.settings.arguments as int?;
          if (orderId == null) {
            return const OrderSelectClientPage();
          }
          return OrderDetailPage(orderId: orderId);
        },
      },
    );
  }
}
