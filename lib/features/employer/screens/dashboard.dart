import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_constants.dart';
import '../../../data/models/applicant_model.dart';
import '../../../data/models/job_model.dart';
import '../../../routes/app_routes.dart';
import '../../subscription/controllers/subscription_controller.dart';
import '../controllers/company_controller.dart';
import '../controllers/job_controller.dart';
import 'employer_metric_details_screen.dart';

class EmployerDashboardScreen extends StatefulWidget {
  EmployerDashboardScreen({super.key});

  @override
  State<EmployerDashboardScreen> createState() => _EmployerDashboardScreenState();
}

class _EmployerDashboardScreenState extends State<EmployerDashboardScreen> {
  final JobController controller = Get.find<JobController>();
  final CompanyController companyController = Get.find<CompanyController>();
  final SubscriptionController subscriptionController = Get.find<SubscriptionController>();
  final TextEditingController searchController = TextEditingController();

  DateTime selectedDate = DateTime.now();
  String statusFilter = 'All';

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final double width = MediaQuery.sizeOf(context).width;
    final bool compact = width < 380;

    return SafeArea(
      child: Stack(
        children: <Widget>[
          Obx(() {
            final List<ApplicantModel> recent = _filterApplicants(controller.recentApplications);
            final List<JobModel> jobs = _filterJobs(controller.activeJobs);

            return ListView(
              padding: const EdgeInsets.fromLTRB(14, 12, 14, 118),
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _iconBtn(Icons.menu_rounded, () => Get.snackbar('Menu', 'Drawer action can be connected here')),
                    const Spacer(),
                    Stack(
                      children: <Widget>[
                        _iconBtn(Icons.notifications_none_rounded, () => Get.snackbar('Notifications', 'No new alerts')),
                        Positioned(
                          right: 10,
                          top: 10,
                          child: Container(
                            width: 16,
                            height: 16,
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              shape: BoxShape.circle,
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Center(
                              child: Text('3', style: TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.w700)),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 10),
                    CircleAvatar(
                      radius: compact ? 20 : 22,
                      backgroundColor: const Color(0xFFDDE5FF),
                      child: Text(_initials(_name()), style: TextStyle(color: const Color(0xFF1B2B63), fontWeight: FontWeight.w700, fontSize: compact ? 12 : 14)),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 12 : 16),
                Text('Good Morning, ${_name()}', style: TextStyle(color: const Color(0xFF4C5472), fontSize: compact ? 14 : 15)),
                const SizedBox(height: 4),
                Text('Employer Dashboard', style: TextStyle(fontSize: compact ? 30 : 34, fontWeight: FontWeight.w800, color: const Color(0xFF0A163A), height: 1.06)),
                const SizedBox(height: 4),
                Text('Track jobs, applicants, and hiring activity.', style: TextStyle(color: const Color(0xFF5E6682), fontSize: compact ? 14 : 16)),
                const SizedBox(height: 12),
                _planCountdownCard(compact: compact),
                SizedBox(height: compact ? 10 : 14),
                Row(
                  children: <Widget>[
                    Expanded(child: _searchInput()),
                    const SizedBox(width: 10),
                    _chipBtn(
                      Icons.calendar_today_outlined,
                      DateFormat('MMM d').format(selectedDate),
                      _pickDate,
                      compact: compact,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: <Widget>[
                    Expanded(child: _statusInput()),
                    const SizedBox(width: 10),
                    _chipBtn(Icons.tune, 'Filter', _openFilterSheet, compact: compact),
                  ],
                ),
                const SizedBox(height: 14),
                LayoutBuilder(
                  builder: (BuildContext context, BoxConstraints c) {
                    const double gap = 8;
                    final double w = (c.maxWidth - gap) / 2;
                    return Wrap(
                      spacing: gap,
                      runSpacing: gap,
                      children: <Widget>[
                        _metricCard(w, Icons.business_center_rounded, const Color(0xFF2F6BFF), controller.totalJobsPosted.toString(), 'Total Jobs\nPosted', () => _openMetric(EmployerMetricDetailsScreen.totalJobs), compact: compact),
                        _metricCard(w, Icons.cases_rounded, const Color(0xFF10B981), controller.activeJobsCount.toString(), 'Active Jobs', () => _openMetric(EmployerMetricDetailsScreen.activeJobs), compact: compact),
                        _metricCard(w, Icons.groups_rounded, const Color(0xFF7C3AED), controller.totalApplicants.toString(), 'Total\nApplicants', () => _openMetric(EmployerMetricDetailsScreen.totalApplicants), compact: compact),
                        _metricCard(w, Icons.verified_rounded, const Color(0xFFF97316), controller.shortlistedCount.toString(), 'Shortlisted', () => _openMetric(EmployerMetricDetailsScreen.shortlisted), compact: compact),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 16),
                _titleRow('Recent Applications', () => Get.toNamed(AppRoutes.applicants)),
                const SizedBox(height: 8),
                _recentCard(recent),
                const SizedBox(height: 16),
                _titleRow('Active Jobs', () => _openMetric(EmployerMetricDetailsScreen.activeJobs)),
                const SizedBox(height: 8),
                if (jobs.isEmpty) _emptyCard('No jobs match your filters'),
                ...jobs.map(_jobCard),
              ],
            );
          }),
          Positioned(
            right: 16,
            bottom: 98,
            child: InkWell(
              borderRadius: BorderRadius.circular(38),
              onTap: () {
                if (!subscriptionController.hasEmployerPlan) {
                  Get.toNamed(AppRoutes.employerSubscription, arguments: <String, dynamic>{'redirectToPostJob': true});
                  return;
                }
                Get.toNamed(AppRoutes.postJob);
              },
              child: Container(
                width: compact ? 66 : 72,
                height: compact ? 66 : 72,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: <Color>[AppColors.gradientStart, AppColors.gradientEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: <BoxShadow>[BoxShadow(color: Color(0x332F6BFF), blurRadius: 16, offset: Offset(0, 8))],
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(Icons.add, color: Colors.white, size: compact ? 24 : 26),
                    Text('Post Job', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w700, fontSize: compact ? 10 : 11)),
                  ],
                ),
              ),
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
          width: 42,
          height: 42,
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFE6E9F2))),
          child: Icon(icon, size: 20, color: const Color(0xFF303C67)),
        ),
      ),
    );
  }

  Widget _searchInput() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE6E9F2))),
      child: TextField(
        controller: searchController,
        onChanged: (_) => setState(() {}),
        decoration: const InputDecoration(
          hintText: 'Search jobs, applicants...',
          prefixIcon: Icon(Icons.search_rounded),
          border: InputBorder.none,
          contentPadding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }

  Widget _statusInput() {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE6E9F2))),
      child: TextField(
        readOnly: true,
        onTap: _openFilterSheet,
        decoration: InputDecoration(
          hintText: statusFilter == 'All' ? 'All statuses' : statusFilter,
          prefixIcon: const Icon(Icons.insights_outlined),
          suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        ),
      ),
    );
  }

  Widget _chipBtn(IconData icon, String label, VoidCallback onTap, {required bool compact}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 14, vertical: compact ? 10 : 12),
        decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), border: Border.all(color: const Color(0xFFE6E9F2))),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(icon, size: compact ? 15 : 18, color: const Color(0xFF576189)),
            SizedBox(width: compact ? 6 : 8),
            Text(
              label,
              style: TextStyle(
                color: const Color(0xFF28345F),
                fontWeight: FontWeight.w700,
                fontSize: compact ? 12 : 13,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metricCard(
    double width,
    IconData icon,
    Color c,
    String value,
    String label,
    VoidCallback onTap, {
    required bool compact,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: width,
        padding: EdgeInsets.all(compact ? 10 : 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFE6E9F2)),
          boxShadow: const <BoxShadow>[BoxShadow(color: Color(0x11000000), blurRadius: 12, offset: Offset(0, 5))],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            CircleAvatar(
              radius: compact ? 18 : 21,
              backgroundColor: c,
              child: Icon(icon, color: Colors.white, size: compact ? 16 : 19),
            ),
            SizedBox(height: compact ? 7 : 9),
            Text(
              value,
              style: TextStyle(
                fontSize: compact ? 21 : 24,
                fontWeight: FontWeight.w800,
                color: const Color(0xFF0A163A),
              ),
            ),
            Text(
              label,
              style: TextStyle(
                color: const Color(0xFF4C5472),
                fontSize: compact ? 12 : 13,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
            SizedBox(height: compact ? 5 : 6),
            Text(
              'Tap to view details',
              style: TextStyle(color: c, fontWeight: FontWeight.w700, fontSize: compact ? 10 : 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget _planCountdownCard({required bool compact}) {
    final bool active = subscriptionController.hasEmployerPlan;
    final String title = active ? 'Employer Plan Active' : 'No Active Employer Plan';
    final String subtitle = active
        ? subscriptionController.employerPlanExpiryLabel
        : 'Activate a plan to unlock job posting';

    return Container(
      padding: EdgeInsets.all(compact ? 12 : 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(18),
        gradient: const LinearGradient(
          colors: <Color>[AppColors.gradientStart, AppColors.gradientEnd],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x332F6BFF),
            blurRadius: 16,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: <Widget>[
          Container(
            width: compact ? 42 : 46,
            height: compact ? 42 : 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(Icons.timer_outlined, color: Colors.white),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: compact ? 14 : 15,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subscriptionController.employerPlanLabel,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          FilledButton(
            onPressed: () => Get.toNamed(AppRoutes.employerSubscription),
            style: FilledButton.styleFrom(
              backgroundColor: Colors.white,
              foregroundColor: AppColors.primary,
            ),
            child: Text(active ? 'Manage' : 'Activate'),
          ),
        ],
      ),
    );
  }

  Widget _titleRow(String title, VoidCallback onTap) {
    return Row(
      children: <Widget>[
        Text(title, style: const TextStyle(color: Color(0xFF0A163A), fontWeight: FontWeight.w800, fontSize: 18)),
        const Spacer(),
        TextButton.icon(
          onPressed: onTap,

          icon: const Icon(Icons.chevron_right_rounded),
          label: const Text('View All'),
          style: TextButton.styleFrom(foregroundColor: AppColors.primary),
        ),
      ],
    );
  }

  Widget _recentCard(List<ApplicantModel> list) {
    if (list.isEmpty) {
      return _emptyCard('No recent applications match your filters');
    }

    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(22), border: Border.all(color: const Color(0xFFE6E9F2))),
      child: Column(
        children: list.take(3).toList().asMap().entries.map((entry) {
          final int i = entry.key;
          final ApplicantModel a = entry.value;
          final bool showDivider = i != list.take(3).length - 1;
          return Column(
            children: <Widget>[
              InkWell(
                onTap: () => Get.toNamed(AppRoutes.applicantDetail, arguments: a),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: <Widget>[
                      CircleAvatar(radius: 24, backgroundColor: const Color(0xFFE6ECFF), child: Text(_initials(a.name), style: const TextStyle(fontWeight: FontWeight.w700))),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(a.name, style: const TextStyle(color: Color(0xFF0A163A), fontWeight: FontWeight.w700, fontSize: 18)),
                            Text('${a.title} • ${a.experience} Experience', style: const TextStyle(color: Color(0xFF5E6682))),
                            Text('Applied on ${DateFormat('MMM d, y').format(selectedDate.subtract(Duration(days: i)))}', style: const TextStyle(color: Color(0xFF767E98))),
                          ],
                        ),
                      ),
                      _statusChip(a.status),
                    ],
                  ),
                ),
              ),
              if (showDivider) const Divider(height: 1, color: Color(0xFFE8ECF7)),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _jobCard(JobModel job) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE6E9F2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(job.title, style: const TextStyle(color: Color(0xFF0A163A), fontWeight: FontWeight.w800, fontSize: 20)),
          const SizedBox(height: 4),
          Text('${job.location} • ${job.jobType}', style: const TextStyle(color: Color(0xFF5E6682))),
          const SizedBox(height: 8),
          _statusChip(job.status),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => Get.toNamed(AppRoutes.postJob, arguments: job),
                  icon: const Icon(Icons.edit_outlined, size: 16),
                  label: const Text('Edit'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.icon(
                  onPressed: job.isPaused ? () => controller.activateJob(job.id) : () => controller.pauseJob(job.id),
                  icon: Icon(job.isPaused ? Icons.play_circle_outline_rounded : Icons.pause_circle_outline_rounded, size: 16),
                  label: Text(job.isPaused ? 'Activate' : 'Pause'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: job.isClosed ? null : () => controller.closeJob(job.id),
                  icon: const Icon(Icons.cancel_outlined, size: 16),
                  label: Text(job.isClosed ? 'Closed' : 'Close'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFD9465A),
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
                    textStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusChip(String status) {
    Color bg = const Color(0xFFEAF0FF);
    Color fg = AppColors.primary;
    if (status == 'Rejected') {
      bg = const Color(0xFFFFEBEE);
      fg = const Color(0xFFD32F2F);
    } else if (status == 'Shortlisted' || status == 'Active') {
      bg = const Color(0xFFE7F8F0);
      fg = const Color(0xFF14995F);
    } else if (status == 'Paused') {
      bg = const Color(0xFFFFF4DB);
      fg = const Color(0xFFCE7A00);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Text(status, style: TextStyle(color: fg, fontWeight: FontWeight.w700, fontSize: 13)),
    );
  }

  Widget _emptyCard(String message) {
    return Container(
      padding: const EdgeInsets.all(AppConstants.padding),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), border: Border.all(color: const Color(0xFFE6E9F2))),
      child: Text(message, style: const TextStyle(color: Color(0xFF667094))),
    );
  }

  Future<void> _pickDate() async {
    final DateTime now = DateTime.now();
    final DateTime? result = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 5),
      lastDate: DateTime(now.year + 5),
      initialDate: selectedDate,
    );
    if (result != null) {
      setState(() => selectedDate = result);
    }
  }

  void _openFilterSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (BuildContext context) {
        final List<String> options = <String>['All', 'Applied', 'Shortlisted', 'Rejected'];
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: options
                .map((String option) => ChoiceChip(
                      label: Text(option),
                      selected: statusFilter == option,
                      onSelected: (bool selected) {
                        if (!selected) return;
                        setState(() => statusFilter = option);
                        Navigator.of(context).pop();
                      },
                    ))
                .toList(),
          ),
        );
      },
    );
  }

  List<ApplicantModel> _filterApplicants(List<ApplicantModel> source) {
    final String q = searchController.text.trim().toLowerCase();
    return source.where((ApplicantModel e) {
      final bool matchQ = q.isEmpty || e.name.toLowerCase().contains(q) || e.title.toLowerCase().contains(q) || e.skills.any((String s) => s.toLowerCase().contains(q));
      final bool matchStatus = statusFilter == 'All' || e.status == statusFilter;
      return matchQ && matchStatus;
    }).toList();
  }

  List<JobModel> _filterJobs(List<JobModel> source) {
    final String q = searchController.text.trim().toLowerCase();
    return source.where((JobModel e) {
      return q.isEmpty || e.title.toLowerCase().contains(q) || e.location.toLowerCase().contains(q) || e.skills.any((String s) => s.toLowerCase().contains(q));
    }).toList();
  }

  String _name() {
    final String n = companyController.companyNameController.text.trim();
    return n.isEmpty ? 'Employer' : n;
  }

  String _initials(String input) {
    final List<String> parts = input.trim().split(RegExp(r'\s+')).where((String e) => e.isNotEmpty).toList();
    if (parts.isEmpty) return 'AR';
    if (parts.length == 1) return parts.first.substring(0, parts.first.length > 1 ? 2 : 1).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  void _openMetric(String metric) {
    Get.toNamed(AppRoutes.employerMetricDetails, arguments: metric);
  }
}


