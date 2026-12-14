import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:signalr_netcore/signalr_client.dart';
import 'package:yecontinuity/core/constants.dart';
import 'package:yecontinuity/core/dio_client.dart';
import 'package:yecontinuity/domain/chats/chat_message.dart';
import 'package:yecontinuity/ui/feature/auth/models/auth_state.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';

/// Ligação SignalR ao `/chathub`.
///
/// Há uma só ligação para a app inteira, aberta enquanto houver sessão.
/// A lista de conversas e o detalhe ouvem o mesmo [messages].
class ChatHub {
  ChatHub({required String token}) : _token = token;

  final String _token;
  HubConnection? _connection;
  Timer? _retryTimer;
  bool _disposed = false;
  bool _isConnected = false;

  final _messages = StreamController<ChatMessage>.broadcast();
  final _connectedChanges = StreamController<bool>.broadcast();

  /// Mensagens novas (enviadas por mim ou recebidas), de todas as conversas.
  Stream<ChatMessage> get messages => _messages.stream;

  Stream<bool> get connectedChanges => _connectedChanges.stream;

  bool get isConnected => _isConnected;

  /// Esperas entre tentativas quando a ligação falha ou cai de vez.
  static const _retryDelays = [
    Duration(seconds: 5),
    Duration(seconds: 10),
    Duration(seconds: 30),
    Duration(seconds: 60),
  ];

  int _retryAttempt = 0;
  bool _connecting = false;

  Future<void> connect() async {
    if (_disposed || _connecting) return;
    _connecting = true;
    _retryTimer?.cancel();
    _retryTimer = null;

    // Liga sempre com uma ligação nova; a antiga (se existir) já fechou.
    final old = _connection;
    _connection = null;
    if (old != null) {
      try {
        await old.stop();
      } catch (_) {}
    }

    final connection = HubConnectionBuilder()
        .withUrl(
          '${ApiConstants.baseUrl}${ApiConstants.chatHub}',
          options: HttpConnectionOptions(
            accessTokenFactory: () async => _token,
          ),
        )
        .withAutomaticReconnect()
        .build();

    _connection = connection;

    connection.on('ReceiveMessage', _onReceiveMessage);
    connection.onreconnecting(({error}) => _setConnected(false));
    connection.onreconnected(({connectionId}) {
      _retryAttempt = 0;
      _setConnected(true);
    });
    connection.onclose(({error}) {
      // Ignora o fecho de ligações antigas ou do logout.
      if (_disposed || !identical(_connection, connection)) return;
      _setConnected(false);
      // O reconnect automático desiste ao fim de ~40 s. Daqui para a frente
      // tenta a app, com esperas cada vez maiores, enquanto houver sessão.
      _scheduleRetry();
    });

    try {
      await connection.start();
      _retryAttempt = 0;
      _setConnected(true);
    } catch (e) {
      debugPrint('[ChatHub] Falha ao ligar: $e');
      _setConnected(false);
      // O reconnect automático só atua depois da 1.ª ligação.
      _scheduleRetry();
    } finally {
      _connecting = false;
    }
  }

  void _scheduleRetry() {
    if (_disposed || (_retryTimer?.isActive ?? false)) return;
    final index = _retryAttempt < _retryDelays.length
        ? _retryAttempt
        : _retryDelays.length - 1;
    _retryAttempt++;
    _retryTimer = Timer(_retryDelays[index], () {
      if (!_disposed) unawaited(connect());
    });
  }

  void _onReceiveMessage(List<Object?>? arguments) {
    final raw = (arguments == null || arguments.isEmpty)
        ? null
        : arguments.first;
    if (raw is! Map) return;

    try {
      _messages.add(ChatMessage.fromJson(Map<String, dynamic>.from(raw)));
    } catch (e) {
      debugPrint('[ChatHub] Mensagem inválida: $e');
    }
  }

  /// Envia uma mensagem. O servidor devolve-a pelo `ReceiveMessage`,
  /// por isso não é preciso acrescentá-la à mão.
  Future<void> sendMessage({
    required String conversationId,
    required String receiverId,
    required String receiverName,
    required String senderName,
    required String content,
  }) async {
    final connection = _connection;
    if (connection == null ||
        connection.state != HubConnectionState.Connected) {
      throw StateError('Sem ligação ao chat.');
    }

    await connection.invoke(
      'SendMessage',
      args: <Object>[
        {
          'receiver': receiverId,
          'receiverName': receiverName,
          'senderName': senderName,
          'content': content,
          'conversationId': conversationId,
          'sentAt': DateTime.now().toUtc().toIso8601String(),
        },
      ],
    );
  }

  void _setConnected(bool value) {
    if (_disposed || _isConnected == value) return;
    _isConnected = value;
    _connectedChanges.add(value);
  }

  Future<void> dispose() async {
    _disposed = true;
    _retryTimer?.cancel();
    final connection = _connection;
    _connection = null;
    await _messages.close();
    await _connectedChanges.close();
    try {
      await connection?.stop();
    } catch (_) {}
  }
}

/// `null` quando não há sessão.
final chatHubProvider = Provider<ChatHub?>((ref) {
  final token = ref.watch(
    authProvider.select(
      (auth) => auth is AuthStateAuthenticated ? auth.user.token : null,
    ),
  );
  if (token == null) return null;

  final hub = ChatHub(token: token);
  unawaited(hub.connect());
  ref.onDispose(() => unawaited(hub.dispose()));
  return hub;
});

/// `true` quando o SignalR está ligado (para ativar o botão de enviar).
final chatHubConnectedProvider = StreamProvider<bool>((ref) async* {
  final hub = ref.watch(chatHubProvider);
  if (hub == null) {
    yield false;
    return;
  }
  yield hub.isConnected;
  yield* hub.connectedChanges;
});

/// Nome com que assino as mensagens: `alternativeName` se existir,
/// senão `fullName` (mesma regra da web).
///
/// O login não traz o `alternativeName`, por isso vem de `/api/users/me`.
final mySenderNameProvider = FutureProvider<String>((ref) async {
  final auth = ref.watch(authProvider);
  final fallback = auth is AuthStateAuthenticated ? auth.user.fullName : '';

  try {
    final dio = ref.read(authenticatedDioProvider);
    final response = await dio.get(
      '${ApiConstants.baseUrl}${ApiConstants.usersMe}',
    );
    final data = response.data;
    if (data is Map<String, dynamic>) {
      final alternative = (data['alternativeName'] as String?)?.trim();
      if (alternative != null && alternative.isNotEmpty) return alternative;

      final full = (data['fullName'] as String?)?.trim();
      if (full != null && full.isNotEmpty) return full;
    }
  } catch (_) {
    // Sem /me usa o nome do login.
  }
  return fallback;
});

/// Conversa que está aberta no ecrã de detalhe (ou `null`).
///
/// Serve para a lista não marcar como "não lida" uma mensagem que
/// estou a ver nesse momento.
class OpenChatNotifier extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String conversationId) => state = conversationId;

  void close(String conversationId) {
    if (state == conversationId) state = null;
  }
}

final openChatIdProvider = NotifierProvider<OpenChatNotifier, String?>(
  OpenChatNotifier.new,
);
