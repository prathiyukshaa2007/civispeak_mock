import 'dart:ui';

import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/utils/app_error_handler.dart';
import 'services/firebase_bootstrap.dart';
import 'widgets/error_state_view.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  FlutterError.onError = (FlutterErrorDetails details) {
    FlutterError.presentError(details);
    debugPrint(
      'CiviSpeak FlutterError: ${AppErrorHandler.friendlyMessage(details.exception)}',
    );
  };

  PlatformDispatcher.instance.onError = (Object error, StackTrace stackTrace) {
    debugPrint(
      'CiviSpeak Uncaught Error: ${AppErrorHandler.friendlyMessage(error)}',
    );
    return true;
  };

  ErrorWidget.builder = (FlutterErrorDetails details) {
    return Material(
      color: const Color(0xFFF1F5F9),
      child: ErrorStateView(
        title: 'Display error',
        message: AppErrorHandler.friendlyMessage(details.exception),
      ),
    );
  };

  await FirebaseBootstrap.initialize();
  runApp(const CiviSpeakApp());
}
