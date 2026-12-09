import 'package:go_router/go_router.dart';

import '../../features/notices/presentation/notices_screen.dart';

/// One screen only: notices open in place, so there is no detail route.
final appRouter = GoRouter(
  routes: [
    GoRoute(path: '/', builder: (context, state) => const NoticesScreen()),
  ],
);
