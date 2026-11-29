import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/upload_job_model.dart';
import '../../providers/audio_provider.dart';
import '../../services/upload_service.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_card.dart';

class UploadManagerScreen extends ConsumerStatefulWidget {
  const UploadManagerScreen({super.key});

  @override
  ConsumerState<UploadManagerScreen> createState() => _UploadManagerScreenState();
}

class _UploadManagerScreenState extends ConsumerState<UploadManagerScreen> {
  final UploadService _uploadService = UploadService();

  List<UploadJobModel> _jobs = [];
  Map<String, dynamic> _quota = {'used': 0, 'limit': 20, 'remaining': 20};
  String _activeFilter = 'all'; // all, processing, completed, failed
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadUploads();
  }

  Future<void> _loadUploads() async {
    setState(() => _isLoading = true);
    try {
      final res = await _uploadService.getUploads(status: _activeFilter);
      setState(() {
        _jobs = res['jobs'] as List<UploadJobModel>;
        _quota = res['quota'] as Map<String, dynamic>;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  void _showNewUploadSheet() {
    final audios = ref.read(audioLibraryProvider).audios;
    int? selectedAudioFileId = audios.isNotEmpty ? audios.first.audioFileId : null;
    int? selectedAssetId = audios.isNotEmpty ? audios.first.id : null;
    final nameController = TextEditingController(text: audios.isNotEmpty ? audios.first.title : 'Spatial_Track');
    bool spatial3d = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
              ),
              padding: EdgeInsets.fromLTRB(20, 16, 20, MediaQuery.of(context).viewInsets.bottom + 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 44,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AppColors.outlineVariant,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Upload Studio Asset',
                    style: GoogleFonts.plusJakartaSans(fontSize: 18, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Configure Roblox Universe permissions & Spatial 3D',
                    style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant),
                  ),
                  const SizedBox(height: 16),

                  // Select audio
                  Text('Select Audio Track', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  if (audios.isEmpty)
                    const Text('No audio in library. Please import first.')
                  else
                    DropdownButtonFormField<int>(
                      value: selectedAssetId,
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: AppColors.surfaceContainerLow,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                      ),
                      items: audios
                          .map((a) => DropdownMenuItem(
                                value: a.id,
                                child: Text(a.title, maxLines: 1, overflow: TextOverflow.ellipsis),
                              ))
                          .toList(),
                      onChanged: (val) {
                        final found = audios.firstWhere((a) => a.id == val);
                        setSheetState(() {
                          selectedAssetId = val;
                          selectedAudioFileId = found.audioFileId;
                          nameController.text = found.title;
                        });
                      },
                    ),
                  const SizedBox(height: 14),

                  // Asset Name
                  Text('Asset Name', style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nameController,
                    decoration: InputDecoration(
                      hintText: 'e.g. Ambient_Space_Station',
                      filled: true,
                      fillColor: AppColors.surfaceContainerLow,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Spatial 3D toggle
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainerLow,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Mark as Spatial 3D Sound', style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600)),
                            Text('Auto-calculates Roblox RollOffMin/Max', style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline)),
                          ],
                        ),
                        Switch(
                          value: spatial3d,
                          activeColor: AppColors.primary,
                          onChanged: (v) => setSheetState(() => spatial3d = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Submit Button
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: selectedAudioFileId == null
                          ? null
                          : () async {
                              Navigator.pop(context);
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Starting Roblox Ingestion...')),
                              );

                              try {
                                final job = await _uploadService.submitUpload(
                                  audioFileId: selectedAudioFileId!,
                                  audioAssetId: selectedAssetId,
                                  assetName: nameController.text.trim(),
                                  spatial3d: spatial3d,
                                );

                                _loadUploads();
                                ref.read(audioLibraryProvider.notifier).loadInitialData();

                                if (!mounted) return;
                                context.push('/upload-detail', extra: job);
                              } catch (e) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Upload failed: $e')),
                                );
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                      ),
                      child: Text(
                        'Start Roblox Ingestion',
                        style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final usedQuota = _quota['used'] ?? 0;
    final limitQuota = _quota['limit'] ?? 20;
    final quotaProgress = limitQuota > 0 ? (usedQuota / limitQuota).clamp(0.0, 1.0) : 0.0;

    return Column(
      children: [
        const GlassAppBar(
          title: 'Upload Manager',
          subtitle: 'SOUNDDECK',
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadUploads,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 110),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Status & Quick Stats Ribbon
                  GlassCard(
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.secondaryContainer.withOpacity(0.5),
                                shape: BoxShape.circle,
                              ),
                              child: const Center(
                                child: Icon(Icons.sync_rounded, color: AppColors.tertiary, size: 18),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Cloud Synced',
                                  style: GoogleFonts.plusJakartaSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.onSurface,
                                  ),
                                ),
                                Text(
                                  'Roblox Open Cloud v2 active',
                                  style: GoogleFonts.inter(fontSize: 11, color: AppColors.onSurfaceVariant),
                                ),
                              ],
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceContainerHigh.withOpacity(0.8),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            'LIVE',
                            style: GoogleFonts.plusJakartaSans(
                              fontSize: 9,
                              fontWeight: FontWeight.w700,
                              color: AppColors.secondary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Publish to SoundDeck Cloud CTA Card
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          AppColors.primaryFixed.withOpacity(0.7),
                          Colors.white.withOpacity(0.9),
                          AppColors.tertiaryFixed.withOpacity(0.35),
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withOpacity(0.08),
                          blurRadius: 20,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Publish to SoundDeck Cloud',
                                    style: GoogleFonts.plusJakartaSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    'Lossless .OGG & .MP3 encoding with auto-metadata injection.',
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: AppColors.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              width: 48,
                              height: 48,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.cloud_upload_rounded, color: AppColors.primary, size: 28),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: _showNewUploadSheet,
                            icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                            label: const Text('UPLOAD NEW AUDIO'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 4,
                              shadowColor: AppColors.primary.withOpacity(0.3),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Quota Card
                  GlassCard(
                    borderRadius: 18,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                const Icon(Icons.data_usage_rounded, size: 18, color: AppColors.primary),
                                const SizedBox(width: 6),
                                Text(
                                  'Roblox Cloud API Quota',
                                  style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ),
                            Text(
                              '$usedQuota / $limitQuota Used',
                              style: GoogleFonts.inter(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.onSurfaceVariant),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: LinearProgressIndicator(
                            value: quotaProgress,
                            minHeight: 8,
                            backgroundColor: AppColors.surfaceContainerHighest,
                            valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
                          ),
                        ),
                        const SizedBox(height: 6),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('${limitQuota - usedQuota} free slots remaining', style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline)),
                            Text('RESETS MONTHLY', style: GoogleFonts.plusJakartaSans(fontSize: 9, fontWeight: FontWeight.bold, color: AppColors.primary)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Status Filter Tabs
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _tabBtn('all', 'All (${_jobs.length})'),
                        const SizedBox(width: 6),
                        _tabBtn('processing', 'Processing'),
                        const SizedBox(width: 6),
                        _tabBtn('completed', 'Completed'),
                        const SizedBox(width: 6),
                        _tabBtn('failed', 'Failed'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Queue List
                  if (_isLoading)
                    const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
                  else if (_jobs.isEmpty)
                    GlassCard(
                      borderRadius: 18,
                      padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                      child: Center(
                        child: Column(
                          children: [
                            Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.surfaceContainerHigh.withOpacity(0.7),
                              ),
                              child: const Icon(Icons.cloud_off_rounded, color: AppColors.onSurfaceVariant, size: 26),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No uploads yet',
                              style: GoogleFonts.plusJakartaSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Tap Upload New Audio above to publish your first track.',
                              style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    )
                  else
                    ..._jobs.map((job) => _jobCard(job)).toList(),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _tabBtn(String status, String label) {
    final active = _activeFilter == status;
    return GestureDetector(
      onTap: () {
        setState(() => _activeFilter = status);
        _loadUploads();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          color: active ? Colors.white : AppColors.surfaceContainerHigh.withOpacity(0.6),
          borderRadius: BorderRadius.circular(20),
          boxShadow: active
              ? [BoxShadow(color: AppColors.primary.withOpacity(0.12), blurRadius: 8, offset: const Offset(0, 2))]
              : null,
        ),
        child: Text(
          label,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            color: active ? AppColors.primary : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _jobCard(UploadJobModel job) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        borderRadius: 16,
        padding: const EdgeInsets.all(12),
        onTap: () => context.push('/upload-detail', extra: job),
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: job.status == 'completed'
                    ? AppColors.success.withOpacity(0.15)
                    : (job.status == 'failed'
                        ? AppColors.error.withOpacity(0.15)
                        : AppColors.primary.withOpacity(0.15)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                job.status == 'completed'
                    ? Icons.verified_rounded
                    : (job.status == 'failed' ? Icons.error_outline_rounded : Icons.sync_rounded),
                color: job.status == 'completed'
                    ? AppColors.success
                    : (job.status == 'failed' ? AppColors.error : AppColors.primary),
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    job.audioAsset?.title ?? job.audioFile?.originalName ?? 'Uploaded Asset',
                    style: GoogleFonts.plusJakartaSans(fontSize: 13, fontWeight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 2),
                  Row(
                    children: [
                      if (job.audioAsset?.robloxAssetId != null) ...[
                        Text(
                          'ID: ${job.audioAsset!.robloxAssetId}',
                          style: GoogleFonts.inter(fontSize: 11, color: AppColors.primary, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(width: 6),
                      ],
                      Text(
                        job.providerRequestId ?? 'Pending provider',
                        style: GoogleFonts.inter(fontSize: 10, color: AppColors.outline),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded, size: 20, color: AppColors.outline),
          ],
        ),
      ),
    );
  }
}
