import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

class AppLogger {
  AppLogger._();

  static File? _file;

  static Future<void> initialize() async {
    try {
      final directory = await getApplicationSupportDirectory();
      _file = File('${directory.path}${Platform.pathSeparator}resume_iq.log');
      await _file!.writeAsString(
        '\n--- App launch ${DateTime.now().toIso8601String()} ---\n',
        mode: FileMode.append,
        flush: true,
      );
      await info('Logger initialized at ${_file!.path}');
    } catch (error, stackTrace) {
      debugPrint('ResumeIQ logger initialization failed: $error');
      debugPrintStack(stackTrace: stackTrace);
    }
  }

  static Future<void> info(String message) => _write('INFO', message);

  static Future<void> error(
    String message,
    Object error,
    StackTrace stackTrace,
  ) =>
      _write('ERROR', '$message: $error\n$stackTrace');

  static Future<void> _write(String level, String message) async {
    final entry = '${DateTime.now().toIso8601String()} [$level] $message';
    developer.log(message,
        name: 'ResumeIQ', level: level == 'ERROR' ? 1000 : 800);
    debugPrint(entry);
    try {
      await _file?.writeAsString('$entry\n',
          mode: FileMode.append, flush: true);
    } catch (error) {
      debugPrint('ResumeIQ log write failed: $error');
    }
  }
}
