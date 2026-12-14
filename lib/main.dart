import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/api_constants.dart';
import 'features/auth/presentation/screens/login_screen.dart';
import 'features/profile/business/cubit/profile_cubit.dart';
import 'features/profile/data/repository/profile_repository.dart';
import 'features/profile/data/web_service/profile_service.dart';
import 'features/shop/business/cubit/shop_cubit.dart';
import 'features/shop/data/repositories/shop_repository.dart';
import 'features/shop/data/webservices/dummy_json_webservice.dart';

void main() {
  final repository = DummyJsonShopRepository(
    DummyJsonWebService(accessToken: ApiConstance.accessToken),
  );
  runApp(EcommerceApp(repository: repository));
}

class EcommerceApp extends StatelessWidget {
  const EcommerceApp({super.key, required this.repository});

  final ShopRepository repository;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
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
    );
  }
}
