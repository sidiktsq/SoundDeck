import 'audio_asset_model.dart';

class ConversionJobModel {
  final int id;
  final int userId;
  final int audioFileId;
  final String inputFormat;
  final String outputFormat;
  final String? outputPath;
  final String status;
  final String? errorMessage;
  final AudioFileModel? audioFile;
  final DateTime? createdAt;

  ConversionJobModel({
    required this.id,
    required this.userId,
    required this.audioFileId,
    required this.inputFormat,
    required this.outputFormat,
    this.outputPath,
    required this.status,
    this.errorMessage,
    this.audioFile,
    this.createdAt,
  });

  factory ConversionJobModel.fromJson(Map<String, dynamic> json) {
    return ConversionJobModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      audioFileId: json['audio_file_id'] is int ? json['audio_file_id'] : int.parse(json['audio_file_id'].toString()),
      inputFormat: json['input_format'] ?? '',
      outputFormat: json['output_format'] ?? '',
      outputPath: json['output_path'],
      status: json['status'] ?? 'pending',
      errorMessage: json['error_message'],
      audioFile: json['audio_file'] != null ? AudioFileModel.fromJson(json['audio_file']) : null,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }
}
