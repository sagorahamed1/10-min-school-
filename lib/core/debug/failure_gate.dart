import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Debug switches for the mock API. `failNextLoad` / `failNextSave` fire once
/// and then switch themselves off, so a single tap shows one error or rollback.
class FailureGate {
  final failNextLoad = ValueNotifier<bool>(false);
  final failNextSave = ValueNotifier<bool>(false);

  /// Makes `GET /notices` answer with an empty list (to see the empty state).
  final emptyResponse = ValueNotifier<bool>(false);

  bool consumeLoadFailure() => _consume(failNextLoad);
  bool consumeSaveFailure() => _consume(failNextSave);

  bool _consume(ValueNotifier<bool> flag) {
    final was = flag.value;
    flag.value = false;
    return was;
  }
}

final failureGateProvider = Provider<FailureGate>((ref) => FailureGate());
