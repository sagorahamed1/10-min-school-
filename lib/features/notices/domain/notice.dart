import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice.freezed.dart';

enum NoticeCategory { classes, exams, general }

@freezed
abstract class Notice with _$Notice {
  const factory Notice({
    required String id,
    required NoticeCategory category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,

    /// Time of day as sent by the API, e.g. `09:45:00`.
    required String publishedAt,
    required bool isRead,
    String? link,
  }) = _Notice;
}
