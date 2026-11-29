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

  Future<Map<String, dynamic>> convertAudio({
    required int audioFileId,
    required String outputFormat,
    String? bitrate,
    String? sampleRate,
    String? channels,
    bool normalize = false,
  }) async {
    final response = await _client.dio.post(
      ApiConstants.conversions,
      data: {
        'audio_file_id': audioFileId,
        'output_format': outputFormat,
        if (bitrate != null) 'bitrate': bitrate,
        if (sampleRate != null) 'sample_rate': sampleRate,
        if (channels != null) 'channels': channels,
        'normalize': normalize,
      },
    );

    return {
      'job': ConversionJobModel.fromJson(response.data['data']),
      'converted_asset': response.data['converted_asset'] != null
          ? AudioAssetModel.fromJson(response.data['converted_asset'])
          : null,
    };
  }

  Future<ConversionJobModel> getConversionDetail(int id) async {
    final response = await _client.dio.get('${ApiConstants.conversions}/$id');
    return ConversionJobModel.fromJson(response.data['data']);
  }
}
