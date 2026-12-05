import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mantralia/app.dart';
import 'package:mantralia/core/auth_service.dart';

import 'widget_test.dart' show preferences, tapVisible;

void main() {
  testWidgets('Registration confirms only after server verification', (
    tester,
  ) async {
    final prefs = await preferences();
    final requests = <String>[];
    var approved = false;
    final auth = AuthService(
      baseUrl: 'https://auth.example/api',
      clientFactory: () => MockClient((request) async {
        final path = request.url.path;
        requests.add(path);
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        expect(request.method, 'POST');
        expect(request.followRedirects, isFalse);
        if (path == '/api/register') {
          expect(body['email'], 'persona@example.com');
          return http.Response(
            '{"verified":false,"ticket":"pending-ticket"}',
            201,
          );
        }
        expect(body['ticket'], 'pending-ticket');
        return switch (path) {
          '/api/verification/change-email' => http.Response(
            '{"verified":false,"ticket":"pending-ticket"}',
            200,
          ),
          '/api/verification/resend' => http.Response('{}', 200),
          '/api/verification/status' => http.Response(
            approved
                ? '{"verified":true,"sessionToken":"test-token"}'
                : '{"verified":false}',
            200,
          ),
          _ => throw StateError('Ruta inesperada: $path'),
        };
      }),
    );
    await tester.pumpWidget(
      MantraliaApp(
        preferences: prefs,
        authService: auth,
        initialRoute: '/register',
      ),
    );
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.first, 'persona@example.com');
    await tester.enterText(fields.last, 'sample password');
    await tapVisible(tester, find.text('Crear mi cuenta'));
    expect(find.text('Revisa tu correo'), findsOneWidget);
    expect(find.text('persona@example.com'), findsOneWidget);
    await tapVisible(tester, find.text('Comprobar mi correo'));
    expect(find.textContaining('aún no está confirmado'), findsOneWidget);
    expect(auth.sessionToken, isNull);
    expect(prefs.welcomeSeen, isFalse);
    await tapVisible(tester, find.text('Cambiar correo'));
    await tester.enterText(fields.first, 'nuevo@example.com');
    await tapVisible(tester, find.text('Actualizar correo'));
    expect(find.text('nuevo@example.com'), findsOneWidget);
    await tapVisible(tester, find.text('Reenviar correo'));
    expect(find.text('Correo reenviado a nuevo@example.com.'), findsOneWidget);
    approved = true;
    await tapVisible(tester, find.text('Comprobar mi correo'));
    expect(find.text('Tu meditación de hoy'), findsOneWidget);
    expect(auth.sessionToken, 'test-token');
    expect(requests.length, 5);
  });

  test('Service rejects insecure URL and missing verification proof', () async {
    final insecure = AuthService(baseUrl: 'http://auth.example');
    expect(insecure.available, isFalse);
    await expectLater(
      insecure.recover('persona@example.com'),
      throwsA(isA<AuthFailure>()),
    );
    final auth = AuthService(
      baseUrl: 'https://auth.example',
      clientFactory: () => MockClient((_) async => http.Response('{}', 200)),
    );
    await expectLater(
      auth.signIn('persona@example.com', 'sample password'),
      throwsA(isA<AuthFailure>()),
    );
    expect(auth.sessionToken, isNull);
  });
}
