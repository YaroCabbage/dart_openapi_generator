import 'dart:typed_data';

import 'package:json_annotation/json_annotation.dart';

part 'file_dto.g.dart';

/// Metadata about an uploaded file
@JsonSerializable(createFactory: false)
class FileDto {
  final String id;
  final String name;
  final String mimeType;
  final int sizeBytes;
  final Uri downloadUrl;
  final DateTime uploadedAt;

  const FileDto({
    required this.id,
    required this.name,
    required this.mimeType,
    required this.sizeBytes,
    required this.downloadUrl,
    required this.uploadedAt,
  });

  Map<String, dynamic> toJson() => _$FileDtoToJson(this);
}

/// Upload request with binary file data
@JsonSerializable(createToJson: false)
class FileUploadDto {
  final String name;
  final String? description;
  final Uint8List data;

  const FileUploadDto({
    required this.name,
    this.description,
    required this.data,
  });

  factory FileUploadDto.fromJson(Map<String, dynamic> json) => _$FileUploadDtoFromJson(json);
}
