import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import 'app/brand.dart';
import 'app/tokens.dart';
import 'core/frame_log.dart';
import 'features/shell/shell.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  logFrames();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  runApp(const ChillaraApp());
}

class ChillaraApp extends StatelessWidget {
  const ChillaraApp({super.key, this.home = const Shell()});

  final Widget home;

  @override
  Widget build(BuildContext context) => AnnotatedRegion(
    value: const SystemUiOverlayStyle(
      statusBarColor: Color(0x00000000),
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: Color(0x00000000),
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
    child: WidgetsApp(
      title: kAppName,
      color: Tint.gold,
      debugShowCheckedModeBanner: false,
      pageRouteBuilder: <T>(RouteSettings s, WidgetBuilder b) =>
          PageRouteBuilder<T>(settings: s, pageBuilder: (c, _, _) => b(c)),
      home: home,
      textStyle: Type.body(16),
    ),
  );
}
