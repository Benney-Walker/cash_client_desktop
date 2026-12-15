export '../dashboard/dashboard_models.dart' show transactionTypeLabel, TypeTotal;
export 'audit_entry.dart';
export 'audit_filter.dart';
export 'collections_report_data.dart';
export 'collector_day_row.dart';
export 'handover_row.dart';
export 'portfolio_report_data.dart';
export 'portfolio_row.dart';
export 'transaction_report_data.dart';
export 'transaction_row.dart';
export 'trial_balance.dart';
export 'trial_balance_line.dart';

/// The audit log's actions (`AuditAction`) with plain names, for the
/// filter and the list. An action the app doesn't know yet is shown as the
/// backend names it.
const auditActionLabels = <String, String>{
  'LOGIN_SUCCEEDED': 'Signed in',
  'LOGIN_FAILED': 'Sign-in failed',
  'STAFF_LOCKED': 'Account locked',
  'STAFF_UNLOCKED': 'Account unlocked',
  'PERMISSION_DENIED': 'Request refused',
  'STAFF_CREATED': 'Staff added',
  'STAFF_PROFILE_UPDATED': 'Staff details changed',
  'STAFF_ROLES_CHANGED': 'Staff roles changed',
  'STAFF_DEACTIVATED': 'Staff deactivated',
  'STAFF_REACTIVATED': 'Staff reactivated',
  'STAFF_PASSWORD_RESET': 'Password reset',
  'MEMBER_REGISTERED': 'Member registered',
  'MEMBER_CONTACT_UPDATED': 'Member contact details changed',
  'MEMBER_UPDATE_REQUESTED': 'Member change requested',
  'MEMBER_UPDATE_APPROVED': 'Member change approved',
  'MEMBER_UPDATE_REJECTED': 'Member change rejected',
  'KYC_SUBMITTED': 'ID document uploaded',
  'KYC_RESUBMITTED': 'ID document uploaded again',
  'KYC_AUTO_VERIFIED': 'ID verified automatically',
  'KYC_SENT_TO_MANUAL_REVIEW': 'ID sent for review',
  'KYC_APPROVED': 'ID approved',
  'KYC_REJECTED': 'ID rejected',
  'KYC_DOCUMENT_VIEWED': 'ID picture viewed',
  'FINANCIAL_SETTINGS_UPDATED': 'Financial settings changed',
  'COLLECTOR_DEVICE_REGISTERED': 'Collector phone registered',
  'COLLECTOR_DEVICE_RELEASED': 'Collector phone released',
  'ACCOUNT_STATEMENT_GENERATED': 'Statement made',
  'LOAN_PRODUCT_CREATED': 'Loan product added',
  'LOAN_PRODUCT_UPDATED': 'Loan product changed',
  'LOAN_APPLICATION_SUBMITTED': 'Loan applied for',
  'LOAN_APPROVED': 'Loan approved and paid out',
  'LOAN_REJECTED': 'Loan rejected',
  'FIRST_ADMINISTRATOR_PROVISIONED': 'First administrator set up',
  'BRANCH_CREATED': 'Branch added',
};

/// What an audit entry is about (`AuditTargetType`).
const auditTargetLabels = <String, String>{
  'STAFF': 'Staff',
  'MEMBER': 'Member',
  'SETTINGS': 'Settings',
  'ACCOUNT': 'Account',
  'LOAN_PRODUCT': 'Loan product',
  'LOAN_APPLICATION': 'Loan application',
  'REQUEST': 'Request',
  'BRANCH': 'Branch',
};
