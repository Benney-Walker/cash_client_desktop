/// The account a new member opens alongside their shares account. The
/// backend opens the shares account itself and rejects SHARES here
/// (`MemberService.parseSelectedAccountType`).
enum MemberAccountType {
  savings('SAVINGS', 'Savings'),
  current('CURRENT', 'Current');

  const MemberAccountType(this.backendName, this.label);

  final String backendName;
  final String label;
}
