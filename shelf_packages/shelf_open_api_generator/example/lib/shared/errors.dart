import 'package:json_annotation/json_annotation.dart';

part 'errors.g.dart';

/// A generic API error response
@JsonSerializable()
class ApiError {
  /// The error message describing what went wrong
  final String message;

  /// The error code for programmatic handling
  ///
  /// `ERR_UNKNOWN`
  final String code;

  const ApiError({required this.message, required this.code});

  factory ApiError.fromJson(Map<String, dynamic> json) => _$ApiErrorFromJson(json);
  Map<String, dynamic> toJson() => _$ApiErrorToJson(this);
}

/// Validation error with field-level details
@JsonSerializable()
class ValidationError {
  final String message;
  final Map<String, List<String>> fieldErrors;

  const ValidationError({required this.message, this.fieldErrors = const {}});

  factory ValidationError.fromJson(Map<String, dynamic> json) => _$ValidationErrorFromJson(json);
  Map<String, dynamic> toJson() => _$ValidationErrorToJson(this);
}

/// Not found error
@JsonSerializable()
class NotFoundError {
  final String message;

  /// The resource type that was not found
  final String resourceType;

  /// The ID that was looked up
  final String resourceId;

  const NotFoundError({
    required this.message,
    required this.resourceType,
    required this.resourceId,
  });

  factory NotFoundError.fromJson(Map<String, dynamic> json) => _$NotFoundErrorFromJson(json);
  Map<String, dynamic> toJson() => _$NotFoundErrorToJson(this);
}
