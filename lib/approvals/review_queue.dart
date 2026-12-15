import 'package:flutter/material.dart';

import 'approval_api.dart';
import 'review_queue_state.dart';

/// What a review pane calls once its item is approved or rejected, with
/// the line to show above the list.
typedef OnReviewed = void Function(String message);

/// One review queue, shared by Approvals' two tabs and Loans' applications.
///
/// Two layouts: a status picker and the paged list on the left with the
/// chosen item on the right (chosen design 12 A, for loan applications), or
/// [oneAtATime] (chosen design 15 C, for Approvals): a grey band with the
/// status picker, "1 of 3 waiting for review" and Previous / Next, and the
/// current item filling the page. In that layout the first item opens by
/// itself and the item's area keeps the key `<keyPrefix>.item.<id>`.
///
/// After a review the item leaves the list (its status changed) and the next
/// one opens, so a queue can be worked through in order.
class ReviewQueue<S, T> extends StatefulWidget {
  const ReviewQueue({
    super.key,
    required this.keyPrefix,
    required this.statuses,
    required this.statusLabel,
    required this.statusKey,
    required this.load,
    required this.idOf,
    required this.titleOf,
    required this.subtitleOf,
    required this.pane,
    required this.emptyText,
    required this.nothingSelected,
    required this.nothingSelectedIcon,
    this.onWaitingCount,
    this.oneAtATime = false,
  });

  /// Test keys: `<keyPrefix>.item.<id>`, `.status`, `.more`, `.done`, …
  final String keyPrefix;

  /// The first is the waiting status, shown first and counted.
  final List<S> statuses;
  final String Function(S status) statusLabel;

  /// A short name for test keys: `<keyPrefix>.tab.<statusKey>`.
  final String Function(S status) statusKey;
  final Future<PagedResult<T>> Function(S status, int page) load;
  final String Function(T item) idOf;
  final String Function(T item) titleOf;
  final String Function(T item) subtitleOf;
  final Widget Function(T item, OnReviewed onReviewed) pane;
  final String Function(S status) emptyText;
  final String nothingSelected;
  final IconData nothingSelectedIcon;

  /// The number waiting, each time the waiting list loads or shrinks.
  final ValueChanged<int>? onWaitingCount;

  /// Show one item at a time with Previous and Next instead of a list.
  final bool oneAtATime;

  @override
  State<ReviewQueue<S, T>> createState() => ReviewQueueState<S, T>();
}
