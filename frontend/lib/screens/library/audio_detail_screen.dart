import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/api_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/audio_asset_model.dart';
import '../../providers/audio_provider.dart';
import '../../providers/player_provider.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/frequency_visualizer.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_card.dart';

class AudioDetailScreen extends ConsumerStatefulWidget {
  final AudioAssetModel? asset;

  const AudioDetailScreen({super.key, this.asset});

  @override
  ConsumerState<AudioDetailScreen> createState() => _AudioDetailScreenState();
}

class _AudioDetailScreenState extends ConsumerState<AudioDetailScreen> {
  late AudioAssetModel _asset;

  @override
  void initState() {
    super.initState();
    _asset = widget.asset ??
        AudioAssetModel(
          id: 0,
          userId: 0,
          title: 'Selected Studio Track',
        );

    // Auto-load into player if URL present
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_asset.audioUrl != null) {
        ref.read(playerProvider.notifier).playAsset(_asset);
      }
    });
  }

  void _copyAssetId() {
    if (_asset.robloxAssetId != null) {
      Clipboard.setData(ClipboardData(text: _asset.robloxAssetId!));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copied rbxassetid://${_asset.robloxAssetId}')),
      );
    }
  }

  Future<void> _downloadAudio() async {
    final downloadUrl = '${ApiConstants.baseUrl}/audios/${_asset.id}/download';
    final uri = Uri.parse(downloadUrl);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text('Mengunduh ${_asset.title}... Periksa folder Download HP Anda.'),
      ),
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      try {
        await launchUrl(uri);
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    final player = ref.watch(playerProvider);
    final isPlaying = player.currentAsset?.id == _asset.id && player.isPlaying;

    final pos = player.position;
    final dur = player.duration > Duration.zero
        ? player.duration
        : Duration(seconds: _asset.audioFile?.duration?.toInt() ?? 120);

    final progress = dur.inMilliseconds > 0
        ? (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0)
        : 0.0;

    return Scaffold(
      appBar: const GlassAppBar(
        title: 'Audio Detail',
        subtitle: 'SOUNDDECK',
        showBackButton: true,
      ),
      body: AmbientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              // Centerpiece Crystal Audio Artwork & Dynamic Visualizer Card
              GlassCard(
                borderRadius: 24,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Artwork / Holographic Diamond Prism placeholder
                    Container(
                      width: double.infinity,
                      height: 190,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: [
                            AppColors.primary.withOpacity(0.7),
                            AppColors.primaryContainer,
                            AppColors.tertiaryContainer,
                          ],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(18),
                        boxShadow: [
                          BoxShadow(
                            color: AppColors.primary.withOpacity(0.2),
                            blurRadius: 20,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Stack(
                        children: [
                          Center(
                            child: Icon(
                              Icons.diamond_rounded,
                              size: 72,
                              color: Colors.white.withOpacity(0.9),
                            ),
                          ),
                          Positioned(
                            bottom: 12,
                            left: 12,
                            right: 12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                              decoration: BoxDecoration(
                                color: Colors.black.withOpacity(0.45),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(Icons.graphic_eq_rounded, color: AppColors.tertiaryFixed, size: 16),
                                      const SizedBox(width: 6),
                                      Text(
                                        'Frequency 32-Bit Float',
                                        style: GoogleFonts.plusJakartaSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    '128 BPM',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.tertiaryFixed,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Title & Meta
                    Text(
                      _asset.title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'SoundDeck Studio Master • Spatial 3D Ready',
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 14),

                    // Waveform Visualizer
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        children: [
                          FrequencyVisualizer(barCount: 26, height: 32, isPlaying: isPlaying),
                          const SizedBox(height: 6),
                          Slider(
                            value: progress,
                            activeColor: AppColors.primary,
                            inactiveColor: AppColors.surfaceContainerHighest,
                            onChanged: (val) {
                              final seekTarget = Duration(milliseconds: (val * dur.inMilliseconds).toInt());
                              ref.read(playerProvider.notifier).seek(seekTarget);
                            },
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                '${pos.inMinutes.toString().padLeft(2, '0')}:${(pos.inSeconds % 60).toString().padLeft(2, '0')}',
                                style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline),
                              ),
                              Text(
                                '${dur.inMinutes.toString().padLeft(2, '0')}:${(dur.inSeconds % 60).toString().padLeft(2, '0')}',
                                style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Transport Controls Rack
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                      children: [
                        // Loop Button
                        IconButton(
                          icon: Icon(
                            player.isLooping ? Icons.repeat_one_rounded : Icons.repeat_rounded,
                            color: player.isLooping ? AppColors.primary : AppColors.outline,
                            size: 22,
                          ),
                          onPressed: () {
                            ref.read(playerProvider.notifier).toggleLoop();
                          },
                        ),
                        // Rewind 10s
                        IconButton(
                          icon: const Icon(Icons.replay_10_rounded, color: AppColors.onSurface, size: 26),
                          onPressed: () {
                            ref.read(playerProvider.notifier).seekRelative(-10);
                          },
                        ),
                        // Main Play/Pause
                        GestureDetector(
                          onTap: () {
                            ref.read(playerProvider.notifier).playAsset(_asset);
                          },
                          child: Container(
                            width: 62,
                            height: 62,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                colors: [AppColors.primary, AppColors.primaryContainer],
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.primary.withOpacity(0.35),
                                  blurRadius: 18,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Icon(
                              isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              size: 34,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        // Forward 10s
                        IconButton(
                          icon: const Icon(Icons.forward_10_rounded, color: AppColors.onSurface, size: 26),
                          onPressed: () {
                            ref.read(playerProvider.notifier).seekRelative(10);
                          },
                        ),
                        // Favorite Button
                        IconButton(
                          icon: Icon(
                            _asset.isFavorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
                            color: _asset.isFavorite ? AppColors.error : AppColors.outline,
                            size: 22,
                          ),
                          onPressed: () {
                            ref.read(audioLibraryProvider.notifier).toggleFavorite(_asset);
                            setState(() {
                              _asset = _asset.copyWith(isFavorite: !_asset.isFavorite);
                            });
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Roblox Asset ID Card
              GlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.primaryFixed,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(Icons.token_rounded, size: 16, color: AppColors.primary),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'SoundDeck Asset ID',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            _asset.robloxAssetId != null ? 'ROBLOX SYNCED' : 'UNMAPPED',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow.withOpacity(0.8),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('ASSET URI', style: GoogleFonts.inter(fontSize: 9, color: AppColors.outline)),
                                Text(
                                  _asset.robloxAssetId != null
                                      ? 'rbxassetid://${_asset.robloxAssetId}'
                                      : 'No Asset ID assigned',
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (_asset.robloxAssetId != null)
                            ElevatedButton.icon(
                              onPressed: _copyAssetId,
                              icon: const Icon(Icons.content_copy_rounded, size: 14),
                              label: const Text('Copy'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Download Track Button
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton.icon(
                  onPressed: _downloadAudio,
                  icon: const Icon(Icons.file_download_rounded, size: 20),
                  label: Text(
                    'Download Audio (${_asset.audioFile?.mimeType.replaceAll('audio/', '').toUpperCase() ?? 'OGG'}) ke HP',
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 3,
                    shadowColor: AppColors.primary.withOpacity(0.3),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Studio Spatial Specs Grid
              GlassCard(
                borderRadius: 20,
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Studio Spatial Calibration',
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        _metricTile('Studio Access', 'Verified Creator', Icons.check_circle_rounded, AppColors.success),
                        const SizedBox(width: 10),
                        _metricTile('Rolloff Min/Max', '10 / 100 Studs', Icons.sensors_rounded, AppColors.primary),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        _metricTile('Doppler Effect', 'Active 1.0x', Icons.surround_sound_rounded, AppColors.tertiary),
                        const SizedBox(width: 10),
                        _metricTile('Format', _asset.audioFile?.mimeType ?? 'audio/ogg', Icons.graphic_eq_rounded, AppColors.secondary),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _metricTile(String title, String val, IconData icon, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow.withOpacity(0.7),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: GoogleFonts.inter(fontSize: 10, color: AppColors.outline)),
            const SizedBox(height: 4),
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    val,
                    style: GoogleFonts.plusJakartaSans(fontSize: 11, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
