import 'dart:io';

import 'package:yecontinuity/core/constants.dart';

/// BYPASS DE CERTIFICADO, SÓ PARA DESENVOLVIMENTO.
///
/// Porquê: em desenvolvimento a app fala com o backend .NET local
/// (`https://10.0.2.2:7121` no emulador). Esse backend usa o certificado de
/// desenvolvimento do ASP.NET Core (`dotnet dev-certs`), que é auto-assinado,
/// só é confiável no Windows e foi emitido para `localhost`. O Android não o
/// aceita e dá `CERTIFICATE_VERIFY_FAILED`. Na web funciona porque é o browser
/// do Windows que faz a ligação.
///
/// O que faz: aceita certificados inválidos APENAS do host do
/// `ApiConstants.baseUrl` (ex.: `10.0.2.2`). Qualquer outro host continua a
/// ser validado normalmente.
///
/// Porquê aqui e não no Dio: o `HttpOverrides.global` aplica-se a todos os
/// `HttpClient` da app, por isso cobre o Dio (API REST) e o SignalR
/// (`signalr_netcore`, que não usa o Dio).
///
/// Segurança: só é ativado em `kDebugMode` (ver `main.dart`), nunca nas builds
/// de release. Com o `baseUrl` de produção não tem efeito, porque esse
/// certificado é válido e a callback nunca é chamada.
class DevHttpOverrides extends HttpOverrides {
  DevHttpOverrides() : _devHost = Uri.parse(ApiConstants.baseUrl).host;

  final String _devHost;

  @override
  HttpClient createHttpClient(SecurityContext? context) {
    return super.createHttpClient(context)
      ..badCertificateCallback = (X509Certificate cert, String host, int port) =>
          host == _devHost;
  }
}
