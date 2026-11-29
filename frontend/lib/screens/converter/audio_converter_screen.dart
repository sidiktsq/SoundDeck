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
  String _targetFormat = 'ogg'; // ogg, mp3, wav
  double _bitrate = 192; // 96, 128, 192, 320
  String _sampleRate = '44.1 kHz'; // 32.0, 44.1, 48.0
  String _channel = 'Stereo'; // Stereo, Mono
  bool _normalize = true;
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
    int? audioFileId;

    if (_selectedLibraryAsset != null && _selectedLibraryAsset!.audioFileId != null) {
      audioFileId = _selectedLibraryAsset!.audioFileId;
    } else if (_selectedFile != null) {
      // Upload file first to get an audio_file_id
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Uploading audio file for conversion...')),
      );

      final audioService = ref.read(audioServiceProvider);
      final uploadedAsset = await audioService.uploadAudio(file: _selectedFile!);
      audioFileId = uploadedAsset.audioFileId;
    } else {
      // Pick first asset from library if available
      final audios = ref.read(audioLibraryProvider).audios;
      if (audios.isNotEmpty) {
        audioFileId = audios.first.audioFileId;
      }
    }

    if (audioFileId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select or upload an audio file to convert')),
      );
      return;
    }

    setState(() => _isConverting = true);

    try {
      final res = await _conversionService.convertAudio(
        audioFileId: audioFileId,
        outputFormat: _targetFormat,
        bitrate: '${_bitrate.toInt()} kbps',
        sampleRate: _sampleRate,
        channels: _channel,
        normalize: _normalize,
      );

      setState(() => _isConverting = false);
      ref.read(audioLibraryProvider.notifier).loadInitialData();

      if (!mounted) return;
      context.push('/conversion-detail', extra: res);
    } catch (e) {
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
          title: 'Audio Converter',
          subtitle: 'SOUNDDECK',
        ),
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Audio Engine Banner
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceContainerLow.withOpacity(0.85),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: AppColors.primary.withOpacity(0.12)),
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
                              'SOUNDDECK AUDIO ENGINE',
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
                        'Optimize audio specifically for SoundDeck studio requirements — lossless compression, seamless loop tags, and rapid cloud injection.',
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
                          child: const Icon(Icons.cloud_upload_rounded, color: AppColors.primary, size: 30),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _selectedFile != null
                              ? _selectedFile!.path.split(Platform.pathSeparator).last
                              : (_selectedLibraryAsset != null
                                  ? _selectedLibraryAsset!.title
                                  : 'Tap to select audio file'),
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
                                onPressed: () {
                                  _showSelectFromLibraryModal();
                                },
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

                // Target Format Selector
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
                            'Target Format',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            'Optimal Engine Sync',
                            style: GoogleFonts.inter(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _formatOption('ogg', 'OGG', 'SoundDeck Native', 'Seamless loop'),
                          const SizedBox(width: 8),
                          _formatOption('mp3', 'MP3', 'Standard', 'Compact file'),
                          const SizedBox(width: 8),
                          _formatOption('wav', 'WAV', 'Lossless', 'Studio Master'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Acoustic Specs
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
                            'Acoustic Specs',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurface,
                            ),
                          ),
                          Text(
                            'SOUNDDECK SAFE PARAMS',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.onSurfaceVariant,
                              letterSpacing: 0.8,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Bit Rate Slider
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Bit Rate',
                            style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed.withOpacity(0.6),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${_bitrate.toInt()} kbps',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Slider(
                        value: _bitrate,
                        min: 96,
                        max: 320,
                        divisions: 7,
                        activeColor: AppColors.primary,
                        inactiveColor: AppColors.surfaceContainerHighest,
                        onChanged: (val) => setState(() => _bitrate = val),
                      ),
                      const SizedBox(height: 8),

                      // Sample Rate Buttons
                      Text(
                        'Sample Rate',
                        style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _sampleRateBtn('32.0 kHz'),
                          const SizedBox(width: 8),
                          _sampleRateBtn('44.1 kHz'),
                          const SizedBox(width: 8),
                          _sampleRateBtn('48.0 kHz'),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Channels & Normalize Volume
                      Row(
                        children: [
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Channel', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500)),
                                  DropdownButton<String>(
                                    value: _channel,
                                    underline: const SizedBox(),
                                    isDense: true,
                                    items: ['Stereo', 'Mono']
                                        .map((c) => DropdownMenuItem(value: c, child: Text(c, style: const TextStyle(fontSize: 12))))
                                        .toList(),
                                    onChanged: (v) => setState(() => _channel = v ?? 'Stereo'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.surfaceContainerLow.withOpacity(0.7),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text('Normalize', style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w500)),
                                  Switch(
                                    value: _normalize,
                                    activeColor: AppColors.primary,
                                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                                    onChanged: (v) => setState(() => _normalize = v),
                                  ),
                                ],
                              ),
                            ),
                          ),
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
                              Text('Encoding Audio Stem...'),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.transform_rounded, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                'Convert to ${_targetFormat.toUpperCase()}',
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

  Widget _formatOption(String format, String title, String tag, String desc) {
    final isSelected = _targetFormat == format;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _targetFormat = format),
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.plusJakartaSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isSelected ? AppColors.onPrimaryFixed : AppColors.onSurface,
                    ),
                  ),
                  if (isSelected)
                    const Icon(Icons.check_circle_rounded, size: 16, color: AppColors.primary),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                tag,
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: AppColors.primary,
                ),
              ),
              Text(
                desc,
                style: GoogleFonts.inter(fontSize: 9, color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _sampleRateBtn(String rate) {
    final isSelected = _sampleRate == rate;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _sampleRate = rate),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary : AppColors.surfaceContainerLow.withOpacity(0.7),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Center(
            child: Text(
              rate,
              style: GoogleFonts.plusJakartaSans(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : AppColors.onSurface,
              ),
            ),
          ),
        ),
      ),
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
