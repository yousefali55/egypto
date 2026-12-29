class ApiConstants {
  // Change this URL only when switching to production.
  static const String baseUrl = 'https://api.egyptoasset.com/api/v1/';

  static String? resolveUploadUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;

    final value = path.trim();
    final uri = Uri.tryParse(value);
    if (uri == null) return null;

    if (uri.hasScheme) {
      if ((uri.scheme != 'http' && uri.scheme != 'https') ||
          !uri.hasAuthority ||
          uri.host.isEmpty) {
        return null;
      }
      return uri.toString();
    }

    final rootRelativePath = '/${value.replaceFirst(RegExp(r'^/+'), '')}';
    return Uri.parse(baseUrl).resolve(rootRelativePath).toString();
  }

  static String? resolveMediaUrl(String? path) {
    if (path == null || path.trim().isEmpty) return null;

    final value = path.trim();
    final uri = Uri.tryParse(value);
    if (uri != null && uri.hasScheme) {
      if ((uri.scheme != 'http' && uri.scheme != 'https') ||
          !uri.hasAuthority ||
          uri.host.isEmpty) {
        return null;
      }
      return uri.toString();
    }

    final base = Uri.parse(baseUrl);
    final apiPrefix =
        '/${base.pathSegments.where((segment) => segment.isNotEmpty).join('/')}/';
    final relativePath = value.startsWith(apiPrefix)
        ? '/${value.replaceFirst(RegExp(r'^/+'), '')}'
        : value.startsWith('api/v1/media/')
        ? '/$value'
        : value.startsWith('/media/')
        ? '${base.path}$value'.replaceAll(RegExp(r'//+'), '/')
        : value.startsWith('media/')
        ? value
        : null;
    if (relativePath == null) return null;
    final resolved = relativePath.startsWith('/')
        ? base.resolveUri(Uri.parse(relativePath))
        : base.resolve(relativePath);
    if (resolved.scheme != 'http' && resolved.scheme != 'https') return null;
    return resolved.toString();
  }

  static const String login = 'auth/login';
  static const String register = 'auth/register';
  static const String forgotPassword = 'auth/forgot-password';
  static const String resetPassword = 'auth/reset-password';
  static const String logout = 'auth/logout';
  static const String verifyOtp = 'auth/verify-otp';
  static const String resendOtp = 'auth/resend-otp';
  static const String refresh = 'auth/refresh';

  static const String getProfile = 'profile';
  static const String changePassword = 'profile/password';
  static const String updateInstapayIdentifier = 'profile/instapay-identifier';

  static const String identity = 'identity';
  static const String identityStatus = '$identity/status';

  static const String hostProperties = 'properties/host';
  static const String activateHost = 'profile/activate-host';

  static const String properties = 'properties';
  static const String amenities = 'amenities';
  static const String searchProperties = 'search/properties';

  static const String bookings = 'bookings';
  static const String hostBookings = 'host/bookings';

  static const String adminPayments = 'admin/payments';
  static const String adminPendingPayments = '$adminPayments/pending';
  static const String adminManualReviewPayments =
      '$adminPayments/manual-review';

  static const String adminDashboardStats = 'admin/dashboard/stats';
  static const String adminBookings = 'admin/bookings';

  static const String adminFinancial = 'admin/financial';
  static const String adminFinancialQueue = '$adminFinancial/queue';

  static const String disputes = 'disputes';
  static const String media = 'media';

  static const String adminIdentity = 'admin/identity';

  static const String adminProperties = 'admin/properties';
  static const String adminPendingProperties = '$adminProperties/pending';
}
