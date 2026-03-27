import 'dart:typed_data';
import 'package:example/features/files/dto/file_dto.dart';
import 'package:example/shared/errors.dart';
import 'package:shelf/shelf.dart';
import 'package:shelf_open_api/shelf_open_api.dart';
import 'package:shelf_router/shelf_router.dart';

part 'files_controller.g.dart';

class FilesController {
  const FilesController();

  Router get router => _$FilesControllerRouter(this);

  /// Upload a file
  ///
  /// Upload a file using multipart/form-data encoding.
  @Route.post('/')
  @OpenApiRouteHttp(
    requestBody: FileUploadDto,
    requestContentType: 'multipart/form-data',
    responseBody: FileDto,
    responses: {
      400: ValidationError,
      401: ApiError,
      413: ApiError,
    },
  )
  Future<Response> uploadFile(Request request) async {
    return Response.ok(null);
  }

  /// Download a file
  ///
  /// Returns the raw binary content of the file.
  @Route.get('/<fileId>/download')
  @OpenApiRouteHttp(
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<List<int>> downloadFile(Request request, String fileId) async {
    return [];
  }

  /// Get file metadata
  @Route.get('/<fileId>')
  @OpenApiRouteHttp(
    responseBody: FileDto,
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> getFileMetadata(Request request, String fileId) async {
    return Response.ok(null);
  }

  /// Delete a file
  @Route.delete('/<fileId>')
  @OpenApiRouteHttp(
    responses: {
      401: ApiError,
      404: NotFoundError,
    },
  )
  Future<Response> deleteFile(Request request, String fileId) async {
    return Response.ok(null);
  }
}
