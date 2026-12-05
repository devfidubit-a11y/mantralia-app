import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class AuthFailure implements Exception {
  const AuthFailure(this.status, {this.retryAfter});
  final int status;
  final Duration? retryAfter;
}

class AuthResult {
  const AuthResult(this.email, {this.pendingTicket, this.retryAfter});
  final String email;
  final String? pendingTicket;
  final Duration? retryAfter;
}

class AuthService {
  AuthService({
    String baseUrl = const String.fromEnvironment('MANTRALIA_AUTH_URL'),
    http.Client Function()? clientFactory,
  }) : _base = _httpsUri(baseUrl),
       _clientFactory = clientFactory ?? http.Client.new;

  final Uri? _base;
  final http.Client Function() _clientFactory;
  bool get available => _base != null;
  String? _session;
  String? get sessionToken => _session;
  void clearSession() => _session = null;

  static Uri? _httpsUri(String value) {
    final uri = Uri.tryParse(value);
    return uri != null &&
            uri.scheme == 'https' &&
            uri.host.isNotEmpty &&
            uri.userInfo.isEmpty &&
            !uri.hasQuery &&
            !uri.hasFragment
        ? uri
        : null;
  }

  Future<AuthResult> signIn(String email, String password) async => _readResult(
    await _post('login', {'email': email, 'password': password}),
    email,
  );

  Future<AuthResult> register(
    String email,
    String password, {
    String? ticket,
  }) async => _readResult(
    await _post(ticket == null ? 'register' : 'verification/change-email', {
      'email': email,
      'password': password,
      'ticket': ?ticket,
    }),
    email,
  );

  Future<void> recover(String email) async {
    await _post('recover', {'email': email});
  }

  Future<bool> verify(AuthResult pending) async {
    final data = await _post('verification/status', {
      'ticket': pending.pendingTicket!,
    });
    if (data['verified'] == false) return false;
    _acceptSession(data);
    return true;
  }

  Future<Duration?> resend(AuthResult pending) async {
    final data = await _post('verification/resend', {
      'ticket': pending.pendingTicket!,
    });
    return _delay(data);
  }

  Duration? _delay(Map<String, dynamic> data) {
    final seconds = data['retryAfterSeconds'];
    return seconds is int && seconds > 0 ? Duration(seconds: seconds) : null;
  }

  AuthResult _readResult(Map<String, dynamic> data, String email) {
    if (data['verified'] == false) {
      final ticket = data['ticket'];
      if (ticket is! String || ticket.isEmpty) throw const AuthFailure(502);
      return AuthResult(email, pendingTicket: ticket, retryAfter: _delay(data));
    }
    _acceptSession(data);
    return AuthResult(email);
  }

  void _acceptSession(Map<String, dynamic> data) {
    final token = data['sessionToken'];
    if (data['verified'] != true || token is! String || token.isEmpty) {
      throw const AuthFailure(502);
    }
    _session = token;
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, Object?> payload,
  ) async {
    final base = _base;
    if (base == null) throw const AuthFailure(0);
    final client = _clientFactory();
    try {
      final request =
          http.Request(
              'POST',
              base.replace(
                pathSegments: [
                  ...base.pathSegments.where((part) => part.isNotEmpty),
                  ...path.split('/'),
                ],
              ),
            )
            ..followRedirects = false
            ..headers['content-type'] = 'application/json'
            ..body = jsonEncode(payload);
      final response = await client
          .send(request)
          .then(http.Response.fromStream)
          .timeout(const Duration(seconds: 15));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final seconds = int.tryParse(response.headers['retry-after'] ?? '');
        throw AuthFailure(
          response.statusCode,
          retryAfter: seconds != null && seconds > 0
              ? Duration(seconds: seconds)
              : null,
        );
      }
      if (response.body.isEmpty) return {};
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) throw const AuthFailure(502);
      return decoded;
    } on TimeoutException {
      throw const AuthFailure(503);
    } on http.ClientException {
      throw const AuthFailure(503);
    } on FormatException {
      throw const AuthFailure(502);
    } finally {
      client.close();
    }
  }
}
