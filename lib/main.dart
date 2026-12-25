import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'app/brand.dart';
import 'app/ui.dart';
import 'core/db/open.dart';
import 'core/frame_log.dart';
import 'creatures/atlas.dart';
import 'features/lock/lock.dart';
import 'features/shell/shell.dart';

void main() {
  mark('main');
  WidgetsFlutterBinding.ensureInitialized();
  logFrames();
  askEarly();
  AtlasStore.instance.init();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ProviderScope(child: ChillaraApp()));
}

class ChillaraApp extends StatefulWidget {
  const ChillaraApp({super.key});

  @override
  State<ChillaraApp> createState() => _ChillaraAppState();
}

class _ChillaraAppState extends State<ChillaraApp> {
  late final _router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => const Home())]);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0x00000000),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: MaterialApp.router(
      title: kAppName,
      debugShowCheckedModeBanner: false,
      theme: toyTheme(),
      themeMode: ThemeMode.light,
      routerConfig: _router,
      builder: (_, child) => LockGate(child: child!),
    ),
  );
}
