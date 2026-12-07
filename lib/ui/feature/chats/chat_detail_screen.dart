import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/domain/chats/chat_message.dart';
import 'package:yecontinuity/ui/feature/auth/models/auth_state.dart';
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
    final auth = ref.watch(authProvider);
    final myName = auth is AuthStateAuthenticated ? auth.user.fullName : '';

    final name = detailAsync.value?.chatWith.name ?? widget.initialName ?? '';

    return Scaffold(
      appBar: _ChatAppBar(name: name, connected: connected),
      body: Column(
        children: [
          Expanded(
            child: _buildMessages(
              detailAsync,
              myUserId: myUserId,
              myName: myName,
              otherName: name,
            ),
          ),
          ChatComposer(
            enabled: connected && detailAsync.hasValue,
            onSend: (text) => ref.read(provider.notifier).send(text),
          ),
        ],
      ),
    );
  }

  Widget _buildMessages(
    AsyncValue<ChatDetailState> async, {
    required String? myUserId,
    required String myName,
    required String otherName,
  }) {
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
          return _EmptyConversation(name: otherName);
        }

        // Se as mensagens não enchem o ecrã, não há scroll para pedir
        // as anteriores: verifica depois de desenhar.
        WidgetsBinding.instance.addPostFrameCallback((_) => _maybeLoadOlder());

        final showTopIndicator = data.isLoadingMore || data.loadMoreFailed;

        return ListView.builder(
          controller: _scrollController,
          reverse: true,
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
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

            final day = dayLabelOf(message.sentAt);
            final newDay =
                previous == null || dayLabelOf(previous.sentAt) != day;
            final isOwn = message.senderId == myUserId;

            final bubble = MessageBubble(
              message: message,
              isOwn: isOwn,
              senderName: isOwn ? myName : otherName,
              isFirstInGroup: newDay || !_sameGroup(previous, message),
              isLastInGroup: !_sameGroup(message, next),
            );

            return Column(
              key: ValueKey(message.id),
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (newDay && day.isNotEmpty) DaySeparator(label: day),
                bubble,
              ],
            );
          },
        );
      },
    );
  }

  /// Mesmo remetente e mesmo dia = mesmo grupo.
  bool _sameGroup(ChatMessage? a, ChatMessage? b) =>
      a != null &&
      b != null &&
      a.senderId == b.senderId &&
      dayLabelOf(a.sentAt) == dayLabelOf(b.sentAt);
}

// ===========================================================================
// Topo: voltar · nome + estado · iniciais
// ===========================================================================

class _ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const _ChatAppBar({required this.name, required this.connected});

  final String name;
  final bool connected;

  @override
  Size get preferredSize => const Size.fromHeight(68);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return AppBar(
      toolbarHeight: 68,
      centerTitle: true,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      backgroundColor: theme.scaffoldBackgroundColor,
      leadingWidth: 64,
      leading: Center(
        child: _CircleButton(
          icon: Icons.adaptive.arrow_back,
          tooltip: 'Voltar',
          onTap: () => Navigator.of(context).maybePop(),
        ),
      ),
      title: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          if (!connected) ...[
            const SizedBox(height: 2),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: colors.outline,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  'A ligar…',
                  style: TextStyle(
                    fontSize: 12,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: ChatAvatar(name: name, size: 40),
        ),
      ],
    );
  }
}

class _CircleButton extends StatelessWidget {
  const _CircleButton({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Material(
      color: colors.surfaceContainerHigh,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Tooltip(
          message: tooltip,
          child: SizedBox.square(
            dimension: 40,
            child: Icon(icon, size: 20, color: colors.onSurface),
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// Estados auxiliares
// ===========================================================================

class _EmptyConversation extends StatelessWidget {
  const _EmptyConversation({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ChatAvatar(name: name, size: 72),
          const SizedBox(height: 16),
          Text(
            name,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            'Ainda não há mensagens. Diz olá! 👋',
            style: TextStyle(color: colors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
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
