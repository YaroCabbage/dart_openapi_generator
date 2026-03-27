# Dart OpenAPI Generator

Generate [OpenAPI 3.0](https://swagger.io/specification/v3/) specification files (JSON/YAML) from your Dart [shelf](https://pub.dev/packages/shelf) controllers using `build_runner`.

## Packages

| Package | Description |
|---------|-------------|
| [shelf_open_api_generator](shelf_packages/shelf_open_api_generator/) | The `build_runner` code generator that produces OpenAPI specs |
| [shelf_open_api](shelf_packages/shelf_open_api/) | Annotation classes (`@OpenApiFile`, `@OpenApiRouteHttp`, etc.) |
| [open_api_specification](shelf_packages/open_api_specification/) | OpenAPI 3.0 model classes (`SchemaOpenApi`, `OperationOpenApi`, etc.) |
| [shelf_routing](shelf_packages/shelf_routing/) | Typed routing for shelf |
| [shelf_routing_generator](shelf_packages/shelf_routing_generator/) | Routing code generator |

## Getting Started

### Use in your project

Add the dependencies to your `pubspec.yaml`:

```yaml
dependencies:
  shelf_open_api:
    git:
      url: https://github.com/YaroCabbage/dart_openapi_generator.git
      path: shelf_packages/shelf_open_api

dev_dependencies:
  build_runner: ^2.10.0
  shelf_open_api_generator:
    git:
      url: https://github.com/YaroCabbage/dart_openapi_generator.git
      path: shelf_packages/shelf_open_api_generator
```

You will also need the following dependency overrides for the local packages:

```yaml
dependency_overrides:
  open_api_specification:
    git:
      url: https://github.com/YaroCabbage/dart_openapi_generator.git
      path: shelf_packages/open_api_specification
  shelf_routing:
    git:
      url: https://github.com/YaroCabbage/dart_openapi_generator.git
      path: shelf_packages/shelf_routing
  shelf_routing_generator:
    git:
      url: https://github.com/YaroCabbage/dart_openapi_generator.git
      path: shelf_packages/shelf_routing_generator
```

Then run:

```bash
dart pub get
dart run build_runner build
```

Your generated OpenAPI spec will appear in the `public/` folder.

### Freezed support (optional)

If you use [freezed](https://pub.dev/packages/freezed), add:

```yaml
dependencies:
  freezed_annotation: ^3.0.0

dev_dependencies:
  freezed: ^3.0.0
```

The generator automatically detects `@Freezed`, `@FreezedUnionValue`, and `unionKey` configuration.

## Development

### Clone and setup

```bash
git clone https://github.com/YaroCabbage/dart_openapi_generator.git
cd dart_openapi_generator
dart pub get
```

This is a Dart [pub workspace](https://dart.dev/tools/pub/workspaces). Running `dart pub get` at the root resolves all packages locally.

### Run tests

```bash
cd shelf_packages/shelf_open_api_generator
dart test
```

Or use melos to run across all packages:

```bash
melos run test --no-select
```

### Available melos scripts

| Command | Description |
|---------|-------------|
| `melos run test --no-select` | Run tests in all packages |
| `melos run analyze --no-select` | Run `dart analyze` in all packages |
| `melos run format` | Format all Dart files |
| `melos run generate --no-select` | Run `build_runner` where needed |

### Project structure

```
dart_openapi_generator/
├── pubspec.yaml              # Dart workspace root
├── melos.yaml                # Monorepo scripts
└── shelf_packages/
    ├── open_api_specification/   # OpenAPI 3.0 model classes
    ├── shelf_open_api/           # Annotation classes
    ├── shelf_open_api_generator/ # The code generator (127 tests)
    ├── shelf_routing/            # Typed routing for shelf
    └── shelf_routing_generator/  # Routing code generator
```

## Features

- Request/response body schemas from Dart types
- Error responses with status codes (`responses: {400: ValidationError}`)
- `@Deprecated` detection on route methods
- Default values in schemas
- File uploads (`multipart/form-data`, binary)
- Full Freezed support (union types, `oneOf`, `discriminator`, generics)
- `json_serializable` integration (`@JsonKey`, `@JsonValue`)
- Documentation from doc comments (`summary`, `description`, `example`)
- Tags/groups, security schemes, server configuration
- JSON and YAML output formats

See the [shelf_open_api_generator README](shelf_packages/shelf_open_api_generator/README.md) for full documentation.

## Credits

This project is based on [shelf_open_api_generator](https://pub.dev/packages/shelf_open_api_generator) originally created by [BreX900](https://github.com/BreX900) as part of [mek-packages](https://github.com/BreX900/mek-packages).

## License

See [LICENSE](shelf_packages/shelf_open_api_generator/LICENSE).
