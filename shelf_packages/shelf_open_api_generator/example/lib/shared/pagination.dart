import 'package:json_annotation/json_annotation.dart';

part 'pagination.g.dart';

/// Paginated response metadata
@JsonSerializable(createFactory: false)
class PaginationMeta {
  final int total;
  final int page;
  final int pageSize;
  final bool hasMore;

  const PaginationMeta({
    required this.total,
    required this.page,
    required this.pageSize,
    required this.hasMore,
  });

  Map<String, dynamic> toJson() => _$PaginationMetaToJson(this);
}
