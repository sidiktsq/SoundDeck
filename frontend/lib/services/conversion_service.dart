import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/audio_asset_model.dart';
import '../models/conversion_job_model.dart';

class ConversionService {
  final ApiClient _client = ApiClient();

  Future<List<ConversionJobModel>> getConversions() async {
    final response = await _client.dio.get(ApiConstants.conversions);
    final List data = response.data['data'] ?? [];
    return data.map((json) => ConversionJobModel.fromJson(json)).toList();
  }

  /// Initiate a Roblox bypass conversion.
  ///
  /// [speedFactor] — how much to speed up (1.5x to 4.0x, default 2.5x).
  /// The backend calculates PlaybackSpeed = 1/speedFactor for Roblox Studio.
  Future<Map<String, dynamic>> convertAudio({
    required int audioFileId,
    double speedFactor = 2.5,
    String outputFormat = 'mp3',
  }) async {
    final response = await _client.dio.post(
      ApiConstants.conversions,
      data: {
        'audio_file_id': audioFileId,
        'speed_factor': speedFactor,
        'output_format': outputFormat,
      },
    );

    return {
      'job': ConversionJobModel.fromJson(response.data['data']),
      'converted_asset': response.data['converted_asset'] != null
          ? AudioAssetModel.fromJson(response.data['converted_asset'])
          : null,
      'bypass_info': response.data['bypass_info'],
    };
  }

  Future<ConversionJobModel> getConversionDetail(int id) async {
    final response = await _client.dio.get('${ApiConstants.conversions}/$id');
    return ConversionJobModel.fromJson(response.data['data']);
  }
}
