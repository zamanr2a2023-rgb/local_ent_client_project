import 'package:http/http.dart' as http;

class HttpClient {
  HttpClient({
    http.Client? client,
    Duration timeout = const Duration(seconds: 12),
  })  : _client = client ?? http.Client(),
        _timeout = timeout;

  final http.Client _client;
  final Duration _timeout;

  Future<http.Response> get(
    Uri uri, {
    Map<String, String>? headers,
  }) {
    return _client.get(uri, headers: headers).timeout(_timeout);
  }

  void close() {
    _client.close();
  }
}
