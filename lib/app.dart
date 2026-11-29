import 'package:flutter/material.dart';
import 'features/home/home_screen.dart';
import 'state/app_controller.dart';
import 'ui/design.dart';

class CourtsideApp extends StatelessWidget {
  final AppController controller;
  const CourtsideApp({super.key, required this.controller});

  @override
  Widget build(BuildContext context) => AppScope(
    controller: controller,
    child: ListenableBuilder(
      listenable: controller,
      builder: (context, _) => MaterialApp(
        title: 'Courtside',
        debugShowCheckedModeBanner: false,
        theme: courtsideLightTheme(),
        darkTheme: courtsideDarkTheme(),
        themeMode: controller.themeMode,
        home: const HomeScreen(),
      ),
    ),
  );
}
