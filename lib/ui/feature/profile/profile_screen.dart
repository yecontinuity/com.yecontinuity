// lib/ui/feature/profile/profile_screen.dart
import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/domain/produts/product.dart';
import 'package:yecontinuity/routing/router.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/profile/models/profile_models.dart';
import 'package:yecontinuity/ui/feature/profile/providers/profile_provider.dart';

void _comingSoon(BuildContext context) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(const SnackBar(content: Text('Brevemente disponível.')));
}

// ===========================================================================
// ECRÃ
// ===========================================================================

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(profileProvider);
    ref.invalidate(donatedProductsProvider);
    await Future.wait([
      ref.read(profileProvider.future).then<void>((_) {}, onError: (_) {}),
      ref
          .read(donatedProductsProvider.future)
          .then<void>((_) {}, onError: (_) {}),
    ]);
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final colors = Theme.of(context).colorScheme;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Terminar sessão?'),
        content: const Text('Vais precisar de iniciar sessão novamente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: colors.error,
              foregroundColor: colors.onError,
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Terminar sessão'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      ref.read(authProvider.notifier).logout();
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Session expired -> logout.
    ref.listen(profileProvider, (_, next) {
      final error = next.error;
      if (error is DioException && error.response?.statusCode == 401) {
        ref.read(authProvider.notifier).logout();
      }
    });

    final profileAsync = ref.watch(profileProvider);

    // On iOS the glass tab bar floats over the content (extendBody), so its
    // height comes through here; on Android this is 0.
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: () => _refresh(ref),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.fromLTRB(16, 24, 16, bottomInset + 24),
            children: [
              profileAsync.when(
                data: (profile) => _ProfileHeader(profile: profile),
                loading: () => const _HeaderSkeleton(),
                error: (_, _) => _ErrorCard(
                  message: 'Não foi possível carregar o teu perfil.',
                  onRetry: () => ref.invalidate(profileProvider),
                ),
              ),
              const SizedBox(height: 24),

              // ---- Card 1: quality ----
              if (profileAsync.hasValue)
                _QualityCard(points: profileAsync.value!.points)
              else if (profileAsync.isLoading)
                const _CardSkeleton(height: 150),

              const SizedBox(height: 16),

              // ---- Card 2: donated items ----
              const _DonationsCard(),

              const SizedBox(height: 24),

              // ---- Settings & help ----
              _MenuGroup(
                items: [
                  _MenuItem(
                    icon: Icons.person_outline_rounded,
                    title: 'A minha conta',
                    subtitle: 'Dados pessoais e palavra-passe',
                    onTap: () => _comingSoon(context),
                  ),
                  _MenuItem(
                    icon: Icons.notifications_none_rounded,
                    title: 'Notificações',
                    subtitle: 'Escolhe o que queres receber',
                    onTap: () => _comingSoon(context),
                  ),
                  _MenuItem(
                    icon: Icons.settings_outlined,
                    title: 'Definições',
                    subtitle: 'Idioma e aparência',
                    onTap: () => const SettingsRoute().push(context),
                  ),
                  _MenuItem(
                    icon: Icons.help_outline_rounded,
                    title: 'Centro de ajuda',
                    subtitle: 'Perguntas frequentes e contacto',
                    onTap: () => _comingSoon(context),
                  ),
                  _MenuItem(
                    icon: Icons.info_outline_rounded,
                    title: 'Sobre',
                    subtitle: 'Termos, privacidade e versão',
                    onTap: () => _comingSoon(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _MenuGroup(
                items: [
                  _MenuItem(
                    icon: Icons.logout_rounded,
                    title: 'Terminar sessão',
                    destructive: true,
                    showChevron: false,
                    onTap: () => _confirmLogout(context, ref),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ===========================================================================
// HEADER: avatar (photo or initials), name, level
// ===========================================================================

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final level = profile.level;

    return Column(
      children: [
        _Avatar(profile: profile),
        const SizedBox(height: 16),
        Text(
          profile.displayName,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        if (profile.email.isNotEmpty) ...[
          const SizedBox(height: 4),
          Text(
            profile.email,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: level.color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(level.icon, size: 16, color: level.color),
              const SizedBox(width: 6),
              Text(
                'Nível ${level.label}',
                style: theme.textTheme.labelLarge?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.profile});

  final UserProfile profile;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final photo = profile.photoUrl;
    final hasPhoto = photo != null && photo.isNotEmpty;

    return SizedBox(
      width: 108,
      height: 108,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          CircleAvatar(
            radius: 54,
            backgroundColor: colors.primaryContainer,
            // Photo is optional. If it is missing or fails to load,
            // the initials below stay visible.
            foregroundImage: hasPhoto ? NetworkImage(photo) : null,
            onForegroundImageError: hasPhoto ? (_, _) {} : null,
            child: Text(
              profile.initials,
              style: TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.w700,
                color: colors.onPrimaryContainer,
              ),
            ),
          ),
          Positioned(
            right: -2,
            bottom: -2,
            child: Material(
              color: colors.primary,
              shape: CircleBorder(
                side: BorderSide(color: colors.surface, width: 3),
              ),
              child: InkWell(
                customBorder: const CircleBorder(),
                // TODO: pick/upload a photo (e.g. with image_picker).
                onTap: () => _comingSoon(context),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Icon(
                    Icons.camera_alt_outlined,
                    size: 18,
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// CARD 1: quality badge + progress
// ===========================================================================

class _QualityCard extends StatelessWidget {
  const _QualityCard({required this.points});

  final int points;

  void _showLevels(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _LevelsSheet(points: points),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final level = TrustLevel.fromPoints(points);
    final next = level.next;

    return _AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: level.color.withValues(alpha: 0.15),
                  border: Border.all(color: level.color, width: 2),
                ),
                child: Icon(level.icon, color: level.color, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Qualidade',
                      style: theme.textTheme.labelLarge?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(
                      'Nível ${level.label}',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Text(
                      '$points pontos',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Como funciona',
                icon: const Icon(Icons.info_outline_rounded),
                onPressed: () => _showLevels(context),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: TweenAnimationBuilder<double>(
              tween: Tween(end: level.progress(points)),
              duration: const Duration(milliseconds: 600),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => LinearProgressIndicator(
                value: value,
                minHeight: 8,
                color: next?.color ?? level.color,
                backgroundColor: colors.outlineVariant.withValues(alpha: 0.5),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            next == null
                ? 'Nível máximo alcançado. Obrigado por ajudares a comunidade!'
                : 'Faltam ${next.minPoints - points} pontos para o nível ${next.label}.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _LevelsSheet extends StatelessWidget {
  const _LevelsSheet({required this.points});

  final int points;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final current = TrustLevel.fromPoints(points);

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'A tua qualidade cresce',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Quanto mais ajudas a comunidade, mais pontos ganhas e mais '
              'confiança inspiras.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 20),
            for (final level in TrustLevel.values)
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(level.icon, color: level.color),
                title: Text(
                  level.label,
                  style: TextStyle(
                    fontWeight: level == current
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
                subtitle: Text('A partir de ${level.minPoints} pontos'),
                trailing: points >= level.minPoints
                    ? Icon(Icons.check_circle_rounded, color: colors.primary)
                    : null,
              ),
            const SizedBox(height: 12),
            // Example copy: adjust to your real scoring rules.
            Text(
              'Como ganhar pontos',
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            const _Tip(text: 'Doa artigos em bom estado.'),
            const _Tip(text: 'Conclui as entregas combinadas.'),
            const _Tip(text: 'Responde depressa às mensagens.'),
            const _Tip(text: 'Recebe boas avaliações de quem recebe.'),
          ],
        ),
      ),
    );
  }
}

class _Tip extends StatelessWidget {
  const _Tip({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(Icons.trending_up_rounded, size: 18, color: colors.primary),
          const SizedBox(width: 10),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

// ===========================================================================
// CARD 2: donated items
// ===========================================================================

class _DonationsCard extends ConsumerWidget {
  const _DonationsCard();

  static const _previewCount = 3;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final donationsAsync = ref.watch(donatedProductsProvider);

    return _AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.volunteer_activism_outlined, color: colors.primary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Artigos doados',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (donationsAsync.hasValue)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.primary.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    '${donationsAsync.value!.length}',
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          donationsAsync.when(
            loading: () => const Column(
              children: [
                _DonationSkeleton(),
                _DonationSkeleton(),
              ],
            ),
            error: (_, _) => _InlineError(
              message: 'Não foi possível carregar os artigos.',
              onRetry: () => ref.invalidate(donatedProductsProvider),
            ),
            data: (products) {
              if (products.isEmpty) return const _EmptyDonations();

              final preview = products.take(_previewCount).toList();

              return Column(
                children: [
                  for (final p in preview) _DonationTile(product: p),
                  if (products.length > _previewCount)
                    Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                        // TODO: navigate to a full "my donations" page.
                        onPressed: () => _comingSoon(context),
                        child: Text('Ver todos (${products.length})'),
                      ),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _DonationTile extends StatelessWidget {
  const _DonationTile({required this.product});

  final Product product;

  /// Turns an ISO date into dd/MM/yyyy; falls back to the raw text.
  static String _formatDate(String raw) {
    final d = DateTime.tryParse(raw)?.toLocal();
    if (d == null) return raw;
    String two(int n) => n.toString().padLeft(2, '0');
    return '${two(d.day)}/${two(d.month)}/${d.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              product.thumbnail,
              width: 56,
              height: 56,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => Container(
                width: 56,
                height: 56,
                color: colors.surfaceContainerHighest,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  product.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${product.location.city} · ${_formatDate(product.createdAt)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyDonations extends StatelessWidget {
  const _EmptyDonations();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Icon(Icons.inventory_2_outlined, size: 40, color: colors.outline),
          const SizedBox(height: 10),
          Text(
            'Ainda não doaste nenhum artigo.',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.tonalIcon(
            onPressed: () => const AddRoute().go(context),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Doar um artigo'),
          ),
        ],
      ),
    );
  }
}

// ===========================================================================
// MENU
// ===========================================================================

class _MenuItem {
  const _MenuItem({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.destructive = false,
    this.showChevron = true,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;
  final bool showChevron;
}

class _MenuGroup extends StatelessWidget {
  const _MenuGroup({required this.items});

  final List<_MenuItem> items;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return _AppCard(
      padding: EdgeInsets.zero,
      child: Column(
        children: [
          for (var i = 0; i < items.length; i++) ...[
            if (i > 0)
              Divider(
                height: 1,
                indent: 68,
                color: colors.outlineVariant.withValues(alpha: 0.5),
              ),
            _MenuTile(item: items[i]),
          ],
        ],
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});

  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final color = item.destructive ? colors.error : colors.primary;

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(item.icon, color: color, size: 22),
      ),
      title: Text(
        item.title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w600,
          color: item.destructive ? colors.error : null,
        ),
      ),
      subtitle: item.subtitle == null
          ? null
          : Text(
              item.subtitle!,
              style: TextStyle(fontSize: 12),
            ),
      trailing: item.showChevron
          ? Icon(Icons.chevron_right_rounded, color: colors.onSurfaceVariant)
          : null,
      onTap: () {
        HapticFeedback.selectionClick();
        item.onTap();
      },
    );
  }
}

// ===========================================================================
// Shared building blocks
// ===========================================================================

class _AppCard extends StatelessWidget {
  const _AppCard({
    required this.child,
    this.padding = const EdgeInsets.all(16),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Card(
      margin: EdgeInsets.zero,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      color: colors.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: colors.outlineVariant.withValues(alpha: 0.6)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class _ErrorCard extends StatelessWidget {
  const _ErrorCard({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return _AppCard(
      child: _InlineError(message: message, onRetry: onRetry),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Column(
      children: [
        Icon(Icons.error_outline_rounded, color: colors.error),
        const SizedBox(height: 8),
        Text(message, textAlign: TextAlign.center),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Tentar novamente'),
        ),
      ],
    );
  }
}

class _Skeleton extends StatelessWidget {
  const _Skeleton({this.width, required this.height, this.radius = 12});

  final double? width;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}

class _HeaderSkeleton extends StatelessWidget {
  const _HeaderSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        _Skeleton(width: 108, height: 108, radius: 54),
        SizedBox(height: 16),
        _Skeleton(width: 160, height: 24),
        SizedBox(height: 8),
        _Skeleton(width: 120, height: 16),
      ],
    );
  }
}

class _CardSkeleton extends StatelessWidget {
  const _CardSkeleton({required this.height});

  final double height;

  @override
  Widget build(BuildContext context) => _Skeleton(height: height, radius: 20);
}

class _DonationSkeleton extends StatelessWidget {
  const _DonationSkeleton();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          _Skeleton(width: 56, height: 56),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _Skeleton(height: 16),
                SizedBox(height: 8),
                _Skeleton(width: 100, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
