import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:yecontinuity/core/constants.dart';
import 'package:yecontinuity/core/dio_client.dart';
import 'package:yecontinuity/domain/chats/chat.dart';
import 'package:yecontinuity/domain/chats/chat_message.dart';
import 'package:yecontinuity/ui/feature/auth/models/auth_state.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chat_hub_provider.dart';

class PaginatedChats {
  final List<Chat> items;
  final int page;
  final bool hasMore;
  final bool isLoadingMore;
  final bool loadMoreFailed;

  const PaginatedChats({
    required this.items,
    required this.page,
    required this.hasMore,
    this.isLoadingMore = false,
    this.loadMoreFailed = false,
  });

  PaginatedChats copyWith({
    List<Chat>? items,
    int? page,
    bool? hasMore,
    bool? isLoadingMore,
    bool? loadMoreFailed,
  }) {
    return PaginatedChats(
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      loadMoreFailed: loadMoreFailed ?? this.loadMoreFailed,
    );
  }
}

// ---------------------------------------------------------------------------
// Utilizador autenticado
// ---------------------------------------------------------------------------

/// Id do utilizador com sessão iniciada (para saber quem enviou a última
/// mensagem).
final myUserIdProvider = Provider<String?>((ref) {
  final auth = ref.watch(authProvider);
  return auth is AuthStateAuthenticated ? auth.user.id : null;
});

// ---------------------------------------------------------------------------
// Pesquisa
// ---------------------------------------------------------------------------

class ChatsSearchQueryNotifier extends Notifier<String> {
  @override
  String build() => '';

  void set(String value) => state = value.trim();
}

final chatsSearchQueryProvider =
    NotifierProvider<ChatsSearchQueryNotifier, String>(
      ChatsSearchQueryNotifier.new,
    );

// ---------------------------------------------------------------------------
// Filtro (Todas / Não lidas / Lidas)
// ---------------------------------------------------------------------------

enum ChatFilter { all, unread, read }

class ChatFilterNotifier extends Notifier<ChatFilter> {
  @override
  ChatFilter build() => ChatFilter.all;

  void set(ChatFilter value) => state = value;
}

final chatsFilterProvider = NotifierProvider<ChatFilterNotifier, ChatFilter>(
  ChatFilterNotifier.new,
);

/// Aplica a pesquisa e o filtro à lista já carregada.
///
/// A pesquisa também é feita aqui porque a API ainda não aceita `searchTerm`.
/// Quando passar a aceitar, este filtro continua a funcionar sem mudanças.
List<Chat> applyChatFilters(
  List<Chat> chats, {
  required String query,
  required ChatFilter filter,
  required String? myUserId,
}) {
  final q = query.toLowerCase();

  return chats.where((chat) {
    final matchesQuery =
        q.isEmpty ||
        chat.chatWith.toLowerCase().contains(q) ||
        chat.lastContent.toLowerCase().contains(q);

    final unread = chat.isUnreadFor(myUserId);
    final matchesFilter = switch (filter) {
      ChatFilter.all => true,
      ChatFilter.unread => unread,
      ChatFilter.read => !unread,
    };

    return matchesQuery && matchesFilter;
  }).toList();
}

int countUnreadChats(List<Chat> chats, String? myUserId) =>
    chats.where((c) => c.isUnreadFor(myUserId)).length;

// ---------------------------------------------------------------------------
// Lista paginada (infinite scroll)
// ---------------------------------------------------------------------------

class PaginatedChatsNotifier extends AsyncNotifier<PaginatedChats> {
  /// Ao mudar a pesquisa, o build() corre outra vez e a lista reinicia na página 1.
  @override
  Future<PaginatedChats> build() async {
    final query = ref.watch(chatsSearchQueryProvider);

    // Tempo real: cada mensagem nova atualiza a conversa e sobe-a para o topo.
    final hub = ref.watch(chatHubProvider);
    if (hub != null) {
      final subscription = hub.messages.listen(_onNewMessage);
      ref.onDispose(subscription.cancel);
    }

    final result = await _fetchPage(page: 1, query: query);

    return PaginatedChats(items: result.items, page: 1, hasMore: result.hasMore);
  }

  /// Já envia `page` e `searchTerm`, embora a API ainda os ignore.
  ///
  /// Aceita os dois formatos de resposta:
  ///  • hoje: uma lista simples `[ {...}, {...} ]` (sem paginação);
  ///  • futuro: `{ "items": [ ... ] }`, como nos produtos.
  Future<({List<Chat> items, bool hasMore})> _fetchPage({
    required int page,
    required String query,
  }) async {
    final dio = ref.read(authenticatedDioProvider);

    final response = await dio.get(
      '${ApiConstants.baseUrl}${ApiConstants.chats}',
      queryParameters: {'page': page, 'searchTerm': query},
    );

    final data = response.data;
    final isPaginated = data is Map<String, dynamic>;
    final raw = isPaginated
        ? (data['items'] as List<dynamic>? ?? const [])
        : (data as List<dynamic>? ?? const []);

    final items = raw
        .map((json) => Chat.fromJson(json as Map<String, dynamic>))
        // Tal como na web: conversas sem mensagens não aparecem.
        .where((chat) => chat.lastSenderId.isNotEmpty)
        .toList();

    return (
      items: items,
      // Lista simples = sem paginação, já veio tudo.
      hasMore: isPaginated && raw.isNotEmpty,
    );
  }

  Future<void> loadMore() async {
    final current = state.value;
    if (current == null || !current.hasMore || current.isLoadingMore) return;

    state = AsyncData(
      current.copyWith(isLoadingMore: true, loadMoreFailed: false),
    );

    try {
      final nextPage = current.page + 1;
      final result = await _fetchPage(
        page: nextPage,
        query: ref.read(chatsSearchQueryProvider),
      );

      state = AsyncData(
        current.copyWith(
          items: [...current.items, ...result.items],
          page: nextPage,
          hasMore: result.hasMore,
          isLoadingMore: false,
        ),
      );
    } catch (e) {
      // 401: a sessão expirou, faz logout (o router leva para o login).
      if (e is DioException && e.response?.statusCode == 401) {
        await ref.read(authProvider.notifier).logout();
        return;
      }
      // Mantém as conversas já carregadas e mostra "tentar novamente" no fim.
      state = AsyncData(
        current.copyWith(isLoadingMore: false, loadMoreFailed: true),
      );
    }
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    await future;
  }

  /// Marca a conversa como lida na lista (ao abrir o detalhe).
  void markAsRead(String conversationId) {
    final current = state.value;
    if (current == null) return;

    state = AsyncData(
      current.copyWith(
        items: [
          for (final chat in current.items)
            chat.id == conversationId ? chat.copyWith(isRead: true) : chat,
        ],
      ),
    );
  }

  void _onNewMessage(ChatMessage message) {
    final current = state.value;
    if (current == null) return;

    final index = current.items.indexWhere(
      (c) => c.id == message.conversationId,
    );

    // Conversa que ainda não está na lista (ex.: alguém escreveu pela 1.ª vez).
    if (index == -1) {
      ref.invalidateSelf();
      return;
    }

    final myUserId = ref.read(myUserIdProvider);
    final isOpen = ref.read(openChatIdProvider) == message.conversationId;

    final updated = current.items[index].copyWith(
      lastContent: message.content,
      lastSender: message.senderName,
      lastSenderId: message.senderId,
      updatedAt: 'agora',
      // Lida se fui eu que enviei ou se a conversa está aberta.
      isRead: message.senderId == myUserId || isOpen,
    );

    state = AsyncData(
      current.copyWith(
        items: [
          updated,
          for (var i = 0; i < current.items.length; i++)
            if (i != index) current.items[i],
        ],
      ),
    );
  }
}

final paginatedChatsProvider =
    AsyncNotifierProvider<PaginatedChatsNotifier, PaginatedChats>(
      PaginatedChatsNotifier.new,
    );
