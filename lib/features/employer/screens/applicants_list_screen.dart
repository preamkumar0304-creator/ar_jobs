import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/applicant_model.dart';
import '../../../routes/app_routes.dart';
import '../controllers/job_controller.dart';

class ApplicantsListScreen extends StatelessWidget {
  ApplicantsListScreen({super.key, this.embedded = false});

  final JobController controller = Get.find<JobController>();
  final bool embedded;

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 380;

    final Widget content = SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Applicants',
                    style: TextStyle(
                      fontSize: compact ? 30 : 34,
                      height: 1.05,
                      fontWeight: FontWeight.w800,
                      color: const Color(0xFF0A163A),
                    ),
                  ),
                ),
                _iconBtn(Icons.search_rounded, () => Get.snackbar('Search', 'Use the search in dashboard or add advanced search here')),
                const SizedBox(width: 8),
                _iconBtn(Icons.tune_rounded, () => Get.snackbar('Filter', 'Use tabs to filter by status')),
              ],
            ),
            const SizedBox(height: 14),
            Obx(() {
              final int shortlisted = controller.applicants.where((ApplicantModel e) => e.status == 'Shortlisted').length;
              final int rejected = controller.applicants.where((ApplicantModel e) => e.status == 'Rejected').length;

              return Row(
                children: <Widget>[
                  Expanded(child: _statusTab('All', controller.applicants.length, compact: compact)),
                  const SizedBox(width: 8),
                  Expanded(child: _statusTab('Shortlisted', shortlisted, compact: compact)),
                  const SizedBox(width: 8),
                  Expanded(child: _statusTab('Rejected', rejected, compact: compact)),
                ],
              );
            }),
            const SizedBox(height: 10),
            Expanded(
              child: Obx(() {
                final List<ApplicantModel> items = controller.filteredApplicants;
                if (items.isEmpty) {
                  return _emptyCard();
                }
                return ListView.separated(
                  itemCount: items.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (_, int index) => _applicantCard(context, items[index], compact: compact),
                );
              }),
            ),
          ],
        ),
      ),
    );

    if (embedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF3F5FB),
      appBar: AppBar(title: const Text('Applicants')),
      body: content,
    );
  }

  Widget _statusTab(String label, int count, {required bool compact}) {
    final bool selected = controller.applicantTab.value == label;
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: () => controller.setApplicantTab(label),
      child: Container(
        height: 48,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFE6E9F2)),
          gradient: selected
              ? const LinearGradient(
                  colors: <Color>[AppColors.gradientStart, AppColors.gradientEnd],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                )
              : null,
          color: selected ? null : Colors.white,
        ),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$label ($count)',
              style: TextStyle(
                color: selected ? Colors.white : const Color(0xFF17203F),
                fontWeight: FontWeight.w700,
                fontSize: compact ? 12 : 14,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _applicantCard(BuildContext context, ApplicantModel applicant, {required bool compact}) {
    final bool shortlisted = applicant.status == 'Shortlisted';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6E9F2)),
      ),
      child: Column(
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Stack(
                children: <Widget>[
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: const Color(0xFFE6ECFF),
                    child: Text(
                      _initials(applicant.name),
                      style: const TextStyle(
                        color: Color(0xFF1B2B63),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Positioned(
                    right: 0,
                    bottom: 0,
                    child: Container(
                      width: 14,
                      height: 14,
                      decoration: BoxDecoration(
                        color: _dotColor(applicant.status),
                        shape: BoxShape.circle,
                        border: Border.all(color: Colors.white, width: 2),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            applicant.name,
                            style: TextStyle(
                              fontSize: compact ? 16 : 18,
                              fontWeight: FontWeight.w800,
                              color: const Color(0xFF0A163A),
                            ),
                          ),
                        ),
                        _statusChip(applicant.status),
                        if (!compact)
                          IconButton(
                            onPressed: () => Get.snackbar('Actions', applicant.name),
                            icon: const Icon(Icons.more_vert_rounded),
                            color: const Color(0xFF6A738E),
                            iconSize: 20,
                          ),
                      ],
                    ),
                    Text('${applicant.experience} Experience', style: TextStyle(color: const Color(0xFF5E6682), fontSize: compact ? 13 : 15)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: applicant.skills
                          .map((String skill) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: _tagBg(applicant.status),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Text(skill, style: TextStyle(color: _tagFg(applicant.status), fontWeight: FontWeight.w600)),
                              ))
                          .toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(height: 1, color: Color(0xFFE8ECF7)),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: shortlisted ? () => controller.removeFromShortlist(applicant) : () => controller.shortlist(applicant),
                  icon: Icon(shortlisted ? Icons.bookmark_remove_outlined : Icons.bookmark_add_outlined, size: 16),
                  label: Text(shortlisted ? 'Remove' : 'Shortlist'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: shortlisted ? const Color(0xFFD32F2F) : const Color(0xFF14995F),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => controller.reject(applicant),
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: const Text('Reject'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD32F2F),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.applicantDetail, arguments: applicant),
                  icon: const Icon(Icons.person_outline_rounded, size: 16),
                  label: const Text('View Profile'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Get.snackbar('Downloading Resume', applicant.resumePath),
                  icon: const Icon(Icons.download_rounded, size: 16),
                  label: const Text('Download Resume'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                  ),
                ),
              ),
            ],
          ),
          if (compact) const SizedBox(height: 2),
          if (compact)
            Align(
              alignment: Alignment.centerRight,
              child: IconButton(
                onPressed: () => Get.snackbar('Actions', applicant.name),
                icon: const Icon(Icons.more_horiz_rounded),
                color: const Color(0xFF6A738E),
                iconSize: 20,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minHeight: 24, minWidth: 24),
              ),
            ),
        ],
      ),
    );
  }

  Widget _iconBtn(IconData icon, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE6E9F2))),
          child: Icon(icon, size: 20, color: const Color(0xFF303C67)),
        ),
      ),
    );
  }

  Widget _statusChip(String status) {
    Color bg = const Color(0xFFEAF0FF);
    Color fg = AppColors.primary;
    if (status == 'Rejected') {
      bg = const Color(0xFFFFEBEE);
      fg = const Color(0xFFD32F2F);
    } else if (status == 'Shortlisted') {
      bg = const Color(0xFFE7F8F0);
      fg = const Color(0xFF14995F);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(status, style: TextStyle(color: fg, fontWeight: FontWeight.w700)),
    );
  }

  Widget _emptyCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppConstants.padding),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE6E9F2))),
      child: const Text('No applicants for this filter', style: TextStyle(color: Color(0xFF667094))),
    );
  }

  Color _dotColor(String status) {
    if (status == 'Rejected') return const Color(0xFFF43F5E);
    if (status == 'Shortlisted') return const Color(0xFF10B981);
    return AppColors.primary;
  }

  Color _tagBg(String status) {
    if (status == 'Rejected') return const Color(0xFFFFEEF1);
    if (status == 'Shortlisted') return const Color(0xFFEAF8F2);
    return const Color(0xFFEFF2FF);
  }

  Color _tagFg(String status) {
    if (status == 'Rejected') return const Color(0xFFD32F2F);
    if (status == 'Shortlisted') return const Color(0xFF14995F);
    return AppColors.primary;
  }

  String _initials(String input) {
    final List<String> parts = input.trim().split(RegExp(r'\s+')).where((String e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'AR';
    if (parts.length == 1) return parts.first.substring(0, parts.first.length > 1 ? 2 : 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

