
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin/auth/admin_login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://dbjxycxgosimzabtrefn.supabase.co',
    anonKey: 'sb_publishable_30fuB_HRjGzasqwro2Dh3w_m35B3zy5',
  );

  runApp(const ShareTripAdminApp());
}

class ShareTripAdminApp extends StatelessWidget {
  const ShareTripAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ShareTrip Admin',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AdminWelcomePage(),
    );
  }
}
