import 'package:flutter/material.dart';

import '../services/india_city_service.dart';

/// Searchable location/city picker - collapses after selection.
class SearchableLocationPicker extends StatefulWidget {
  final List<String> cities;
  final String? selected;
  final ValueChanged<String?> onSelected;
  final String allCitiesLabel;
  final String searchHint;
  final bool hindi;

  const SearchableLocationPicker({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelected,
    required this.allCitiesLabel,
    required this.searchHint,
    this.hindi = false,
  });

  @override
  State<SearchableLocationPicker> createState() => _SearchableLocationPickerState();
}

class _SearchableLocationPickerState extends State<SearchableLocationPicker> {
  String _query = '';
  bool _panelOpen = false;
  bool _customMode = false;
  final TextEditingController _customCity = TextEditingController();

  @override
  void dispose() {
    _customCity.dispose();
    super.dispose();
  }

  String _label(String city) => IndiaCityService.displayLabel(city, hindi: widget.hindi);

  List<String> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.cities;
    return widget.cities.where((c) {
      final en = c.toLowerCase();
      final hi = _label(c).toLowerCase();
      return en.contains(q) || hi.contains(q);
    }).toList();
  }

  void _select(String? city) {
    widget.onSelected(city);
    setState(() {
      _panelOpen = false;
      _customMode = false;
      _query = '';
    });
  }

  void _submitCustomCity() {
    final value = _customCity.text.trim();
    if (value.isEmpty) return;
    _customCity.clear();
    _select(value);
  }

  String get _summaryLabel => (widget.selected != null && widget.selected!.isNotEmpty)
      ? _label(widget.selected!)
      : widget.allCitiesLabel;

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final hasSelection = widget.selected != null && widget.selected!.isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFF3D3D7B).withValues(alpha: 0.18)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3D3D7B).withValues(alpha: 0.06),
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
                      const Color(0xFF3D3D7B).withValues(alpha: 0.08),
                      const Color(0xFFF9A825).withValues(alpha: 0.08),
                    ],
                  ),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 20,
                      color: hasSelection ? const Color(0xFF3D3D7B) : Colors.grey.shade500,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _summaryLabel,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: hasSelection ? FontWeight.w700 : FontWeight.w600,
                          color: hasSelection ? const Color(0xFF3D3D7B) : const Color(0xFF121A2C),
                        ),
                      ),
                    ),
                    Icon(
                      _panelOpen ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                      color: const Color(0xFF3D3D7B),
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
                  hintText: widget.searchHint,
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
            if (_customMode)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _customCity,
                        autofocus: true,
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          hintText: widget.hindi ? 'शहर का नाम लिखें' : 'Enter city name',
                          isDense: true,
                          filled: true,
                          fillColor: Colors.grey.shade50,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        ),
                        onSubmitted: (_) => _submitCustomCity(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _submitCustomCity,
                      icon: const Icon(Icons.check_circle, color: Color(0xFF3D3D7B)),
                    ),
                  ],
                ),
              )
            else
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 240),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: [
                    ListTile(
                      dense: true,
                      title: Text(widget.allCitiesLabel, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
                      leading: Radio<String?>(
                        value: null,
                        groupValue: widget.selected,
                        activeColor: const Color(0xFF3D3D7B),
                        onChanged: (_) => _select(null),
                      ),
                      onTap: () => _select(null),
                    ),
                    ...filtered.map(
                      (c) => ListTile(
                        dense: true,
                        title: Text(_label(c), style: const TextStyle(fontSize: 13)),
                        leading: Radio<String?>(
                          value: c,
                          groupValue: widget.selected,
                          activeColor: const Color(0xFF3D3D7B),
                          onChanged: (_) => _select(c),
                        ),
                        onTap: () => _select(c),
                      ),
                    ),
                    ListTile(
                      dense: true,
                      title: Text(
                        widget.hindi ? 'अन्य' : 'Other',
                        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                      ),
                      leading: const Icon(Icons.edit_location_alt_outlined, size: 20, color: Colors.grey),
                      onTap: () => setState(() => _customMode = true),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}
