import 'package:flutter/material.dart';
import 'package:irrigadorapp/Provider/irrigadores_provider.dart';
import 'package:irrigadorapp/Telas/splash_page.dart';
import 'package:provider/provider.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:irrigadorapp/api/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(
    ChangeNotifierProvider(
      create: (_) => IrrigadoresProvider(),
      child: MaterialApp(home: SplashPage()),
    ),
  );
}
