import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/api_service.dart';
import 'data/repository.dart';
import 'domain/repositories/nexus_repository_contract.dart';
import 'features/auth/presentation/session_view_model.dart';
import 'features/auth/presentation/sign_in_screen.dart';
import 'features/catalog/presentation/catalog_view_model.dart';
import 'features/catalog/presentation/home_screen.dart';
import 'features/lists/presentation/list_detail_screen.dart';
import 'features/lists/presentation/list_detail_view_model.dart';
import 'features/lists/presentation/create_list/create_list_screen.dart';
import 'features/lists/presentation/create_list/create_list_view_model.dart';
import 'features/products/presentation/add_product_screen.dart';
import 'features/products/presentation/add_product_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ApiService(
    url: ApiService.urlFromBuild,
    anonKey: ApiService.keyFromBuild,
  );

  final repository = NexusRepository(api);
  final session = SessionViewModel(repository);

  await session.restore();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: api),
        Provider<NexusRepositoryContract>.value(value: repository),
        ChangeNotifierProvider.value(value: session),
        ChangeNotifierProvider(create: (_) => CatalogViewModel(repository)),
      ],
      child: NexusNoteApp(session: session, configured: api.configured),
    ),
  );
}

class NexusNoteApp extends StatefulWidget {
  const NexusNoteApp({
    super.key,
    required this.session,
    required this.configured,
  });

  final SessionViewModel session;
  final bool configured;

  @override
  State<NexusNoteApp> createState() => _NexusNoteAppState();
}

class _NexusNoteAppState extends State<NexusNoteApp> {
  late final GoRouter router = GoRouter(
    initialLocation: widget.session.authenticated ? '/' : '/login',
    refreshListenable: widget.session,

    redirect: (context, state) {
      final signedIn = widget.session.authenticated;

      final authPage =
          state.matchedLocation == '/login' ||
          state.matchedLocation == '/signup';

      if (!signedIn && !authPage) return '/login';
      if (signedIn && authPage) return '/';

      return null;
    },

    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const SignInScreen(createAccount: false),
      ),

      GoRoute(
        path: '/signup',
        builder: (context, state) => const SignInScreen(createAccount: true),
      ),

      GoRoute(path: '/', builder: (context, state) => const HomeScreen()),

      GoRoute(
        path: '/lists/new',
        builder: (context, state) {
          final repository = context.read<NexusRepositoryContract>();

          return ChangeNotifierProvider(
            create: (_) => CreateListViewModel(repository),
            child: const CreateListScreen(),
          );
        },
      ),

      GoRoute(
        path: '/lists/:id',
        builder: (context, state) {
          final listId = state.pathParameters['id']!;
          final listName = state.extra as String? ?? 'Lista';

          final repository = context.read<NexusRepositoryContract>();

          return ChangeNotifierProvider(
            create: (_) => ListDetailViewModel(repository)..load(listId),
            child: ListDetailScreen(listId: listId, listName: listName),
          );
        },
      ),

      GoRoute(
        path: '/add-product',
        builder: (context, state) {
          final listId = state.extra as String;
          final repository = context.read<NexusRepositoryContract>();

          return ChangeNotifierProvider(
            create: (_) => AddProductViewModel(repository),
            child: AddProductScreen(listId: listId),
          );
        },
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'NexusNote',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Color(0xFF2E7D32),
          onPrimary: Colors.white,
          primaryContainer: Color(0xFFE8F5E9),
          onPrimaryContainer: Color(0xFF212121),
          secondary: Color(0xFF2E7D32),
          onSecondary: Colors.white,
          secondaryContainer: Color(0xFFE8F5E9),
          onSecondaryContainer: Color(0xFF212121),
          surface: Colors.white,
          onSurface: Color(0xFF212121),
          surfaceContainerLow: Color(0xFFF5F5F5),
          outline: Color(0xFFE0E0E0),
          outlineVariant: Color(0xFFE0E0E0),
          error: Color(0xFFB3261E),
          onError: Colors.white,
        ),
        scaffoldBackgroundColor: const Color(0xFFFAFAFA),
        useMaterial3: true,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.white,
          foregroundColor: Color(0xFF212121),
          surfaceTintColor: Colors.transparent,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide(color: Color(0xFFE0E0E0)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide(color: Color(0xFFE0E0E0)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.all(Radius.circular(14)),
            borderSide: BorderSide(color: Color(0xFF2E7D32), width: 1.5),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(14)),
            ),
          ),
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(18)),
          ),
        ),
      ),
      builder: (context, child) => widget.configured
          ? child!
          : Banner(
              message: 'Configura Supabase',
              location: BannerLocation.topEnd,
              child: child!,
            ),
    );
  }
}
