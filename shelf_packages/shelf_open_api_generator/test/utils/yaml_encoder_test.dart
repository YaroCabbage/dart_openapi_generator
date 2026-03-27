import 'package:open_api_specification/open_api_spec.dart';
import 'package:shelf_open_api_generator/src/dto/config.dart';
import 'package:shelf_open_api_generator/src/utils/yaml_encoder.dart';
import 'package:test/test.dart';

void main() {
  group('YamlEncoder', () {
    const encoder = YamlEncoder();

    group('simple key-value pairs', () {
      test('encodes string values', () {
        final result = encoder.convert({'name': 'hello'});
        expect(result, equals('name: hello'));
      });

      test('encodes integer values', () {
        final result = encoder.convert({'count': 42});
        expect(result, equals('count: 42'));
      });

      test('encodes double values', () {
        final result = encoder.convert({'ratio': 3.14});
        expect(result, equals('ratio: 3.14'));
      });

      test('encodes boolean true', () {
        final result = encoder.convert({'enabled': true});
        expect(result, equals('enabled: true'));
      });

      test('encodes boolean false', () {
        final result = encoder.convert({'enabled': false});
        expect(result, equals('enabled: false'));
      });

      test('encodes multiple key-value pairs', () {
        final result = encoder.convert({
          'name': 'app',
          'version': '1.0.0',
        });
        expect(result, equals('name: app\nversion: 1.0.0'));
      });
    });

    group('null values', () {
      test('omits null values entirely', () {
        final result = encoder.convert({'name': 'hello', 'description': null});
        expect(result, equals('name: hello\ndescription:'));
      });

      test('map with only null values produces keys with no values', () {
        final result = encoder.convert({'a': null, 'b': null});
        expect(result, equals('a:\nb:'));
      });
    });

    group('nested objects', () {
      test('encodes a nested map', () {
        final result = encoder.convert({
          'info': {
            'title': 'My API',
            'version': '1.0.0',
          },
        });
        expect(
          result,
          equals('info:\n'
              '  title: My API\n'
              '  version: 1.0.0'),
        );
      });

      test('encodes deeply nested maps', () {
        final result = encoder.convert({
          'a': {
            'b': {
              'c': 'deep',
            },
          },
        });
        expect(
          result,
          equals('a:\n'
              '  b:\n'
              '    c: deep'),
        );
      });
    });

    group('lists', () {
      test('encodes a list of strings', () {
        final result = encoder.convert({
          'tags': ['one', 'two', 'three'],
        });
        expect(
          result,
          equals('tags:\n'
              '  - one\n'
              '  - two\n'
              '  - three'),
        );
      });

      test('encodes a list of numbers', () {
        final result = encoder.convert({
          'values': [1, 2, 3],
        });
        expect(
          result,
          equals('values:\n'
              '  - 1\n'
              '  - 2\n'
              '  - 3'),
        );
      });

      test('encodes a list of maps', () {
        final result = encoder.convert({
          'servers': [
            {'url': 'http://localhost:8080'},
            {'url': 'https://api.example.com'},
          ],
        });
        // URLs contain special characters (://) so they get quoted
        expect(
          result,
          equals('servers:\n'
              '  - url: "http://localhost:8080"\n'
              '  - url: "https://api.example.com"'),
        );
      });

      test('encodes a list of maps with multiple keys', () {
        final result = encoder.convert({
          'servers': [
            {'url': 'http://localhost', 'description': 'Local'},
          ],
        });
        // URL contains :// so it gets quoted
        expect(
          result,
          equals('servers:\n'
              '  - url: "http://localhost"\n'
              '    description: Local'),
        );
      });
    });

    group('empty collections', () {
      test('encodes an empty map as { }', () {
        final result = encoder.convert({
          'metadata': <String, dynamic>{},
        });
        expect(result, equals('metadata: { }'));
      });

      test('encodes an empty list as [ ]', () {
        final result = encoder.convert({
          'items': <dynamic>[],
        });
        expect(result, equals('items: [ ]'));
      });
    });

    group('special characters in strings', () {
      test('wraps strings containing colon in quotes', () {
        final result = encoder.convert({'url': 'http://example.com'});
        // colon is a special character, so it should be quoted
        expect(result, contains('"'));
      });

      test('wraps strings containing special YAML characters in quotes', () {
        final result = encoder.convert({'value': 'a: b'});
        expect(result, equals('value: "a: b"'));
      });

      test('wraps strings that look like booleans in quotes', () {
        final result = encoder.convert({'value': 'true'});
        expect(result, equals('value: "true"'));
      });

      test('wraps strings that look like false in quotes', () {
        final result = encoder.convert({'value': 'false'});
        expect(result, equals('value: "false"'));
      });

      test('wraps strings that look like null in quotes', () {
        final result = encoder.convert({'value': 'null'});
        expect(result, equals('value: "null"'));
      });

      test('wraps strings that look like numbers in quotes', () {
        final result = encoder.convert({'value': '42'});
        expect(result, equals('value: "42"'));
      });

      test('wraps strings with hash character in quotes', () {
        final result = encoder.convert({'comment': 'a # b'});
        expect(result, equals('comment: "a # b"'));
      });

      test('escapes backslashes in strings', () {
        final result = encoder.convert({'path': r'C:\Users'});
        expect(result, contains(r'C:\\Users'));
      });

      test('escapes double quotes in strings', () {
        final result = encoder.convert({'text': 'say "hello"'});
        expect(result, contains(r'\"hello\"'));
      });
    });

    group('multiline strings', () {
      test('uses block scalar for strings with newlines', () {
        final result = encoder.convert({
          'description': 'line1\nline2\n',
        });
        // Should use | (literal block scalar with trailing newline)
        expect(result, contains('|'));
        expect(result, contains('line1'));
        expect(result, contains('line2'));
      });

      test('uses |- for strings with newlines but no trailing newline', () {
        final result = encoder.convert({
          'description': 'line1\nline2',
        });
        expect(result, contains('|-'));
      });

      test('does not use block scalar when disabled', () {
        const noBlockEncoder = YamlEncoder(shouldMultilineStringInBlock: false);
        final result = noBlockEncoder.convert({
          'description': 'line1\nline2',
        });
        expect(result, isNot(contains('|-')));
        expect(result, isNot(contains('|')));
        // Should use escaped \n instead
        expect(result, contains(r'\n'));
      });
    });

    group('custom indent', () {
      test('uses 4-space indent', () {
        const encoder4 = YamlEncoder(indent: 4);
        final result = encoder4.convert({
          'parent': {'child': 'value'},
        });
        expect(
          result,
          equals('parent:\n'
              '    child: value'),
        );
      });
    });

    group('toEncodable', () {
      test('uses toEncodable for custom objects', () {
        final encoder = YamlEncoder(
          toEncodable: (object) {
            if (object is DateTime) {
              return object.toIso8601String();
            }
            return object;
          },
        );
        final result = encoder.convert({
          'created': DateTime.utc(2025, 1, 15),
        });
        expect(result, contains('2025-01-15'));
      });
    });

    group('complex OpenAPI-like structure', () {
      test('encodes a realistic OpenAPI spec fragment', () {
        final result = encoder.convert({
          'openapi': '3.0.3',
          'info': {
            'title': 'Pet Store',
            'version': '1.0.0',
          },
          'paths': <String, dynamic>{},
          'servers': [
            {'url': 'http://localhost:8080'},
          ],
        });
        expect(result, contains('openapi: 3.0.3'));
        expect(result, contains('title: Pet Store'));
        expect(result, contains('version: 1.0.0'));
        expect(result, contains('paths: { }'));
      });
    });
  });

  group('Config', () {
    group('default values', () {
      test('creates config with defaults when given empty map', () {
        final config = Config.fromJson({});

        expect(config.info, isNull);
        expect(config.servers, hasLength(1));
        expect(config.servers.first.url, equals('http://localhost:8080'));
        expect(config.securitySchemes, isEmpty);
      });
    });

    group('fromJson with info', () {
      test('parses info field', () {
        final config = Config.fromJson({
          'info': {
            'title': 'My API',
            'version': '2.0.0',
          },
        });

        expect(config.info, isNotNull);
        expect(config.info!.title, equals('My API'));
        expect(config.info!.version, equals('2.0.0'));
        expect(config.info!.description, isNull);
      });

      test('parses info with all fields', () {
        final config = Config.fromJson({
          'info': {
            'title': 'Full API',
            'version': '3.0.0',
            'description': 'A complete API',
            'termsOfService': 'https://example.com/tos',
          },
        });

        expect(config.info!.title, equals('Full API'));
        expect(config.info!.version, equals('3.0.0'));
        expect(config.info!.description, equals('A complete API'));
        expect(config.info!.termsOfService, equals('https://example.com/tos'));
      });
    });

    group('fromJson with servers', () {
      test('parses custom servers list', () {
        final config = Config.fromJson({
          'servers': [
            {'url': 'https://api.example.com'},
            {'url': 'https://staging.example.com', 'description': 'Staging'},
          ],
        });

        expect(config.servers, hasLength(2));
        expect(config.servers[0].url, equals('https://api.example.com'));
        expect(config.servers[0].description, isNull);
        expect(config.servers[1].url, equals('https://staging.example.com'));
        expect(config.servers[1].description, equals('Staging'));
      });

      test('uses default server when servers key is absent', () {
        final config = Config.fromJson({});

        expect(config.servers, hasLength(1));
        expect(config.servers.first.url, equals('http://localhost:8080'));
      });
    });

    group('fromJson with securitySchemes', () {
      test('parses security_schemes with bearer auth', () {
        final config = Config.fromJson({
          'security_schemes': {
            'bearerAuth': {
              'type': 'http',
              'scheme': 'bearer',
            },
          },
        });

        expect(config.securitySchemes, hasLength(1));
        expect(config.securitySchemes.containsKey('bearerAuth'), isTrue);

        final scheme = config.securitySchemes['bearerAuth']!;
        expect(scheme.type, equals(SecuritySchemeTypeOpenApi.http));
        expect(scheme.scheme, equals(SecuritySchemeNameOpenApi.bearer));
      });

      test('parses security_schemes with apiKey', () {
        final config = Config.fromJson({
          'security_schemes': {
            'apiKey': {
              'type': 'apiKey',
              'name': 'X-API-Key',
              'in': 'header',
            },
          },
        });

        expect(config.securitySchemes, hasLength(1));
        final scheme = config.securitySchemes['apiKey']!;
        expect(scheme.type, equals(SecuritySchemeTypeOpenApi.apiKey));
        expect(scheme.name, equals('X-API-Key'));
        expect(scheme.in$, equals(SecuritySchemeInOpenApi.header));
      });

      test('uses empty map when security_schemes is absent', () {
        final config = Config.fromJson({});

        expect(config.securitySchemes, isEmpty);
      });
    });

    group('fromJson with all fields', () {
      test('parses a complete config', () {
        final config = Config.fromJson({
          'info': {
            'title': 'Complete API',
            'version': '1.0.0',
          },
          'servers': [
            {'url': 'https://api.example.com'},
          ],
          'security_schemes': {
            'bearer': {
              'type': 'http',
              'scheme': 'bearer',
              'bearerFormat': 'JWT',
            },
          },
        });

        expect(config.info, isNotNull);
        expect(config.info!.title, equals('Complete API'));
        expect(config.servers, hasLength(1));
        expect(config.servers.first.url, equals('https://api.example.com'));
        expect(config.securitySchemes, hasLength(1));
        expect(
          config.securitySchemes['bearer']!.bearerFormat,
          equals('JWT'),
        );
      });
    });

    group('Config constructor', () {
      test('creates with default values', () {
        const config = Config();

        expect(config.info, isNull);
        expect(config.servers, hasLength(1));
        expect(config.servers.first.url, equals('http://localhost:8080'));
        expect(config.securitySchemes, isEmpty);
      });

      test('creates with custom values', () {
        const config = Config(
          info: InfoOpenApi(title: 'Test', version: '1.0.0'),
          servers: [ServerOpenApi(url: 'https://custom.example.com')],
          securitySchemes: {},
        );

        expect(config.info!.title, equals('Test'));
        expect(config.servers.first.url, equals('https://custom.example.com'));
      });
    });
  });
}
