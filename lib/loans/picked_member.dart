import '../members/member_api.dart';

/// A member the application is for, or a guarantor.
class PickedMember {
  const PickedMember({required this.id, required this.name, this.status, this.detail});

  final String id;
  final String name;
  final MembershipStatus? status;

  /// Phone or branch, to tell people with the same name apart.
  final String? detail;

  bool get active => status == MembershipStatus.active;

  static PickedMember fromSummary(MemberSummary m) => PickedMember(
        id: m.memberId,
        name: m.fullName,
        status: m.status,
        detail: [m.phoneNumber, m.branchName].whereType<String>().join(' · '),
      );
}
