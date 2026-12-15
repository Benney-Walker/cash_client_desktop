/// Why a call to the backend failed, in terms the UI can act on.
enum ApiFailure {
  /// The app was built without `API_BASE_URL`.
  notConfigured,

  /// No connection, DNS failure, timeout and the like.
  network,

  /// 401. From the login endpoint this means a wrong staff ID or password,
  /// or an inactive account (the backend deliberately doesn't say which).
  /// Anywhere else it means the session is no longer valid.
  unauthorized,

  /// 403: signed in, but this role isn't allowed to do that.
  forbidden,

  /// 400: the backend rejected the request's fields.
  validation,

  /// 404: the thing asked for doesn't exist.
  notFound,

  /// 409: the request clashes with what's already there, such as a phone
  /// number another staff member uses.
  conflict,

  /// 5xx.
  server,

  /// A response the app doesn't understand.
  unexpectedResponse,
}
