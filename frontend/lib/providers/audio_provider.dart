import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/audio_asset_model.dart';
import '../models/category_model.dart';
import '../services/audio_service.dart';

final audioServiceProvider = Provider<AudioService>((ref) => AudioService());

class AudioLibraryState {
  final List<AudioAssetModel> audios;
  final List<CategoryModel> categories;
  final dynamic selectedCategoryId;
  final String searchQuery;
  final String sortBy;
  final bool isLoading;
  final String? errorMessage;
  final Map<String, dynamic>? dashboardStats;

  AudioLibraryState({
    this.audios = const [],
    this.categories = const [],
    this.selectedCategoryId = 'all',
    this.searchQuery = '',
    this.sortBy = 'latest',
    this.isLoading = false,
    this.errorMessage,
    this.dashboardStats,
  });

  AudioLibraryState copyWith({
    List<AudioAssetModel>? audios,
    List<CategoryModel>? categories,
    dynamic selectedCategoryId,
    String? searchQuery,
    String? sortBy,
    bool? isLoading,
    String? errorMessage,
    Map<String, dynamic>? dashboardStats,
  }) {
    return AudioLibraryState(
      audios: audios ?? this.audios,
      categories: categories ?? this.categories,
      selectedCategoryId: selectedCategoryId ?? this.selectedCategoryId,
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      dashboardStats: dashboardStats ?? this.dashboardStats,
    );
  }
}

class AudioLibraryNotifier extends Notifier<AudioLibraryState> {
  AudioService get _service => ref.read(audioServiceProvider);

  @override
  AudioLibraryState build() {
    return AudioLibraryState();
  }

  Future<void> loadInitialData() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final cats = await _service.getCategories();
      final stats = await _service.getDashboardStats();
      final audios = await _service.getAudios(
        search: state.searchQuery,
        categoryId: state.selectedCategoryId,
        sort: state.sortBy,
      );

      state = state.copyWith(
        categories: cats,
        dashboardStats: stats,
        audios: audios,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load library data',
      );
    }
  }

  Future<void> fetchAudios() async {
    try {
      final audios = await _service.getAudios(
        search: state.searchQuery,
        categoryId: state.selectedCategoryId,
        sort: state.sortBy,
      );
      state = state.copyWith(audios: audios);
    } catch (_) {}
  }

  void setCategory(dynamic categoryId) {
    state = state.copyWith(selectedCategoryId: categoryId);
    fetchAudios();
  }

  void setSearchQuery(String query) {
    state = state.copyWith(searchQuery: query);
    fetchAudios();
  }

  void setSortBy(String sort) {
    state = state.copyWith(sortBy: sort);
    fetchAudios();
  }

  Future<void> toggleFavorite(AudioAssetModel asset) async {
    final newFav = !asset.isFavorite;
    // Optimistic UI update
    final updatedList = state.audios.map((a) {
      if (a.id == asset.id) return a.copyWith(isFavorite: newFav);
      return a;
    }).toList();
    state = state.copyWith(audios: updatedList);

    try {
      if (newFav) {
        await _service.addFavorite(asset.id);
      } else {
        await _service.removeFavorite(asset.id);
      }
    } catch (_) {
      // Revert if error
      fetchAudios();
    }
  }

  Future<void> deleteAsset(int id) async {
    await _service.deleteAudio(id);
    state = state.copyWith(
      audios: state.audios.where((a) => a.id != id).toList(),
    );
  }

  Future<void> refreshDashboard() async {
    try {
      final stats = await _service.getDashboardStats();
      state = state.copyWith(dashboardStats: stats);
    } catch (_) {}
  }
}

final audioLibraryProvider =
    NotifierProvider<AudioLibraryNotifier, AudioLibraryState>(AudioLibraryNotifier.new);
