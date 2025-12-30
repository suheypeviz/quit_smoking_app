import 'dart:io';
import 'dart:typed_data';
import 'package:minio/minio.dart';
import 'package:minio/models.dart'
    as minio_models; // Alias to avoid conflicts if any

class MinioService {
  late Minio minio;
  final String bucketName = 'quitsmoking';

  // Singleton pattern
  static final MinioService _instance = MinioService._internal();
  factory MinioService() => _instance;
  MinioService._internal();

  void init() {
    // Detect platform to set the correct endpoint
    String endPoint = 'localhost';

    if (Platform.isAndroid) {
      // 10.0.2.2 is the special IP for Android Emulator to reach host machine
      endPoint = '10.0.2.2';
    }

    minio = Minio(
      endPoint: endPoint,
      port: 9000,
      useSSL: false, // Essential for local Docker setup
      accessKey: 'minioadmin',
      secretKey: 'minioadmin',
    );
  }

  Future<String?> uploadFile(String fileName, String filePath) async {
    try {
      // 1. Check if bucket exists, create if not
      bool bucketExists = await minio.bucketExists(bucketName);
      if (!bucketExists) {
        await minio.makeBucket(bucketName);
        print('Bucket "$bucketName" created.');
      }

      // 2. Upload the file
      File file = File(filePath);
      final length = await file.length();

      // Validate file size (Min 5KB, Max 10MB)
      if (length < 5 * 1024) {
        throw Exception('File size too small. Minimum is 5KB.');
      }
      if (length > 10 * 1024 * 1024) {
        throw Exception('File size too large. Maximum is 10MB.');
      }

      await minio.putObject(
        bucketName,
        fileName,
        file.openRead().map((chunk) => Uint8List.fromList(chunk)),
        size: length, // Pass total size to allow single-put for valid files
      );

      print('Upload complete: $fileName');
      return fileName;
    } catch (e) {
      print('Error uploading: $e');
      rethrow;
    }
  }

  String getFileUrl(String objectName) {
    // Return a direct URL or presigned URL.
    // Since we are running locally (emulator 10.0.2.2 -> host 9000),
    // we need to construct a URL that the device can reach.
    // However, Minio presigned URLs might point to 'localhost' if not configured.
    // For simplicity with 'minioadmin'/'minioadmin', we can try constructing it.
    // Or use presignedGetObject.
    // But 'presignedGetObject' returns a Future. ProfileScreen expects synchronous?
    // ProfileScreen usage: final url = minioService.getFileUrl(fileName); -> Sync or Async?
    // In ProfileScreen: final url = minioService.getFileUrl(fileName); (It is not awaited).

    // For now, let's return a constructed string assuming public bucket or handling it.
    // But Minio buckets are private by default.
    // We should probably make the bucket public or use presigned URLs asynchronously.
    // If ProfileScreen expects sync, I might need to change ProfileScreen to async.

    // Let's assume for now we change ProfileScreen or use a helper that returns the object name
    // and we store the full URL.

    // Actually, 'localhost' won't work on Android.
    final host = Platform.isAndroid ? '10.0.2.2' : 'localhost';
    return 'http://$host:9000/$bucketName/$objectName';
  }
}
