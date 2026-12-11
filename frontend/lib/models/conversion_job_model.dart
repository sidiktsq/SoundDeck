import 'audio_asset_model.dart';

class ConversionJobModel {
  final int id;
  final int userId;
  final int audioFileId;
  final String inputFormat;
  final String outputFormat;
  final String? outputPath;
  final double? speedFactor;
  final double? originalDuration;
  final double? bypassDuration;
  final int? outputFileSize;
  final int? sampleRate;
  final double? playbackSpeedNormal;
  final double? playbackSpeedUpbeat;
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
    this.speedFactor,
    this.originalDuration,
    this.bypassDuration,
    this.outputFileSize,
    this.sampleRate,
    this.playbackSpeedNormal,
    this.playbackSpeedUpbeat,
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
      speedFactor: json['speed_factor'] != null ? double.tryParse(json['speed_factor'].toString()) : null,
      originalDuration: json['original_duration'] != null ? double.tryParse(json['original_duration'].toString()) : null,
      bypassDuration: json['bypass_duration'] != null ? double.tryParse(json['bypass_duration'].toString()) : null,
      outputFileSize: json['output_file_size'] != null ? int.tryParse(json['output_file_size'].toString()) : null,
      sampleRate: json['sample_rate'] != null ? int.tryParse(json['sample_rate'].toString()) : null,
      playbackSpeedNormal: json['playback_speed_normal'] != null ? double.tryParse(json['playback_speed_normal'].toString()) : null,
      playbackSpeedUpbeat: json['playback_speed_upbeat'] != null ? double.tryParse(json['playback_speed_upbeat'].toString()) : null,
      status: json['status'] ?? 'pending',
      errorMessage: json['error_message'],
      audioFile: json['audio_file'] != null ? AudioFileModel.fromJson(json['audio_file']) : null,
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
    );
  }

  String get formattedOriginalDuration {
    if (originalDuration == null) return '00:00';
    final int totalSeconds = originalDuration!.toInt();
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedBypassDuration {
    if (bypassDuration == null) return '00:00';
    final int totalSeconds = bypassDuration!.toInt();
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String get formattedOutputFileSize {
    if (outputFileSize == null) return '0 B';
    if (outputFileSize! < 1024) return '$outputFileSize B';
    if (outputFileSize! < 1024 * 1024) return '${(outputFileSize! / 1024).toStringAsFixed(1)} KB';
    return '${(outputFileSize! / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  String get formattedSampleRate {
    if (sampleRate == null) return '48,000 Hz';
    final formatted = sampleRate.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]},',
    );
    return '$formatted Hz';
  }
}
