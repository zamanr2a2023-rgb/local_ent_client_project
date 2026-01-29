import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

class FunctionsService {
  FunctionsService(this._functions);

  final FirebaseFunctions _functions;

  Future<T?> call<T>({
    required String name,
    Map<String, dynamic>? parameters,
  }) async {
    debugPrint('FunctionsService: a chamar $name.');
    final callable = _functions.httpsCallable(name);
    final result = await callable.call<T>(parameters);
    return result.data;
  }
}
