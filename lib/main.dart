import 'package:devfest_poll_app/firebase_options.dart';
import 'package:devfest_poll_app/pages/dashboard_view.dart';
import 'package:devfest_poll_app/pages/login_view.dart';
import 'package:devfest_poll_app/pages/voting_view.dart';
import 'package:devfest_poll_app/service/firestore_service.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(
    Provider<FirestoreService>(
      create: (_) => FirestoreService(),
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DevFest Poll',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginView(),
        '/': (context) => const VotingView(),
        '/dashboard': (context) => const DashboardView(),
      },
    );
  }
}
