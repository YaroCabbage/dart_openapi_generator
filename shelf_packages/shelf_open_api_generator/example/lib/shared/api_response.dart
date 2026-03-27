import 'package:freezed_annotation/freezed_annotation.dart';

part 'api_response.freezed.dart';
part 'api_response.g.dart';

/// A paginated API response wrapper.
///
/// Demonstrates generic Freezed class.
@freezed
class PaginatedResponse<T> with _$PaginatedResponse<T> {
  const factory PaginatedResponse({
    required List<T> items,
    required int total,
    required int page,
    required int pageSize,
    @Default(false) bool hasMore,
  }) = _PaginatedResponse<T>;

  factory PaginatedResponse.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) => _$PaginatedResponseFromJson(json, fromJsonT);
}

/// Union type for API results — success or failure.
///
/// Demonstrates Freezed union with custom union key.
@Freezed(unionKey: 'status', unionValueCase: FreezedUnionCase.snake)
sealed class ApiResult<T> with _$ApiResult<T> {
  const factory ApiResult.success({
    required T data,
    String? message,
  }) = ApiSuccess<T>;

  const factory ApiResult.failure({
    required String error,
    required int errorCode,
    Map<String, dynamic>? details,
  }) = ApiFailure<T>;

  factory ApiResult.fromJson(
    Map<String, dynamic> json,
    T Function(Object?) fromJsonT,
  ) => _$ApiResultFromJson(json, fromJsonT);
}
