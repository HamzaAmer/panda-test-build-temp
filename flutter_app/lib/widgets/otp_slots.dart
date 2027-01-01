import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Shared slot editing for every OTP / code field (customer auth,
/// courier login, courier stop code).
///
/// Device rule (Hamza, 2027-01-01): any slot can be tapped/selected on
/// its own. Backspace deletes THAT slot's digit in place — the other
/// digits never shift and focus stays on the same slot. Typing while a
/// filled slot is selected replaces its digit, then advances. Paste
/// and autofill still distribute across the slots, and [onChanged]
/// fires after every edit so auto-verify keeps working.
class OtpSlots {
  OtpSlots(this.length, {required this.onChanged, this.onFocusChanged})
      : controllers = List.generate(length, (_) => TextEditingController()),
        focusNodes = List.generate(length, (_) => FocusNode()),
        _previous = List.filled(length, '') {
    for (var i = 0; i < length; i++) {
      final index = i;
      controllers[index].addListener(() => _track(index));
      focusNodes[index].addListener(() => _focusChanged(index));
      focusNodes[index].onKeyEvent = (node, event) => _keyEvent(index, event);
    }
  }

  final int length;

  /// Fired after any edit (typed, deleted, pasted, autofilled).
  final VoidCallback onChanged;

  /// Fired when a slot gains focus / is tapped (e.g. travelling
  /// focus-line indicators).
  final void Function(int index)? onFocusChanged;

  final List<TextEditingController> controllers;
  final List<FocusNode> focusNodes;

  /// Last settled (0/1-digit) text per slot. A two-digit transient
  /// value never overwrites this, so typing over a filled slot can be
  /// told apart from pasting into an empty one. Programmatic fills and
  /// clears (demo code, resend) stay in sync through the listeners.
  final List<String> _previous;

  /// Slot the user explicitly selected (tap / focus / advance).
  /// A delete arriving for any other slot is ignored and restored:
  /// backspace must never walk back on its own (Hamza, device).
  int _selected = 0;

  String get code => controllers.map((c) => c.text).join();

  void dispose() {
    for (final c in controllers) {
      c.dispose();
    }
    for (final f in focusNodes) {
      f.dispose();
    }
  }

  void _track(int i) {
    final text = controllers[i].text;
    if (text.length <= 1) _previous[i] = text;
  }

  void _focusChanged(int i) {
    if (!focusNodes[i].hasFocus) return;
    _selected = i;
    onFocusChanged?.call(i);
    // Selecting the digit is what makes backspace delete it in place
    // and typing replace it, wherever the tap landed in the slot.
    _selectSoon(i);
  }

  /// Wire to each slot field's onTap.
  void handleTap(int i) {
    _selected = i;
    focusNodes[i].requestFocus();
    _select(i);
    onFocusChanged?.call(i);
    _selectSoon(i);
  }

  void _selectSoon(int i) {
    // Post-frame so the field's own tap cursor placement cannot
    // override the selection.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (focusNodes[i].hasFocus) _select(i);
    });
  }

  void _select(int i) {
    final c = controllers[i];
    c.selection = c.text.isEmpty
        ? const TextSelection.collapsed(offset: 0)
        : TextSelection(baseOffset: 0, extentOffset: c.text.length);
  }

  void _set(int i, String digit) {
    controllers[i].value = TextEditingValue(
      text: digit,
      selection: TextSelection.collapsed(offset: digit.length),
    );
  }

  KeyEventResult _keyEvent(int i, KeyEvent event) {
    final isDelete = event.logicalKey == LogicalKeyboardKey.backspace ||
        event.logicalKey == LogicalKeyboardKey.delete;
    if (event is! KeyUpEvent &&
        (event.logicalKey == LogicalKeyboardKey.arrowLeft ||
            event.logicalKey == LogicalKeyboardKey.arrowRight)) {
      final rtl =
          Directionality.of(focusNodes[i].context!) == TextDirection.rtl;
      final forward = (event.logicalKey == LogicalKeyboardKey.arrowLeft) == rtl;
      final target = (i + (forward ? 1 : -1)).clamp(0, length - 1);
      focusNodes[target].requestFocus();
      _selectSoon(target);
      return KeyEventResult.handled;
    }
    if (!isDelete || event is KeyUpEvent) return KeyEventResult.ignored;
    // Hardware-keyboard path (soft keyboards delete the selection,
    // which lands in handleChanged as an empty value): clear only
    // this slot, never step back into the previous one.
    if (controllers[i].text.isNotEmpty) {
      _set(i, '');
      onChanged();
    } else {
      _select(i);
    }
    return KeyEventResult.handled;
  }

  /// Wire to each slot field's onChanged.
  void handleChanged(int i, String value) {
    if (value.isEmpty && i != _selected && _previous[i].isNotEmpty) {
      // Delete hit a slot the user did not select: restore it and
      // keep focus on the selected slot. No automatic step back.
      _set(i, _previous[i]);
      focusNodes[_selected].requestFocus();
      _selectSoon(_selected);
      return;
    }
    final digits = value
        .replaceAllMapped(
            RegExp(r'[٠-٩]'), (m) => '${m.group(0)!.codeUnitAt(0) - 0x660}')
        .replaceAll(RegExp(r'\D'), '');
    final wasFilled = _previous[i].isNotEmpty;
    if (digits.length > 1 && !(wasFilled && digits.length == 2)) {
      // Paste / autofill: a full code always fills from the first
      // slot, a fragment fills from the tapped slot onward. Slots
      // outside the pasted range keep their digits.
      final start = digits.length >= length ? 0 : i;
      for (var j = 0; j < digits.length && start + j < length; j++) {
        _set(start + j, digits[j]);
      }
      final target = math.min(start + digits.length, length - 1);
      focusNodes[target].requestFocus();
      _selectSoon(target);
    } else {
      // One digit typed, a digit deleted, or typing over a filled
      // slot whose cursor was collapsed (the field briefly holds
      // old+new): the new digit is the one the cursor just passed.
      final digit = digits.isEmpty
          ? ''
          : digits.length == 1
              ? digits
              : controllers[i].selection.baseOffset <= 1
                  ? digits[0]
                  : digits[1];
      _set(i, digit);
      if (digit.isNotEmpty) {
        if (i < length - 1) {
          _selected = i + 1;
          focusNodes[i + 1].requestFocus();
        } else {
          _selectSoon(i);
        }
      }
      // Deleted: focus stays on this slot, nothing shifts.
    }
    onChanged();
  }
}
