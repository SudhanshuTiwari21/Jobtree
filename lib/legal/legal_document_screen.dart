import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import 'jobtree_legal_content.dart';

enum LegalDocumentType { terms, privacy }

class LegalDocumentScreen extends StatelessWidget {
  final LanguageLike language;
  final LegalDocumentType type;

  const LegalDocumentScreen({
    super.key,
    required this.language,
    required this.type,
  });

  /// Accepts either the app's Language enum via [isHindi], without importing
  /// main.dart (avoids circular imports).
  factory LegalDocumentScreen.forApp({
    required bool hindi,
    required LegalDocumentType type,
  }) {
    return LegalDocumentScreen(
      language: hindi ? LanguageLike.hindi : LanguageLike.english,
      type: type,
    );
  }

  bool get _hi => language == LanguageLike.hindi;

  @override
  Widget build(BuildContext context) {
    final isTerms = type == LegalDocumentType.terms;
    final title = isTerms
        ? (_hi ? 'नियम और शर्तें' : 'Terms & Conditions')
        : (_hi ? 'गोपनीयता नीति' : 'Privacy Policy');
    final sections = isTerms
        ? JobtreeLegalContent.terms(hindi: _hi)
        : JobtreeLegalContent.privacy(hindi: _hi);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF121A2C)),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: Color(0xFF121A2C),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Text(
            isTerms
                ? (_hi
                    ? 'Jobtree Technologies Private Limited'
                    : 'JOBTREE – TERMS AND CONDITIONS')
                : (_hi
                    ? 'JOBTREE – गोपनीयता नीति'
                    : 'JOBTREE – PRIVACY POLICY'),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              color: Color(0xFF121A2C),
            ),
          ),
          if (!isTerms) ...[
            const SizedBox(height: 6),
            Text(
              _hi
                  ? 'प्रभावी तिथि: ${JobtreeLegalContent.privacyEffectiveDate}'
                  : 'Effective Date: ${JobtreeLegalContent.privacyEffectiveDate}',
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
          const SizedBox(height: 20),
          for (final section in sections) ...[
            Text(
              section.title,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: Color(0xFF121A2C),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              section.body,
              style: TextStyle(
                fontSize: 14,
                height: 1.55,
                color: Colors.grey.shade800,
              ),
            ),
            const SizedBox(height: 20),
          ],
          InkWell(
            onTap: () async {
              final uri = Uri.parse(
                'mailto:${JobtreeLegalContent.supportEmail}?subject=${Uri.encodeComponent(title)}',
              );
              if (await canLaunchUrl(uri)) {
                await launchUrl(uri);
              }
            },
            child: Text(
              JobtreeLegalContent.supportEmail,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: Color(0xFF3D3D7B),
                decoration: TextDecoration.underline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

enum LanguageLike { english, hindi }
