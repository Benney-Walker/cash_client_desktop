/// What a fake member backend saw of one upload.
class SeenUpload {
  SeenUpload(this.memberId, this.fields, this.fileField, this.fileName,
      this.fileBytes, this.contentType);

  /// From the path (`/api/v1/members/{memberId}/kyc-document`).
  final String memberId;
  final Map<String, String> fields;
  final String? fileField;
  final String? fileName;
  final List<int> fileBytes;
  final String? contentType;
}
