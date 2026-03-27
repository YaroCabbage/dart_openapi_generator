/// Annotations for the shelf_open_api_generator library.
library shelf_open_api;

import 'package:meta/meta_meta.dart';

enum OpenApiFileFormat { yaml, json }

@TargetKind.classType
class OpenApiFile {
  final Set<OpenApiFileFormat> formats;

  const OpenApiFile({this.formats = const {OpenApiFileFormat.json, OpenApiFileFormat.yaml}});
}

class OpenApiRouteIgnore {
  const OpenApiRouteIgnore();
}

@TargetKind.method
class OpenApiRouteHttp {
  final List<Map<String, List<String>>> security;
  final Type? requestQuery;
  final Type? requestBody;
  final Type? responseBody;
  final Map<int, Type> responses;
  final String? requestContentType;

  const OpenApiRouteHttp({
    this.security = const <Map<String, List<String>>>[],
    this.requestQuery,
    this.requestBody,
    this.responseBody,
    this.responses = const <int, Type>{},
    this.requestContentType,
  });
}

@TargetKind.getter
class OpenApiRouteMount {
  final Type serviceType;

  const OpenApiRouteMount(this.serviceType);
}
