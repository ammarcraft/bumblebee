// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'client.dart';
import 'core/theme.dart';
import 'features/room/room_shell_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeClient();
  final initialCode = Uri.base.queryParameters['code'];
  runApp(
    ProviderScope(
      child: BumbleBeeApp(initialJoinCode: initialCode),
    ),
  );
}

class BumbleBeeApp extends StatelessWidget {
  const BumbleBeeApp({super.key, this.initialJoinCode});

  final String? initialJoinCode;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BumbleBee — Spatial Second Brain',
      debugShowCheckedModeBanner: false,
      theme: BumbleBeeTheme.dark(),
      home: RoomShellScreen(initialJoinCode: initialJoinCode),
    );
  }
}
