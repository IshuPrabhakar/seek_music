import 'package:flutter/material.dart';

import '../routing/app_router_config.dart';

 class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'Seek Music',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      routeInformationParser: AppRouterConfig.router.routeInformationParser,
      routeInformationProvider: AppRouterConfig.router.routeInformationProvider,
      routerDelegate: AppRouterConfig.router.routerDelegate,
    );
  }
}
