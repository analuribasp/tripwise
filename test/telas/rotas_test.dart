import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:tripwise/app_routes.dart';

void main() {
  group('Rotas do aplicativo', () {
    test('define corretamente os caminhos das telas principais', () {
      expect(AppRoutes.splash, '/');
      expect(AppRoutes.welcome, '/inicio');
      expect(AppRoutes.login, '/login');
      expect(AppRoutes.signup, '/cadastro');
      expect(AppRoutes.home, '/home');
      expect(AppRoutes.preferences, '/preferencias');
      expect(AppRoutes.match, '/match');
      expect(AppRoutes.destination, '/destino');
      expect(AppRoutes.tripForm, '/viagem/formulario');
      expect(AppRoutes.myTrips, '/viagens');
      expect(AppRoutes.tripDetail, '/viagem');
      expect(AppRoutes.profile, '/perfil');
      expect(AppRoutes.about, '/sobre');
    });

    test('mantém as abas inferiores na ordem correta', () {
      expect(
        AppRoutes.tabs,
        [
          AppRoutes.home,
          AppRoutes.preferences,
          AppRoutes.myTrips,
          AppRoutes.about,
        ],
      );
    });

    test('gera rotas para as telas principais', () {
      final rotas = [
        AppRoutes.splash,
        AppRoutes.welcome,
        AppRoutes.login,
        AppRoutes.signup,
        AppRoutes.home,
        AppRoutes.preferences,
        AppRoutes.match,
        AppRoutes.myTrips,
        AppRoutes.profile,
        AppRoutes.about,
      ];

      for (final nome in rotas) {
        final rota = AppRoutes.onGenerateRoute(
          RouteSettings(name: nome),
        );

        expect(rota, isA<MaterialPageRoute<dynamic>>());
        expect(rota.settings.name, nome);
      }
    });

    test('não lança erro quando rotas com argumentos recebem dados inválidos', () {
      final rotas = [
        AppRoutes.destination,
        AppRoutes.tripForm,
        AppRoutes.tripDetail,
      ];

      for (final nome in rotas) {
        final rota = AppRoutes.onGenerateRoute(
          RouteSettings(name: nome),
        );

        expect(rota, isA<MaterialPageRoute<dynamic>>());
        expect(rota.settings.name, nome);
      }
    });

    test('gera uma rota para nomes desconhecidos', () {
      final rota = AppRoutes.onGenerateRoute(
        const RouteSettings(name: '/rota-inexistente'),
      );

      expect(rota, isA<MaterialPageRoute<dynamic>>());
      expect(rota.settings.name, '/rota-inexistente');
    });
  });
}