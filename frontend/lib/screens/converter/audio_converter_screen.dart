import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/audio_asset_model.dart';
import '../../providers/audio_provider.dart';
import '../../services/conversion_service.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_card.dart';

class AudioConverterScreen extends ConsumerStatefulWidget {
  const AudioConverterScreen({super.key});

  @override
  ConsumerState<AudioConverterScreen> createState() => _AudioConverterScreenState();
}

class _AudioConverterScreenState extends ConsumerState<AudioConverterScreen> {
  final ConversionService _conversionService = ConversionService();

  File? _selectedFile;
  AudioAssetModel? _selectedLibraryAsset;
  double _speedFactor = 2.5;
  String _outputFormat = 'mp3';
  bool _isConverting = false;

  Future<void> _pickFile() async {
    final picked = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: ['mp3', 'wav', 'ogg', 'flac', 'm4a'],
    );

    if (picked != null && picked.path != null) {
      setState(() {
        _selectedFile = File(picked.path!);
        _selectedLibraryAsset = null;
      });
    }
  }

  Future<void> _startConversion() async {
    if (_selectedLibraryAsset == null &&
        _selectedFile == null &&
        ref.read(audioLibraryProvider).audios.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pilih file audio terlebih dahulu!')),
      );
      return;
    }

    setState(() => _isConverting = true);

    try {
      int? audioFileId;

      if (_selectedLibraryAsset != null && _selectedLibraryAsset!.audioFileId != null) {
        audioFileId = _selectedLibraryAsset!.audioFileId;
      } else if (_selectedFile != null) {
        final audioService = ref.read(audioServiceProvider);
        final uploadedAsset = await audioService.uploadAudio(file: _selectedFile!);
        audioFileId = uploadedAsset.audioFileId;
      } else {
        final audios = ref.read(audioLibraryProvider).audios;
        if (audios.isNotEmpty) {
          audioFileId = audios.first.audioFileId;
        }
      }

      if (audioFileId == null) {
        if (!mounted) return;
        setState(() => _isConverting = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih file audio terlebih dahulu!')),
        );
        return;
      }

      final res = await _conversionService.convertAudio(
        audioFileId: audioFileId,
        speedFactor: _speedFactor,
        outputFormat: _outputFormat,
      );

      if (!mounted) return;
      setState(() => _isConverting = false);
      ref.read(audioLibraryProvider.notifier).loadInitialData();
      context.push('/conversion-detail', extra: res);
    } catch (e) {
      if (!mounted) return;
      setState(() => _isConverting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Conversion failed: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final library = ref.watch(audioLibraryProvider);

    return Column(
      children: [
        const GlassAppBar(
          title: 'Roblox Audio Bypass',
          subtitle: 'SOUNDDECK',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Bypass Info Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        AppColors.primary.withOpacity(0.08),
                        AppColors.tertiaryContainer.withOpacity(0.12),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.primary.withOpacity(0.15)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'ROBLOX BYPASS ENGINE',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: AppColors.tertiaryContainer,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              'v2.4 Core',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 9,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Speed up audio agar lolos moderasi Roblox, lalu atur PlaybackSpeed di Roblox Studio supaya terdengar normal.',
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: AppColors.onSurfaceVariant,
                          height: 1.4,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Upload Card / Selected File
                GlassCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
                  child: Center(
                    child: Column(
                      children: [
                        Container(
                          width: 56,
                          height: 56,
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Icon(
                            _selectedFile != null || _selectedLibraryAsset != null
                                ? Icons.audiotrack_rounded
                                : Icons.cloud_upload_rounded,
                            color: AppColors.primary,
                            size: 30,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _selectedFile != null
                              ? _selectedFile!.path.split(Platform.pathSeparator).last
                              : (_selectedLibraryAsset != null
                                  ? _selectedLibraryAsset!.title
                                  : 'Tap untuk pilih file audio'),
                          style: GoogleFonts.plusJakartaSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.onSurface,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Supports .mp3, .wav, .ogg, .flac • Max 50 MB',
                          style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              onPressed: _pickFile,
                              icon: const Icon(Icons.add_circle_outline_rounded, size: 16),
                              label: const Text('From Device'),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AppColors.primary,
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                              ),
                            ),
                            if (library.audios.isNotEmpty) ...[
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: _showSelectFromLibraryModal,
                                icon: const Icon(Icons.library_music_rounded, size: 16),
                                label: const Text('From Vault'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // Speed Factor Selector
                GlassCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Bypass Speed Factor',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed.withOpacity(0.7),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${_speedFactor}x',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Semakin tinggi = durasi semakin pendek',
                        style: GoogleFonts.inter(fontSize: 11, color: AppColors.onSurfaceVariant),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _speedOption(1.5, 'Ringan'),
                          const SizedBox(width: 8),
                          _speedOption(2.0, 'Normal'),
                          const SizedBox(width: 8),
                          _speedOption(2.5, 'Optimal'),
                          const SizedBox(width: 8),
                          _speedOption(3.0, 'Cepat'),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Roblox Studio preview
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceContainerLow.withOpacity(0.7),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.primary.withOpacity(0.1)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(Icons.sports_esports_rounded, size: 14, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Text(
                                  'Preview Settingan Roblox Studio',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.primary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            _robloxSettingRow(
                              'PlaybackSpeed',
                              '${(1 / _speedFactor).toStringAsFixed(2)}',
                              'Tempo Normal',
                            ),
                            const SizedBox(height: 4),
                            _robloxSettingRow(
                              'PlaybackSpeed',
                              '${((1 / _speedFactor) + 0.1).toStringAsFixed(2)}',
                              'Sedikit Upbeat',
                            ),
                            const SizedBox(height: 4),
                            _robloxSettingRow('Volume', '1.2 - 1.4', 'Recommended'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Output Format Selector
                GlassCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Output Format',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _formatOption('mp3', 'MP3', 'Standard'),
                          const SizedBox(width: 8),
                          _formatOption('ogg', 'OGG', 'Roblox Native'),
                          const SizedBox(width: 8),
                          _formatOption('wav', 'WAV', 'Lossless'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Convert Button
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _isConverting ? null : _startConversion,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      elevation: 4,
                      shadowColor: AppColors.primary.withOpacity(0.35),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                    ),
                    child: _isConverting
                        ? const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                              ),
                              SizedBox(width: 12),
                              Text('Memproses Bypass Audio...'),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.bolt_rounded, size: 22),
                              const SizedBox(width: 8),
                              Text(
                                'Bypass Convert ${_speedFactor}x',
                                style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _speedOption(double speed, String label) {
    final isSelected = _speedFactor == speed;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _speedFactor = speed),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surfaceContainerLow.withOpacity(0.7),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary : Colors.transparent,
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              Text(
                '${speed}x',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  color: isSelected ? Colors.white : AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  fontWeight: FontWeight.w500,
                  color: isSelected ? Colors.white70 : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _formatOption(String format, String title, String subtitle) {
    final isSelected = _outputFormat == format;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _outputFormat = format),
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryFixed : AppColors.surfaceContainerLow.withOpacity(0.7),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? AppColors.primary.withOpacity(0.4) : Colors.transparent,
              width: 1.2,
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.onPrimaryFixed : AppColors.onSurface,
                    ),
                  ),
                  if (isSelected) ...[
                    const SizedBox(width: 4),
                    const Icon(Icons.check_circle_rounded, size: 14, color: AppColors.primary),
                  ],
                ],
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                style: GoogleFonts.inter(
                  fontSize: 9,
                  color: isSelected ? AppColors.primary : AppColors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _robloxSettingRow(String key, String value, String desc) {
    return Row(
      children: [
        Text(
          '• $key: ',
          style: GoogleFonts.inter(fontSize: 11, color: AppColors.onSurfaceVariant),
        ),
        Text(
          value,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
        Text(
          ' ($desc)',
          style: GoogleFonts.inter(fontSize: 10, color: AppColors.onSurfaceVariant),
        ),
      ],
    );
  }

  void _showSelectFromLibraryModal() {
    final audios = ref.read(audioLibraryProvider).audios;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Select Track from Vault',
                style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              ...audios.map((asset) => ListTile(
                    leading: const Icon(Icons.audio_file_rounded, color: AppColors.primary),
                    title: Text(asset.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(asset.audioFile?.originalName ?? ''),
                    onTap: () {
                      setState(() {
                        _selectedLibraryAsset = asset;
                        _selectedFile = null;
                      });
                      Navigator.pop(context);
                    },
                  )),
            ],
          ),
        );
      },
    );
  }
}
