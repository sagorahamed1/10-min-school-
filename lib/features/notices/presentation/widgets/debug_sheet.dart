import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/debug/failure_gate.dart';

Future<void> showDebugSheet(BuildContext context) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (_) => const _DebugSheet(),
  );
}

class _DebugSheet extends ConsumerWidget {
  const _DebugSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final gate = ref.watch(failureGateProvider);
    Widget tile(String label, ValueNotifier<bool> flag) =>
        ValueListenableBuilder(
          valueListenable: flag,
          builder: (_, on, _) => SwitchListTile(
            title: Text(label),
            value: on,
            onChanged: (v) => flag.value = v,
          ),
        );
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'debugTitle'.tr(),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          tile('debugFailLoad'.tr(), gate.failNextLoad),
          tile('debugFailSave'.tr(), gate.failNextSave),
          tile('debugEmpty'.tr(), gate.emptyResponse),
        ],
      ),
    );
  }
}
