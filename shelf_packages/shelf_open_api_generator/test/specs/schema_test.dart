import 'package:open_api_specification/open_api_spec.dart';
import 'package:test/test.dart';

void main() {
  group('SchemaOpenApi', () {
    test('serializes string type', () {
      final schema = SchemaOpenApi(type: TypeOpenApi.string);
      final json = schema.toJson();
      expect(json['type'], 'string');
      expect(json['format'], isNull);
    });

    test('serializes integer with format', () {
      final schema = SchemaOpenApi(type: TypeOpenApi.integer, format: FormatOpenApi.int64);
      final json = schema.toJson();
      expect(json['type'], 'integer');
      expect(json['format'], 'int64');
    });

    test('serializes binary format for file uploads', () {
      final schema = SchemaOpenApi(type: TypeOpenApi.string, format: FormatOpenApi.binary);
      final json = schema.toJson();
      expect(json['type'], 'string');
      expect(json['format'], 'binary');
    });

    test('serializes date-time format', () {
      final schema = SchemaOpenApi(type: TypeOpenApi.string, format: FormatOpenApi.dateTime);
      final json = schema.toJson();
      expect(json['format'], 'date-time');
    });

    test('serializes uri format', () {
      final schema = SchemaOpenApi(type: TypeOpenApi.string, format: FormatOpenApi.uri);
      final json = schema.toJson();
      expect(json['format'], 'uri');
    });

    test('serializes enum values', () {
      final schema = SchemaOpenApi(
        type: TypeOpenApi.string,
        enum$: ['admin', 'user', 'guest'],
      );
      final json = schema.toJson();
      expect(json['enum'], ['admin', 'user', 'guest']);
    });

    test('serializes array with items', () {
      final schema = SchemaOpenApi(
        type: TypeOpenApi.array,
        items: SchemaOpenApi(type: TypeOpenApi.string),
      );
      final json = schema.toJson();
      expect(json['type'], 'array');
      expect(json['items'], isNotNull);
    });

    test('serializes object with properties', () {
      final schema = SchemaOpenApi(
        title: 'UserDto',
        type: TypeOpenApi.object,
        required: ['name', 'email'],
        properties: {
          'name': SchemaOpenApi(type: TypeOpenApi.string),
          'email': SchemaOpenApi(type: TypeOpenApi.string),
          'age': SchemaOpenApi(type: TypeOpenApi.integer),
        },
      );
      final json = schema.toJson();
      expect(json['title'], 'UserDto');
      expect(json['type'], 'object');
      expect(json['required'], ['name', 'email']);
      expect(json['properties'], isA<Map>());
      expect((json['properties'] as Map).length, 3);
    });

    test('serializes nullable', () {
      final schema = SchemaOpenApi(type: TypeOpenApi.string, nullable: true);
      final json = schema.toJson();
      expect(json['nullable'], true);
    });

    test('omits nullable when false', () {
      final schema = SchemaOpenApi(type: TypeOpenApi.string);
      final json = schema.toJson();
      expect(json['nullable'], isNull);
    });

    test('serializes default value', () {
      final schema = SchemaOpenApi(
        type: TypeOpenApi.integer,
        default$: 42,
      );
      final json = schema.toJson();
      expect(json['default'], 42);
    });

    test('serializes string default value', () {
      final schema = SchemaOpenApi(
        type: TypeOpenApi.string,
        default$: 'hello',
      );
      final json = schema.toJson();
      expect(json['default'], 'hello');
    });

    test('serializes boolean default value', () {
      final schema = SchemaOpenApi(
        type: TypeOpenApi.boolean,
        default$: false,
      );
      final json = schema.toJson();
      expect(json['default'], false);
    });

    test('serializes oneOf for union types', () {
      final schema = SchemaOpenApi(
        title: 'WebhookEvent',
        oneOf: [
          SchemaOpenApi(title: 'MessageCreated', type: TypeOpenApi.object),
          SchemaOpenApi(title: 'MessageDeleted', type: TypeOpenApi.object),
        ],
      );
      final json = schema.toJson();
      expect(json['oneOf'], isA<List>());
      expect((json['oneOf'] as List).length, 2);
    });

    test('serializes discriminator', () {
      final schema = SchemaOpenApi(
        title: 'WebhookEvent',
        oneOf: [
          SchemaOpenApi(title: 'MessageCreated', type: TypeOpenApi.object),
        ],
        discriminator: DiscriminatorOpenApi(
          propertyName: 'eventType',
          mapping: {
            'messageCreated': '#/components/schemas/MessageCreated',
          },
        ),
      );
      final json = schema.toJson();
      expect(json['discriminator'], isNotNull);
      final disc = json['discriminator'] as Map;
      expect(disc['propertyName'], 'eventType');
      expect(disc['mapping'], isNotNull);
      expect((disc['mapping'] as Map)['messageCreated'],
          '#/components/schemas/MessageCreated');
    });

    test('serializes allOf', () {
      final schema = SchemaOpenApi(
        allOf: [
          SchemaOpenApi(
              type: TypeOpenApi.object,
              properties: {'id': SchemaOpenApi(type: TypeOpenApi.string)}),
          SchemaOpenApi(
              type: TypeOpenApi.object,
              properties: {'name': SchemaOpenApi(type: TypeOpenApi.string)}),
        ],
      );
      final json = schema.toJson();
      expect(json['allOf'], isA<List>());
      expect((json['allOf'] as List).length, 2);
    });

    test('serializes additionalProperties for map types', () {
      final schema = SchemaOpenApi(
        type: TypeOpenApi.object,
        additionalProperties: SchemaOpenApi(type: TypeOpenApi.string),
      );
      final json = schema.toJson();
      expect(json['additionalProperties'], isNotNull);
    });

    test('serializes description and example', () {
      final schema = SchemaOpenApi(
        type: TypeOpenApi.string,
        description: 'A test field',
        example: 'hello@example.com',
      );
      final json = schema.toJson();
      expect(json['description'], 'A test field');
      expect(json['example'], 'hello@example.com');
    });

    test('roundtrip from/toJson for simple schema', () {
      final original = SchemaOpenApi(
        title: 'TestSchema',
        type: TypeOpenApi.object,
        required: ['field1'],
        properties: {
          'field1': SchemaOpenApi(type: TypeOpenApi.string),
          'field2':
              SchemaOpenApi(type: TypeOpenApi.integer, format: FormatOpenApi.int64),
        },
      );
      final json = original.toJson();
      final restored = SchemaOpenApi.fromJson(json);
      expect(restored.title, 'TestSchema');
      expect(restored.type, TypeOpenApi.object);
      expect(restored.required, ['field1']);
      expect(restored.properties?.length, 2);
    });
  });

  group('DiscriminatorOpenApi', () {
    test('serializes with propertyName', () {
      final disc = DiscriminatorOpenApi(propertyName: 'type');
      final json = disc.toJson();
      expect(json['propertyName'], 'type');
    });

    test('serializes with mapping', () {
      final disc = DiscriminatorOpenApi(
        propertyName: 'eventType',
        mapping: {
          'created': '#/components/schemas/CreatedEvent',
          'deleted': '#/components/schemas/DeletedEvent',
        },
      );
      final json = disc.toJson();
      expect(json['propertyName'], 'eventType');
      expect((json['mapping'] as Map).length, 2);
    });

    test('omits empty mapping', () {
      final disc = DiscriminatorOpenApi(propertyName: 'type');
      final json = disc.toJson();
      expect(json['mapping'], isNull);
    });

    test('roundtrip fromJson/toJson', () {
      final original = DiscriminatorOpenApi(
        propertyName: 'kind',
        mapping: {'a': '#/components/schemas/A'},
      );
      final json = original.toJson();
      final restored = DiscriminatorOpenApi.fromJson(json);
      expect(restored.propertyName, 'kind');
      expect(restored.mapping['a'], '#/components/schemas/A');
    });
  });

  group('OperationOpenApi', () {
    test('serializes deprecated flag', () {
      final op = OperationOpenApi(
        operationId: 'test',
        responses: {200: ResponseOpenApi(description: 'OK')},
        deprecated: true,
      );
      final json = op.toJson();
      expect(json['deprecated'], true);
    });

    test('omits deprecated when false', () {
      final op = OperationOpenApi(
        operationId: 'test',
        responses: {200: ResponseOpenApi(description: 'OK')},
      );
      final json = op.toJson();
      expect(json['deprecated'], isNull);
    });

    test('serializes multiple responses', () {
      final op = OperationOpenApi(
        operationId: 'test',
        responses: {
          200: ResponseOpenApi(description: 'Success'),
          400: ResponseOpenApi(description: 'Bad Request'),
          404: ResponseOpenApi(description: 'Not Found'),
        },
      );
      final json = op.toJson();
      final responses = json['responses'] as Map;
      expect(responses.length, 3);
    });

    test('serializes tags', () {
      final op = OperationOpenApi(
        operationId: 'test',
        tags: ['Users', 'Admin'],
        responses: {200: ResponseOpenApi(description: 'OK')},
      );
      final json = op.toJson();
      expect(json['tags'], ['Users', 'Admin']);
    });

    test('serializes security', () {
      final op = OperationOpenApi(
        operationId: 'test',
        responses: {200: ResponseOpenApi(description: 'OK')},
        security: [
          {'bearerAuth': <String>[]}
        ],
      );
      final json = op.toJson();
      expect(json['security'], isNotNull);
    });
  });

  group('GroupMediaOpenApi', () {
    test('serializes json content type', () {
      final media = GroupMediaOpenApi(
        json: MediaOpenApi(schema: SchemaOpenApi(type: TypeOpenApi.string)),
      );
      final json = media.toJson();
      expect(json['application/json'], isNotNull);
    });

    test('serializes formData for file uploads', () {
      final media = GroupMediaOpenApi(
        formData: MediaOpenApi(
          schema:
              SchemaOpenApi(type: TypeOpenApi.string, format: FormatOpenApi.binary),
        ),
      );
      final json = media.toJson();
      expect(json['multipart/form-data'], isNotNull);
    });

    test('serializes octetStream', () {
      final media = GroupMediaOpenApi(
        octetStream: MediaOpenApi(
          schema:
              SchemaOpenApi(type: TypeOpenApi.string, format: FormatOpenApi.binary),
        ),
      );
      final json = media.toJson();
      expect(json['application/octet-stream'], isNotNull);
    });

    test('serializes textPlain', () {
      final media = GroupMediaOpenApi(
        textPlain: MediaOpenApi(schema: SchemaOpenApi(type: TypeOpenApi.string)),
      );
      final json = media.toJson();
      expect(json['text/plain'], isNotNull);
    });
  });

  group('RequestBodyOpenApi', () {
    test('serializes with required flag', () {
      final body = RequestBodyOpenApi(
        required: true,
        content: GroupMediaOpenApi(
          json: MediaOpenApi(schema: SchemaOpenApi(type: TypeOpenApi.object)),
        ),
      );
      final json = body.toJson();
      expect(json['required'], true);
      expect(json['content'], isNotNull);
    });
  });
}
