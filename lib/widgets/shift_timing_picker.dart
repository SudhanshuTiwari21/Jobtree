import 'package:flutter/material.dart';

/// Encodes shift timing in job description (no DB migration).
class ShiftTimingMeta {
  ShiftTimingMeta._();

  static const String _tag = '|||JT_SHIFT|||';

  static String mergeIntoDescription(String userText, ShiftTimingState state) {
    final clean = stripMeta(userText);
    final encoded = '$_tag${state.encode()}$_tag';
    if (clean.isEmpty) return encoded;
    return '$encoded\n$clean';
  }

  static String stripMeta(String? text) {
    if (text == null || text.isEmpty) return '';
    final start = text.indexOf(_tag);
    if (start < 0) return text.trim();
    final end = text.indexOf(_tag, start + _tag.length);
    if (end < 0) return text.trim();
    final after = text.substring(end + _tag.length).trim();
    final before = text.substring(0, start).trim();
    return [before, after].where((s) => s.isNotEmpty).join('\n').trim();
  }

  static ShiftTimingState? parseFromDescription(String? text) {
    if (text == null || !text.contains(_tag)) return null;
    final start = text.indexOf(_tag);
    final end = text.indexOf(_tag, start + _tag.length);
    if (end < 0) return null;
    final payload = text.substring(start + _tag.length, end);
    return ShiftTimingState.decode(payload);
  }
}

class ShiftTimingState {
  /// `part_time_freelance` or `hours`
  String mode;
  int fromHour;
  int fromMinute;
  String fromMeridiem;
  int toHour;
  int toMinute;
  String toMeridiem;

  ShiftTimingState({
    required this.mode,
    required this.fromHour,
    required this.fromMinute,
    required this.fromMeridiem,
    required this.toHour,
    required this.toMinute,
    required this.toMeridiem,
  });

  factory ShiftTimingState.defaults() => ShiftTimingState(
        mode: 'hours',
        fromHour: 9,
        fromMinute: 0,
        fromMeridiem: 'AM',
        toHour: 8,
        toMinute: 0,
        toMeridiem: 'PM',
      );

  factory ShiftTimingState.fromLegacyShiftType(String? shiftType) {
    final s = ShiftTimingState.defaults();
    if (shiftType == 'part_time_freelance') {
      s.mode = 'part_time_freelance';
    }
    return s;
  }

  factory ShiftTimingState.fromJob({String? shiftType, String? description}) {
    final parsed = ShiftTimingMeta.parseFromDescription(description);
    if (parsed != null) return parsed;
    return ShiftTimingState.fromLegacyShiftType(shiftType);
  }

  String encode() {
    if (mode == 'part_time_freelance') return 'part_time_freelance';
    return 'hours|$fromHour|$fromMinute|$fromMeridiem|$toHour|$toMinute|$toMeridiem';
  }

  static ShiftTimingState? decode(String payload) {
    if (payload == 'part_time_freelance') {
      return ShiftTimingState(
        mode: 'part_time_freelance',
        fromHour: 9,
        fromMinute: 0,
        fromMeridiem: 'AM',
        toHour: 8,
        toMinute: 0,
        toMeridiem: 'PM',
      );
    }
    final parts = payload.split('|');
    if (parts.length < 7 || parts[0] != 'hours') return null;
    return ShiftTimingState(
      mode: 'hours',
      fromHour: int.tryParse(parts[1]) ?? 9,
      fromMinute: int.tryParse(parts[2]) ?? 0,
      fromMeridiem: parts[3],
      toHour: int.tryParse(parts[4]) ?? 8,
      toMinute: int.tryParse(parts[5]) ?? 0,
      toMeridiem: parts[6],
    );
  }

  String toApiShiftType() =>
      mode == 'part_time_freelance' ? 'part_time_freelance' : 'shift_based';

  String displayLabel(bool hindi) {
    if (mode == 'part_time_freelance') {
      return hindi ? 'पार्ट टाइम (फ्रीलांसिंग)' : 'Part time (freelancing)';
    }
    final f = _formatClock(fromHour, fromMinute, fromMeridiem);
    final t = _formatClock(toHour, toMinute, toMeridiem);
    return hindi ? '$f से $t तक' : '$f to $t';
  }

  String get fromSlotKey => _slotKey(fromHour, fromMinute, fromMeridiem);
  String get toSlotKey => _slotKey(toHour, toMinute, toMeridiem);

  static String _slotKey(int h, int m, String mer) =>
      '$h|${m.toString().padLeft(2, '0')}|$mer';

  static String _formatClock(int h, int m, String mer) {
    final mm = m.toString().padLeft(2, '0');
    return '$h:$mm ${mer.toLowerCase()}';
  }

  static String slotLabel(String key) {
    final p = key.split('|');
    if (p.length < 3) return key;
    return _formatClock(int.tryParse(p[0]) ?? 9, int.tryParse(p[1]) ?? 0, p[2]);
  }
}

class ShiftTimingLabels {
  final bool hindi;
  final String shiftTiming;
  final String partTimeFreelance;
  final String chooseTimeSlot;
  final String fromLabel;
  final String toLabel;

  const ShiftTimingLabels({
    required this.hindi,
    required this.shiftTiming,
    required this.partTimeFreelance,
    required this.chooseTimeSlot,
    required this.fromLabel,
    required this.toLabel,
  });
}

class ShiftTimingPicker extends StatelessWidget {
  final ShiftTimingLabels labels;
  final ShiftTimingState state;
  final ValueChanged<ShiftTimingState> onChanged;

  const ShiftTimingPicker({
    super.key,
    required this.labels,
    required this.state,
    required this.onChanged,
  });

  static const _primary = Color(0xFF3D3D7B);

  /// Common salon shift slots — shown as plain text in one dropdown each.
  static final List<String> timeSlots = [
    for (final mer in ['AM', 'PM'])
      for (final h in [1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12])
        for (final m in [0, 30])
          ShiftTimingState._slotKey(h, m, mer),
  ];

  void _patch(ShiftTimingState Function(ShiftTimingState) fn) {
    onChanged(fn(state));
  }

  void _setFromSlot(String key) {
    final p = key.split('|');
    if (p.length < 3) return;
    _patch((s) => ShiftTimingState(
          mode: 'hours',
          fromHour: int.tryParse(p[0]) ?? s.fromHour,
          fromMinute: int.tryParse(p[1]) ?? s.fromMinute,
          fromMeridiem: p[2],
          toHour: s.toHour,
          toMinute: s.toMinute,
          toMeridiem: s.toMeridiem,
        ));
  }

  void _setToSlot(String key) {
    final p = key.split('|');
    if (p.length < 3) return;
    _patch((s) => ShiftTimingState(
          mode: 'hours',
          fromHour: s.fromHour,
          fromMinute: s.fromMinute,
          fromMeridiem: s.fromMeridiem,
          toHour: int.tryParse(p[0]) ?? s.toHour,
          toMinute: int.tryParse(p[1]) ?? s.toMinute,
          toMeridiem: p[2],
        ));
  }

  Widget _modeTile({required String value, required String title}) {
    final selected = state.mode == value;
    return InkWell(
      onTap: () => _patch((s) => ShiftTimingState(
            mode: value,
            fromHour: s.fromHour,
            fromMinute: s.fromMinute,
            fromMeridiem: s.fromMeridiem,
            toHour: s.toHour,
            toMinute: s.toMinute,
            toMeridiem: s.toMeridiem,
          )),
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: selected ? _primary.withValues(alpha: 0.06) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: selected ? _primary : Colors.grey.shade300,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 20,
              color: selected ? _primary : Colors.grey.shade500,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: const Color(0xFF121A2C),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _slotDecoration() => InputDecoration(
        isDense: true,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: const OutlineInputBorder(
          borderRadius: BorderRadius.all(Radius.circular(10)),
          borderSide: BorderSide(color: _primary, width: 1.5),
        ),
      );

  Widget _slotDropdown({
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    final safeValue = timeSlots.contains(value) ? value : timeSlots.first;
    return DropdownButtonFormField<String>(
      value: safeValue,
      isExpanded: true,
      decoration: _slotDecoration(),
      icon: const Icon(Icons.keyboard_arrow_down, size: 20),
      style: const TextStyle(
        fontSize: 14,
        color: Color(0xFF121A2C),
        fontWeight: FontWeight.w600,
      ),
      items: timeSlots
          .map(
            (k) => DropdownMenuItem(
              value: k,
              child: Text(ShiftTimingState.slotLabel(k)),
            ),
          )
          .toList(),
      onChanged: (v) {
        if (v != null) onChanged(v);
      },
    );
  }

  /// One row as in the sketch: `[9:00 am ▼] से [8:00 pm ▼] तक`
  Widget _oneRowTimePicker() {
    // Hindi sketch: "से … तक" ; English: "… to …"
    final mid = labels.hindi ? 'से' : 'to';
    final end = labels.hindi ? 'तक' : '';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
      decoration: BoxDecoration(
        color: const Color(0xFFF7F7FB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: _slotDropdown(
              value: state.fromSlotKey,
              onChanged: _setFromSlot,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 6),
            child: Text(
              mid,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFF121A2C),
              ),
            ),
          ),
          Expanded(
            flex: 5,
            child: _slotDropdown(
              value: state.toSlotKey,
              onChanged: _setToSlot,
            ),
          ),
          if (end.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 6),
              child: Text(
                end,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF121A2C),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          labels.shiftTiming,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey.shade800,
          ),
        ),
        const SizedBox(height: 10),
        _modeTile(value: 'part_time_freelance', title: labels.partTimeFreelance),
        const SizedBox(height: 8),
        _modeTile(value: 'hours', title: labels.chooseTimeSlot),
        if (state.mode == 'hours') ...[
          const SizedBox(height: 12),
          _oneRowTimePicker(),
        ],
      ],
    );
  }
}
