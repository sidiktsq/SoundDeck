import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/activity_model.dart';
import '../models/upload_job_model.dart';

class UploadService {
  final ApiClient _client = ApiClient();

  Future<Map<String, dynamic>> getUploads({String? status}) async {
    final response = await _client.dio.get(
      ApiConstants.uploads,
      queryParameters: {
        if (status != null && status != 'all') 'status': status,
      },
    );

    final List data = response.data['data'] ?? [];
    final quota = response.data['quota'] ?? {};

    return {
      'jobs': data.map((json) => UploadJobModel.fromJson(json)).toList(),
      'quota': quota,
    };
  }

  Future<UploadJobModel> submitUpload({
    required int audioFileId,
    int? audioAssetId,
    String? assetName,
    bool spatial3d = true,
  }) async {
    final response = await _client.dio.post(
      ApiConstants.uploads,
      data: {
        'audio_file_id': audioFileId,
        if (audioAssetId != null) 'audio_asset_id': audioAssetId,
        if (assetName != null) 'asset_name': assetName,
        'spatial_3d': spatial3d,
      },
    );

    return UploadJobModel.fromJson(response.data['data']);
  }

  Future<UploadJobModel> getUploadDetail(int id) async {
    final response = await _client.dio.get('${ApiConstants.uploads}/$id');
    return UploadJobModel.fromJson(response.data['data']);
  }

  Future<List<ActivityModel>> getActivities({String? category, String? date}) async {
    final response = await _client.dio.get(
      ApiConstants.activities,
      queryParameters: {
        if (category != null && category != 'all') 'category': category,
        if (date != null && date != 'all') 'date': date,
      },
    );

    final List data = response.data['data'] ?? [];
    return data.map((json) => ActivityModel.fromJson(json)).toList();
  }
}
