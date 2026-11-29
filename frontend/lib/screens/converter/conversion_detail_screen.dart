import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../core/constants/api_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../models/conversion_job_model.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/frequency_visualizer.dart';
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
        content: Text('Mengunduh file audio ${job?.outputFormat.toUpperCase() ?? 'OGG'}... Periksa folder Download HP Anda.'),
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
    final job = conversionData?['job'] as ConversionJobModel?;

    final inputFormat = job?.inputFormat.toUpperCase() ?? 'WAV';
    final outputFormat = job?.outputFormat.toUpperCase() ?? 'OGG';

    return Scaffold(
      appBar: const GlassAppBar(
        title: 'Conversion Detail',
        subtitle: 'SOUNDDECK',
        showBackButton: true,
      ),
      body: AmbientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Main Glass Conversion Card
              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    // Card Header: Status & Filenames
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(Icons.swap_calls_rounded, color: AppColors.primary, size: 24),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  job?.audioFile?.originalName ?? 'audio_stem.$inputFormat',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                Text(
                                  'Encoding: $inputFormat ➔ $outputFormat',
                                  style: GoogleFonts.inter(
                                    fontSize: 11,
                                    color: AppColors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.success.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 6,
                                height: 6,
                                decoration: const BoxDecoration(
                                  color: AppColors.success,
                                  shape: BoxShape.circle,
                                ),
                              ),
                              const SizedBox(width: 5),
                              Text(
                                'COMPLETED',
                                style: GoogleFonts.plusJakartaSans(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.success,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),

                    // Real-Time Waveform & Crystal Spectrum Visualizer
                    Container(
                      height: 100,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLow.withOpacity(0.7),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('100% Normalized', style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline)),
                              Text('Zero-Click Loop', style: GoogleFonts.inter(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const FrequencyVisualizer(barCount: 26, height: 38),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Peak Guard -0.1 dB', style: GoogleFonts.inter(fontSize: 10, color: AppColors.outline)),
                              Text('Dynamic Range Clear', style: GoogleFonts.inter(fontSize: 10, color: AppColors.success)),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Progress Track Completed
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('100% Complete', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700, color: AppColors.primary)),
                        Text('Lossless Encode', style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: const LinearProgressIndicator(
                        value: 1.0,
                        minHeight: 6,
                        backgroundColor: AppColors.surfaceContainerHighest,
                        valueColor: AlwaysStoppedAnimation<Color>(AppColors.primary),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Acoustic Specs Comparison Grid
              Text(
                'Acoustic Specs Comparison',
                style: GoogleFonts.plusJakartaSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: AppColors.onSurface,
                ),
              ),
              const SizedBox(height: 10),

              Row(
                children: [
                  // Source Profile
                  Expanded(
                    child: GlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('SOURCE', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(height: 8),
                          Text(inputFormat, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold)),
                          Text('Uncompressed Stem', style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline)),
                          const Divider(height: 16),
                          _specRow('Rate', '48.0 kHz'),
                          _specRow('Depth', '24-Bit Float'),
                          _specRow('Bitrate', '1411 kbps'),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),

                  // Target OGG Profile
                  Expanded(
                    child: GlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppColors.primaryFixed,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: const Text('TARGET', style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ),
                          const SizedBox(height: 8),
                          Text(outputFormat, style: GoogleFonts.plusJakartaSans(fontSize: 16, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          Text('SoundDeck Standard', style: GoogleFonts.inter(fontSize: 11, color: AppColors.primary)),
                          const Divider(height: 16),
                          _specRow('Rate', '44.1 kHz'),
                          _specRow('Encoding', 'Vorbis Lossless'),
                          _specRow('Bitrate', '192 kbps'),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // Action Buttons
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: () => _downloadConvertedFile(context, job),
                  icon: const Icon(Icons.file_download_rounded, size: 22),
                  label: Text(
                    'Download File (${outputFormat}) ke HP',
                    style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    elevation: 4,
                    shadowColor: AppColors.primary.withOpacity(0.35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton.icon(
                  onPressed: () {
                    context.go('/home');
                  },
                  icon: const Icon(Icons.check_circle_outline_rounded, size: 18),
                  label: const Text('Back to Studio Dashboard'),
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

  Widget _specRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 10, color: AppColors.outline)),
          Text(value, style: GoogleFonts.inter(fontSize: 10, fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}
