import 'package:shelf_open_api_generator/src/utils/doc.dart';
import 'package:test/test.dart';

// These functions mirror the private implementations in schemas_registry.dart.
// They are duplicated here for unit testing purposes.

(bool, Object?) parseDefaultValue(String? defaultValueCode) {
  if (defaultValueCode == null) return (false, null);
  if (defaultValueCode == 'null') return (false, null);
  if (defaultValueCode == 'true') return (true, true);
  if (defaultValueCode == 'false') return (true, false);

  final asInt = int.tryParse(defaultValueCode);
  if (asInt != null) return (true, asInt);

  final asDouble = double.tryParse(defaultValueCode);
  if (asDouble != null) return (true, asDouble);

  if ((defaultValueCode.startsWith("'") && defaultValueCode.endsWith("'")) ||
      (defaultValueCode.startsWith('"') && defaultValueCode.endsWith('"'))) {
    final inner = defaultValueCode.substring(1, defaultValueCode.length - 1);
    return (true, inner);
  }

  return (false, null);
}

String transformUnionCase(String name, String unionCase) {
  switch (unionCase) {
    case 'none':
      return name;
    case 'kebab':
      return name
          .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '-${m[0]!.toLowerCase()}')
          .replaceFirst(RegExp(r'^-'), '');
    case 'pascal':
      return name[0].toUpperCase() + name.substring(1);
    case 'snake':
      return name
          .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')
          .replaceFirst(RegExp(r'^_'), '');
    case 'screamingSnake':
      return name
          .replaceAllMapped(RegExp(r'[A-Z]'), (m) => '_${m[0]!.toLowerCase()}')
          .replaceFirst(RegExp(r'^_'), '')
          .toUpperCase();
    default:
      return name;
  }
}

void main() {
  group('parseDefaultValue', () {
    test('returns (false, null) for null input', () {
      expect(parseDefaultValue(null), (false, null));
    });

    test('returns (false, null) for "null" string', () {
      expect(parseDefaultValue('null'), (false, null));
    });

    test('parses true boolean', () {
      expect(parseDefaultValue('true'), (true, true));
    });

    test('parses false boolean', () {
      expect(parseDefaultValue('false'), (true, false));
    });

    test('parses integer', () {
      expect(parseDefaultValue('42'), (true, 42));
    });

    test('parses negative integer', () {
      expect(parseDefaultValue('-1'), (true, -1));
    });

    test('parses zero', () {
      expect(parseDefaultValue('0'), (true, 0));
    });

    test('parses double', () {
      expect(parseDefaultValue('3.14'), (true, 3.14));
    });

    test('parses single-quoted string', () {
      expect(parseDefaultValue("'hello'"), (true, 'hello'));
    });

    test('parses double-quoted string', () {
      expect(parseDefaultValue('"world"'), (true, 'world'));
    });

    test('parses empty single-quoted string', () {
      expect(parseDefaultValue("''"), (true, ''));
    });

    test('returns (false, null) for complex expression', () {
      expect(parseDefaultValue('const []'), (false, null));
    });

    test('returns (false, null) for enum value', () {
      expect(parseDefaultValue('MyEnum.value'), (false, null));
    });

    test('returns (false, null) for constructor call', () {
      expect(parseDefaultValue('const Foo()'), (false, null));
    });
  });

  group('transformUnionCase', () {
    test('none preserves name', () {
      expect(transformUnionCase('myConstructor', 'none'), 'myConstructor');
    });

    test('kebab converts camelCase', () {
      expect(transformUnionCase('messageCreated', 'kebab'), 'message-created');
    });

    test('kebab with single word', () {
      expect(transformUnionCase('message', 'kebab'), 'message');
    });

    test('pascal capitalizes first letter', () {
      expect(transformUnionCase('messageCreated', 'pascal'), 'MessageCreated');
    });

    test('pascal with already capitalized', () {
      expect(transformUnionCase('Message', 'pascal'), 'Message');
    });

    test('snake converts camelCase', () {
      expect(transformUnionCase('messageCreated', 'snake'), 'message_created');
    });

    test('snake with single word', () {
      expect(transformUnionCase('message', 'snake'), 'message');
    });

    test('screamingSnake converts camelCase', () {
      expect(transformUnionCase('messageCreated', 'screamingSnake'), 'MESSAGE_CREATED');
    });

    test('screamingSnake with single word', () {
      expect(transformUnionCase('message', 'screamingSnake'), 'MESSAGE');
    });

    test('unknown case returns name unchanged', () {
      expect(transformUnionCase('myName', 'unknown'), 'myName');
    });

    test('kebab with multiple uppercase', () {
      expect(transformUnionCase('myLongConstructorName', 'kebab'), 'my-long-constructor-name');
    });

    test('snake with multiple uppercase', () {
      expect(transformUnionCase('myLongConstructorName', 'snake'), 'my_long_constructor_name');
    });
  });

  group('Doc', () {
    test('Doc.none has all null fields', () {
      expect(Doc.none.summary, null);
      expect(Doc.none.description, null);
      expect(Doc.none.example, null);
    });

    test('parses summary only', () {
      final doc = Doc.from('/// Summary line');
      expect(doc.summary, 'Summary line');
      expect(doc.description, null);
    });

    test('parses summary and description', () {
      final doc = Doc.from('/// Summary\n///\n/// Description text');
      expect(doc.summary, 'Summary');
      expect(doc.description, 'Description text');
    });

    test('parses example from backticks', () {
      final doc = Doc.from('/// Summary\n///\n/// `example_value`');
      expect(doc.example, 'example_value');
    });

    test('summaryAndDescription combines both', () {
      final doc = Doc.from('/// Summary\n///\n/// Description');
      expect(doc.summaryAndDescription, 'Summary\nDescription');
    });

    test('summaryAndDescription returns summary if no description', () {
      final doc = Doc.from('/// Just summary');
      expect(doc.summaryAndDescription, 'Just summary');
    });

    test('clean returns null for empty doc', () {
      expect(Doc.clean('///'), null);
    });

    test('clean returns text for non-empty doc', () {
      expect(Doc.clean('/// Hello'), 'Hello');
    });

    test('clean trims leading/trailing empty lines', () {
      expect(Doc.clean('///\n/// Hello\n///'), 'Hello');
    });
  });
}
