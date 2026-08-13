import 'package:flutter/material.dart';

import '../app_responsive.dart';
import '../data/job_taxonomy_catalog.dart';
import '../theme/jobtree_theme.dart';

/// Full-screen picker: choose category, then multi-select sub-skills. Returns [JobTaxonomyPickResult].
class JobTaxonomySelectionScreen extends StatefulWidget {
  final bool hindi;
  final JobTaxonomyCatalog catalog;
  final String? initialCategoryId;
  final List<String> initialCompoundSkills;
  final bool forSeekerProfile;

  const JobTaxonomySelectionScreen({
    super.key,
    required this.hindi,
    required this.catalog,
    this.initialCategoryId,
    this.initialCompoundSkills = const [],
    this.forSeekerProfile = false,
  });

  @override
  State<JobTaxonomySelectionScreen> createState() => _JobTaxonomySelectionScreenState();
}

class _JobTaxonomySelectionScreenState extends State<JobTaxonomySelectionScreen> {
  int _step = 0;
  String _query = '';
  JobTaxonomyCategory? _cat;
  final Set<String> _picked = {};
  String? _expandedSectionId;
  final Map<String, GlobalKey> _sectionKeys = {};

  static const _barA = Color(0xFF3D3D7B);
  static const _barB = Color(0xFFF9A825);

  @override
  void initState() {
    super.initState();
    _cat = widget.catalog.categoryById(widget.initialCategoryId);
    for (final x in widget.initialCompoundSkills) {
      _picked.add(x);
    }
    if (_cat != null) {
      for (final sec in widget.catalog.sections) {
        if (sec.categories.any((c) => c.id == _cat!.id)) {
          _expandedSectionId = sec.id;
          break;
        }
      }
    }
  }

  GlobalKey _keyFor(String id) => _sectionKeys.putIfAbsent(id, GlobalKey.new);

  void _onExpand(String sectionId, bool open) {
    setState(() => _expandedSectionId = open ? sectionId : null);
    if (open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _keyFor(sectionId).currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.05,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.hindi;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF121A2C),
        elevation: 0,
        title: Text(
          _step == 0
              ? (hi ? 'जॉब टाइप चुनें' : 'Choose job type')
              : (hi ? 'स्किल सेट चुनें' : 'Choose skill set'),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            if (_step == 1) {
              setState(() => _step = 0);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          if (_step == 1 && _cat != null)
            TextButton(
              onPressed: () {
                final skills = _picked.where((e) => e.startsWith('${_cat!.id}/')).toList();
                if (widget.forSeekerProfile &&
                    _cat!.subcategories.isNotEmpty &&
                    skills.isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        hi
                            ? 'कम से कम एक स्किल चुनें'
                            : 'Select at least one skill',
                      ),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }
                Navigator.pop(
                  context,
                  JobTaxonomyPickResult(categoryId: _cat!.id, compoundSkillIds: skills),
                );
              },
              child: Text(hi ? 'सेव करें' : 'Save', style: const TextStyle(fontWeight: FontWeight.w600)),
            ),
        ],
      ),
      body: _step == 0 ? _buildCategoryStep(hi) : _buildSubStep(hi),
    );
  }

  Widget _buildCategoryStep(bool hi) {
    final sections = widget.catalog.sections.where((s) => s.id != 'legacy_quick_roles').toList();
    return Column(
      children: [
        Padding(
          padding: AppResponsive.scrollScreenPadding(context, bottom: 8),
          child: TextField(
            decoration: InputDecoration(
              hintText: hi ? 'खोजें…' : 'Search roles…',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              isDense: true,
            ),
            onChanged: (v) => setState(() => _query = v),
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
            itemCount: sections.length,
            itemBuilder: (context, si) {
              final sec = sections[si];
              final children = sec.categories
                  .where((c) {
                    final q = _query.trim().toLowerCase();
                    if (q.isEmpty) return true;
                    return c.labelEn.toLowerCase().contains(q) ||
                        c.labelHi.toLowerCase().contains(q) ||
                        c.id.toLowerCase().contains(q);
                  })
                  .toList();
              if (children.isEmpty) return const SizedBox.shrink();
              final barColor = si.isEven ? _barA : _barB;
              final expanded = _expandedSectionId == sec.id || _query.trim().isNotEmpty;
              return Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: KeyedSubtree(
                  key: _keyFor(sec.id),
                  child: Material(
                    color: barColor.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                    child: Theme(
                      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                      child: ExpansionTile(
                        key: ValueKey('${sec.id}-$expanded'),
                        initiallyExpanded: expanded,
                        onExpansionChanged: (open) => _onExpand(sec.id, open),
                        tilePadding: const EdgeInsets.symmetric(horizontal: 10),
                        childrenPadding: EdgeInsets.zero,
                        dense: true,
                        visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
                        collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        leading: Container(
                          width: 4,
                          height: 28,
                          decoration: BoxDecoration(color: barColor, borderRadius: BorderRadius.circular(4)),
                        ),
                        title: Text(
                          sec.labelFor(hi),
                          style: TextStyle(fontWeight: FontWeight.w700, color: barColor, fontSize: 14),
                        ),
                        children: children
                            .map(
                              (c) => ListTile(
                                dense: true,
                                visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
                                title: Text(c.labelFor(hi), maxLines: 2, overflow: TextOverflow.ellipsis),
                                trailing: const Icon(Icons.chevron_right),
                                onTap: () {
                                  setState(() {
                                    if (_cat?.id != c.id) {
                                      _picked.removeWhere((e) => !e.startsWith('${c.id}/'));
                                    }
                                    _cat = c;
                                    _step = 1;
                                  });
                                },
                              ),
                            )
                            .toList(),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildSubStep(bool hi) {
    final c = _cat!;
    return ListView(
      padding: AppResponsive.scrollScreenPadding(context, top: 16, bottom: 24),
      children: [
        Text(
          c.labelFor(hi),
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF121A2C)),
        ),
        const SizedBox(height: 4),
        Text(
          widget.forSeekerProfile
              ? (hi ? 'आप को क्या क्या skills आती हैं – चुनें' : 'Select skills you have')
              : (hi ? 'उम्मीदवार को क्या क्या आना चाहिए' : 'What should the applicant know'),
          style: TextStyle(fontSize: 13, color: Colors.grey.shade700),
        ),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: c.subcategories.map((s) {
            final compound = c.compoundId(s);
            final on = _picked.contains(compound);
            return FilterChip(
              label: Text(
                s.labelFor(hi),
                style: const TextStyle(fontSize: 12),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              selected: on,
              selectedColor: JobtreeColors.primary.withValues(alpha: 0.15),
              checkmarkColor: JobtreeColors.primary,
              onSelected: (_) {
                setState(() {
                  if (on) {
                    _picked.remove(compound);
                  } else {
                    _picked.add(compound);
                  }
                });
              },
            );
          }).toList(),
        ),
      ],
    );
  }
}
