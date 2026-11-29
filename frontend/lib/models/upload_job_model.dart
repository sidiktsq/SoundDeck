import 'audio_asset_model.dart';

class UploadJobModel {
  final int id;
  final int userId;
  final int audioFileId;
  final int? audioAssetId;
  final String? providerRequestId;
  final String status;
  final String? errorMessage;
  final AudioFileModel? audioFile;
  final AudioAssetModel? audioAsset;
  final DateTime? createdAt;

  UploadJobModel({
    required this.id,
    required this.userId,
    required this.audioFileId,
    this.audioAssetId,
    this.providerRequestId,
    required this.status,
    this.errorMessage,
    this.audioFile,
    this.audioAsset,
    this.createdAt,
  });

  factory UploadJobModel.fromJson(Map<String, dynamic> json) {
    return UploadJobModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      audioFileId: json['audio_file_id'] is int ? json['audio_file_id'] : int.parse(json['audio_file_id'].toString()),
      audioAssetId: json['audio_asset_id'] != null ? int.tryParse(json['audio_asset_id'].toString()) : null,
      providerRequestId: json['provider_request_id'],
      status: json['status'] ?? 'pending',
      errorMessage: json['error_message'],
      audioFile: json['audio_file'] != null ? AudioFileModel.fromJson(json['audio_file']) : null,
      audioAsset: json['audio_asset'] != null ? AudioAssetModel.fromJson(json['audio_asset']) : null,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }
}
