import 'dart:async';

import 'package:flutter/material.dart';

import '../api/api_exception.dart';
import '../common/labelled_field.dart';
import '../members/member_api.dart';
import 'account_finder.dart';
import 'member_accounts.dart';

/// The state of [AccountFinder].
class AccountFinderState extends State<AccountFinder> {
  final _query = TextEditingController();
  Timer? _timer;
  int _searchNumber = 0;

  String _searched = '';
  List<MemberSummary> _results = const [];
  bool _loading = false;
  Object? _error;

  @override
  void dispose() {
    _timer?.cancel();
    _query.dispose();
    super.dispose();
  }

  void _changed(String text) {
    _timer?.cancel();
    final query = text.trim();
    if (query.length < MemberApi.minQueryLength) {
      _searchNumber++;
      setState(() {
        _searched = '';
        _results = const [];
        _loading = false;
        _error = null;
      });
      return;
    }
    _timer = Timer(widget.debounce, () => _search(query));
  }

  Future<void> _search(String query) async {
    final number = ++_searchNumber;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await widget.api.searchMembers(query);
      if (!mounted || number != _searchNumber) return;
      setState(() {
        _searched = query;
        _results = page.items;
      });
    } catch (error) {
      if (!mounted || number != _searchNumber) return;
      setState(() {
        _searched = query;
        _results = const [];
        _error = error;
      });
    } finally {
      if (mounted && number == _searchNumber) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final error = _error;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        LabelledField(
          label: 'Find an account',
          child: TextField(
            key: const Key('tx.search'),
            controller: _query,
            autofocus: true,
            onChanged: _changed,
            onSubmitted: (text) {
              final query = text.trim();
              if (query.length < MemberApi.minQueryLength) {
                return;
              }
              _timer?.cancel();
              _search(query);
            },
            decoration: InputDecoration(
              hintText: 'Account number, name or phone',
              prefixIcon: const Icon(Icons.search),
              suffixIcon: _loading
                  ? const Padding(
                      padding: EdgeInsets.all(14),
                      child: SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    )
                  : null,
            ),
          ),
        ),
        const SizedBox(height: 12),
        Expanded(
          child: Semantics(
            liveRegion: true,
            child: Builder(builder: (context) {
              if (error != null) {
                return Column(
                  key: const Key('tx.searchError'),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      error is ApiException
                          ? commonFailureMessage(error, action: 'search members')
                          : 'Something went wrong. Try again.',
                      style: textTheme.bodyMedium?.copyWith(color: scheme.error),
                    ),
                    TextButton.icon(
                      onPressed: () => _search(_searched),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try again'),
                    ),
                  ],
                );
              }
              if (_searched.isEmpty) {
                return Text(
                  'Type an account number, or at least '
                  '${MemberApi.minQueryLength} characters of a name or '
                  'phone number.',
                  style: textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                );
              }
              if (_results.isEmpty) {
                return Text(
                  'No members match "$_searched".',
                  key: const Key('tx.noResults'),
                  style: textTheme.bodyMedium
                      ?.copyWith(color: scheme.onSurfaceVariant),
                );
              }
              return ListView(
                children: [
                  for (final member in _results)
                    MemberAccounts(
                      member: member,
                      onPick: (number) => widget.onPick(member, number),
                    ),
                ],
              );
            }),
          ),
        ),
      ],
    );
  }
}
