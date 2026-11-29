import 'dart:io';
import 'package:dio/dio.dart';
import '../core/constants/api_constants.dart';
import '../core/network/api_client.dart';
import '../models/audio_asset_model.dart';
import '../models/category_model.dart';

class AudioService {
  final ApiClient _client = ApiClient();

  Future<List<AudioAssetModel>> getAudios({
    String? search,
    dynamic categoryId,
    bool favoritesOnly = false,
    String sort = 'latest',
  }) async {
    final response = await _client.dio.get(
      ApiConstants.audios,
      queryParameters: {
        if (search != null && search.isNotEmpty) 'search': search,
        if (categoryId != null && categoryId != 'all') 'category_id': categoryId,
        if (favoritesOnly) 'favorites_only': true,
        'sort': sort,
      },
    );

    final List data = response.data['data'] ?? [];
    return data.map((json) => AudioAssetModel.fromJson(json)).toList();
  }

  Future<AudioAssetModel> uploadAudio({
    required File file,
    String? title,
    int? categoryId,
    String? description,
    String? robloxAssetId,
  }) async {
    final fileName = file.path.split(Platform.pathSeparator).last;
    final formData = FormData.fromMap({
      'audio': await MultipartFile.fromFile(file.path, filename: fileName),
      if (title != null) 'title': title,
      if (categoryId != null) 'category_id': categoryId,
      if (description != null) 'description': description,
      if (robloxAssetId != null) 'roblox_asset_id': robloxAssetId,
    });

    final response = await _client.dio.post(
      ApiConstants.audios,
      data: formData,
    );

    return AudioAssetModel.fromJson(response.data['data']);
  }

  Future<AudioAssetModel> getAudioDetail(int id) async {
    final response = await _client.dio.get('${ApiConstants.audios}/$id');
    return AudioAssetModel.fromJson(response.data['data']);
  }

  Future<void> deleteAudio(int id) async {
    await _client.dio.delete('${ApiConstants.audios}/$id');
  }

  Future<List<CategoryModel>> getCategories() async {
    final response = await _client.dio.get(ApiConstants.categories);
    final List data = response.data['data'] ?? [];
    return data.map((json) => CategoryModel.fromJson(json)).toList();
  }

  Future<List<AudioAssetModel>> getFavorites() async {
    final response = await _client.dio.get(ApiConstants.favorites);
    final List data = response.data['data'] ?? [];
    return data.map((json) => AudioAssetModel.fromJson(json)).toList();
  }

  Future<void> addFavorite(int audioAssetId) async {
    await _client.dio.post(
      ApiConstants.favorites,
      data: {'audio_asset_id': audioAssetId},
    );
  }

  Future<void> removeFavorite(int audioAssetId) async {
    await _client.dio.delete('${ApiConstants.favorites}/$audioAssetId');
  }

  Future<Map<String, dynamic>> getDashboardStats() async {
    final response = await _client.dio.get(ApiConstants.dashboardStats);
    return response.data;
  }
}
