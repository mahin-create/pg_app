import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';

class FirebaseService {
  FirebaseService._();

  static const int maxPhotoBytes = 350 * 1024;
  static const int maxTotalEncodedBytes = 750 * 1024;

  /// Encodes picked PG photos as compact base64 data URIs stored directly
  /// inside the Firestore PG document so the app works on Firebase's free
  /// Spark plan without requiring Firebase Storage.
  static Future<List<String>> uploadPGPhotos({
    required String ownerId,
    required List<XFile> files,
  }) async {
    final urls = <String>[];
    var totalEncodedLength = 0;

    for (var i = 0; i < files.length; i++) {
      try {
        final bytes = await files[i].readAsBytes();
        if (bytes.lengthInBytes > maxPhotoBytes) {
          debugPrint(
            'Photo $i skipped (${bytes.lengthInBytes} bytes exceeds limit)',
          );
          continue;
        }
        final dataUri = 'data:image/jpeg;base64,${base64Encode(bytes)}';
        if (totalEncodedLength + dataUri.length > maxTotalEncodedBytes) {
          debugPrint('Photo $i skipped to stay within Firestore 1MB doc limit');
          break;
        }
        totalEncodedLength += dataUri.length;
        urls.add(dataUri);
      } catch (e) {
        debugPrint('Photo encoding error for photo $i: $e');
      }
    }

    return urls;
  }
}
