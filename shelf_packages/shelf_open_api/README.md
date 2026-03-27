# Shelf Open Api Generator

Generate [OpenAPI 3.0][OpenApi Specification] specification files (JSON/YAML) from your Dart [shelf] controllers using [build_runner].

## Features

- [x] Info (Versioning, EndPoint and more api info)
- [x] Params (Supported only string type params)
- [x] Requests
- [x] Responses
- [x] Bad Responses
- [x] Reused schemas by `$ref`
- [-] Inheritance and Polymorphism by `allOf`, `oneOf`, `anyOf`, `discriminator` (Partial implemented)
- [x] Freezed & sealed class union types (`oneOf`, `discriminator`, custom `unionKey`, `@FreezedUnionValue`)
- [-] Security (Partial implemented)
- [x] Docs (`summary`, `description`, `example`)
- [x] Tags/Groups
- [x] json_serializable
- [x] Deprecated operations by `@Deprecated()` meta annotation
- [x] File uploads (multipart/form-data, binary)
- [x] Default values `default`

## Quick Start

### Installation

Add the following to your `pubspec.yaml`:

```yaml
# pubspec.yaml
dependencies:
  shelf_open_api:

dev_dependencies:
  build_runner:
  shelf_open_api_generator:
```

> **Freezed support**: If you use [freezed], add `freezed_annotation` to your dependencies.
> The generator automatically detects `@Freezed`, `@FreezedUnionValue`, and union key configuration.

> It is recommended to use with the [shelf_routing] and [shelf_routing_generator] packages
> for typed routing and automatic request/response type inference.

### Basic Usage

1. Annotate your controller class with `@OpenApiFile()`:

```dart
@OpenApiFile()
class MessagesController {
  @Route.get('/messages')
  @OpenApiRouteHttp(responseBody: MessageDto)
  Future<Response> fetch(Request request) async {
    // ...
  }

  @Route.post('/messages')
  @OpenApiRouteHttp(requestBody: MessageCreateDto, responseBody: MessageDto)
  Future<Response> create(Request request) async {
    // ...
  }
}
```

2. Run the code generator:

```bash
dart run build_runner build
```

3. Find the generated specification in the `public/` folder.

## Annotations Reference

### @OpenApiFile

Marks a class as the root OpenAPI spec entry point. Place on your main controller.

**Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `formats` | `Set<OpenApiFileFormat>` | `{json, yaml}` | Output formats to generate |

```dart
@OpenApiFile(formats: {OpenApiFileFormat.json})
class ApiController {
  // ...
}
```

### @OpenApiRouteHttp

Configures an HTTP route for OpenAPI generation. Place on route handler methods.

**Parameters:**

| Parameter | Type | Default | Description |
|-----------|------|---------|-------------|
| `requestQuery` | `Type?` | `null` | DTO class for query parameters |
| `requestBody` | `Type?` | `null` | DTO class for request body |
| `responseBody` | `Type?` | `null` | DTO class for success response body |
| `responses` | `Map<int, Type>` | `{}` | Error responses keyed by HTTP status code |
| `requestContentType` | `String?` | `null` | Content type override (e.g. `'multipart/form-data'`) |
| `security` | `List<Map<String, List<String>>>` | `[]` | Security requirements for this operation |

```dart
@Route.get('/users')
@OpenApiRouteHttp(
  requestQuery: UserFetchDto,
  responseBody: UserDto,
  responses: {401: ApiError},
)
Future<Response> fetchUsers(Request request) async { ... }
```

### @OpenApiRouteMount

Mounts a sub-controller. Place on getters that return child controllers.

**Parameters:**

| Parameter | Type | Description |
|-----------|------|-------------|
| `serviceType` | `Type` | The controller class type |

```dart
@OpenApiFile()
class ApiController {
  @Route.mount('/messages')
  @OpenApiRouteMount(MessagesController)
  MessagesController get messages => MessagesController();
}
```

### @OpenApiRouteIgnore

Excludes a route from the generated specification. Takes no parameters.

```dart
@Route.get('/health')
@OpenApiRouteIgnore()
Future<Response> healthCheck(Request request) async { ... }
```

## Schema Generation

### Supported Types

| Dart Type | OpenAPI Type | Format |
|-----------|-------------|--------|
| `String` | string | -- |
| `int` | integer | int64 |
| `double` | number | double |
| `num` | number | -- |
| `bool` | boolean | -- |
| `DateTime` | string | date-time |
| `Uri` | string | uri |
| `Uint8List` | string | binary |
| `List<int>` | string | binary |
| `List<T>` | array | -- |
| `Map<String, T>` | object (additionalProperties) | -- |
| enum | string/integer | -- |
| class | object | -- |

### json_serializable Integration

The generator respects `json_serializable` annotations:

- `@JsonKey(name: 'custom_name')` -- renames fields in the generated spec
- `@JsonValue('custom')` -- customizes enum serialization values
- `@JsonEnum(valueField: 'code')` -- uses a specific field for enum values

### Default Values

Constructor parameters with default values automatically populate the `default` field in the spec:

```dart
class FetchDto {
  final int limit;
  final int offset;

  const FetchDto({this.limit = 20, this.offset = 0});
}
```

Supported literal types: `bool`, `int`, `double`, `String`. Complex expressions are skipped.

### Documentation

Doc comments on classes and fields map to OpenAPI `summary`, `description`, and `example`:

```dart
class MessageCreateDto {
  /// The id of the chat where the message will be sent
  final String chatId;

  /// The content of the message.
  ///
  /// You can enter texts and emojis. Images are not supported.
  ///
  /// `Hi, Luigi!`
  final String content;

  const MessageCreateDto({
    required this.chatId,
    required this.content,
  });
}
```

The first line becomes `summary`. Text after a blank line becomes `description`. A line containing only a code span (backtick-wrapped) becomes `example`.

## Responses

### Success Response

Set via the `responseBody` parameter on `@OpenApiRouteHttp`. When using [shelf_routing], return types like `JsonResponse<UserDto>` are inferred automatically.

### Error Responses

Map HTTP status codes to DTO types using the `responses` parameter:

```dart
@Route.post('/notifications')
@OpenApiRouteHttp(
  requestBody: NotificationCreateDto,
  responseBody: NotificationDto,
  responses: {
    400: ValidationError,
    401: ApiError,
    404: NotFoundError,
  },
)
Future<Response> create(Request request) async { ... }
```

### Deprecated Operations

Apply the `@Deprecated` annotation to mark an operation as deprecated in the spec:

```dart
@Deprecated('Use newEndpoint instead')
@Route.get('/old')
@OpenApiRouteHttp(responseBody: UserDto)
Future<Response> oldEndpoint(Request request) async { ... }
```

## File Uploads

### multipart/form-data

Set `requestContentType` to `'multipart/form-data'` for file upload routes:

```dart
@Route.post('/files')
@OpenApiRouteHttp(
  requestBody: FileUploadDto,
  requestContentType: 'multipart/form-data',
  responseBody: FileDto,
)
Future<Response> upload(Request request) async { ... }
```

Fields of type `Uint8List` and `List<int>` are automatically mapped to `type: string, format: binary`.

### Binary Downloads

Routes returning `List<int>` or `Response` with raw bytes produce an `application/octet-stream` response in the spec.

## Freezed & Union Types

### Single-Constructor Freezed

Standard freezed classes work out of the box:

```dart
@freezed
class UserDto with _$UserDto {
  const factory UserDto({
    required String id,
    required String name,
    @Default(UserRole.member) UserRole role,
  }) = _UserDto;

  factory UserDto.fromJson(Map<String, dynamic> json) => _$UserDtoFromJson(json);
}
```

### Union Types (Sealed Classes)

Classes with multiple named factory constructors (or sealed classes) generate `oneOf` schemas with a `discriminator`:

```dart
@Freezed(unionKey: 'eventType')
sealed class WebhookEvent with _$WebhookEvent {
  const factory WebhookEvent.messageCreated({
    required String messageId,
    required String content,
  }) = MessageCreatedEvent;

  @FreezedUnionValue('message_removed')
  const factory WebhookEvent.messageDeleted({
    required String messageId,
  }) = MessageDeletedEvent;

  factory WebhookEvent.fromJson(Map<String, dynamic> json) =>
      _$WebhookEventFromJson(json);
}
```

Supported Freezed features:

- `@Freezed(unionKey: 'type')` -- custom discriminator property name (default: `runtimeType`)
- `@Freezed(unionValueCase: FreezedUnionCase.snake)` -- transforms variant names to snake_case
- `@FreezedUnionValue('custom')` -- per-variant discriminator value override
- Generic Freezed classes (`Paginated<T>`) -- type arguments are resolved at usage site

### Generic Classes

```dart
@freezed
class PaginatedResponse<T> with _$PaginatedResponse<T> {
  const factory PaginatedResponse({
    required List<T> items,
    required int total,
    @Default(false) bool hasMore,
  }) = _PaginatedResponse<T>;
}
```

When used as `PaginatedResponse<UserDto>`, the generator produces a schema named `PaginatedResponseUserDto` with the type parameter resolved.

## Security

Define security schemes in `build.yaml` and reference them from route annotations:

```yaml
# build.yaml
targets:
  $default:
    builders:
      shelf_open_api_generator:
        options:
          security_schemes:
            bearerAuth:
              type: http
              scheme: Bearer
              bearerFormat: JWT
```

```dart
@Route.get('/me')
@OpenApiRouteHttp(
  security: [{'bearerAuth': []}],
  responseBody: UserDto,
)
Future<Response> getProfile(Request request) async { ... }
```

## Configuration (build.yaml)

All configuration is set in `build.yaml` under the `shelf_open_api_generator` builder options.

```yaml
targets:
  $default:
    builders:
      shelf_open_api_generator:
        options:
          info:
            title: 'My API'
            description: 'API description'
            version: '1.0.0'
            termsOfService: 'https://example.com/tos'
          servers:
            - url: 'https://api.example.com'
              description: 'Production'
            - url: 'http://localhost:8080'
              description: 'Local development'
          security_schemes:
            bearerAuth:
              type: http
              scheme: Bearer
              bearerFormat: JWT
```

| Option | Type | Default | Description |
|--------|------|---------|-------------|
| `info.title` | `String` | -- | API title (required) |
| `info.description` | `String?` | `null` | API description |
| `info.version` | `String` | -- | API version (required) |
| `info.termsOfService` | `String?` | `null` | URL to terms of service |
| `servers` | `List` | `[{url: 'http://localhost:8080'}]` | Server URLs |
| `security_schemes` | `Map` | `{}` | Named security scheme definitions |

## Related Packages

- [shelf_open_api] -- Annotation classes used by this generator
- [open_api_specification] -- OpenAPI model classes
- [shelf_routing] / [shelf_routing_generator] -- Typed routing for shelf (recommended)
- [open_api_client_generator] -- Generate client code from OpenAPI specs

[build_runner]: https://pub.dev/packages/build_runner
[shelf]: https://pub.dev/packages/shelf
[shelf_open_api]: https://pub.dev/packages/shelf_open_api
[shelf_open_api_generator]: https://pub.dev/packages/shelf_open_api_generator
[shelf_routing]: https://pub.dev/packages/shelf_routing
[shelf_routing_generator]: https://pub.dev/packages/shelf_routing_generator
[OpenApi Specification]: https://swagger.io/specification/v3/
[open_api_client_generator]: https://pub.dev/packages/open_api_client_generator
[open_api_specification]: https://pub.dev/packages/open_api_specification
[freezed]: https://pub.dev/packages/freezed
