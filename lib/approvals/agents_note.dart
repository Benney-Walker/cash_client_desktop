import 'package:flutter/material.dart';

import '../common/outlined_section.dart';

/// What an Agent sees on Approvals: reviewing is for administrators.
class AgentsNote extends StatelessWidget {
  const AgentsNote({super.key});

  @override
  Widget build(BuildContext context) {
    return OutlinedSection(
      key: const Key('approvals.agentsNote'),
      title: 'For administrators',
      child: Text(
        'Administrators review ID documents and member updates here. To '
        "change a member's phone number, address or occupation, open the "
        'member and choose "Request a change"; the request and its outcome '
        'show on that member.',
        style: Theme.of(context).textTheme.bodyMedium,
      ),
    );
  }
}
