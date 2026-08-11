import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'app.dart';
import 'core/services/app_logger.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await AppLogger.initialize();

      FlutterError.onError = (details) {
        FlutterError.presentError(details);
        unawaited(
          AppLogger.error(
            'Flutter framework error',
            details.exception,
            details.stack ?? StackTrace.current,
          ),
        );
      };
      PlatformDispatcher.instance.onError = (error, stackTrace) {
        unawaited(
            AppLogger.error('Uncaught platform error', error, stackTrace));
        return true;
      };

      await AppLogger.info('Starting Flutter UI');
      runApp(const _AppBootstrap());
    },
    (error, stackTrace) {
      unawaited(
        AppLogger.error('Uncaught asynchronous error', error, stackTrace),
      );
    },
  );
}

class _AppBootstrap extends StatefulWidget {
  const _AppBootstrap();

  @override
  State<_AppBootstrap> createState() => _AppBootstrapState();
}

class _AppBootstrapState extends State<_AppBootstrap> {
  bool? _firebaseReady;

  @override
  void initState() {
    super.initState();
    AppLogger.info('App bootstrap initialized');
    _initializeFirebase();
  }

  Future<void> _initializeFirebase() async {
    var ready = false;
    try {
      await AppLogger.info('Initializing Firebase');
      await Firebase.initializeApp().timeout(const Duration(seconds: 8));
      ready = true;
      await AppLogger.info('Firebase initialized');
    } catch (error, stackTrace) {
      await AppLogger.error(
        'Firebase initialization failed; continuing in demo mode',
        error,
        stackTrace,
      );
      // Keep the app usable in demo mode when Firebase is unavailable,
      // misconfigured, or a device service fails during startup.
    }
    await AppLogger.info('Bootstrap complete (firebaseReady: $ready)');
    if (mounted) setState(() => _firebaseReady = ready);
  }

  @override
  Widget build(BuildContext context) {
    final firebaseReady = _firebaseReady;
    if (firebaseReady != null) {
      return ResumeIqApp(firebaseReady: firebaseReady);
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.document_scanner_outlined, size: 64),
              const SizedBox(height: 20),
              Text(
                'ResumeAI',
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 24),
              const CircularProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
