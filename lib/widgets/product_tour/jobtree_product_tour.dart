import 'package:flutter/material.dart';
import 'package:tutorial_coach_mark/tutorial_coach_mark.dart';

import '../../services/product_tour_service.dart';
import '../../theme/jobtree_theme.dart';

/// Spotlight-style guided tour with step counter and skip.
class JobtreeProductTour {
  JobtreeProductTour._();

  static Future<void> showSeekerHomeTour({
    required BuildContext context,
    required bool hindi,
    required GlobalKey browseAllJobsKey,
    required GlobalKey applicationsNavKey,
    required GlobalKey profileNavKey,
  }) async {
    if (!context.mounted) return;
    final show = await ProductTourService.shouldShowSeekerTour();
    if (!show || !context.mounted) return;

    final targets = _buildTargets(
      hindi: hindi,
      steps: [
        _TourStep(
          key: browseAllJobsKey,
          title: hindi ? 'सभी जॉब्स देखें' : 'Browse all jobs',
          body: hindi
              ? 'यहाँ टैप करके अपने शहर की सभी जॉब पोस्ट देखें और फ़िल्टर लगाएँ।'
              : 'Tap here to browse every job post in your area and apply filters.',
        ),
        _TourStep(
          key: applicationsNavKey,
          title: hindi ? 'कहाँ apply किया' : 'Your applications',
          body: hindi
              ? 'जिन जॉब्स पर आपने apply किया, उनकी status यहाँ देखें।'
              : 'Track every job you applied to and chat with employers.',
        ),
        _TourStep(
          key: profileNavKey,
          title: hindi ? 'मेरा प्रोफ़ाइल' : 'Your profile',
          body: hindi
              ? 'प्रोफ़ाइल पूरी करें — बेहतर jobs मिलने की संभावना बढ़ती है।'
              : 'Complete your profile to get matched with better jobs.',
        ),
      ],
      onFinish: ProductTourService.markSeekerTourDone,
    );

    if (!context.mounted) return;
    TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      opacityShadow: 0.82,
      hideSkip: false,
      skipWidget: _skipButton(hindi),
      onFinish: () => ProductTourService.markSeekerTourDone(),
      onSkip: () {
        ProductTourService.markSeekerTourDone();
        return true;
      },
    ).show(context: context);
  }

  static Future<void> showOwnerHomeTour({
    required BuildContext context,
    required bool hindi,
    required GlobalKey postJobFabKey,
    required GlobalKey candidatesNavKey,
    required GlobalKey profileNavKey,
  }) async {
    if (!context.mounted) return;
    final show = await ProductTourService.shouldShowOwnerTour();
    if (!show || !context.mounted) return;

    final targets = _buildTargets(
      hindi: hindi,
      steps: [
        _TourStep(
          key: postJobFabKey,
          title: hindi ? 'नई जॉब पोस्ट करें' : 'Post a new job',
          body: hindi
              ? 'यह + बटन दबाकर 2 मिनट में जॉब पोस्ट करें।'
              : 'Tap + to publish a job in under 2 minutes.',
          align: ContentAlign.top,
        ),
        _TourStep(
          key: candidatesNavKey,
          title: hindi ? 'सभी कैंडिडेट देखें' : 'Browse candidates',
          body: hindi
              ? 'सभी candidates browse करें, filter लगाएँ, shortlist करें।'
              : 'Browse all candidates, filter by city/role, and shortlist.',
        ),
        _TourStep(
          key: profileNavKey,
          title: hindi ? 'मेरा प्रोफ़ाइल' : 'Business profile',
          body: hindi
              ? 'सैलून विवरण, फोटो और verification यहाँ manage करें।'
              : 'Manage salon details, photos, and verification here.',
        ),
      ],
      onFinish: ProductTourService.markOwnerTourDone,
    );

    if (!context.mounted) return;
    TutorialCoachMark(
      targets: targets,
      colorShadow: Colors.black,
      opacityShadow: 0.82,
      hideSkip: false,
      skipWidget: _skipButton(hindi),
      onFinish: () => ProductTourService.markOwnerTourDone(),
      onSkip: () {
        ProductTourService.markOwnerTourDone();
        return true;
      },
    ).show(context: context);
  }

  static List<TargetFocus> _buildTargets({
    required bool hindi,
    required List<_TourStep> steps,
    required Future<void> Function() onFinish,
  }) {
    final total = steps.length;
    return List.generate(steps.length, (i) {
      final step = steps[i];
      return TargetFocus(
        identify: 'step_$i',
        keyTarget: step.key,
        alignSkip: Alignment.topRight,
        enableOverlayTab: true,
        shape: ShapeLightFocus.RRect,
        radius: 14,
        paddingFocus: 8,
        contents: [
          TargetContent(
            align: step.align,
            builder: (context, controller) {
              return _CoachCard(
                stepIndex: i + 1,
                totalSteps: total,
                title: step.title,
                body: step.body,
                hindi: hindi,
                onNext: () {
                  if (i < total - 1) {
                    controller.next();
                  } else {
                    controller.skip();
                    onFinish();
                  }
                },
                isLast: i == total - 1,
              );
            },
          ),
        ],
      );
    });
  }

  static Widget _skipButton(bool hindi) {
    return Padding(
      padding: const EdgeInsets.only(top: 16, right: 16),
      child: Material(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          onTap: () {},
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Text(
              hindi ? 'छोड़ें' : 'Skip',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14),
            ),
          ),
        ),
      ),
    );
  }
}

class _TourStep {
  final GlobalKey key;
  final String title;
  final String body;
  final ContentAlign align;

  const _TourStep({
    required this.key,
    required this.title,
    required this.body,
    this.align = ContentAlign.bottom,
  });
}

class _CoachCard extends StatelessWidget {
  final int stepIndex;
  final int totalSteps;
  final String title;
  final String body;
  final bool hindi;
  final VoidCallback onNext;
  final bool isLast;

  const _CoachCard({
    required this.stepIndex,
    required this.totalSteps,
    required this.title,
    required this.body,
    required this.hindi,
    required this.onNext,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.15),
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            hindi ? 'चरण $stepIndex/$totalSteps' : 'Step $stepIndex/$totalSteps',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: JobtreeColors.primary.withValues(alpha: 0.85),
              letterSpacing: 0.3,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: JobtreeColors.textPrimary),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: TextStyle(fontSize: 14, height: 1.45, color: JobtreeColors.textSecondary),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: onNext,
            style: FilledButton.styleFrom(
              backgroundColor: JobtreeColors.primary,
              minimumSize: const Size(double.infinity, 44),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              isLast ? (hindi ? 'समझ गया' : 'Got it') : (hindi ? 'आगे' : 'Next'),
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}
