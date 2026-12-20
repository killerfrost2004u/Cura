import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureCollection {
  SecureCollection(this.storage, this.namespace, {this.allowTemporary = false});
  final FlutterSecureStorage storage;
  final String namespace;
  final bool allowTemporary;
  Future<void> _pending = Future.value();
  bool _temporary = false;
  bool get temporary => _temporary;
  String? _memory;

  // Serialize the entire read-modify-write across accounts, including first load.
  Future<T> transact<T>(
      String account,
      bool Function() active,
      T Function(Map<String, dynamic>?) transform,
      Map<String, dynamic> Function(T) encode,
      {required bool writing,
      bool Function(T)? changed}) {
    final result = _pending.then((_) async {
      if (!active()) throw StateError('Inactive session');
      String? raw;
      try {
        raw = _temporary ? _memory : await storage.read(key: namespace);
      } on MissingPluginException {
        if (!allowTemporary) rethrow;
        _temporary = true;
        raw = _memory;
      }
      if (!active()) throw StateError('Inactive session');
      final records = raw == null
          ? <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;
      final exists = records.containsKey(account);
      final value =
          transform(exists ? records[account] as Map<String, dynamic> : null);
      if (writing || !exists || (changed?.call(value) ?? false)) {
        records[account] = encode(value);
        final payload = jsonEncode(records);
        if (!active()) throw StateError('Inactive session');
        if (_temporary) {
          _memory = payload;
        } else {
          await storage.write(key: namespace, value: payload);
        }
      }
      return value;
    });
    _pending = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
