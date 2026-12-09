import 'package:freezed_annotation/freezed_annotation.dart';

import '../domain/notice.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

@freezed
abstract class NoticeDto with _$NoticeDto {
  const NoticeDto._();

  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required String publishedAt,
    required bool isRead,
    String? link,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);

  Notice toDomain() => Notice(
    id: id,
    category: NoticeCategory.values.firstWhere(
      (c) => c.name == category,
      orElse: () => NoticeCategory.general,
    ),
    titleEn: titleEn,
    titleBn: titleBn,
    bodyEn: bodyEn,
    bodyBn: bodyBn,
    publishedAt: publishedAt,
    isRead: isRead,
    link: link,
  );
}
