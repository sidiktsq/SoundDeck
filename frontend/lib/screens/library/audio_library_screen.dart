import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/audio_asset_model.dart';
import '../../providers/audio_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_card.dart';

class AudioLibraryScreen extends ConsumerStatefulWidget {
  const AudioLibraryScreen({super.key});

  @override
  ConsumerState<AudioLibraryScreen> createState() => _AudioLibraryScreenState();
}

class _AudioLibraryScreenState extends ConsumerState<AudioLibraryScreen> {
  final _searchController = TextEditingController();
  bool _isGridView = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _handleImport() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'ogg', 'flac', 'm4a'],
    );

    if (picked != null && picked.path != null) {
      final file = File(picked.path!);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Importing audio to library...')),
      );

      final audioService = ref.read(audioServiceProvider);
      await audioService.uploadAudio(file: file);

      ref.read(audioLibraryProvider.notifier).fetchAudios();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Audio asset added to your Sound Vault!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(audioLibraryProvider);
    final player = ref.watch(playerProvider);

    return Column(
      children: [
        const GlassAppBar(
          title: 'Audio Library',
          subtitle: 'SOUNDDECK',
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: () => ref.read(audioLibraryProvider.notifier).loadInitialData(),
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sound Vault Header Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.surfaceContainer,
                          AppColors.surfaceContainerLow,
                          AppColors.secondaryContainer.withOpacity(0.2),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.04),
                          blurRadius: 16,
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 42,
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withOpacity(0.12),
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: const Icon(Icons.library_music_rounded, color: AppColors.primary, size: 24),
                                ),
                                const SizedBox(width: 12),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Sound Vault',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      '${library.audios.length} ASSETS',
                                      style: GoogleFonts.plusJakartaSans(
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                        letterSpacing: 0.8,
                                        color: AppColors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            ElevatedButton.icon(
                              onPressed: _handleImport,
                              icon: const Icon(Icons.cloud_upload_rounded, size: 16),
                              label: const Text('Import'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                elevation: 3,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        // Search Bar
                        Container(
                          height: 46,
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.85),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Row(
                            children: [
                              const Icon(Icons.search_rounded, size: 20, color: AppColors.outline),
                              const SizedBox(width: 8),
                              Expanded(
                                child: TextField(
                                  controller: _searchController,
                                  onChanged: (v) {
                                    ref.read(audioLibraryProvider.notifier).setSearchQuery(v);
                                  },
                                  decoration: InputDecoration(
                                    hintText: 'Search tracks, tags, or Asset IDs...',
                                    hintStyle: GoogleFonts.inter(fontSize: 12, color: AppColors.outline),
                                    border: InputBorder.none,
                                    isDense: true,
                                  ),
                                ),
                              ),
                              if (_searchController.text.isNotEmpty)
                                GestureDetector(
                                  onTap: () {
                                    _searchController.clear();
                                    ref.read(audioLibraryProvider.notifier).setSearchQuery('');
                                  },
                                  child: const Icon(Icons.cancel_rounded, size: 18, color: AppColors.outline),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Horizontal Category Filter Chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _categoryChip(
                          id: 'all',
                          title: 'All',
                          count: library.audios.length,
                          selected: library.selectedCategoryId == 'all',
                        ),
                        const SizedBox(width: 8),
                        ...library.categories.map((cat) => Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: _categoryChip(
                                id: cat.id,
                                title: cat.name,
                                count: cat.tracksCount,
                                selected: library.selectedCategoryId == cat.id,
                              ),
                            )),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Sorting & View Mode Controls
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Text(
                            'SORT BY',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 10,
                              fontWeight: FontWeight.w700,
                              color: AppColors.outline,
                              letterSpacing: 0.8,
                            ),
                          ),
                          const SizedBox(width: 6),
                          DropdownButton<String>(
                            value: library.sortBy,
                            underline: const SizedBox(),
                            isDense: true,
                            items: const [
                              DropdownMenuItem(value: 'latest', child: Text('Date Added', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'title', child: Text('Title', style: TextStyle(fontSize: 12))),
                              DropdownMenuItem(value: 'oldest', child: Text('Oldest', style: TextStyle(fontSize: 12))),
                            ],
                            onChanged: (v) {
                              if (v != null) ref.read(audioLibraryProvider.notifier).setSortBy(v);
                            },
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          IconButton(
                            icon: Icon(
                              Icons.view_agenda_rounded,
                              size: 20,
                              color: !_isGridView ? AppColors.primary : AppColors.outline,
                            ),
                            onPressed: () => setState(() => _isGridView = false),
                          ),
                          IconButton(
                            icon: Icon(
                              Icons.grid_view_rounded,
                              size: 20,
                              color: _isGridView ? AppColors.primary : AppColors.outline,
                            ),
                            onPressed: () => setState(() => _isGridView = true),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Track Cards or Empty State
                  if (library.audios.isEmpty)
                    GlassCard(
                      borderRadius: 22,
                      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                      child: Center(
                        child: Column(
                          children: [
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.primary.withOpacity(0.1),
                              ),
                              child: const Icon(Icons.library_music_rounded, color: AppColors.primary, size: 30),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'No audio assets yet',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Import or convert audio to build your SoundDeck library',
                              style: GoogleFonts.inter(fontSize: 13, color: AppColors.onSurfaceVariant),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: _handleImport,
                              icon: const Icon(Icons.cloud_upload_rounded, size: 18),
                              label: const Text('Import Audio File'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
                                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  else if (_isGridView)
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.88,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                      ),
                      itemCount: library.audios.length,
                      itemBuilder: (context, index) {
                        final asset = library.audios[index];
                        return _gridAssetCard(asset, player);
                      },
                    )
                  else
                    ...library.audios.map((asset) => _listAssetCard(asset, player)).toList(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _categoryChip({
    required dynamic id,
    required String title,
    required int count,
    required bool selected,
  }) {
    return GestureDetector(
      onTap: () {
        ref.read(audioLibraryProvider.notifier).setCategory(id);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(20),
          boxShadow: selected
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.25), blurRadius: 8, offset: const Offset(0, 3))]
              : null,
        ),
        child: Row(
          children: [
            Text(
              title,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 12,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                color: selected ? Colors.white : AppColors.onSurfaceVariant,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: selected ? Colors.white.withOpacity(0.25) : AppColors.outlineVariant.withOpacity(0.4),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: selected ? Colors.white : AppColors.onSurfaceVariant,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _listAssetCard(AudioAssetModel asset, dynamic player) {
    final isPlaying = player.currentAsset?.id == asset.id && player.isPlaying;

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        borderRadius: 18,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        onTap: () => context.push('/audio-detail', extra: asset),
        child: Row(
          children: [
            GestureDetector(
              onTap: () {
                ref.read(playerProvider.notifier).playAsset(asset);
              },
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isPlaying ? AppColors.primary : AppColors.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(
                  isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                  color: isPlaying ? Colors.white : AppColors.primary,
                  size: 24,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    asset.title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.onSurface,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Row(
                    children: [
                      if (asset.robloxAssetId != null) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'rbx://${asset.robloxAssetId}',
                            style: GoogleFonts.inter(fontSize: 10, color: AppColors.primary, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        asset.audioFile?.formattedDuration ?? '00:00',
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        '•  ${asset.audioFile?.formattedSize ?? ''}',
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(
                asset.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                color: asset.isFavorite ? AppColors.error : AppColors.outline,
                size: 20,
              ),
              onPressed: () {
                ref.read(audioLibraryProvider.notifier).toggleFavorite(asset);
              },
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.outline),
          ],
        ),
      ),
    );
  }

  Widget _gridAssetCard(AudioAssetModel asset, dynamic player) {
    final isPlaying = player.currentAsset?.id == asset.id && player.isPlaying;

    return GlassCard(
      borderRadius: 18,
      padding: const EdgeInsets.all(12),
      onTap: () => context.push('/audio-detail', extra: asset),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              GestureDetector(
                onTap: () {
                  ref.read(playerProvider.notifier).playAsset(asset);
                },
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: isPlaying ? AppColors.primary : AppColors.primary.withOpacity(0.12),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                    color: isPlaying ? Colors.white : AppColors.primary,
                    size: 20,
                  ),
                ),
              ),
              IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                icon: Icon(
                  asset.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                  color: asset.isFavorite ? AppColors.error : AppColors.outline,
                  size: 18,
                ),
                onPressed: () {
                  ref.read(audioLibraryProvider.notifier).toggleFavorite(asset);
                },
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                asset.title,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Text(
                asset.audioFile?.formattedDuration ?? '00:00',
                style: GoogleFonts.inter(fontSize: 10, color: AppColors.outline),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
