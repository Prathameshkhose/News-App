import 'package:flutter/material.dart';
import 'package:newsapp/app/view/categories/categories_screen.dart';
import 'package:newsapp/app/view/splash/splash_screen.dart';

import '../view/articles/article_details.dart';
import '../view/home/home_screen.dart';
import 'app_routes.dart';

class AppPages {
  static const initialRoute = Routes.splashScreenRoute;
  static Map<String, WidgetBuilder> routes = {
    Routes.splashScreenRoute: (context) => const SplashScreen(),
    Routes.homeScreenRoute: (context) => const HomeScreen(),
    Routes.categoriesScreenRoute: (context) => const CategoriesScreen(),
  };
}