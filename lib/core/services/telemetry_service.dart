import 'dart:io';
import 'package:opentelemetry/api.dart';
import 'package:opentelemetry/sdk.dart';
// import 'package:logging/logging.dart'; // User snippet had this, might be useful but unused in snippet logic

class TelemetryService {
  late TracerProvider _tracerProvider;
  late Tracer _tracer;
  bool _initialized = false;

  void init() {
    if (_initialized) return;

    // Detect platform for correct endpoint
    // Android Emulator: 10.0.2.2
    // iOS / Desktop: localhost
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    final customPort = 4318;

    final exporter = CollectorExporter(
      Uri.parse('http://$host:$customPort/v1/traces'),
    );

    // 2. Configure the Processor (How to batch data)
    final processor = BatchSpanProcessor(exporter);

    // 3. Configure the Provider (The manager)
    _tracerProvider = TracerProviderBase(
      processors: [processor],
      resource: Resource([
        Attribute.fromString('service.name', 'quit-smoking-app'),
        Attribute.fromString(
          'os.type',
          'android',
        ), // Dynamic based on platform ideally
      ]),
    );

    // 4. Register globally
    registerGlobalTracerProvider(_tracerProvider);
    _tracer = _tracerProvider.getTracer('quit-smoking-app');
    _initialized = true;
  }

  // Helper to trace a function
  Future<T> traceAction<T>(String name, Future<T> Function() action) async {
    if (!_initialized) init();

    final span = _tracer.startSpan(name);
    try {
      return await action();
    } catch (e, stack) {
      span.recordException(e, stackTrace: stack);
      span.setStatus(StatusCode.error, e.toString());
      rethrow;
    } finally {
      span.end();
    }
  }
}
