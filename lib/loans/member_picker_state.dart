import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../common/labelled_field.dart';
import '../members/member_api.dart';
import 'member_picker.dart';
import 'picked_member.dart';

/// The state of [MemberPicker]: the query and its results.
class MemberPickerState extends State<MemberPicker> {
  final _query = TextEditingController();
  Timer? _pause;
  List<MemberSummary>? _results;
  Object? _error;
  int _run = 0;

  @override
  void dispose() {
    _pause?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String text) {
    _pause?.cancel();
    if (text.trim().length < MemberApi.minQueryLength) {
      setState(() {
        _results = null;
        _error = null;
      });
      return;
    }
    _pause = Timer(const Duration(milliseconds: 400), () => _search(text));
  }

  Future<void> _search(String text) async {
    final run = ++_run;
    try {
      final page = await widget.api.searchMembers(text);
      if (mounted && run == _run) {
        setState(() {
          _results = page.items;
          _error = null;
        });
      }
    } catch (e) {
      if (mounted && run == _run) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = _results;
    final error = _error;
    final scheme = Theme.of(context).colorScheme;
    final k = widget.keyPrefix;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabelledField(
          label: widget.label,
          child: TextField(
            key: Key('$k.field'),
            controller: _query,
            onChanged: _changed,
            decoration: const InputDecoration(
              hintText: 'Name, phone number or account number',
              prefixIcon: Icon(Icons.search),
            ),
          ),
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              error is ApiException
                  ? commonFailureMessage(error, action: 'find members')
                  : 'Something went wrong.',
              style: TextStyle(color: scheme.error),
            ),
          ),
        if (results != null && results.isEmpty)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text('No members match.'),
          ),
        if (results != null)
          for (final m in results)
            ListTile(
              key: Key('$k.result.${m.memberId}'),
              contentPadding: EdgeInsets.zero,
              title: Text(m.fullName),
              subtitle: Text([
                if (m.status != null) m.status!.label,
                if (m.phoneNumber != null) m.phoneNumber!,
                if (m.branchName != null) m.branchName!,
              ].join(' · ')),
              onTap: () {
                widget.onPicked(PickedMember.fromSummary(m));
                _query.clear();
                setState(() => _results = null);
              },
            ),
      ],
    );
  }
}
