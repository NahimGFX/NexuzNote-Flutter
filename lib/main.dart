import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'data/api_service.dart';
import 'data/repository.dart';
import 'presentation/screens.dart';
import 'presentation/add_product_screen.dart';
import 'presentation/view_models.dart';

import 'presentation/create_list/create_list_screen.dart';
import 'presentation/create_list/create_list_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final api = ApiService(
    url: ApiService.urlFromBuild,
    anonKey: ApiService.keyFromBuild,
  );

  final repository = NexusRepository(api);
  final session = SessionViewModel(repository, api);

  await session.restore();

  runApp(
    MultiProvider(
      providers: [
        Provider.value(value: api),
        Provider.value(value: repository),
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
          final repository = context.read<NexusRepository>();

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

          final repository = context.read<NexusRepository>();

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

          return AddProductScreen(listId: listId);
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
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff39745a),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        inputDecorationTheme: const InputDecorationTheme(
          border: OutlineInputBorder(),
        ),
        cardTheme: const CardThemeData(
          elevation: 0,
          margin: EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(16)),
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
