import 'package:fit_for_food_flutter_project/data/auth_service.dart';
import 'package:fit_for_food_flutter_project/ui/common/notifications_service.dart';
import 'package:fit_for_food_flutter_project/ui/home/home_page.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fit_for_food_flutter_project/ui/auth/login_page.dart';

void main() => runApp(AppState());

// AGREGADO: Relación con los services
class AppState extends StatelessWidget {
  const AppState({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthServices()),
      ],
      child: MyApp(),
    );
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      supportedLocales: [
        Locale('en', ''), // English, no country code
        Locale('es', ''), // Spanish, no country code
      ],
      title: 'Flutter Demo',
      theme: ThemeData(
        primarySwatch: Colors.green,
      ),
      initialRoute: '/',
      routes: {
        '/': (_) => LoginPage(),
        'homePage': (_) => HomePage(),
      },
      scaffoldMessengerKey: NotificationsServices.messengerKey,
    );
  }
}
