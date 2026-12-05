import 'provisioning_failure.dart';

/// Shown when the credit union is suspended, at setup and on the suspended
/// screen (Company Backend doc, Part 3.3 and 3.4).
const String suspendedMessage =
    "This credit union's access is suspended. Contact Bynex Labs.";

/// What the setup screen says when sending the setup code fails (Company
/// Backend doc, Part 3.3).
String setupErrorMessage(ProvisioningFailure failure) => switch (failure) {
      ProvisioningFailure.invalidSetupCode =>
        "That setup code isn't valid. Check it with your credit union.",
      ProvisioningFailure.creditUnionInactive => suspendedMessage,
      ProvisioningFailure.deviceAlreadyTied =>
        'This computer is already set up for another credit union. '
            'Contact Bynex Labs to release it.',
      ProvisioningFailure.network || ProvisioningFailure.server =>
        "Can't reach the setup server. Check your connection and try again.",
      ProvisioningFailure.invalidConfig =>
        "The setup server's answer couldn't be confirmed, so it wasn't "
            'used. Try again, or contact Bynex Labs if it keeps happening.',
      ProvisioningFailure.notConfigured =>
        "This copy of Cash Client can't be set up: it was built without "
            'the setup server. Install it again from Bynex Labs.',
      ProvisioningFailure.deviceUnavailable =>
        "This computer's setup couldn't be read or saved. Try again, or "
            'reinstall Cash Client.',
      ProvisioningFailure.invalidToken ||
      ProvisioningFailure.validation ||
      ProvisioningFailure.conflict ||
      ProvisioningFailure.unexpected =>
        "Setup didn't work. Try again.",
    };

/// What the setup screen says when the computer couldn't even start setup.
String startFailureMessage(ProvisioningFailure failure) => switch (failure) {
      ProvisioningFailure.notConfigured =>
        "This copy of Cash Client can't be set up: it was built without "
            'the setup server. Install it again from Bynex Labs.',
      _ => "This computer's ID or setup couldn't be read. Try again, or "
          'reinstall Cash Client.',
    };
