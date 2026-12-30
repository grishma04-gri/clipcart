import 'package:login/firebase_options.dart';
import 'package:login/repository/image_repo.dart';
import 'package:login/repository/image_repo_impl.dart';
import 'package:login/repository/product_repo.dart';
import 'package:login/repository/product_repo_impl.dart';
import 'package:login/repository/user_repo.dart';
import 'package:login/repository/user_repo_impl.dart';
import 'package:login/view/splash_screen.dart';
import 'package:login/viewmodel/image_view_model.dart';
import 'package:login/viewmodel/user_view_model.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'viewmodel/product_view_model.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<UserRepo>(create: (_) => UserRepoImpl()),

        ChangeNotifierProvider<UserViewModel>(
          create: (context) =>
              UserViewModel(userRepo: context.read<UserRepo>()),
        ),

        Provider<ProductRepo>(create: (_) => ProductRepoImpl()),

        ChangeNotifierProvider<ProductViewModel>(
          create: (context) =>
              ProductViewModel(productRepo: context.read<ProductRepo>()),
        ),

        Provider<ImageRepo>(create: (_) => ImageRepoImpl()),

        ChangeNotifierProvider(
          create: (context) =>
              ImageViewModel(imageRepo: context.read<ImageRepo>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Flutter Demo',
        theme: ThemeData(
          appBarTheme: AppBarThemeData(backgroundColor: Colors.white),
        ),
        home: SplashScreen(),
      ),
    );
  }
}