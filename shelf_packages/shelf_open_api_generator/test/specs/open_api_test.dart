import 'dart:convert';
import 'package:open_api_specification/open_api.dart';
import 'package:open_api_specification/open_api_spec.dart';
import 'package:test/test.dart';

/// Roundtrip through JSON to get raw maps (toJson returns model objects for nested fields)
Map<String, dynamic> _toRawJson(OpenApi api) {
  return jsonDecode(jsonEncode(api.toJson())) as Map<String, dynamic>;
}

void main() {
  group('OpenApi model', () {
    test('creates minimal valid spec', () {
      final json = _toRawJson(OpenApi(
        openapi: '3.0.0',
        info: InfoOpenApi(title: 'Test API', version: '1.0.0'),
        paths: {},
      ));
      expect(json['openapi'], '3.0.0');
      expect(json['info']['title'], 'Test API');
      expect(json['info']['version'], '1.0.0');
      expect(json['paths'], isEmpty);
    });

    test('includes servers when specified', () {
      final json = _toRawJson(OpenApi(
        openapi: '3.0.0',
        info: InfoOpenApi(title: 'Test', version: '1.0.0'),
        paths: {},
        servers: [ServerOpenApi(url: 'http://localhost:8080')],
      ));
      expect(json['servers'], isNotNull);
      expect((json['servers'] as List).first['url'], 'http://localhost:8080');
    });

    test('includes tags', () {
      final json = _toRawJson(OpenApi(
        openapi: '3.0.0',
        info: InfoOpenApi(title: 'Test', version: '1.0.0'),
        paths: {},
        tags: [
          TagOpenApi(name: 'Users', description: 'User operations'),
          TagOpenApi(name: 'Messages'),
        ],
      ));
      final tags = json['tags'] as List;
      expect(tags.length, 2);
      expect(tags[0]['name'], 'Users');
      expect(tags[0]['description'], 'User operations');
    });

    test('includes security schemes in components', () {
      final json = _toRawJson(OpenApi(
        openapi: '3.0.0',
        info: InfoOpenApi(title: 'Test', version: '1.0.0'),
        paths: {},
        components: ComponentsOpenApi(
          securitySchemes: {
            'bearerAuth': SecuritySchemeOpenApi(
              type: SecuritySchemeTypeOpenApi.http,
              scheme: SecuritySchemeNameOpenApi.bearer,
              bearerFormat: 'JWT',
            ),
          },
        ),
      ));
      final schemes = json['components']['securitySchemes'] as Map;
      expect(schemes['bearerAuth']['type'], 'http');
      expect(schemes['bearerAuth']['scheme'], 'Bearer');
    });

    test('full spec with paths and operations', () {
      final api = OpenApi(
        openapi: '3.0.0',
        info: InfoOpenApi(
          title: 'Test API',
          description: 'A test API',
          version: '2.0.0',
        ),
        paths: {
          '/users': ItemPathOpenApi(
            get: OperationOpenApi(
              operationId: 'listUsers',
              tags: ['Users'],
              summary: 'List all users',
              responses: {
                200: ResponseOpenApi(
                  description: 'Success',
                  content: GroupMediaOpenApi(
                    json: MediaOpenApi(
                      schema: SchemaOpenApi(
                        type: TypeOpenApi.array,
                        items: SchemaOpenApi(type: TypeOpenApi.object),
                      ),
                    ),
                  ),
                ),
              },
            ),
            post: OperationOpenApi(
              operationId: 'createUser',
              tags: ['Users'],
              summary: 'Create a user',
              requestBody: RequestBodyOpenApi(
                required: true,
                content: GroupMediaOpenApi(
                  json: MediaOpenApi(
                    schema: SchemaOpenApi(
                      type: TypeOpenApi.object,
                      properties: {
                        'name': SchemaOpenApi(type: TypeOpenApi.string),
                        'email': SchemaOpenApi(type: TypeOpenApi.string),
                      },
                    ),
                  ),
                ),
              ),
              responses: {
                201: ResponseOpenApi(description: 'Created'),
                400: ResponseOpenApi(
                  description: 'Validation Error',
                  content: GroupMediaOpenApi(
                    json: MediaOpenApi(
                      schema: SchemaOpenApi(
                        type: TypeOpenApi.object,
                        properties: {
                          'message': SchemaOpenApi(type: TypeOpenApi.string),
                        },
                      ),
                    ),
                  ),
                ),
              },
              deprecated: false,
            ),
          ),
          '/users/{userId}': ItemPathOpenApi(
            get: OperationOpenApi(
              operationId: 'getUser',
              tags: ['Users'],
              parameters: [
                ParameterOpenApi(
                  name: 'userId',
                  in$: ParameterInOpenApi.path,
                  required: true,
                  schema: SchemaOpenApi(type: TypeOpenApi.string),
                ),
              ],
              responses: {
                200: ResponseOpenApi(description: 'Success'),
                404: ResponseOpenApi(description: 'Not Found'),
              },
            ),
            delete: OperationOpenApi(
              operationId: 'deleteUser',
              tags: ['Users'],
              deprecated: true,
              responses: {
                204: ResponseOpenApi(description: 'Deleted'),
              },
            ),
          ),
        },
      );

      final json = _toRawJson(api);

      // Verify structure
      expect(json['openapi'], '3.0.0');
      expect(json['paths'], isA<Map>());
      expect((json['paths'] as Map).length, 2);

      // Verify /users path
      final usersPath = json['paths']['/users'] as Map;
      expect(usersPath['get'], isNotNull);
      expect(usersPath['post'], isNotNull);
      expect(usersPath['get']['operationId'], 'listUsers');
      expect(usersPath['post']['operationId'], 'createUser');

      // Verify error responses on create (keys are strings after JSON roundtrip)
      final createResponses = usersPath['post']['responses'] as Map;
      expect(createResponses.containsKey('201'), isTrue);
      expect(createResponses.containsKey('400'), isTrue);

      // Verify deprecated on delete
      final deleteOp = json['paths']['/users/{userId}']['delete'] as Map;
      expect(deleteOp['deprecated'], true);

      // Verify path parameters
      final getParams = json['paths']['/users/{userId}']['get']['parameters'] as List;
      expect(getParams.length, 1);
      expect(getParams[0]['name'], 'userId');
      expect(getParams[0]['in'], 'path');
      expect(getParams[0]['required'], true);
    });

    test('spec with union type (oneOf + discriminator)', () {
      final api = OpenApi(
        openapi: '3.0.0',
        info: InfoOpenApi(title: 'Test', version: '1.0.0'),
        paths: {
          '/events': ItemPathOpenApi(
            get: OperationOpenApi(
              operationId: 'getEvent',
              responses: {
                200: ResponseOpenApi(
                  description: 'Success',
                  content: GroupMediaOpenApi(
                    json: MediaOpenApi(
                      schema: SchemaOpenApi(
                        title: 'WebhookEvent',
                        oneOf: [
                          SchemaOpenApi(
                            title: 'MessageCreated',
                            type: TypeOpenApi.object,
                            properties: {
                              'messageId': SchemaOpenApi(type: TypeOpenApi.string),
                              'content': SchemaOpenApi(type: TypeOpenApi.string),
                            },
                          ),
                          SchemaOpenApi(
                            title: 'MessageDeleted',
                            type: TypeOpenApi.object,
                            properties: {
                              'messageId': SchemaOpenApi(type: TypeOpenApi.string),
                            },
                          ),
                        ],
                        discriminator: DiscriminatorOpenApi(
                          propertyName: 'eventType',
                          mapping: {
                            'messageCreated': '#/components/schemas/MessageCreated',
                            'messageDeleted': '#/components/schemas/MessageDeleted',
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              },
            ),
          ),
        },
      );

      final json = _toRawJson(api);
      final responseSchema = json['paths']['/events']['get']['responses']['200']['content']['application/json']['schema'] as Map;
      expect(responseSchema['oneOf'], isA<List>());
      expect((responseSchema['oneOf'] as List).length, 2);
      expect(responseSchema['discriminator']['propertyName'], 'eventType');
      expect((responseSchema['discriminator']['mapping'] as Map).length, 2);
    });

    test('spec with file upload (multipart/form-data)', () {
      final api = OpenApi(
        openapi: '3.0.0',
        info: InfoOpenApi(title: 'Test', version: '1.0.0'),
        paths: {
          '/files': ItemPathOpenApi(
            post: OperationOpenApi(
              operationId: 'uploadFile',
              requestBody: RequestBodyOpenApi(
                required: true,
                content: GroupMediaOpenApi(
                  formData: MediaOpenApi(
                    schema: SchemaOpenApi(
                      type: TypeOpenApi.object,
                      properties: {
                        'name': SchemaOpenApi(type: TypeOpenApi.string),
                        'data': SchemaOpenApi(type: TypeOpenApi.string, format: FormatOpenApi.binary),
                      },
                    ),
                  ),
                ),
              ),
              responses: {200: ResponseOpenApi(description: 'OK')},
            ),
          ),
        },
      );

      final json = _toRawJson(api);
      final requestContent = json['paths']['/files']['post']['requestBody']['content'] as Map;
      expect(requestContent.containsKey('multipart/form-data'), isTrue);
      final formSchema = requestContent['multipart/form-data']['schema'] as Map;
      expect(formSchema['properties']['data']['format'], 'binary');
    });
  });

  group('organizeOpenApi', () {
    test('organizes schemas into components', () {
      // organizeOpenApi expects the same format as toJson() output — string keys for responses
      final rawJson = {
        'openapi': '3.0.0',
        'info': {'title': 'Test', 'version': '1.0.0'},
        'paths': {
          '/test': {
            'get': {
              'operationId': 'test',
              'responses': {
                '200': {
                  'description': 'OK',
                  'content': {
                    'application/json': {
                      'schema': {
                        'title': 'TestDto',
                        'type': 'object',
                        'properties': {
                          'name': {'type': 'string'},
                        },
                      },
                    },
                  },
                },
              },
            },
          },
        },
      };

      final organized = organizeOpenApi(rawJson);
      expect(organized, isA<Map>());
      expect(organized['openapi'], '3.0.0');
    });
  });
}
