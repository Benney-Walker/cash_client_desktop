/// Common reasons offered when rejecting (owner decision 24 November 2026:
/// pick one or type your own). Each is written for the staff member who
/// sees it.
abstract final class RejectionReasons {
  static const idDocument = [
    'The picture is blurry or hard to read.',
    "The ID number doesn't match the card.",
    "The name on the card doesn't match the member.",
    'The card has expired.',
    'Part of the card is cut off.',
  ];

  static const memberUpdate = [
    "The member didn't ask for this change.",
    "The new phone number couldn't be confirmed with the member.",
    'The new details have a mistake.',
  ];

  /// The longest reason the app sends. The backend only needs it not to be
  /// blank.
  static const maxLength = 500;
}
