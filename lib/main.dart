import 'dart:io';
import 'package:flutter/material.dart';
import 'package:macos_window_utils/macos/ns_window_toolbar_style.dart';
import 'package:macos_window_utils/window_manipulator.dart';
import 'package:window_manager/window_manager.dart';

const double titleBarHeight = 40;
const Color titleBarColor = Color(0xFF121212);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();

  if (Platform.isMacOS) {
    await WindowManipulator.initialize();
    await MacToolbar.show();
    windowManager.addListener(MacToolbar());
  }

  const options = WindowOptions(titleBarStyle: TitleBarStyle.hidden);
  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  runApp(const MyApp());
}

// set macOS titlebar to 40pt to match in-app top bar
class MacToolbar with WindowListener {
  static Future<void> show() async {
    await WindowManipulator.addToolbar();
    await WindowManipulator.setToolbarStyle(
      toolbarStyle: NSWindowToolbarStyle.unifiedCompact,
    );
  }

  @override
  void onWindowEnterFullScreen() => WindowManipulator.removeToolbar();

  @override
  void onWindowLeaveFullScreen() => show();
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Mauve Launcher',
      debugShowCheckedModeBanner: false,
      // resize edges for a frameless window
      builder: Platform.isMacOS ? null : VirtualWindowFrameInit(),
      home: const Scaffold(
        backgroundColor: Colors.black,
        body: Align(
          alignment: Alignment.topCenter,
          child: TitleBar()
        ),
      ),
    );
  }
}

class TitleBar extends StatelessWidget {
  const TitleBar({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: titleBarHeight,
      child: ColoredBox(
        color: titleBarColor,
        // draw custom window controls on windows and linux
        child: Platform.isMacOS
            ? const DragToMoveArea(child: SizedBox.expand())
            : const WindowCaption(
                brightness: Brightness.dark,
                backgroundColor: titleBarColor,
              ),
      ),
    );
  }
}
