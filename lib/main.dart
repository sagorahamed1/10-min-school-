import 'package:dio/dio.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/debug/failure_gate.dart';
import 'features/notices/data/mock_notices_adapter.dart';
import 'features/notices/data/notices_repository_impl.dart';
import 'features/notices/data/read_state_store.dart';
import 'features/notices/domain/notices_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await EasyLocalization.ensureInitialized();

  final prefs = await SharedPreferences.getInstance();
  final store = ReadStateStore(prefs);
  final gate = FailureGate();

  final dio = Dio(BaseOptions(baseUrl: 'https://mock.local'))
    ..httpClientAdapter = MockNoticesAdapter(
      gate: gate,
      savedReadFlags: store.load(),
    );

  runApp(
    EasyLocalization(
      supportedLocales: const [Locale('en'), Locale('bn')],
      path: 'assets/translations',
      fallbackLocale: const Locale('en'),
      child: ProviderScope(
        overrides: [
          failureGateProvider.overrideWithValue(gate),
          noticesRepositoryProvider.overrideWithValue(
            NoticesRepositoryImpl(dio, store),
          ),
        ],
        child: const App(),
      ),
    ),
  );
}
