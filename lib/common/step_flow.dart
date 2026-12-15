// Pieces shared by the step-by-step forms (Add staff, Register member,
// Apply for a loan) and many pages. Each lives in its own file (one class
// per file); this file re-exports them so existing imports keep working.
// Each takes a [keyPrefix] where tests need to find its parts, for example
// `addStaff.step2` or `registerMember.edit.Personal`.
export 'error_banner.dart';
export 'info_note.dart';
export 'review_section.dart';
export 'status_pill.dart';
export 'status_tone.dart';
export 'step_indicator.dart';
