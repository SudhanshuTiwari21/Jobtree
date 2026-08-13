import 'package:flutter/material.dart';

import '../data/job_taxonomy_catalog.dart';
import '../theme/jobtree_theme.dart';

/// Searchable job-type picker: collapses after selection; one accordion open at a time.
/// Alternating theme colors on section bars; no legacy "earlier job types" section.
class JobTypeFilterPicker extends StatefulWidget {
  final bool hindi;
  final JobTaxonomyCatalog taxonomy;
  final String? selectedCategoryId;
  final ValueChanged<String?> onSelected;
  final String allTypesLabel;

  const JobTypeFilterPicker({
    super.key,
    required this.hindi,
    required this.taxonomy,
    required this.selectedCategoryId,
    required this.onSelected,
    required this.allTypesLabel,
  });

  @override
  State<JobTypeFilterPicker> createState() => _JobTypeFilterPickerState();
}

class _JobTypeFilterPickerState extends State<JobTypeFilterPicker> {
  String _query = '';
  String? _expandedSectionId;
  bool _panelOpen = false;
  final ScrollController _scrollController = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {};

  static const _barA = Color(0xFF3D3D7B);
  static const _barB = Color(0xFFF9A825);

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  GlobalKey _keyFor(String sectionId) =>
      _sectionKeys.putIfAbsent(sectionId, GlobalKey.new);

  @override
  void initState() {
    super.initState();
    _expandedSectionId = _sectionForCategory(widget.selectedCategoryId);
  }

  String? _sectionForCategory(String? catId) {
    if (catId == null || catId.isEmpty) return null;
    for (final sec in widget.taxonomy.sections) {
      if (sec.categories.any((c) => c.id == catId)) return sec.id;
    }
    return null;
  }

  bool _matchesQuery(JobTaxonomyCategory c) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return c.labelEn.toLowerCase().contains(q) ||
        c.labelHi.toLowerCase().contains(q) ||
        c.id.toLowerCase().contains(q);
  }

  void _select(String? id) {
    widget.onSelected(id);
    setState(() {
      _panelOpen = false;
      _expandedSectionId = null;
      _query = '';
    });
  }

  void _onSectionExpansion(String sectionId, bool open) {
    setState(() => _expandedSectionId = open ? sectionId : null);
    if (open) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _keyFor(sectionId).currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            alignment: 0.02,
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  String get _summaryLabel {
    final id = widget.selectedCategoryId;
    if (id == null || id.isEmpty) return widget.allTypesLabel;
    return widget.taxonomy.categoryLabel(id, widget.hindi);
  }

  @override
  Widget build(BuildContext context) {
    final hi = widget.hindi;
    final sections = widget.taxonomy.sections.where((s) => s.id != 'legacy_quick_roles').toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: JobtreeColors.primary.withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: JobtreeColors.primary.withValues(alpha: 0.06),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
              onTap: () => setState(() => _panelOpen = !_panelOpen),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      JobtreeColors.primary.withValues(alpha: 0.08),
                      const Color(0xFFF9A825).withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _summaryLabel,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: widget.selectedCategoryId != null ? FontWeight.w700 : FontWeight.w600,
                          color: widget.selectedCategoryId != null
                              ? JobtreeColors.primary
                              : const Color(0xFF121A2C),
                        ),
                      ),
                    ),
                    Icon(
                      _panelOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: JobtreeColors.primary,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_panelOpen) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 6),
              child: TextField(
                decoration: InputDecoration(
                  hintText: hi ? 'जॉब टाइप खोजें…' : 'Search job type…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  isDense: true,
                  filled: true,
                  fillColor: Colors.grey.shade50,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
            ),
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ListView(
                controller: _scrollController,
                shrinkWrap: true,
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 8),
                children: [
                  ListTile(
                    dense: true,
                    visualDensity: const VisualDensity(horizontal: 0, vertical: -2),
                    title: Text(widget.allTypesLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    leading: Radio<String?>(
                      value: null,
                      groupValue: widget.selectedCategoryId,
                      activeColor: JobtreeColors.primary,
                      onChanged: (_) => _select(null),
                    ),
                    onTap: () => _select(null),
                  ),
                  const SizedBox(height: 4),
                  ...List.generate(sections.length, (i) {
                    final sec = sections[i];
                    final children = sec.categories.where(_matchesQuery).toList();
                    if (_query.trim().isNotEmpty && children.isEmpty) return const SizedBox.shrink();
                    final expanded = _expandedSectionId == sec.id || _query.trim().isNotEmpty;
                    final barColor = i.isEven ? _barA : _barB;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: KeyedSubtree(
                        key: _keyFor(sec.id),
                        child: Material(
                          color: barColor.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(10),
                          child: Theme(
                            data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                            child: ExpansionTile(
                              key: ValueKey('${sec.id}-$expanded'),
                              initiallyExpanded: expanded,
                              onExpansionChanged: (open) => _onSectionExpansion(sec.id, open),
                              tilePadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                              childrenPadding: EdgeInsets.zero,
                              dense: true,
                              visualDensity: const VisualDensity(horizontal: 0, vertical: -3),
                              collapsedShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              leading: Container(
                                width: 4,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: barColor,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                              title: Text(
                                sec.labelFor(hi),
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: barColor,
                                ),
                              ),
                              children: children
                                  .map(
                                    (c) => ListTile(
                                      dense: true,
                                      visualDensity: const VisualDensity(horizontal: 0, vertical: -3),
                                      contentPadding: const EdgeInsets.only(left: 28, right: 8),
                                      title: Text(c.labelFor(hi), style: const TextStyle(fontSize: 12.5)),
                                      leading: Radio<String?>(
                                        value: c.id,
                                        groupValue: widget.selectedCategoryId,
                                        activeColor: barColor,
                                        onChanged: (_) => _select(c.id),
                                      ),
                                      onTap: () => _select(c.id),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
