import '../../../../core/services/secure_collection.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class LocalAdhdSource extends SecureCollection {
  LocalAdhdSource(FlutterSecureStorage storage)
      : super(storage, key, allowTemporary: true);
  static const key = 'cura.local.adhd.v1';
}
