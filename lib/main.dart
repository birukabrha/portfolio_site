import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'app/bindings.dart';
import 'app/theme.dart';
import 'data/portfolio_data.dart';
import 'views/home_view.dart';
import 'views/project_detail_view.dart';

void main() {
  runApp(const PortfolioApp());
}

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: '${PortfolioData.profile.name} · Flutter Developer',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      initialBinding: AppBinding(),
      initialRoute: '/',
      defaultTransition: Transition.fadeIn,
      transitionDuration: const Duration(milliseconds: 450),
      getPages: [
        GetPage(name: '/', page: () => const HomeView()),
        GetPage(
          name: '/project/:id',
          page: () => const ProjectDetailView(),
          transition: Transition.fadeIn,
          curve: Curves.easeOutCubic,
          transitionDuration: const Duration(milliseconds: 550),
        ),
      ],
      unknownRoute: GetPage(name: '/404', page: () => const HomeView()),
    );
  }
}
