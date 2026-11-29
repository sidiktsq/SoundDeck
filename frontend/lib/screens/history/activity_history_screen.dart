import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/theme/app_colors.dart';
import '../../models/activity_model.dart';
import '../../services/upload_service.dart';
import '../../widgets/ambient_background.dart';
import '../../widgets/glass_app_bar.dart';
import '../../widgets/glass_card.dart';

class ActivityHistoryScreen extends StatefulWidget {
  const ActivityHistoryScreen({super.key});

  @override
  State<ActivityHistoryScreen> createState() => _ActivityHistoryScreenState();
}

class _ActivityHistoryScreenState extends State<ActivityHistoryScreen> {
  final UploadService _service = UploadService();

  List<ActivityModel> _activities = [];
  String _selectedDate = 'all'; // all, today, week, month
  String _selectedCategory = 'all'; // all, conversion, upload, deletion
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadActivities();
  }

  Future<void> _loadActivities() async {
    setState(() => _isLoading = true);
    try {
      final list = await _service.getActivities(
        category: _selectedCategory,
        date: _selectedDate,
      );
      setState(() {
        _activities = list;
        _isLoading = false;
      });
    } catch (_) {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const GlassAppBar(
        title: 'Activity History',
        subtitle: 'SOUNDDECK',
        showBackButton: true,
      ),
      body: AmbientBackground(
        child: RefreshIndicator(
          onRefresh: _loadActivities,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Session Audit Banner
                GlassCard(
                  borderRadius: 20,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 38,
                                height: 38,
                                decoration: BoxDecoration(
                                  color: AppColors.primary.withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Icon(Icons.history_toggle_off_rounded, color: AppColors.primary, size: 22),
                              ),
                              const SizedBox(width: 10),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Text(
                                        'Session Audit',
                                        style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
                                      ),
                                      const SizedBox(width: 6),
                                      Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                                        decoration: BoxDecoration(
                                          color: AppColors.primaryFixed,
                                          borderRadius: BorderRadius.circular(8),
                                        ),
                                        child: const Text('LIVE', style: TextStyle(fontSize: 8, fontWeight: FontWeight.bold, color: AppColors.primary)),
                                      ),
                                    ],
                                  ),
                                  Text(
                                    'All cloud conversions & SoundDeck asset syncs',
                                    style: GoogleFonts.inter(fontSize: 11, color: AppColors.outline),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),

                      // Quick Stats Strip
                      Row(
                        children: [
                          _statBox('Syncs Today', '${_activities.where((a) => a.action.contains('upload')).length}'),
                          const SizedBox(width: 8),
                          _statBox('Compliance', 'Pass'),
                          const SizedBox(width: 8),
                          _statBox('Actions', '${_activities.length}'),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Category Filter Pills
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _catFilter('all', 'All Activities'),
                      const SizedBox(width: 6),
                      _catFilter('conversion', 'Conversions'),
                      const SizedBox(width: 6),
                      _catFilter('upload', 'Uploads'),
                      const SizedBox(width: 6),
                      _catFilter('deletion', 'Deletions'),
                    ],
                  ),
                ),
                const SizedBox(height: 14),

                // Timeline List
                if (_isLoading)
                  const Center(child: Padding(padding: EdgeInsets.all(24), child: CircularProgressIndicator()))
                else if (_activities.isEmpty)
                  GlassCard(
                    borderRadius: 18,
                    padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 20),
                    child: Center(
                      child: Column(
                        children: [
                          Container(
                            width: 50,
                            height: 50,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.surfaceContainer,
                            ),
                            child: const Icon(Icons.history_rounded, color: AppColors.outline, size: 26),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            'No activity history yet',
                            style: GoogleFonts.plusJakartaSans(fontSize: 15, fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Your cloud conversions and SoundDeck asset syncs will appear here.',
                            style: GoogleFonts.inter(fontSize: 12, color: AppColors.onSurfaceVariant),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                else
                  ..._activities.map((act) => _activityTile(act)).toList(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _statBox(String label, String value) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.surfaceContainerLow.withOpacity(0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Text(label, style: GoogleFonts.inter(fontSize: 9, color: AppColors.outline)),
            const SizedBox(height: 2),
            Text(value, style: GoogleFonts.plusJakartaSans(fontSize: 14, fontWeight: FontWeight.bold, color: AppColors.primary)),
          ],
        ),
      ),
    );
  }

  Widget _catFilter(String key, String title) {
    final active = _selectedCategory == key;
    return GestureDetector(
      onTap: () {
        setState(() => _selectedCategory = key);
        _loadActivities();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? AppColors.primary : AppColors.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: GoogleFonts.plusJakartaSans(
            fontSize: 11,
            fontWeight: active ? FontWeight.bold : FontWeight.w500,
            color: active ? Colors.white : AppColors.onSurfaceVariant,
          ),
        ),
      ),
    );
  }

  Widget _activityTile(ActivityModel act) {
    IconData icon = Icons.info_outline_rounded;
    Color color = AppColors.primary;

    if (act.action.contains('upload')) {
      icon = Icons.cloud_upload_rounded;
      color = AppColors.tertiary;
    } else if (act.action.contains('convert')) {
      icon = Icons.transform_rounded;
      color = AppColors.secondary;
    } else if (act.action.contains('favorite')) {
      icon = Icons.favorite_rounded;
      color = AppColors.error;
    } else if (act.action.contains('delete')) {
      icon = Icons.delete_outline_rounded;
      color = AppColors.outline;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GlassCard(
        borderRadius: 16,
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    act.description ?? act.action,
                    style: GoogleFonts.plusJakartaSans(fontSize: 12, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    '${act.createdAt.hour.toString().padLeft(2, '0')}:${act.createdAt.minute.toString().padLeft(2, '0')} • ${act.createdAt.day}/${act.createdAt.month}/${act.createdAt.year}',
                    style: GoogleFonts.inter(fontSize: 10, color: AppColors.outline),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

extension CountExtension on Iterable {
  int get count => length;
}
