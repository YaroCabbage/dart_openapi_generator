import 'package:example/features/users/dto/user_dto.dart';
import 'package:example/shared/errors.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_open_api/shelf_open_api.dart';
import 'package:shelf_router/shelf_router.dart';

part 'users_controller.g.dart';

class UsersController {
  const UsersController();

  Router get router => _$UsersControllerRouter(this);

  /// List users
  ///
  /// Returns a list of all users in the system.
  @Route.get('/')
  @OpenApiRouteHttp(
    responseBody: List<UserDto>,
    responses: {
      401: ApiError,
    },
  )
  Future<Response> listUsers(Request request) async {
    return Response.ok(null);
  }

  /// Get user by ID
  ///
  /// Returns a single user by their unique identifier.
  @Route.get('/<userId>')
  @OpenApiRouteHttp(
    responseBody: UserDto,
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> getUser(Request request, String userId) async {
    return Response.ok(null);
  }

  /// Create user
  ///
  /// Creates a new user account.
  @Route.post('/')
  @OpenApiRouteHttp(
    requestBody: UserCreateDto,
    responseBody: UserDto,
    responses: {
      400: ValidationError,
      401: ApiError,
      409: ApiError,
    },
  )
  Future<Response> createUser(Request request) async {
    return Response.ok(null);
  }

  /// Update user
  ///
  /// Updates an existing user's profile.
  @Route.patch('/<userId>')
  @OpenApiRouteHttp(
    requestBody: UserUpdateDto,
    responseBody: UserDto,
    responses: {
      400: ValidationError,
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> updateUser(Request request, String userId) async {
    return Response.ok(null);
  }

  /// Delete user
  @Deprecated('Use deactivateUser instead')
  @Route.delete('/<userId>')
  @OpenApiRouteHttp(
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> deleteUser(Request request, String userId) async {
    return Response.ok(null);
  }
}
