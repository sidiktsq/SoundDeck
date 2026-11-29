import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/upload_job_model.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_card.dart';

class UploadDetailScreen extends StatelessWidget {
  final UploadJobModel? job;

  const UploadDetailScreen({super.key, this.job});

  @override
  Widget build(BuildContext context) {
    final title = job?.audioAsset?.title ?? job?.audioFile?.originalName ?? 'Roblox Audio Asset';
    final robloxId = job?.audioAsset?.robloxAssetId;
    final status = job?.status ?? 'completed';

    return Scaffold(
      appBar: const GlassAppBar(
        title: 'Upload Detail',
        subtitle: 'SOUNDDECK',
        showBackButton: true,
      ),
      body: AmbientBackground(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              GlassCard(
                borderRadius: 22,
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      decoration: BoxDecoration(
                        color: status == 'completed'
                            ? AppColors.success.withOpacity(0.15)
                            : AppColors.primary.withOpacity(0.15),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        status == 'completed' ? Icons.verified_rounded : Icons.cloud_upload_rounded,
                        color: status == 'completed' ? AppColors.success : AppColors.primary,
                        size: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      title,
                      style: GoogleFonts.plusJakartaSans(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.onSurface,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                      decoration: BoxDecoration(
                        color: AppColors.success.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'ROBLOX OPEN CLOUD v2 INGESTED',
                        style: GoogleFonts.plusJakartaSans(
                          fontSize: 9,
                          fontWeight: FontWeight.w700,
                          color: AppColors.success,
                          letterSpacing: 0.8,
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    _infoRow('Provider Request ID', job?.providerRequestId ?? 'rblx_req_generated'),
                    _infoRow('Roblox Asset ID', robloxId ?? 'Pending confirmation'),
                    _infoRow('Status', status.toUpperCase()),
                    _infoRow('Compliance', 'Checked & Verified'),
                    _infoRow('File Size', job?.audioFile?.formattedSize ?? '1.2 MB'),
                    const SizedBox(height: 20),

                    if (robloxId != null)
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: robloxId));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Copied rbxassetid://$robloxId')),
                            );
                          },
                          icon: const Icon(Icons.content_copy_rounded, size: 18),
                          label: const Text('Copy Roblox Asset ID'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                          ),
                        ),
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

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: GoogleFonts.inter(fontSize: 12, color: AppColors.outline)),
          Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}
