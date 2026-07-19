import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:provider/provider.dart';
import 'package:shop_app/backend/firebase/firebase_options.dart';
import 'package:shop_app/backend/services/cart_service.dart';
import 'package:shop_app/frontend/auth/splash_screen.dart';
import 'package:shop_app/frontend/shared/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  await CartService().initialize();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<CartService>.value(
      value: CartService(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Long Châu',
        theme: AppTheme.lightTheme(),
        home: const SplashScreen(),
      ),
    );
  }
}
