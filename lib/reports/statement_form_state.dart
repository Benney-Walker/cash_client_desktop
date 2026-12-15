import 'package:flutter/material.dart';

import '../common/dates.dart';
import 'date_range_bar.dart';
import 'pdf_actions.dart';
import 'statement_form.dart';

/// The state of [StatementForm]: the account and the dates.
class StatementFormState extends State<StatementForm> {
  late final _account = TextEditingController(text: widget.accountNumber ?? '');
  late DateTime _from = DateTime(widget.today.year, widget.today.month);
  late DateTime _to = widget.today;

  @override
  void dispose() {
    _account.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final number = _account.text.trim();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        TextField(
          key: const Key('statement.account'),
          controller: _account,
          readOnly: widget.accountNumber != null,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(labelText: 'Account number'),
        ),
        const SizedBox(height: 12),
        DateRangeBar(
          keyPrefix: 'statement',
          from: _from,
          to: _to,
          today: widget.today,
          onChanged: (f, t) => setState(() {
            _from = f;
            _to = t;
          }),
        ),
        const SizedBox(height: 12),
        PdfActions(
          keyPrefix: 'statement',
          enabled: number.isNotEmpty,
          load: () => widget.api.statementPdf(number, _from, _to),
          fileName: 'statement-${number.replaceAll(RegExp(r'[^0-9A-Za-z-]'), '')}-'
              '${isoDate(_from)}-${isoDate(_to)}',
          savePdf: widget.savePdf,
          printPdf: widget.printPdf,
        ),
        const SizedBox(height: 8),
        Text(
          'Each statement is recorded in the audit log. Agents can make '
          "statements for their own branch's members.",
          style: Theme.of(context).textTheme.bodySmall,
        ),
      ],
    );
  }
}
