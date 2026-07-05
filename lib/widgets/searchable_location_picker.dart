import 'package:flutter/material.dart';

/// Searchable location/city picker — collapses after selection.
class SearchableLocationPicker extends StatefulWidget {
  final List<String> cities;
  final String? selected;
  final ValueChanged<String?> onSelected;
  final String allCitiesLabel;
  final String searchHint;

  const SearchableLocationPicker({
    super.key,
    required this.cities,
    required this.selected,
    required this.onSelected,
    required this.allCitiesLabel,
    required this.searchHint,
  });

  @override
  State<SearchableLocationPicker> createState() => _SearchableLocationPickerState();
}

class _SearchableLocationPickerState extends State<SearchableLocationPicker> {
  String _query = '';
  bool _panelOpen = false;

  List<String> get _filtered {
    final q = _query.trim().toLowerCase();
    if (q.isEmpty) return widget.cities;
    return widget.cities.where((c) => c.toLowerCase().contains(q)).toList();
  }

  void _select(String? city) {
    widget.onSelected(city);
    setState(() {
      _panelOpen = false;
      _query = '';
    });
  }

  String get _summaryLabel =>
      (widget.selected != null && widget.selected!.isNotEmpty) ? widget.selected! : widget.allCitiesLabel;

  @override
  Widget build(BuildContext context) {
    final filtered = _filtered;
    final hasSelection = widget.selected != null && widget.selected!.isNotEmpty;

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
                          fontWeight: hasSelection ? FontWeight.w600 : FontWeight.w500,
                          color: hasSelection ? const Color(0xFF3D3D7B) : const Color(0xFF121A2C),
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
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    leading: const Icon(Icons.location_on_outlined, size: 18, color: Color(0xFF3D3D7B)),
                    title: Text(widget.allCitiesLabel, style: const TextStyle(fontSize: 13)),
                    trailing: Radio<String?>(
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
                      visualDensity: VisualDensity.compact,
                      leading: Icon(Icons.location_on_outlined, size: 18, color: Colors.grey.shade600),
                      title: Text(c, style: const TextStyle(fontSize: 13)),
                      trailing: Radio<String?>(
                        value: c,
                        groupValue: widget.selected,
                        activeColor: const Color(0xFF3D3D7B),
                        onChanged: (_) => _select(c),
                      ),
                      onTap: () => _select(c),
                    ),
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
