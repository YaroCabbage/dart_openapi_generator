import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_dto.freezed.dart';
part 'user_dto.g.dart';

/// A user in the system
///
/// Demonstrates single-constructor Freezed class with defaults and nullable fields.
@freezed
class UserDto with _$UserDto {
  /// Creates a user DTO
  const factory UserDto({
    required String id,
    /// The user's display name
    required String name,
    /// Email address (optional)
    String? email,
    /// Profile picture URL
    Uri? avatarUrl,
    /// User's role in the system
    @Default(UserRole.member) UserRole role,
    /// Account creation date
    required DateTime createdAt,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);
}

/// User role enum
enum UserRole {
  @JsonValue('admin')
  admin,
  @JsonValue('moderator')
  moderator,
  @JsonValue('member')
  member,
  @JsonValue('guest')
  guest,
}

/// Request to create a new user
@freezed
class UserCreateDto with _$UserCreateDto {
  const factory UserCreateDto({
    required String name,
    required String email,
    String? password,
    @Default(UserRole.member) UserRole role,
  }) = _UserCreateDto;

  factory UserCreateDto.fromJson(Map<String, dynamic> json) =>
      _$UserCreateDtoFromJson(json);
}

/// Request to update user profile
@freezed
class UserUpdateDto with _$UserUpdateDto {
  const factory UserUpdateDto({
    String? name,
    String? email,
    Uri? avatarUrl,
  }) = _UserUpdateDto;

  factory UserUpdateDto.fromJson(Map<String, dynamic> json) =>
      _$UserUpdateDtoFromJson(json);
}
