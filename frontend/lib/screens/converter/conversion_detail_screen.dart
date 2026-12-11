import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/api_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/conversion_job_model.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_card.dart';

class ConversionDetailScreen extends StatelessWidget {
  final Map<String, dynamic>? conversionData;

  const ConversionDetailScreen({super.key, this.conversionData});

  Future<void> _downloadConvertedFile(BuildContext context, ConversionJobModel? job) async {
    final jobId = job?.id;
    if (jobId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('ID file konversi tidak ditemukan')),
      );
      return;
    }
    final downloadUrl = '${ApiConstants.baseUrl}/conversions/$jobId/download';
    final uri = Uri.parse(downloadUrl);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: Text(
          'Mengunduh file bypass ${job?.outputFormat.toUpperCase() ?? 'MP3'}... Periksa folder Download HP Anda.',
        ),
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

  void _copyRobloxSettings(BuildContext context, double normalSpeed, double upbeatSpeed) {
    final text = 'PlaybackSpeed: $normalSpeed (Tempo Normal)\n'
        'PlaybackSpeed: $upbeatSpeed (Sedikit Upbeat / Anti-Ngantuk)\n'
        'Volume: 1.2 - 1.4';
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        content: const Text('Settingan Roblox Studio disalin ke clipboard!'),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final job = conversionData?['job'] as ConversionJobModel?;
    final bypassInfo = conversionData?['bypass_info'] as Map<String, dynamic>?;
    final robloxSettings = bypassInfo?['settingan_roblox_studio'] as Map<String, dynamic>?;

    final rawName = bypassInfo?['nama_file']?.toString() ??
        job?.audioFile?.originalName ??
        'audio_bypass.${job?.outputFormat ?? 'mp3'}';
    final baseName = rawName.contains('.') ? rawName.split('.').first : rawName;
    final outputFormat = job?.outputFormat.toUpperCase() ?? 'MP3';

    final durasiAsli = bypassInfo?['durasi_asli']?.toString() ?? job?.formattedOriginalDuration ?? '00:00';
    final durasiBypass = bypassInfo?['durasi_bypass']?.toString() ?? job?.formattedBypassDuration ?? '00:00';
    final ukuranFile = bypassInfo?['ukuran_file']?.toString() ?? job?.formattedOutputFileSize ?? '0 B';
    final speedFactor = bypassInfo?['faktor_speed_proses']?.toString() ??
        '${job?.speedFactor ?? 2.5}x';
    final sampleRate = bypassInfo?['sample_rate']?.toString() ??
        job?.formattedSampleRate ??
        '48,000 Hz';

    final normalSpeed = double.tryParse(
          robloxSettings?['playback_speed_normal']?.toString() ??
              job?.playbackSpeedNormal?.toString() ??
              '0.4',
        ) ??
        0.4;
    final upbeatSpeed = double.tryParse(
          robloxSettings?['playback_speed_upbeat']?.toString() ??
              job?.playbackSpeedUpbeat?.toString() ??
              '0.49',
        ) ??
        0.49;
    final volumeRange = robloxSettings?['volume']?.toString() ?? '1.2 - 1.4';

    final isAudioProcessed = bypassInfo?['is_audio_processed'] as bool? ?? true;
    final engineUsed = bypassInfo?['engine_used']?.toString() ?? 'ffmpeg';

    return Scaffold(
      appBar: const GlassAppBar(
        title: 'Hasil Bypass',
        subtitle: 'SOUNDDECK',
        showBackButton: true,
      ),
      body: AmbientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Bypass Result Card (Discord-bot style in Crystal Glassmorphism)
              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header: Bypass Berhasil!
                    Row(
                      children: [
                        Container(
                          width: 42,
                          height: 42,
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: const Icon(
                            Icons.check_circle_rounded,
                            color: AppColors.success,
                            size: 26,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bypass Berhasil!',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.onSurface,
                                ),
                              ),
                              Text(
                                'Track $baseName siap di-upload ke Roblox.',
                                style: GoogleFonts.inter(
                                  fontSize: 12,
                                  color: AppColors.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: AppColors.primaryFixed,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            speedFactor,
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                      ],
                    ),

                    if (!isAudioProcessed) ...[
                      const SizedBox(height: 14),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.orange.withOpacity(0.4)),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.warning_amber_rounded, color: Colors.orange, size: 20),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                'Server tidak menemukan FFmpeg/SoX (engine: $engineUsed). Audio belum dipercepat secara fisik.',
                                style: GoogleFonts.inter(fontSize: 11, color: Colors.orange.shade900),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    const SizedBox(height: 18),
                    const Divider(height: 1),
                    const SizedBox(height: 16),

                    // Info Badges Grid (Nama File, Durasi Asli, Durasi Bypass, Ukuran File)
                    _infoField('Nama File', rawName),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _infoField('Durasi Asli', durasiAsli)),
                        const SizedBox(width: 10),
                        Expanded(child: _infoField('Durasi Bypass', durasiBypass, highlight: true)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(child: _infoField('Ukuran File', ukuranFile)),
                        const SizedBox(width: 10),
                        Expanded(child: _infoField('Faktor Speed Proses', speedFactor)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _infoField('Sample Rate', sampleRate),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Settingan di Roblox Studio Card
              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: const Icon(
                                Icons.sports_esports_rounded,
                                color: AppColors.primary,
                                size: 18,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              'Settingan di Roblox Studio',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          onPressed: () => _copyRobloxSettings(context, normalSpeed, upbeatSpeed),
                          icon: const Icon(Icons.copy_rounded, size: 18, color: AppColors.primary),
                          tooltip: 'Salin settingan',
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    _settingRow(
                      'PlaybackSpeed',
                      '$normalSpeed',
                      'Tempo Normal',
                      isPrimary: true,
                    ),
                    const SizedBox(height: 8),
                    _settingRow(
                      'PlaybackSpeed',
                      '$upbeatSpeed',
                      'Sedikit Upbeat / Anti-Ngantuk',
                    ),
                    const SizedBox(height: 8),
                    _settingRow(
                      'Volume',
                      volumeRange,
                      'Sesuaikan agar tidak clipping',
                    ),

                    const SizedBox(height: 12),
                    Text(
                      'Pitch: $speedFactor • Format: $outputFormat • Pastikan memiliki hak audio.',
                      style: GoogleFonts.inter(
                        fontSize: 11,
                        color: AppColors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Download Button
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () => _downloadConvertedFile(context, job),
                  icon: const Icon(Icons.file_download_rounded, size: 22),
                  label: Text(
                    'Download File Bypass ($outputFormat)',
                    style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: AppColors.primary.withOpacity(0.35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(26)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () => context.go('/home'),
                  icon: const Icon(Icons.home_rounded, size: 18),
                  label: const Text('Kembali ke Dashboard'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.onSurface,
                    side: BorderSide(color: AppColors.outline.withOpacity(0.3)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoField(String label, String value, {bool highlight = false}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: highlight
                ? AppColors.primaryFixed.withOpacity(0.55)
                : AppColors.surfaceContainerLow.withOpacity(0.8),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: highlight
                  ? AppColors.primary.withOpacity(0.25)
                  : AppColors.outline.withOpacity(0.12),
            ),
          ),
          child: Text(
            value,
            style: GoogleFonts.jetBrainsMono(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: highlight ? AppColors.primary : AppColors.onSurface,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _settingRow(String label, String codeValue, String note, {bool isPrimary = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow.withOpacity(0.7),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Text(
            '• $label: ',
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.onSurface,
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: isPrimary ? AppColors.primary : AppColors.primaryFixed,
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              codeValue,
              style: GoogleFonts.jetBrainsMono(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: isPrimary ? Colors.white : AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              '($note)',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: AppColors.onSurfaceVariant,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}
