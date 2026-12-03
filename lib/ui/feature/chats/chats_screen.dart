import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/routing/router.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/chats/providers/chats_provider.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_filter_bar.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_search_field.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chat_tile.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chats_empty_view.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chats_error_view.dart';
import 'package:yecontinuity/ui/feature/chats/widgets/chats_list_skeleton.dart';
import 'package:yecontinuity/ui/feature/products/widgets/pagination_footer.dart';

class ChatsScreen extends ConsumerStatefulWidget {
  const ChatsScreen({super.key});

  @override
  ConsumerState<ChatsScreen> createState() => _ChatsScreenState();
}

class _ChatsScreenState extends ConsumerState<ChatsScreen> {
  final _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;

    if (position.pixels >= position.maxScrollExtent - 300) {
      ref.read(paginatedChatsProvider.notifier).loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(paginatedChatsProvider, (_, next) {
      final error = next.error;
      if (error is DioException && error.response?.statusCode == 401) {
        ref.read(authProvider.notifier).logout();
      }
    });

    final chatsAsync = ref.watch(paginatedChatsProvider);
    final myUserId = ref.watch(myUserIdProvider);
    final unreadCount = countUnreadChats(
      chatsAsync.value?.items ?? const [],
      myUserId,
    );
    final background = Theme.of(context).scaffoldBackgroundColor;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator.adaptive(
          onRefresh: () => ref.read(paginatedChatsProvider.notifier).refresh(),
          child: CustomScrollView(
            controller: _scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Título grande que encolhe ao fazer scroll (como no iOS).
              SliverAppBar.medium(
                pinned: true,
                automaticallyImplyLeading: false,
                elevation: 0,
                scrolledUnderElevation: 0,
                surfaceTintColor: Colors.transparent,
                backgroundColor: background,
                title: const Text(
                  'Conversas',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              const SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: ChatSearchField(),
                ),
              ),
              SliverToBoxAdapter(
                child: ChatFilterBar(unreadCount: unreadCount),
              ),
              const SliverToBoxAdapter(child: SizedBox(height: 8)),
              ..._buildChatsSlivers(chatsAsync, myUserId),
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 24 + MediaQuery.paddingOf(context).bottom,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildChatsSlivers(
    AsyncValue<PaginatedChats> async,
    String? myUserId,
  ) {
    return async.when(
      // Ao pesquisar, mantém a lista visível em vez de voltar ao esqueleto.
      skipLoadingOnReload: true,
      loading: () => [const ChatsListSkeleton()],
      error: (error, _) => [
        SliverToBoxAdapter(
          child: ChatsErrorView(
            error: error,
            onRetry: () => ref.invalidate(paginatedChatsProvider),
          ),
        ),
      ],
      data: (data) {
        final query = ref.watch(chatsSearchQueryProvider);
        final filter = ref.watch(chatsFilterProvider);

        final chats = applyChatFilters(
          data.items,
          query: query,
          filter: filter,
          myUserId: myUserId,
        );

        if (chats.isEmpty) {
          return [
            SliverToBoxAdapter(
              child: ChatsEmptyView(
                isFiltering: query.isNotEmpty || filter != ChatFilter.all,
              ),
            ),
          ];
        }

        final dividerColor = Theme.of(
          context,
        ).colorScheme.outlineVariant.withValues(alpha: 0.4);

        return [
          SliverList.separated(
            itemCount: chats.length,
            itemBuilder: (context, index) => ChatTile(
              chat: chats[index],
              myUserId: myUserId,
              onTap: () => ChatDetailRoute(
                id: chats[index].id,
                name: chats[index].chatWith,
              ).go(context),
            ),
            separatorBuilder: (_, __) => Divider(
              height: 1,
              thickness: 0.5,
              indent: 80,
              color: dividerColor,
            ),
          ),
          if (data.isLoadingMore || data.loadMoreFailed)
            SliverToBoxAdapter(
              child: PaginationFooter(
                isLoading: data.isLoadingMore,
                failed: data.loadMoreFailed,
                hasMore: data.hasMore,
                onRetry: () =>
                    ref.read(paginatedChatsProvider.notifier).loadMore(),
              ),
            ),
        ];
      },
    );
  }
}
