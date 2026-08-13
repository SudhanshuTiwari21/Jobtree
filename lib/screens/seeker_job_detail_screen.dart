import 'package:flutter/material.dart';

import '../app_responsive.dart';
import '../application_chat_screen.dart';
import '../data/job_taxonomy_catalog.dart';
import '../services/api_service.dart';
import '../services/india_city_service.dart';
import '../theme/jobtree_theme.dart';
import '../widgets/ui/jobtree_card.dart';
import '../widgets/shift_timing_picker.dart';

/// Full-screen tap-to-zoom preview for a salon photo. Duplicated (small) from
/// the shared `jobtreeOpenMediaUrl` helper in main.dart to avoid a circular
/// import (main.dart already imports this screen).
void _openJobMediaPreview(BuildContext context, String url) {
  if (url.isEmpty) return;
  showDialog<void>(
    context: context,
    barrierColor: Colors.black87,
    builder: (ctx) => Dialog(
      backgroundColor: Colors.black,
      insetPadding: const EdgeInsets.all(12),
      child: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4,
              child: Image.network(
                url,
                fit: BoxFit.contain,
                loadingBuilder: (_, child, prog) {
                  if (prog == null) return child;
                  return const Padding(
                    padding: EdgeInsets.all(48),
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                },
                errorBuilder: (_, __, ___) => const Padding(
                  padding: EdgeInsets.all(24),
                  child: Icon(Icons.broken_image_outlined, color: Colors.white54, size: 48),
                ),
              ),
            ),
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IconButton(
              icon: const Icon(Icons.close, color: Colors.white),
              onPressed: () => Navigator.pop(ctx),
            ),
          ),
        ],
      ),
    ),
  );
}

String _facilityDisplayLabel(String id, bool hi) {
  switch (id) {
    case 'accommodation':
      return hi ? 'रहने की सुविधा' : 'Accommodation';
    case 'food':
      return hi ? 'खाना मिलता है' : 'Food provided';
    case 'incentives':
      return hi ? 'इंसेंटिव' : 'Incentives';
    case 'paid_leave':
      return hi ? 'पेड छुट्टी' : 'Paid leave';
    case 'training':
      return hi ? 'ट्रेनिंग' : 'Training';
    default:
      return id.replaceAll('_', ' ');
  }
}

String _roleLabel(SeekerJobItem job, JobTaxonomyCatalog? taxonomy, bool hi) {
  final custom = job.customRoleName?.trim();
  if (custom != null && custom.isNotEmpty) return custom;
  return taxonomy?.categoryLabel(job.jobRole, hi) ?? job.displayRole;
}

String _weeklyOffLabel(String code, bool hi) {
  const en = {
    'mon': 'Mon',
    'tue': 'Tue',
    'wed': 'Wed',
    'thu': 'Thu',
    'fri': 'Fri',
    'sat': 'Sat',
    'sun': 'Sun',
    'monday': 'Monday',
    'tuesday': 'Tuesday',
    'wednesday': 'Wednesday',
    'thursday': 'Thursday',
    'friday': 'Friday',
    'saturday': 'Saturday',
    'sunday': 'Sunday',
  };
  const hiMap = {
    'mon': 'सोम',
    'tue': 'मंगल',
    'wed': 'बुध',
    'thu': 'गुरु',
    'fri': 'शुक्र',
    'sat': 'शनि',
    'sun': 'रवि',
    'monday': 'सोमवार',
    'tuesday': 'मंगलवार',
    'wednesday': 'बुधवार',
    'thursday': 'गुरुवार',
    'friday': 'शुक्रवार',
    'saturday': 'शनिवार',
    'sunday': 'रविवार',
  };
  final key = code.trim().toLowerCase();
  if (hi) return hiMap[key] ?? code;
  return en[key] ?? code;
}

/// Full job post details for seekers (all fields employer entered).
class SeekerJobDetailScreen extends StatefulWidget {
  final bool hindi;
  final SeekerJobItem job;
  final void Function(SeekerJobItem updated)? onJobUpdated;
  final bool hideApplyButton;
  final bool hideCallChat;

  const SeekerJobDetailScreen({
    super.key,
    required this.hindi,
    required this.job,
    this.onJobUpdated,
    this.hideApplyButton = false,
    this.hideCallChat = true,
  });

  @override
  State<SeekerJobDetailScreen> createState() => _SeekerJobDetailScreenState();
}

class _SeekerJobDetailScreenState extends State<SeekerJobDetailScreen> {
  final ApiService _api = ApiService();
  late SeekerJobItem _job;
  JobTaxonomyCatalog? _taxonomy;

  @override
  void initState() {
    super.initState();
    _job = widget.job;
    JobTaxonomyCatalog.instance().then((c) {
      if (mounted) setState(() => _taxonomy = c);
    });
  }

  SeekerJobItem _copyApplied(SeekerJobItem j) => SeekerJobItem(
        id: j.id,
        jobRole: j.jobRole,
        customRoleName: j.customRoleName,
        location: j.location,
        salaryMin: j.salaryMin,
        salaryMax: j.salaryMax,
        workType: j.workType,
        experience: j.experience,
        salonName: j.salonName,
        salonPhone: j.salonPhone,
        description: j.description,
        status: j.status,
        hasApplied: true,
        applicationId: j.applicationId,
        applicationStatus: j.applicationStatus ?? 'applied',
        createdAt: j.createdAt,
        salonPhotoUrls: j.salonPhotoUrls,
        salonVerificationStatus: j.salonVerificationStatus,
        skills: j.skills,
        shiftType: j.shiftType,
        weeklyOff: j.weeklyOff,
        facilities: j.facilities,
        numberOfStaff: j.numberOfStaff,
        accommodation: j.accommodation,
      );

  String _fmtSalary(double v) {
    if (v >= 1000) return '₹${(v / 1000).toStringAsFixed(0)}K';
    return '₹${v.toStringAsFixed(0)}';
  }

  String? _shiftLabel(bool hi) {
    final timing = ShiftTimingState.fromJob(
      shiftType: _job.shiftType,
      description: _job.description,
    );
    if (_job.shiftType == null &&
        ShiftTimingMeta.parseFromDescription(_job.description) == null) {
      return null;
    }
    return timing.displayLabel(hi);
  }

  Future<void> _apply() async {
    if (_job.hasApplied) return;
    final res = await _api.applyToJob(_job.id);
    if (!mounted) return;
    final hi = widget.hindi;
    if (res.success) {
      setState(() => _job = _copyApplied(_job));
      widget.onJobUpdated?.call(_job);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(hi ? 'आवेदन सफल' : 'Application submitted'), backgroundColor: Colors.green),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(res.message ?? (hi ? 'पहले ही आवेदन किया' : 'Already applied')), backgroundColor: Colors.orange),
      );
    }
  }

  Future<void> _call() async {
    if (!_job.callChatUnlocked) return;
    final hi = widget.hindi;
    String? applicationId = _job.applicationId;
    if (applicationId == null || applicationId.isEmpty) {
      final appsRes = await _api.getSeekerApplications(limit: 100);
      if (appsRes.success && appsRes.data != null) {
        for (final app in appsRes.data!) {
          final jobMap = app['job'];
          final jid = app['jobId']?.toString() ?? (jobMap is Map ? jobMap['id']?.toString() : null);
          if (jid == _job.id) {
            applicationId = app['id']?.toString();
            break;
          }
        }
      }
    }
    if (!mounted || applicationId == null || applicationId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(hi ? 'कॉल शुरू नहीं हो सकी' : 'Could not start the call')),
      );
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(hi ? 'कॉल कनेक्ट हो रही है…' : 'Connecting your call…'),
        duration: const Duration(seconds: 2),
      ),
    );
    final callRes = await _api.initiateSeekerSecureCall(applicationId);
    if (!mounted) return;
    if (callRes.success) {
      final opened = await ApiService.openMaskedCallDialer(callRes.data);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(opened
              ? (hi ? 'डायलर में जॉबट्री नंबर डायल करें' : 'Dial the Jobtree number shown in your dialer')
              : (hi ? 'डायलर नहीं खुल सका' : 'Could not open the phone dialer')),
          backgroundColor: opened ? Colors.green : Colors.orange,
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(callRes.message ?? (hi ? 'कॉल नहीं हो सकी' : 'Call could not be connected')),
          backgroundColor: Colors.orange,
        ),
      );
    }
  }

  Future<void> _chat() async {
    if (!_job.callChatUnlocked) return;
    final hi = widget.hindi;
    String? applicationId = _job.applicationId;
    if (applicationId == null || applicationId.isEmpty) {
      final appsRes = await _api.getSeekerApplications(limit: 100);
      if (appsRes.success && appsRes.data != null) {
        for (final app in appsRes.data!) {
          final jobMap = app['job'];
          final jid = app['jobId']?.toString() ?? (jobMap is Map ? jobMap['id']?.toString() : null);
          if (jid == _job.id) {
            applicationId = app['id']?.toString();
            break;
          }
        }
      }
    }
    if (!mounted || applicationId == null) return;
    final roleLabel = _roleLabel(_job, _taxonomy, hi);
    final title = _job.salonName != null && _job.salonName!.isNotEmpty
        ? '${_job.salonName} · $roleLabel'
        : roleLabel;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => ApplicationChatScreen(
          applicationId: applicationId!,
          languageCode: hi ? 'hi' : 'en',
          title: title,
          isSalonOwner: false,
        ),
      ),
    );
  }

  Widget _row(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(label, style: TextStyle(fontSize: 13, color: Colors.grey.shade600, fontWeight: FontWeight.w500)),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 3,
            child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: Color(0xFF121A2C))),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn({required String label, required IconData icon, required VoidCallback? onPressed}) {
    return Expanded(
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, size: 16),
        label: Text(label, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFF3D3D7B),
          side: const BorderSide(color: Color(0xFF3D3D7B)),
          padding: const EdgeInsets.symmetric(vertical: 10),
        ),
      ),
    );
  }

  Widget _employerAvatarFallback(String letter) {
    return Container(
      width: 56,
      height: 56,
      alignment: Alignment.center,
      color: JobtreeColors.primary,
      child: Text(
        letter,
        style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w700),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.hindi;
    final roleLabel = _roleLabel(_job, _taxonomy, hi);
    final skills = _job.skills;
    final skillText = skills.isEmpty
        ? '-'
        : skills.map((s) => _taxonomy?.compoundLabel(s, hi) ?? s).join(', ');
    final desc = ShiftTimingMeta.stripMeta(_job.description ?? '');
    final showApply = !widget.hideApplyButton && !_job.hasApplied;
    // Call/Chat only after employer shortlists (spam wall).
    final showCallChat = _job.callChatUnlocked;
    final name = (_job.salonName ?? '').trim();
    final photos = _job.salonPhotoUrls;
    final facilities = _job.facilities;
    final letter = name.isNotEmpty ? name[0].toUpperCase() : 'S';
    final weekly = _job.weeklyOff.map((d) => _weeklyOffLabel(d, hi)).join(', ');

    return Scaffold(
      backgroundColor: JobtreeColors.surface,
      appBar: AppBar(
        elevation: 0,
        title: Text(roleLabel, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 17)),
      ),
      body: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        padding: AppResponsive.scrollScreenPadding(context, bottom: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            JobtreeCard(
              borderColor: AppResponsive.ownerHomeCardBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipOval(
                        child: (photos.isNotEmpty)
                            ? Image.network(
                                photos.first,
                                width: 56,
                                height: 56,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => _employerAvatarFallback(letter),
                              )
                            : _employerAvatarFallback(letter),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    name.isEmpty ? (hi ? 'सैलून / बिज़नेस' : 'Salon / Business') : name,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Color(0xFF121A2C)),
                                  ),
                                ),
                                if (_job.isSalonVerified) ...[
                                  const SizedBox(width: 4),
                                  const Icon(Icons.verified, size: 16, color: Color(0xFF1565C0)),
                                ],
                              ],
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on_outlined, size: 14, color: Colors.grey.shade500),
                                const SizedBox(width: 2),
                                Expanded(
                                  child: Text(
                                    IndiaCityService.displayLabel(_job.location, hindi: hi),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _row(hi ? 'जॉब टाइप' : 'Job type', roleLabel),
                  if (skills.isNotEmpty) _row(hi ? 'स्किल्स' : 'Skills', skillText),
                  _row(hi ? 'सैलरी रेंज' : 'Salary range', '${_fmtSalary(_job.salaryMin)} - ${_fmtSalary(_job.salaryMax)} ${hi ? 'प्रति माह' : 'per month'}'),
                  if (_job.numberOfStaff != null && _job.numberOfStaff! > 0)
                    _row(hi ? 'वैकेंसी' : 'Vacancies', '${_job.numberOfStaff}'),
                  _row(hi ? 'काम का प्रकार' : 'Work type', _job.workType == 'part_time' ? (hi ? 'पार्ट टाइम' : 'Part time') : (hi ? 'फुल टाइम' : 'Full time')),
                  _row(hi ? 'अनुभव' : 'Experience', _job.experience == 'fresher_ok' ? (hi ? 'फ्रेशर' : 'Fresher') : (hi ? 'अनुभवी' : 'Experienced')),
                  if (_shiftLabel(hi) != null)
                    _row(hi ? 'शिफ्ट का समय' : 'Shift timing', _shiftLabel(hi)!),
                  if (_job.weeklyOff.isNotEmpty)
                    _row(hi ? 'साप्ताहिक अवकाश' : 'Weekly off', weekly),
                  // Accommodation is shown only as a facilities chip when present - no separate row.
                  if (desc.isNotEmpty) _row(hi ? 'विवरण' : 'Description', desc),
                  if (facilities.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(
                      hi ? 'सुविधाएँ' : 'Facilities',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: facilities
                          .map((f) => Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                                decoration: BoxDecoration(
                                  color: JobtreeColors.primary.withValues(alpha: 0.07),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  _facilityDisplayLabel(f, hi),
                                  style: const TextStyle(fontSize: 12, color: JobtreeColors.primary, fontWeight: FontWeight.w500),
                                ),
                              ))
                          .toList(),
                    ),
                  ],
                  if (photos.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Text(
                      hi ? 'सैलून की फोटो' : 'Salon photos',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      height: 88,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: photos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 8),
                        itemBuilder: (context, i) {
                          final url = photos[i];
                          return GestureDetector(
                            onTap: () => _openJobMediaPreview(context, url),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(url, width: 88, height: 88, fit: BoxFit.cover),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: (showApply || showCallChat)
          ? Container(
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: AppResponsive.ownerHomeCardBorder, width: 1.5)),
              ),
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                  child: Row(
                    children: [
                      if (showApply)
                        _actionBtn(
                          label: hi ? 'अप्लाई करें' : 'Apply',
                          icon: Icons.send_outlined,
                          onPressed: _apply,
                        ),
                      if (showApply && showCallChat) const SizedBox(width: 8),
                      if (showCallChat) ...[
                        _actionBtn(label: hi ? 'कॉल करें' : 'Call', icon: Icons.phone_outlined, onPressed: _call),
                        const SizedBox(width: 8),
                        _actionBtn(label: hi ? 'चैट करें' : 'Chat', icon: Icons.chat_bubble_outline, onPressed: _chat),
                      ],
                    ],
                  ),
                ),
              ),
            )
          : null,
    );
  }
}
