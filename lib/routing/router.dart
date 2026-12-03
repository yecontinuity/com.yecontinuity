import 'package:cupertino_native_better/cupertino_native_better.dart'
    show CNTabBarRouteObserver;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:yecontinuity/config/providers/onboarding_provider.dart';
import 'package:yecontinuity/ui/core/ui/shell/app_shell.dart';
import 'package:yecontinuity/ui/feature/auth/login_screen.dart';
import 'package:yecontinuity/ui/feature/auth/models/auth_state.dart';
import 'package:yecontinuity/ui/feature/auth/providers/auth_provider.dart';
import 'package:yecontinuity/ui/feature/auth/register_screen.dart';
import 'package:yecontinuity/ui/feature/chats/chat_detail_screen.dart';
import 'package:yecontinuity/ui/feature/chats/chats_screen.dart';
import 'package:yecontinuity/ui/feature/explorer/explorer_screen.dart';
import 'package:yecontinuity/ui/feature/notifications/notification_screen.dart';
import 'package:yecontinuity/ui/feature/onboardings/onboarding_screen.dart';
import 'package:yecontinuity/ui/feature/onboardings/splash_screen.dart';
import 'package:yecontinuity/ui/feature/onboardings/welcome_screen.dart';
import 'package:yecontinuity/ui/feature/products/product_details_screen.dart';
import 'package:yecontinuity/ui/feature/products/products_screen.dart';
import 'package:yecontinuity/ui/feature/products/publish_screen.dart';
import 'package:yecontinuity/ui/feature/profile/profile_screen.dart';
import 'package:yecontinuity/ui/feature/settings/settings_screen.dart';

part 'router.g.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');

final _publicRoutes = ['/', '/explorer'];

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefresh(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    debugLogDiagnostics: true,
    navigatorKey: rootNavigatorKey,
    initialLocation: const SplashRoute().location,
    refreshListenable: refresh,
    // Keeps the native iOS glass tab bar below sheets and dialogs.
    observers: [CNTabBarRouteObserver()],
    redirect: (context, state) => _redirect(ref, state),
    routes: $appRoutes,
  );
});

class _RouterRefresh extends ChangeNotifier {
  _RouterRefresh(Ref ref) {
    ref.listen(authProvider, (_, _) => notifyListeners());
    ref.listen(onboardingCompleteProvider, (_, _) => notifyListeners());
    ref.listen(splashDoneProvider, (_, _) => notifyListeners());
  }
}

String? _redirect(Ref ref, GoRouterState state) {
  final auth = ref.read(authProvider);
  final onboardingDone = ref.read(onboardingCompleteProvider);
  final location = state.matchedLocation;

  final splash = const SplashRoute().location;
  final onboarding = const OnboardingRoute().location;
  final welcome = const WelcomeRoute().location;

  final isPublicRoute = _publicRoutes.contains(location);

  // sem sessão.
  final entryLocations = {
    splash,
    onboarding,
    welcome,
    const LoginRoute().location,
    const RegisterRoute().location,
  };

  final splashDone = ref.read(splashDoneProvider).hasValue;
  if (!splashDone) {
    return location == splash ? null : splash;
  }

  if (auth is AuthStateAuthenticated) {
    return entryLocations.contains(location)
        ? const ProductRoute().location
        : null;
  }

  if (!onboardingDone) {
    return location == onboarding ? null : onboarding;
  }

  if (isPublicRoute) {
    return switch (location) {
      "/" => const ProductRoute().location,
      "/explorer" => const ExplorerRoute().location,
      _ => const ProductRoute().location,
    };
  }

  if (location == splash ||
      location == onboarding ||
      !entryLocations.contains(location)) {
    return welcome;
  }

  return null;
}

@TypedGoRoute<SplashRoute>(path: '/splash')
class SplashRoute extends GoRouteData with $SplashRoute {
  const SplashRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      _fade(state, const SplashScreen());
}

@TypedGoRoute<OnboardingRoute>(path: '/onboarding')
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      _fade(state, const _OnboardingPage());
}

class _OnboardingPage extends ConsumerWidget {
  const _OnboardingPage();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return OnboardingScreen(
      onFinished: () =>
          ref.read(onboardingCompleteProvider.notifier).complete(),
    );
  }
}

@TypedGoRoute<WelcomeRoute>(path: '/welcome')
class WelcomeRoute extends GoRouteData with $WelcomeRoute {
  const WelcomeRoute();

  @override
  Page<void> buildPage(BuildContext context, GoRouterState state) =>
      _fade(state, const WelcomeScreen());
}

@TypedGoRoute<LoginRoute>(path: '/login')
class LoginRoute extends GoRouteData with $LoginRoute {
  const LoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const LoginScreen();
}

@TypedGoRoute<RegisterRoute>(path: '/register')
class RegisterRoute extends GoRouteData with $RegisterRoute {
  const RegisterRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const RegisterScreen();
}

class SettingsRoute extends GoRouteData with $SettingsRoute {
  const SettingsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const SettingsScreen();
}

@TypedGoRoute<NotificationsRoute>(path: '/notifications')
class NotificationsRoute extends GoRouteData with $NotificationsRoute {
  const NotificationsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const NotificationScreen();
}

// @TypedGoRoute<ProductDetailsRoute>(path: '/products/:productId')
// class ProductDetailsRoute extends GoRouteData with $ProductDetailsRoute {
//   final String productId;
//   const ProductDetailsRoute(this.productId);

//   @override
//   Widget build(BuildContext context, GoRouterState state) =>
//       const ProductDetailsScreen(product: id);
// }

// Branch order MUST match `appDestinations` in app_shell.dart:
// Products, Explorer, Add, Chats, Profile.
@TypedStatefulShellRoute<AppShellRoute>(
  branches: <TypedStatefulShellBranch<StatefulShellBranchData>>[
    TypedStatefulShellBranch<ProductsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ProductRoute>(path: '/'),
      ],
    ),
    TypedStatefulShellBranch<ExplorerBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ExplorerRoute>(path: '/explorer'),
      ],
    ),
    TypedStatefulShellBranch<AddBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<AddRoute>(path: '/publish'),
      ],
    ),
    TypedStatefulShellBranch<ChatsBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ChatsRoute>(
          path: '/chats',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<ChatDetailRoute>(path: ':id'),
          ],
        ),
      ],
    ),
    TypedStatefulShellBranch<ProfileBranch>(
      routes: <TypedRoute<RouteData>>[
        TypedGoRoute<ProfileRoute>(
          path: '/profile',
          routes: <TypedRoute<RouteData>>[
            TypedGoRoute<SettingsRoute>(path: 'settings'),
          ],
        ),
      ],
    ),
  ],
)
class AppShellRoute extends StatefulShellRouteData {
  const AppShellRoute();

  @override
  Widget builder(
    BuildContext context,
    GoRouterState state,
    StatefulNavigationShell navigationShell,
  ) => AppShell(
    navigationShell: navigationShell,
    location: state.uri.path,
  );
}

class ProductsBranch extends StatefulShellBranchData {
  const ProductsBranch();
}

class ExplorerBranch extends StatefulShellBranchData {
  const ExplorerBranch();
}

class AddBranch extends StatefulShellBranchData {
  const AddBranch();
}

class ChatsBranch extends StatefulShellBranchData {
  const ChatsBranch();
}

class ProfileBranch extends StatefulShellBranchData {
  const ProfileBranch();
}

class ProductRoute extends GoRouteData with $ProductRoute {
  const ProductRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ProductsScreen();
}

class ExplorerRoute extends GoRouteData with $ExplorerRoute {
  const ExplorerRoute();

  // TODO: replace with the real Explorer screen.
  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const ExplorerScreen();
}

class AddRoute extends GoRouteData with $AddRoute {
  const AddRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      const PublishScreen();
}

class ChatsRoute extends GoRouteData with $ChatsRoute {
  const ChatsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => ChatsScreen();
}

/// Detalhe do chat: /chats/{id}?name=...
class ChatDetailRoute extends GoRouteData with $ChatDetailRoute {
  const ChatDetailRoute({required this.id, this.name});

  final String id;

  /// Nome da outra pessoa, para o topo não ficar vazio enquanto carrega.
  final String? name;

  @override
  Widget build(BuildContext context, GoRouterState state) =>
      ChatDetailScreen(conversationId: id, initialName: name);
}

class ProfileRoute extends GoRouteData with $ProfileRoute {
  const ProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) => ProfileScreen();
}

CustomTransitionPage<void> _fade(GoRouterState state, Widget child) {
  return CustomTransitionPage<void>(
    key: state.pageKey,
    child: child,
    transitionDuration: const Duration(milliseconds: 350),
    transitionsBuilder: (_, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
  );
}

// ATT: quando alterar, roda esse comando: dart run build_runner build --delete-conflicting-outputs
