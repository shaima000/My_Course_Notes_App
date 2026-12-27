import 'package:flutter/material.dart';
import 'package:notes_app/pages/login_page.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://vgfznndidfcsfxndqpar.supabase.co',
    publishableKey: "sb_publishable_yLYD70jK7AYcqQuEjQ4M6g_Cg3MFRsA",
  );
  runApp(const NotesApp());
}

class NotesApp extends StatelessWidget {
  const NotesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      theme: ThemeData(brightness: Brightness.dark),
      //home: const CoursesPage(),
      home: LoginPage(),
    );
  }
}
