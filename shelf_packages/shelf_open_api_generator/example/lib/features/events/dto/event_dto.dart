import 'package:freezed_annotation/freezed_annotation.dart';

part 'event_dto.freezed.dart';
part 'event_dto.g.dart';

/// A webhook event that can be one of several types.
///
/// Demonstrates Freezed union type with custom unionKey.
@Freezed(unionKey: 'eventType')
sealed class WebhookEvent with _$WebhookEvent {
  /// Event fired when a new message is created
  const factory WebhookEvent.messageCreated({
    required String messageId,
    required String chatId,
    required String content,
    required DateTime timestamp,
  }) = MessageCreatedEvent;

  /// Event fired when a message is deleted
  const factory WebhookEvent.messageDeleted({
    required String messageId,
    required String chatId,
    required DateTime timestamp,
  }) = MessageDeletedEvent;

  /// Event fired when a user joins a chat
  @FreezedUnionValue('user_joined_chat')
  const factory WebhookEvent.userJoined({
    required String userId,
    required String chatId,
    required DateTime timestamp,
  }) = UserJoinedEvent;

  factory WebhookEvent.fromJson(Map<String, dynamic> json) =>
      _$WebhookEventFromJson(json);
}
