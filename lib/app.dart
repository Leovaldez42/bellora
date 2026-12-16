import 'package:bellora/routing/app_router.dart';
import 'package:bellora/state/app_controller.dart';
import 'package:bellora/theme/bellora_theme.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

class BelloraApp extends StatefulWidget {
  const BelloraApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<BelloraApp> createState() => _BelloraAppState();
}

class _BelloraAppState extends State<BelloraApp> with WidgetsBindingObserver {
  late final GoRouter _router = buildRouter(widget.controller);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _router.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      widget.controller.flush();
    }
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        return MaterialApp.router(
          title: 'Bellora',
          locale: const Locale('en', 'IN'),
          supportedLocales: const [Locale('en', 'IN')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          theme: buildBelloraTheme(Brightness.light),
          darkTheme: buildBelloraTheme(Brightness.dark),
          themeMode: widget.controller.themeMode,
          routerConfig: _router,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}
