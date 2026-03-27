import 'package:example/features/events/dto/event_dto.dart';
import 'package:example/shared/errors.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_open_api/shelf_open_api.dart';
import 'package:shelf_router/shelf_router.dart';

part 'events_controller.g.dart';

class EventsController {
  const EventsController();

  Router get router => _$EventsControllerRouter(this);

  /// Get latest event
  ///
  /// Returns the most recent webhook event. The response can be any event type
  /// (MessageCreated, MessageDeleted, or UserJoined).
  @Route.get('/latest')
  @OpenApiRouteHttp(
    responseBody: WebhookEvent,
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> getLatestEvent(Request request) async {
    return Response.ok(null);
  }

  /// List recent events
  ///
  /// Returns a list of recent webhook events of all types.
  @Route.get('/')
  @OpenApiRouteHttp(
    responseBody: List<WebhookEvent>,
    responses: {
      401: ApiError,
    },
  )
  Future<Response> listEvents(Request request) async {
    return Response.ok(null);
  }

  /// Get event by ID
  @Route.get('/<eventId>')
  @OpenApiRouteHttp(
    responseBody: WebhookEvent,
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> getEvent(Request request, String eventId) async {
    return Response.ok(null);
  }
}
