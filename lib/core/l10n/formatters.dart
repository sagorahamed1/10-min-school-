import 'package:flutter/widgets.dart';

import '../../features/notices/domain/notice.dart';

const _bnDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];

String localizeDigits(String input, Locale locale) {
  if (locale.languageCode != 'bn') return input;
  return input.replaceAllMapped(
    RegExp(r'\d'),
    (m) => _bnDigits[int.parse(m[0]!)],
  );
}

/// `09:45:00` -> `9:45 AM` (or `৯:৪৫ AM` in Bangla).
String formatTime(String hhmmss, Locale locale) {
  final parts = hhmmss.split(':');
  final h = int.tryParse(parts[0]) ?? 0;
  final m = parts.length > 1 ? parts[1] : '00';
  final hour12 = h % 12 == 0 ? 12 : h % 12;
  final suffix = h < 12 ? 'AM' : 'PM';
  return localizeDigits('$hour12:$m $suffix', locale);
}

extension NoticeText on Notice {
  String title(Locale locale) =>
      locale.languageCode == 'bn' ? titleBn : titleEn;
  String body(Locale locale) => locale.languageCode == 'bn' ? bodyBn : bodyEn;
}
