import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/domain/chats/chat_message.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chat_detail_provider.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chat_hub_provider.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chats_provider.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_avatar.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_composer.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_messages_skeleton.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chats_error_view.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/message_bubble.dart';

/// Detalhe do chat: mensagens entre mim e outra pessoa.
class ChatDetailScreen extends ConsumerStatefulWidget {
  const ChatDetailScreen({
    super.key,
    required this.conversationId,
    this.initialName,
  });

  final String conversationId;

  /// Nome vindo da lista, para o topo não ficar vazio enquanto carrega.
  final String? initialName;

  @override
  ConsumerState<ChatDetailScreen> createState() => _ChatDetailScreenState();
}

class _ChatDetailScreenState extends ConsumerState<ChatDetailScreen> {
  final _scrollController = ScrollController();
  late final OpenChatNotifier _openChat;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_maybeLoadOlder);
    _openChat = ref.read(openChatIdProvider.notifier);
    Future.microtask(() => _openChat.open(widget.conversationId));
  }

  @override
  void dispose() {
    final openChat = _openChat;
    final id = widget.conversationId;
    Future.microtask(() => openChat.close(id));
    _scrollController
      ..removeListener(_maybeLoadOlder)
      ..dispose();
    super.dispose();
  }

  /// A lista está invertida: as mensagens antigas ficam no fim do scroll.
  void _maybeLoadOlder() {
    if (!_scrollController.hasClients) return;
    final data = ref.read(chatDetailProvider(widget.conversationId)).value;
    if (data == null || data.loadMoreFailed) return;

    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      ref.read(chatDetailProvider(widget.conversationId).notifier).loadOlder();
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = chatDetailProvider(widget.conversationId);

    ref.listen(provider, (_, next) {
      final error = next.error;
      if (error is DioException && error.response?.statusCode == 401) {
        ref.read(authProvider.notifier).logout();
      }
    });

    final detailAsync = ref.watch(provider);
    final connected = ref.watch(chatHubConnectedProvider).value ?? false;
    final myUserId = ref.watch(myUserIdProvider);

    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final name = detailAsync.value?.chatWith.name ?? widget.initialName ?? '';

    return Scaffold(
      appBar: AppBar(
        centerTitle: false,
        titleSpacing: 0,
        elevation: 0,
        scrolledUnderElevation: 0,
        surfaceTintColor: Colors.transparent,
        backgroundColor: theme.scaffoldBackgroundColor,
        shape: Border(
          bottom: BorderSide(
            color: colors.outlineVariant.withValues(alpha: 0.6),
            width: 0.5,
          ),
        ),
        title: Row(
          children: [
            ChatAvatar(name: name, size: 38),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (!connected)
                    Text(
                      'A ligar…',
                      style: TextStyle(
                        fontSize: 12,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(child: _buildMessages(detailAsync, myUserId)),
          ChatComposer(
            enabled: connected && detailAsync.hasValue,
            onSend: (text) => ref.read(provider.notifier).send(text),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages(AsyncValue<ChatDetailState> async, String? myUserId) {
    return async.when(
      skipLoadingOnReload: true,
      loading: () => const ChatMessagesSkeleton(),
      error: (error, _) => Center(
        child: SingleChildScrollView(
          child: ChatsErrorView(
            error: error,
            title: 'Não foi possível carregar as mensagens',
            onRetry: () =>
                ref.invalidate(chatDetailProvider(widget.conversationId)),
          ),
        ),
      ),
      data: (data) {
        final messages = data.messages;

        if (messages.isEmpty) {
          return Center(
            child: Text(
              'Ainda não há mensagens. Diz olá! 👋',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          );
        }

        // Se as mensagens não enchem o ecrã, não há scroll para pedir
        // as anteriores: verifica depois de desenhar.
        WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadOlder());

        final showTopIndicator = data.isLoadingMore || data.loadMoreFailed;

        return ListView.builder(
          controller: _scrollController,
          reverse: true,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          itemCount: messages.length + (showTopIndicator ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == messages.length) {
              return _TopIndicator(
                failed: data.loadMoreFailed,
                onRetry: () => ref
                    .read(chatDetailProvider(widget.conversationId).notifier)
                    .loadOlder(),
              );
            }

            // index 0 = mensagem mais recente (em baixo).
            final i = messages.length - 1 - index;
            final message = messages[i];
            final previous = i > 0 ? messages[i - 1] : null;
            final next = i < messages.length - 1 ? messages[i + 1] : null;

            return MessageBubble(
              key: ValueKey(message.id),
              message: message,
              isOwn: message.senderId == myUserId,
              isFirstInGroup: !_sameSender(previous, message),
              showTime:
                  !_sameSender(next, message) || next!.sentAt != message.sentAt,
            );
          },
        );
      },
    );
  }

  bool _sameSender(ChatMessage? a, ChatMessage b) =>
      a != null && a.senderId == b.senderId;
}

class _TopIndicator extends StatelessWidget {
  const _TopIndicator({required this.failed, required this.onRetry});

  final bool failed;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Center(
        child: failed
            ? TextButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Falhou. Tentar novamente'),
              )
            : const CircularProgressIndicator.adaptive(),
      ),
    );
  }
}
