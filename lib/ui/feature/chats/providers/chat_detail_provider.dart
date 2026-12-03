import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yecontinuity/core/constants.dart';
import 'package:yecontinuity/core/dio_client.dart';
import 'package:yecontinuity/domain/chats/chat_message.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chat_hub_provider.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chats_provider.dart';

class ChatDetailState {
  final ChatWith chatWith;

  /// Da mais antiga para a mais recente.
  final List<ChatMessage> messages;
  final String? cursor;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  const ChatDetailState({
    required this.chatWith,
    required this.messages,
    required this.cursor,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  ChatDetailState copyWith({
    List<ChatMessage>? messages,
    String? cursor,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) {
    return ChatDetailState(
      chatWith: chatWith,
      messages: messages ?? this.messages,
      cursor: cursor ?? this.cursor,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

/// Mensagens de uma conversa, com paginação por cursor e tempo real.
class ChatDetailNotifier extends AsyncNotifier<ChatDetailState> {
  ChatDetailNotifier(this.conversationId);

  final String conversationId;

  static const _pageSize = 20;

  @override
  Future<ChatDetailState> build() async {
    final hub = ref.watch(chatHubProvider);
    if (hub != null) {
      final subscription = hub.messages
          .where((m) => m.conversationId == conversationId)
          .listen(_onNewMessage);
      ref.onDispose(subscription.cancel);
    }

    final page = await _fetchPage(cursor: '');
    final initial = ChatDetailState(
      chatWith: page.chatWith,
      messages: page.messages,
      cursor: page.cursor,
      hasMore: page.hasMore && page.messages.isNotEmpty,
    );

    unawaited(_markConversationAsRead(initial.messages));
    return initial;
  }

  Future<ChatMessagesPage> _fetchPage({required String cursor}) async {
    final dio = ref.read(authenticatedDioProvider);

    final response = await dio.get(
      '${ApiConstants.baseUrl}${ApiConstants.chatMessages(conversationId)}',
      queryParameters: {'cursor': cursor, 'limit': _pageSize},
    );

    return ChatMessagesPage.fromJson(response.data as Map<String, dynamic>);
  }

  /// Mensagens mais antigas (ao subir na conversa).
  Future<void> loadOlder() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreFailed: false),
    );

    try {
      final page = await _fetchPage(cursor: current.cursor ?? '');
      final latest = state.value ?? current;
      final known = latest.messages.map((m) => m.id).toSet();
      final older = page.messages.where((m) => !known.contains(m.id));

      state = AsyncData(
        latest.copyWith(
          messages: [...older, ...latest.messages],
          cursor: page.cursor,
          hasMore: page.hasMore && page.messages.isNotEmpty,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      if (_isUnauthorized(e)) {
        await ref.read(authProvider.notifier).logout();
        return;
      }
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(isLoadingMore: false, loadMoreFailed: true),
      );
    }
  }

  /// Envia pelo SignalR. A mensagem aparece quando o servidor a devolver.
  Future<void> send(String content) async {
    final text = content.trim();
    if (text.isEmpty) return;

    final hub = ref.read(chatHubProvider);
    final current = state.value;
    if (hub == null || current == null) {
      throw StateError('Sem ligação ao chat.');
    }

    final senderName = await ref.read(mySenderNameProvider.future);

    await hub.sendMessage(
      conversationId: conversationId,
      receiverId: current.chatWith.userId,
      receiverName: current.chatWith.name,
      senderName: senderName,
      content: text,
    );
  }

  void _onNewMessage(ChatMessage message) {
    final current = state.value;
    if (current == null) return;
    if (current.messages.any((m) => m.id == message.id)) return;

    state = AsyncData(
      current.copyWith(messages: [...current.messages, message]),
    );

    // Recebi uma mensagem com a conversa aberta: marca-a como lida.
    if (message.senderId != ref.read(myUserIdProvider)) {
      unawaited(_markMessageAsRead(message.id));
    }
  }

  /// Igual à web: só avisa o servidor se a última mensagem é para mim
  /// e ainda não foi lida.
  Future<void> _markConversationAsRead(List<ChatMessage> messages) async {
    // Espera o build terminar antes de mexer noutro provider.
    await Future<void>.delayed(Duration.zero);
    if (!ref.mounted) return;

    ref.read(paginatedChatsProvider.notifier).markAsRead(conversationId);

    final last = messages.isEmpty ? null : messages.last;
    if (last == null ||
        last.isRead ||
        last.receiverId != ref.read(myUserIdProvider)) {
      return;
    }

    try {
      final dio = ref.read(authenticatedDioProvider);
      await dio.patch(
        '${ApiConstants.baseUrl}${ApiConstants.chatRead(conversationId)}',
        data: {'isRead': true},
      );
    } catch (e) {
      if (_isUnauthorized(e) && ref.mounted) {
        await ref.read(authProvider.notifier).logout();
      }
    }
  }

  Future<void> _markMessageAsRead(String messageId) async {
    try {
      final dio = ref.read(authenticatedDioProvider);
      await dio.get(
        '${ApiConstants.baseUrl}'
        '${ApiConstants.chatMessageRead(messageId, conversationId)}',
      );
    } catch (e) {
      if (_isUnauthorized(e) && ref.mounted) {
        await ref.read(authProvider.notifier).logout();
      }
    }
  }

  bool _isUnauthorized(Object e) =>
      e is DioException && e.response?.statusCode == 401;
}

final chatDetailProvider = AsyncNotifierProvider.autoDispose
    .family<ChatDetailNotifier, ChatDetailState, String>(
      ChatDetailNotifier.new,
    );
