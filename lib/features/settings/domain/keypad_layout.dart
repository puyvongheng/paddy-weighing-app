/// Represents the layout arrangement of the numeric keypad in the weighing screen.
enum KeypadLayout {
  /// 7-8-9 on top, 1-2-3 on bottom (Standard Calculator / POS numpad - Default)
  calculator,

  /// 1-2-3 on top, 7-8-9 on bottom (Phone / ATM keypad)
  phone,

  /// Native phone system keyboard input (like editing kg weight)
  systemKeyboard;

  String get label {
    switch (this) {
      case KeypadLayout.calculator:
        return 'ម៉ាស៊ីនគិតលេខ (7 8 9)';
      case KeypadLayout.phone:
        return 'ទូរស័ព្ទដៃ / ATM (1 2 3)';
      case KeypadLayout.systemKeyboard:
        return 'ក្តារចុចទូរស័ព្ទ (System Keyboard)';
    }
  }

  String get subtitle {
    switch (this) {
      case KeypadLayout.calculator:
        return 'ជួរលើ 7 8 9 | ជួរកណ្តាល 4 5 6 | ជួរក្រោម 1 2 3 (លំនាំដើម)';
      case KeypadLayout.phone:
        return 'ជួរលើ 1 2 3 | ជួរកណ្តាល 4 5 6 | ជួរក្រោម 7 8 9 (ងាយស្រួលចុច)';
      case KeypadLayout.systemKeyboard:
        return 'ប្រើក្តារចុចលេខរបស់ទូរស័ព្ទផ្ទាល់ ដូចពេលកែទម្ងន់ (kg)';
    }
  }

  String toStorageString() {
    switch (this) {
      case KeypadLayout.phone:
        return 'phone';
      case KeypadLayout.systemKeyboard:
        return 'system_keyboard';
      case KeypadLayout.calculator:
        return 'calculator';
    }
  }

  static KeypadLayout fromStorageString(String? val) {
    if (val == 'phone') {
      return KeypadLayout.phone;
    }
    if (val == 'system_keyboard') {
      return KeypadLayout.systemKeyboard;
    }
    return KeypadLayout.calculator;
  }
}

