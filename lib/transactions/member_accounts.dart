import 'package:flutter/material.dart';

import '../members/member_api.dart';
import '../members/member_status_style.dart';

class MemberAccounts extends StatelessWidget {
  const MemberAccounts({super.key, required this.member, required this.onPick});

  final MemberSummary member;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final status = member.status;
    final details = [member.phoneNumber, member.branchName]
        .whereType<String>()
        .join(' · ');

    return Card(
      key: Key('tx.result.${member.memberId}'),
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(member.fullName, style: textTheme.titleSmall),
                      if (details.isNotEmpty)
                        Text(
                          details,
                          style: textTheme.bodySmall
                              ?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                if (status != null) membershipPill(status),
              ],
            ),
            const SizedBox(height: 4),
            if (member.accounts.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Text('No accounts yet.', style: textTheme.bodySmall),
              ),
            for (final account in member.accounts)
              ListTile(
                key: Key('tx.account.${account.accountNumber}'),
                dense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 4),
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text(
                  '${account.typeLabel} ${account.accountNumber}',
                  style: const TextStyle(
                    fontFeatures: [FontFeature.tabularFigures()],
                  ),
                ),
                trailing: account.status == null
                    ? null
                    : accountPill(account.status!),
                onTap: () => onPick(account.accountNumber),
              ),
          ],
        ),
      ),
    );
  }
}
