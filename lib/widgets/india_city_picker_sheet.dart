import 'package:flutter/material.dart';

import '../services/india_city_service.dart';

/// Searchable bottom sheet to pick one city from [cities]. Returns selected English name or null.
Future<String?> showIndiaCityPickerSheet(
  BuildContext context, {
  required List<String> cities,
  required bool isLoading,
  String? selected,
  required String title,
  required String searchHint,
  bool hindi = false,
}) {
  return showModalBottomSheet<String>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (sheetContext) {
      return _IndiaCityPickerBody(
        cities: cities,
        isLoading: isLoading,
        selected: selected,
        title: title,
        searchHint: searchHint,
        hindi: hindi,
      );
    },
  );
}

class _IndiaCityPickerBody extends StatefulWidget {
  const _IndiaCityPickerBody({
    required this.cities,
    required this.isLoading,
    required this.selected,
    required this.title,
    required this.searchHint,
    required this.hindi,
  });

  final List<String> cities;
  final bool isLoading;
  final String? selected;
  final String title;
  final String searchHint;
  final bool hindi;

  @override
  State<_IndiaCityPickerBody> createState() => _IndiaCityPickerBodyState();
}

class _IndiaCityPickerBodyState extends State<_IndiaCityPickerBody> {
  late final TextEditingController _search;
  late final TextEditingController _customCity;
  bool _customMode = false;

  @override
  void initState() {
    super.initState();
    _search = TextEditingController();
    _customCity = TextEditingController();
  }

  @override
  void dispose() {
    _search.dispose();
    _customCity.dispose();
    super.dispose();
  }

  String _label(String city) => IndiaCityService.displayLabel(city, hindi: widget.hindi);

  void _submitCustomCity() {
    final value = _customCity.text.trim();
    if (value.isEmpty) return;
    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    final q = _search.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.cities
        : widget.cities.where((city) {
            final en = city.toLowerCase();
            final hi = _label(city).toLowerCase();
            return en.contains(q) || hi.contains(q);
          }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              widget.title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Color(0xFF121A2C),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextField(
              controller: _search,
              decoration: InputDecoration(
                hintText: widget.searchHint,
                prefixIcon: const Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (_) => setState(() {}),
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: widget.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _customMode
                    ? _buildCustomCityInput()
                    : ListView.builder(
                        itemCount: filtered.length + 1,
                        itemBuilder: (context, index) {
                          if (index == filtered.length) {
                            return ListTile(
                              leading: const Icon(Icons.edit_location_alt_outlined, color: Colors.grey),
                              title: Text(
                                widget.hindi ? 'अन्य' : 'Other',
                                style: const TextStyle(fontWeight: FontWeight.w500, color: Color(0xFF121A2C)),
                              ),
                              onTap: () => setState(() => _customMode = true),
                            );
                          }
                          final location = filtered[index];
                          final isSelected = location == widget.selected;
                          return ListTile(
                            leading: Icon(
                              Icons.location_on_outlined,
                              color: isSelected ? const Color(0xFF3D3D7B) : Colors.grey,
                            ),
                            title: Text(
                              _label(location),
                              style: TextStyle(
                                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w400,
                                color: isSelected ? const Color(0xFF3D3D7B) : const Color(0xFF121A2C),
                              ),
                            ),
                            trailing: isSelected ? const Icon(Icons.check, color: Color(0xFF3D3D7B)) : null,
                            onTap: () => Navigator.of(context).pop(location),
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustomCityInput() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextButton.icon(
            onPressed: () => setState(() => _customMode = false),
            icon: const Icon(Icons.arrow_back, size: 18, color: Color(0xFF3D3D7B)),
            label: Text(
              widget.hindi ? 'सूची पर वापस जाएं' : 'Back to list',
              style: const TextStyle(color: Color(0xFF3D3D7B)),
            ),
            style: TextButton.styleFrom(alignment: Alignment.centerLeft),
          ),
          const SizedBox(height: 8),
          Text(
            widget.hindi ? 'अपने शहर का नाम लिखें' : 'Enter your city name',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: Color(0xFF121A2C)),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _customCity,
            autofocus: true,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(
              hintText: widget.hindi ? 'जैसे: बारां' : 'e.g. Baran',
              filled: true,
              fillColor: Colors.grey.shade100,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: (_) => _submitCustomCity(),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _submitCustomCity,
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF3D3D7B),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(
                widget.hindi ? 'पुष्टि करें' : 'Confirm',
                style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
