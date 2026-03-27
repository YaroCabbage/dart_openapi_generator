import 'dart:io';

import 'package:example/features/chats/controllers/chats_controller.dart';
import 'package:example/features/events/controllers/events_controller.dart';
import 'package:example/features/files/controllers/files_controller.dart';
import 'package:example/features/users/controllers/users_controller.dart';
import 'package:example/features/messages/controllers/messages_controller.dart';
import 'package:example/features/notifications/controllers/notifications_controller.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf/shelf_io.dart';
import 'package:shelf_open_api/shelf_open_api.dart';
import 'package:shelf_router/shelf_router.dart';
import 'package:shelf_static/shelf_static.dart';
import 'package:shelf_swagger_ui/shelf_swagger_ui.dart';

part 'main.g.dart';

void main() async {
  final data = File('public/main.json').readAsStringSync();

  final rootRouter = Router()
    ..mount('/', const ApiController().call)
    ..mount('/swagger', SwaggerUI(data, title: 'Swagger Example Api v2'))
    ..mount('/', createStaticHandler('public'));

  final handler = const Pipeline().addHandler(rootRouter);

  final ip = InternetAddress.anyIPv4;
  final server = await serve(handler, ip, 8080);

  final url = 'http://${server.address.address}:${server.port}';
  // ignore: avoid_print
  print('Server listening on $url -> Swagger: $url/swagger');
}

@OpenApiFile()
class ApiController {
  static const _version = '/api-v1';

  const ApiController();

  Router get router => _$ApiControllerRouter(this);

  @Route.mount('$_version/chats')
  @OpenApiRouteMount(ChatsController)
  Router get chats => const ChatsController().router;

  @Route.mount('$_version/messages')
  @OpenApiRouteMount(MessagesController)
  Router get messages => const MessagesController().router;

  @Route.mount('$_version/notifications')
  @OpenApiRouteMount(NotificationsController)
  Router get notifications => const NotificationsController().router;

  @Route.mount('$_version/events')
  @OpenApiRouteMount(EventsController)
  Router get events => const EventsController().router;

  @Route.mount('$_version/users')
  @OpenApiRouteMount(UsersController)
  Router get users => const UsersController().router;

  @Route.mount('$_version/files')
  @OpenApiRouteMount(FilesController)
  Router get files => const FilesController().router;

  Future<Response> call(Request request) => router.call(request);
}
