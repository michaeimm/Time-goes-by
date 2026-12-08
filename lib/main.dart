import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:time_goes_by/clock_widget.dart';
import 'package:window_manager/window_manager.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
  );
  await windowManager.waitUntilReadyToShow(windowOptions);
  await windowManager.setAsFrameless();
  await windowManager.show();
  await windowManager.focus();
  runApp(ProviderScope(child: const MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const _ClockWindow(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class _ClockWindow extends StatelessWidget {
  const _ClockWindow();

  Future<void> _showCloseMenu(
    BuildContext context,
    Offset globalPosition,
  ) async {
    final overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final position = overlay.globalToLocal(globalPosition);
    final shouldClose = await showMenu<bool>(
      context: context,
      position: RelativeRect.fromSize(position & Size.zero, overlay.size),
      items: const [PopupMenuItem(value: true, child: Text('關閉視窗'))],
    );
    if (shouldClose == true) {
      await windowManager.close();
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onSecondaryTapUp: (details) =>
          _showCloseMenu(context, details.globalPosition),
      child: Align(
        alignment: Alignment.centerRight,
        // The clock replaces the title bar as the window's drag area.
        child: MouseRegion(
          cursor: SystemMouseCursors.move,
          hitTestBehavior: HitTestBehavior.deferToChild,
          child: GestureDetector(
            onPanDown: (_) => windowManager.startDragging(),
            child: const ClockWidget(),
          ),
        ),
      ),
    );
  }
}
