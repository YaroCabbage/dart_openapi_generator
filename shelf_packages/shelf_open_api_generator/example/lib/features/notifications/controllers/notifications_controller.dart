import 'package:example/features/notifications/dto/notification_dto.dart';
import 'package:example/shared/errors.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_open_api/shelf_open_api.dart';
import 'package:shelf_router/shelf_router.dart';

part 'notifications_controller.g.dart';

class NotificationsController {
  const NotificationsController();

  Router get router => _$NotificationsControllerRouter(this);

  /// Fetch notifications
  ///
  /// Returns a paginated list of notifications for the current user.
  /// Supports filtering by channel and read status.
  @Route.get('/')
  @OpenApiRouteHttp(
    requestQuery: NotificationFetchDto,
    responseBody: List<NotificationDto>,
    responses: {
      401: ApiError,
    },
  )
  Future<Response> fetchNotifications(Request request) async {
    return Response.ok(null);
  }

  /// Get notification by ID
  ///
  /// Returns a single notification by its unique identifier.
  @Route.get('/<notificationId>')
  @OpenApiRouteHttp(
    responseBody: NotificationDto,
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> getNotification(Request request, String notificationId) async {
    return Response.ok(null);
  }

  /// Send notification
  ///
  /// Creates and sends a new notification to the specified recipients.
  @Route.post('/')
  @OpenApiRouteHttp(
    requestBody: NotificationCreateDto,
    responseBody: NotificationDto,
    responses: {
      400: ValidationError,
      401: ApiError,
    },
  )
  Future<Response> createNotification(Request request) async {
    return Response.ok(null);
  }

  /// Mark notification as read
  @Route.put('/<notificationId>/read')
  @OpenApiRouteHttp(
    responseBody: NotificationDto,
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> markAsRead(Request request, String notificationId) async {
    return Response.ok(null);
  }

  /// Send notification (deprecated)
  ///
  /// This endpoint is deprecated. Use POST / instead.
  @Deprecated('Use createNotification instead')
  @Route.post('/send')
  @OpenApiRouteHttp(
    requestBody: NotificationCreateDto,
    responseBody: NotificationDto,
  )
  Future<Response> sendNotification(Request request) async {
    return Response.ok(null);
  }
}
