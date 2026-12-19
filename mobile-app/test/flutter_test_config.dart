import 'dart:async';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> testExecutable(FutureOr<void> Function() main) async {
 // flutter_tester has no native keystore. Reset the plugin's test store per
 // case, while retaining it across app and GetIt restarts within a case.
 setUp(()=>FlutterSecureStorage.setMockInitialValues({}));
 await main();
}