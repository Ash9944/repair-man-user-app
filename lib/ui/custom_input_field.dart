// Backwards-compatible re-export. New code should use AppInputField directly.
export 'package:repair_man_test/ui/app_components.dart' show AppInputField;

// Alias for any existing usage of CustomInputField
import 'package:repair_man_test/ui/app_components.dart';
typedef CustomInputField = AppInputField;
