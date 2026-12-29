import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/constants/api_constants.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/profile/business/cubit/profile_cubit.dart';
import 'features/profile/data/repository/profile_repository.dart';
import 'features/profile/data/web_service/profile_service.dart';
import 'features/shop/business/cubit/shop_cubit.dart';
import 'features/shop/data/repositories/shop_repository.dart';
import 'features/shop/data/webservices/dummy_json_webservice.dart';
import 'features/wishlist/business/wishlist_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final wishlistController = WishlistController(preferences);
  await wishlistController.load();
  final repository = DummyJsonShopRepository(
    DummyJsonWebService(accessToken: ApiConstance.accessToken),
  );
  runApp(
    EcommerceApp(
      repository: repository,
      wishlistController: wishlistController,
    ),
  );
}

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({
    super.key,
    required this.repository,
    required this.wishlistController,
  });

  final ShopRepository repository;
  final WishlistController wishlistController;

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider<WishlistController>.value(
          value: wishlistController,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => ShopCubit(repository)..loadInitial()),
          BlocProvider(
            create: (_) => ProfileCubit(
              DummyJsonProfileRepository(
                ProfileService(accessToken: ApiConstance.accessToken),
              ),
            ),
          ),
        ],
        child: MaterialApp(
          title: 'Everyday Shop',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF315C4B),
              surface: const Color(0xFFF7F8F5),
            ),
            useMaterial3: true,
            scaffoldBackgroundColor: const Color(0xFFF7F8F5),
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFFF7F8F5),
              surfaceTintColor: Colors.transparent,
            ),
          ),
          home: const LoginScreen(),
        ),
      ),
    );
  }
}
