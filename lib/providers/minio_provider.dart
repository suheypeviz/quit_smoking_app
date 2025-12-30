import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/services/minio_service.dart';

final minioServiceProvider = Provider<MinioService>((ref) {
  final service = MinioService();
  service.init();
  return service;
});
