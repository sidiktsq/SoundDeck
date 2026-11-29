import 'category_model.dart';

class AudioFileModel {
  final int id;
  final String originalName;
  final String storagePath;
  final String mimeType;
  final int fileSize;
  final double? duration;

  AudioFileModel({
    required this.id,
    required this.originalName,
    required this.storagePath,
    required this.mimeType,
    required this.fileSize,
    this.duration,
  });

  factory AudioFileModel.fromJson(Map<String, dynamic> json) {
    return AudioFileModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      originalName: json['original_name'] ?? '',
      storagePath: json['storage_path'] ?? '',
      mimeType: json['mime_type'] ?? '',
      fileSize: json['file_size'] is int ? json['file_size'] : int.tryParse(json['file_size'].toString()) ?? 0,
      duration: json['duration'] != null ? double.tryParse(json['duration'].toString()) : null,
    );
  }

  String get formattedSize {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  String get formattedDuration {
    if (duration == null) return '00:00';
    final int totalSeconds = duration!.toInt();
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }
}

class AudioAssetModel {
  final int id;
  final int userId;
  final int? audioFileId;
  final int? categoryId;
  final String title;
  final String? description;
  final String? robloxAssetId;
  final String permissionStatus;
  final AudioFileModel? audioFile;
  final CategoryModel? category;
  final bool isFavorite;
  final String? audioUrl;
  final DateTime? createdAt;

  AudioAssetModel({
    required this.id,
    required this.userId,
    this.audioFileId,
    this.categoryId,
    required this.title,
    this.description,
    this.robloxAssetId,
    this.permissionStatus = 'self_owned',
    this.audioFile,
    this.category,
    this.isFavorite = false,
    this.audioUrl,
    this.createdAt,
  });

  factory AudioAssetModel.fromJson(Map<String, dynamic> json) {
    return AudioAssetModel(
      id: json['id'] is int ? json['id'] : int.parse(json['id'].toString()),
      userId: json['user_id'] is int ? json['user_id'] : int.parse(json['user_id'].toString()),
      audioFileId: json['audio_file_id'] != null ? int.tryParse(json['audio_file_id'].toString()) : null,
      categoryId: json['category_id'] != null ? int.tryParse(json['category_id'].toString()) : null,
      title: json['title'] ?? '',
      description: json['description'],
      robloxAssetId: json['roblox_asset_id'],
      permissionStatus: json['permission_status'] ?? 'self_owned',
      audioFile: json['audio_file'] != null ? AudioFileModel.fromJson(json['audio_file']) : null,
      category: json['category'] != null ? CategoryModel.fromJson(json['category']) : null,
      isFavorite: json['is_favorite'] == true,
      audioUrl: json['audio_url'],
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  AudioAssetModel copyWith({bool? isFavorite, String? robloxAssetId}) {
    return AudioAssetModel(
      id: id,
      userId: userId,
      audioFileId: audioFileId,
      categoryId: categoryId,
      title: title,
      description: description,
      robloxAssetId: robloxAssetId ?? this.robloxAssetId,
      permissionStatus: permissionStatus,
      audioFile: audioFile,
      category: category,
      isFavorite: isFavorite ?? this.isFavorite,
      audioUrl: audioUrl,
      createdAt: createdAt,
    );
  }
}
