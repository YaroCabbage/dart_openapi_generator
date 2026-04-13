import 'dart:typed_data';

import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:build/build.dart';
import 'package:collection/collection.dart';
import 'package:open_api_specification/open_api_spec.dart';
import 'package:shelf_open_api_generator/src/utils/doc.dart';
import 'package:shelf_open_api_generator/src/utils/json_annotation.dart';
import 'package:shelf_open_api_generator/src/utils/utils.dart';
import 'package:source_gen/source_gen.dart';

class SchemasRegistry {
  final Map<String, Set<DartType>> _schemas = {};

  RefOr<SchemaOpenApi> tryRegister({
    bool isBidirectional = true,
    Doc doc = Doc.none,
    required DartType dartType,
  }) {
    return _SchemaResolver(
      object: true,
      iterables: true,
      isBidirectional: isBidirectional,
      registry: this,
    ).resolve(dartType: dartType, doc: doc);
  }

  RefOr<SchemaOpenApi>? tryRegisterV2({
    bool object = true,
    bool iterables = true,
    bool isBidirectional = true,
    Doc doc = Doc.none,
    required DartType? dartType,
  }) {
    if (dartType == null) return null;
    try {
      return _SchemaResolver(
        object: object,
        iterables: iterables,
        isBidirectional: isBidirectional,
        registry: this,
      ).resolve(dartType: dartType, doc: doc);
    } on _UnsupportedRegistrationType {
      return null;
    }
  }

  void _checkRegistration({required DartType dartType, required String name}) {
    final prevDartTypes = _schemas[name];

    if (prevDartTypes == null) {
      _schemas[name] = {dartType};
    } else if (!prevDartTypes.contains(dartType)) {
      log.warning(
        'Already exist $name component schema with different type!\n'
        '$prevDartTypes | $dartType',
      );
      _schemas[name] = {...prevDartTypes, dartType};
    }
  }
}

class _SchemaResolver {
  static final _dateTimeType = TypeChecker.typeNamed(DateTime, inSdk: true);
  static final _uriType = TypeChecker.typeNamed(Uri, inSdk: true);
  static final _uint8ListType = TypeChecker.typeNamed(Uint8List, inSdk: true);
  static final _freezedChecker =
      TypeChecker.typeNamedLiterally('Freezed', inPackage: 'freezed_annotation');
  static final _freezedUnionValueChecker =
      TypeChecker.typeNamedLiterally('FreezedUnionValue', inPackage: 'freezed_annotation');

  final bool object;
  final bool iterables;
  final bool isBidirectional;
  final SchemasRegistry registry;

  _SchemaResolver({
    required this.object,
    required this.iterables,
    required this.isBidirectional,
    required this.registry,
  });

  RefOr<SchemaOpenApi> resolve({Doc doc = Doc.none, required DartType dartType}) {
    final element = dartType.element;

    final schemaNameForCache = _schemaNameFor(dartType);
    if (schemaNameForCache != null &&
        (registry._schemas[schemaNameForCache]?.contains(dartType) ?? false)) {
      return RefOpenApi('#/components/schemas/$schemaNameForCache', (_) {
        throw UnsupportedError('');
      });
    }

    final description = doc.summaryAndDescription;
    final example = doc.example;

    if (element is EnumElement) {
      registry._checkRegistration(dartType: dartType, name: element.requireName);

      final doc = Doc.from(element.documentationComment);
      final values = element.constants.map((field) {
        return JsonAnnotation.getEnumValue(element, field);
      }).toList();

      return SchemaOpenApi(
        title: element.requireName,
        description: doc.summaryAndDescription,
        example: doc.example,
        type: switch (values) {
          List<int>() => TypeOpenApi.integer,
          List<num>() => TypeOpenApi.number,
          _ => TypeOpenApi.string,
        },
        enum$: values,
      );
    }

    if (dartType.isDartCoreObject) {
      return SchemaOpenApi(
        description: description ?? 'Support any json value type.',
        example: example,
      );
    } else if (dartType.isDartCoreBool) {
      return SchemaOpenApi(description: description, example: example, type: TypeOpenApi.boolean);
    } else if (dartType.isDartCoreNum || dartType.isDartCoreDouble) {
      return SchemaOpenApi(
        description: description,
        example: example,
        type: TypeOpenApi.number,
        format: dartType.isDartCoreDouble ? FormatOpenApi.double : null,
      );
    } else if (dartType.isDartCoreInt) {
      return SchemaOpenApi(
        description: description,
        example: example,
        type: TypeOpenApi.integer,
        format: FormatOpenApi.int64,
      );
    } else if (dartType.isDartCoreString ||
        _uriType.isAssignableFromType(dartType) ||
        _dateTimeType.isAssignableFromType(dartType)) {
      return SchemaOpenApi(
        description: description,
        example: example,
        type: TypeOpenApi.string,
        format: _dateTimeType.isAssignableFromType(dartType)
            ? FormatOpenApi.dateTime
            : (_uriType.isAssignableFromType(dartType) ? FormatOpenApi.uri : null),
      );
    }

    // Detect Uint8List or List<int> as binary file upload types
    if (_uint8ListType.isAssignableFromType(dartType)) {
      return SchemaOpenApi(
        description: description,
        example: example,
        type: TypeOpenApi.string,
        format: FormatOpenApi.binary,
      );
    }
    if (dartType.isDartCoreList) {
      final typeArgument = (dartType as ParameterizedType).typeArguments.single;
      if (typeArgument.isDartCoreInt) {
        return SchemaOpenApi(
          description: description,
          example: example,
          type: TypeOpenApi.string,
          format: FormatOpenApi.binary,
        );
      }
    }

    if (!iterables) throw _UnsupportedRegistrationType();
    if (dartType.isDartCoreIterable || dartType.isDartCoreList) {
      final typeArgument = (dartType as ParameterizedType).typeArguments.single;

      return SchemaOpenApi(
        description: description,
        example: example,
        type: TypeOpenApi.array,
        items: resolve(doc: Doc.none, dartType: typeArgument),
      );
    }

    if (!object) throw _UnsupportedRegistrationType();
    if (dartType.isDartCoreMap) {
      final typeArguments = (dartType as ParameterizedType).typeArguments;

      if (!typeArguments[0].isDartCoreString) {
        throw StateError('Invalid map type. The key type must be a `String` type.');
      }

      return SchemaOpenApi(
        description: description,
        example: example,
        type: TypeOpenApi.object,
        additionalProperties: resolve(dartType: typeArguments[1]),
      );
    } else if (element is ClassElement) {
      // Check if this is a union type (e.g. Freezed sealed class) with no unnamed constructor
      // but with named factory constructors redirecting to subtypes
      if (element.unnamedConstructor == null) {
        return _resolveUnionType(dartType: dartType, element: element, doc: doc);
      }

      // Build type argument substitution map for generic classes
      // e.g. for Paginated<MessageDto>, maps {T: MessageDto}
      final typeSubstitution = _buildTypeSubstitution(dartType, element);

      // Generate a unique schema name incorporating type arguments
      // e.g. Paginated<MessageDto> -> PaginatedMessageDto
      final schemaName = typeSubstitution.isEmpty
          ? element.requireName
          : '${element.requireName}${typeSubstitution.values.map((t) => t.element?.name ?? 'Unknown').join('')}';

      final classDoc = Doc.from(element.documentationComment);
      final parameters = element.requireUnnamedConstructor.formalParameters;
      final fields = element.getters;
      final names = <String, String>{
        for (final e in parameters)
          if (JsonAnnotation.getFieldName(e) case final name?) e.requireName: name,
        for (final e in element.fields)
          if (JsonAnnotation.getFieldName(e) case final name?) e.requireName: name,
        for (final e in fields)
          if (JsonAnnotation.getFieldName(e) case final name?) e.requireName: name,
      };

      final List<_ClassProperty> properties;

      if (isBidirectional) {
        final parameters = element.requireUnnamedConstructor.formalParameters;

        properties = parameters.map((e) {
          final resolvedType = _substituteType(e.type, typeSubstitution);
          final (hasDefault, defaultValue) =
              e.hasDefaultValue ? _parseDefaultValue(e.defaultValueCode) : (false, null);
          return _ClassProperty(
            isRequired: resolvedType.nullabilitySuffix == NullabilitySuffix.none && !e.hasDefaultValue,
            name: e.requireName,
            type: resolvedType,
            hasDefault: hasDefault,
            defaultValue: defaultValue,
          );
        }).toList();
      } else {
        properties = element.getters.map((e) {
          final resolvedType = _substituteType(e.returnType, typeSubstitution);
          return _ClassProperty(
            isRequired: resolvedType.nullabilitySuffix == NullabilitySuffix.none,
            name: e.requireName,
            type: resolvedType,
          );
        }).toList();
      }

      registry._checkRegistration(dartType: dartType, name: schemaName);

      return SchemaOpenApi(
        title: schemaName,
        type: TypeOpenApi.object,
        description: classDoc.summaryAndDescription,
        example: classDoc.example,
        format: null,
        required: properties
            .where((e) => e.isRequired)
            .map((e) => names[e.name] ?? e.name)
            .toList(),
        properties: {
          for (final property in properties)
            names[property.name] ?? property.name: _resolveWithDefault(
              schema: resolve(
                doc: Doc.from(
                  (element.fields.firstWhereOrNull((e) => e.name == property.name)
                          ?? element.getters
                              .firstWhereOrNull((e) => e.name == property.name))
                      ?.documentationComment,
                ),
                dartType: property.type,
              ),
              property: property,
            ),
        },
      );
    }

    log.warning('I cant create $dartType component schema!');
    return SchemaOpenApi(description: 'Unknown value type.');
  }

  /// Returns a unique schema name for a DartType, incorporating type arguments
  /// for parameterized types (e.g. `Paginated<MessageDto>` -> `PaginatedMessageDto`).
  String? _schemaNameFor(DartType dartType) {
    final element = dartType.element;
    if (element == null) return null;
    if (dartType is ParameterizedType && dartType.typeArguments.isNotEmpty) {
      final suffix = dartType.typeArguments.map((t) => t.element?.name ?? 'Unknown').join('');
      return '${element.requireName}$suffix';
    }
    return element.requireName;
  }

  /// Builds a substitution map from type parameter names to concrete type arguments.
  Map<String, DartType> _buildTypeSubstitution(DartType dartType, ClassElement element) {
    final typeSubstitution = <String, DartType>{};
    if (dartType is ParameterizedType && element.typeParameters.isNotEmpty) {
      final typeArgs = dartType.typeArguments;
      for (var i = 0; i < element.typeParameters.length && i < typeArgs.length; i++) {
        typeSubstitution[element.typeParameters[i].name!] = typeArgs[i];
      }
    }
    return typeSubstitution;
  }

  /// Substitutes type parameters with their concrete types.
  /// For example, given `T` and substitution `{T: MessageDto}`, returns `MessageDto`.
  /// For parameterized types like `List<T>`, recursively substitutes type arguments.
  DartType _substituteType(DartType type, Map<String, DartType> substitution) {
    if (substitution.isEmpty) return type;
    final element = type.element;
    if (element is TypeParameterElement && substitution.containsKey(element.name)) {
      return substitution[element.name]!;
    }
    return type;
  }

  RefOr<SchemaOpenApi> _resolveUnionType({
    required DartType dartType,
    required ClassElement element,
    required Doc doc,
  }) {
    final description = doc.summaryAndDescription;

    // Find named factory constructors that redirect to subtypes
    final factories = element.constructors.where((c) {
      return c.isFactory && (c.name?.isNotEmpty ?? false) && c.redirectedConstructor != null;
    }).toList();

    if (factories.isEmpty) {
      log.warning(
          'Cannot create schema for ${element.requireName}: no unnamed constructor and no redirecting factories');
      return SchemaOpenApi(description: 'Unknown value type.');
    }

    registry._checkRegistration(dartType: dartType, name: element.requireName);

    // Read @Freezed annotation for unionKey and unionValueCase
    String unionKey = 'runtimeType'; // Freezed default
    String Function(String factoryName) transformValue = (name) => name; // default: no transform

    final freezedAnnotation = _freezedChecker.firstAnnotationOf(element);
    if (freezedAnnotation != null) {
      final reader = ConstantReader(freezedAnnotation);
      unionKey = reader.peek('unionKey')?.stringValue ?? 'runtimeType';

      final unionValueCase = reader.peek('unionValueCase')?.objectValue.variable?.name;
      if (unionValueCase != null) {
        transformValue = (name) => _transformUnionCase(name, unionValueCase);
      }
    }

    // Resolve each variant as its own schema
    final variants = <RefOr<SchemaOpenApi>>[];
    final discriminatorMapping = <String, String>{};

    for (final factory in factories) {
      final redirected = factory.redirectedConstructor;
      if (redirected == null) continue;

      final variantElement = redirected.enclosingElement as ClassElement;
      final variantType = variantElement.thisType;

      // Register and resolve the variant class
      final variantSchema =
          resolve(dartType: variantType, doc: Doc.from(variantElement.documentationComment));
      variants.add(variantSchema);

      // Check for @FreezedUnionValue('custom') on this factory
      String discriminatorValue;
      final unionValueAnnotation = _freezedUnionValueChecker.firstAnnotationOf(factory);
      if (unionValueAnnotation != null) {
        discriminatorValue =
            ConstantReader(unionValueAnnotation).peek('value')?.stringValue ?? transformValue(factory.name!);
      } else {
        discriminatorValue = transformValue(factory.name!);
      }

      discriminatorMapping[discriminatorValue] = '#/components/schemas/${variantElement.requireName}';
    }

    return SchemaOpenApi(
      title: element.requireName,
      description: description ?? Doc.from(element.documentationComment).summaryAndDescription,
      oneOf: variants,
      discriminator: DiscriminatorOpenApi(
        propertyName: unionKey,
        mapping: discriminatorMapping,
      ),
    );
  }

  RefOr<SchemaOpenApi> _resolveWithDefault({
    required RefOr<SchemaOpenApi> schema,
    required _ClassProperty property,
  }) {
    if (!property.hasDefault) return schema;

    // Only inline schemas can carry a default value; refs cannot.
    if (schema is SchemaOpenApi) {
      return SchemaOpenApi(
        title: schema.title,
        description: schema.description,
        example: schema.example,
        type: schema.type,
        format: schema.format,
        enum$: schema.enum$,
        items: schema.items,
        properties: schema.properties,
        additionalProperties: schema.additionalProperties,
        allOf: schema.allOf,
        required: schema.required,
        nullable: schema.nullable,
        uniqueItems: schema.uniqueItems,
        default$: property.defaultValue,
      );
    }
    return schema;
  }
}

class _ClassProperty {
  final bool isRequired;
  final DartType type;
  final String name;
  final Object? defaultValue;
  final bool hasDefault;

  const _ClassProperty({
    required this.isRequired,
    required this.type,
    required this.name,
    this.defaultValue,
    this.hasDefault = false,
  });
}

/// Attempts to parse a simple literal default value from [defaultValueCode].
/// Returns a record of (parsed, value) where [parsed] is true if the code
/// represents a simple literal (bool, int, double, string, null).
(bool, Object?) _parseDefaultValue(String? defaultValueCode) {
  if (defaultValueCode == null) return (false, null);

  // null literal
  if (defaultValueCode == 'null') return (false, null);

  // bool literals
  if (defaultValueCode == 'true') return (true, true);
  if (defaultValueCode == 'false') return (true, false);

  // int literal
  final asInt = int.tryParse(defaultValueCode);
  if (asInt != null) return (true, asInt);

  // double literal
  final asDouble = double.tryParse(defaultValueCode);
  if (asDouble != null) return (true, asDouble);

  // string literal (single or double quoted)
  if ((defaultValueCode.startsWith("'") && defaultValueCode.endsWith("'")) ||
      (defaultValueCode.startsWith('"') && defaultValueCode.endsWith('"'))) {
    final inner = defaultValueCode.substring(1, defaultValueCode.length - 1);
    return (true, inner);
  }

  // Complex expression - skip
  return (false, null);
}

/// Transforms a factory constructor name according to the given [unionCase].
///
/// Supports the Freezed union case values:
/// - `none`: no transformation (default)
/// - `kebab`: camelCase -> kebab-case
/// - `pascal`: camelCase -> PascalCase
/// - `snake`: camelCase -> snake_case
/// - `screamingSnake`: camelCase -> SCREAMING_SNAKE_CASE
String _transformUnionCase(String name, String unionCase) {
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

class _UnsupportedRegistrationType implements Exception {}
