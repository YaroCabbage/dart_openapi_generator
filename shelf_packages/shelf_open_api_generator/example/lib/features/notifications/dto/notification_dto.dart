import 'package:json_annotation/json_annotation.dart';

part 'notification_dto.g.dart';

/// The type of notification channel
enum NotificationChannel {
  email,
  sms,
  push,
}

/// Priority level for notifications
enum NotificationPriority {
  @JsonValue('low')
  low,
  @JsonValue('normal')
  normal,
  @JsonValue('high')
  high,
  @JsonValue('urgent')
  urgent,
}

/// A notification that was sent to a user
@JsonSerializable()
class NotificationDto {
  final String id;
  final String title;
  final String? body;
  final NotificationChannel channel;
  final NotificationPriority priority;
  final bool isRead;
  final DateTime createdAt;

  const NotificationDto({
    required this.id,
    required this.title,
    this.body,
    required this.channel,
    this.priority = NotificationPriority.normal,
    this.isRead = false,
    required this.createdAt,
  });

  factory NotificationDto.fromJson(Map<String, dynamic> json) => _$NotificationDtoFromJson(json);
  Map<String, dynamic> toJson() => _$NotificationDtoToJson(this);
}

/// Request to create a notification
@JsonSerializable(createToJson: false)
class NotificationCreateDto {
  final String title;
  final String? body;
  final NotificationChannel channel;
  final NotificationPriority priority;
  final List<String> recipientIds;

  const NotificationCreateDto({
    required this.title,
    this.body,
    required this.channel,
    this.priority = NotificationPriority.normal,
    required this.recipientIds,
  });

  factory NotificationCreateDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationCreateDtoFromJson(json);
}

/// Query parameters for fetching notifications
@JsonSerializable(createToJson: false)
class NotificationFetchDto {
  final NotificationChannel? channel;
  final bool? isRead;
  final int limit;
  final int offset;

  const NotificationFetchDto({
    this.channel,
    this.isRead,
    this.limit = 20,
    this.offset = 0,
  });

  factory NotificationFetchDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationFetchDtoFromJson(json);
}
