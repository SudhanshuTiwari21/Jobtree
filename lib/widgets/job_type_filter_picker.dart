import 'package:flutter/material.dart';

import '../data/job_taxonomy_catalog.dart';

/// Searchable job-type picker: collapses after selection; one accordion open at a time.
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
    if (JobTaxonomyCatalog.legacyCategoryLabel(catId, widget.hindi) != null) {
      return 'legacy-roles';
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

  bool _legacyMatchesQuery(({String id, String labelEn, String labelHi}) legacy) {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return true;
    return legacy.labelEn.toLowerCase().contains(q) ||
        legacy.labelHi.toLowerCase().contains(q) ||
        legacy.id.toLowerCase().contains(q);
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
            alignment: 0.05,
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
    final legacyRoles = widget.taxonomy
        .legacyFilterCategories()
        .where(_legacyMatchesQuery)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
              onTap: () => setState(() => _panelOpen = !_panelOpen),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _summaryLabel,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: widget.selectedCategoryId != null ? FontWeight.w600 : FontWeight.w500,
                          color: widget.selectedCategoryId != null
                              ? const Color(0xFF3D3D7B)
                              : const Color(0xFF121A2C),
                        ),
                      ),
                    ),
                    Icon(
                      _panelOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: Colors.grey.shade600,
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_panelOpen) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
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
              constraints: const BoxConstraints(maxHeight: 300),
              child: ListView(
                controller: _scrollController,
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                children: [
                  ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    title: Text(widget.allTypesLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                    leading: Radio<String?>(
                      value: null,
                      groupValue: widget.selectedCategoryId,
                      activeColor: const Color(0xFF3D3D7B),
                      onChanged: (_) => _select(null),
                    ),
                    onTap: () => _select(null),
                  ),
                  const Divider(height: 1),
                  ...sections.map((sec) {
                    final children = sec.categories.where(_matchesQuery).toList();
                    if (_query.trim().isNotEmpty && children.isEmpty) return const SizedBox.shrink();
                    final expanded = _expandedSectionId == sec.id || _query.trim().isNotEmpty;
                    return KeyedSubtree(
                      key: _keyFor(sec.id),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          key: ValueKey('${sec.id}-$expanded'),
                          initiallyExpanded: expanded,
                          onExpansionChanged: (open) => _onSectionExpansion(sec.id, open),
                          tilePadding: const EdgeInsets.symmetric(horizontal: 8),
                          childrenPadding: EdgeInsets.zero,
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          title: Text(
                            sec.labelFor(hi),
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF121A2C)),
                          ),
                          children: children
                              .map(
                                (c) => ListTile(
                                  dense: true,
                                  visualDensity: VisualDensity.compact,
                                  contentPadding: const EdgeInsets.only(left: 20, right: 8),
                                  title: Text(c.labelFor(hi), style: const TextStyle(fontSize: 12.5)),
                                  leading: Radio<String?>(
                                    value: c.id,
                                    groupValue: widget.selectedCategoryId,
                                    activeColor: const Color(0xFF3D3D7B),
                                    onChanged: (_) => _select(c.id),
                                  ),
                                  onTap: () => _select(c.id),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    );
                  }),
                  if (legacyRoles.isNotEmpty) ...[
                    const Divider(height: 1),
                    KeyedSubtree(
                      key: _keyFor('legacy-roles'),
                      child: Theme(
                        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                        child: ExpansionTile(
                          key: const ValueKey('legacy-roles-tile'),
                          initiallyExpanded: _expandedSectionId == 'legacy-roles' || _query.trim().isNotEmpty,
                          onExpansionChanged: (open) => _onSectionExpansion('legacy-roles', open),
                          tilePadding: const EdgeInsets.symmetric(horizontal: 8),
                          childrenPadding: EdgeInsets.zero,
                          dense: true,
                          visualDensity: VisualDensity.compact,
                          title: Text(
                            hi ? 'पुराने जॉब टाइप' : 'Earlier job types',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF121A2C)),
                          ),
                          children: legacyRoles
                              .map(
                                (c) => ListTile(
                                  dense: true,
                                  visualDensity: VisualDensity.compact,
                                  contentPadding: const EdgeInsets.only(left: 20, right: 8),
                                  title: Text(hi ? c.labelHi : c.labelEn, style: const TextStyle(fontSize: 12.5)),
                                  leading: Radio<String?>(
                                    value: c.id,
                                    groupValue: widget.selectedCategoryId,
                                    activeColor: const Color(0xFF3D3D7B),
                                    onChanged: (_) => _select(c.id),
                                  ),
                                  onTap: () => _select(c.id),
                                ),
                              )
                              .toList(),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
