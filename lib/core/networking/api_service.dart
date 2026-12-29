import 'package:dio/dio.dart';
import 'package:egypto/core/networking/api_constants.dart';
import 'package:egypto/core/security/models/refresh_request_model.dart';
import 'package:egypto/core/security/models/refresh_response_model.dart';
import 'package:egypto/features/auth/login/data/model/login_request_model.dart';
import 'package:egypto/features/auth/login/data/model/login_response_model.dart';
import 'package:egypto/features/auth/otp/data/models/otp_requests.dart';
import 'package:egypto/features/auth/password_reset/data/models/password_recovery_requests.dart';
import 'package:egypto/features/auth/register/data/models/register_request_model.dart';
import 'package:egypto/features/auth/register/data/models/register_response_model.dart';
import 'package:egypto/features/my_account/data/models/update_profile_phone_request.dart';
import 'package:egypto/features/my_account/data/models/change_password_request.dart';
import 'package:egypto/features/my_account/data/models/user_profile_model.dart';
import 'package:egypto/features/host_properties/data/models/host_properties_page.dart';
import 'package:egypto/features/home/data/models/search_properties_page.dart';
import 'package:egypto/features/bookings/data/models/booking_models.dart';
import 'package:egypto/features/bookings/data/models/raise_dispute_request.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/features/host_properties/data/models/create_property_request.dart';
import 'package:egypto/features/my_account/data/models/update_instapay_identifier_request.dart';
import 'package:retrofit/retrofit.dart';
part 'api_service.g.dart';

@RestApi()
abstract class ApiService {
  factory ApiService(Dio dio) = _ApiService;

  @GET(ApiConstants.adminDashboardStats)
  Future<dynamic> getAdminDashboardStats();

  @GET(ApiConstants.adminBookings)
  Future<dynamic> getAdminBookings(
    @Query('pageNumber') int pageNumber,
    @Query('pageSize') int pageSize,
  );

  @GET('${ApiConstants.adminBookings}/{id}')
  Future<dynamic> getAdminBookingDetails(@Path('id') String bookingId);

  @GET(ApiConstants.adminFinancialQueue)
  Future<dynamic> getAdminFinancialQueue(
    @Query('type') String? type,
    @Query('status') String? status,
  );

  @POST('${ApiConstants.adminFinancial}/disputes/{disputeId}/resolve')
  Future<dynamic> resolveAdminDispute(
    @Path('disputeId') String disputeId,
    @Body() ResolveDisputeRequest request,
  );

  @MultiPart()
  @POST('${ApiConstants.adminFinancial}/payouts/{payoutId}/execute')
  Future<dynamic> executeAdminPayout(
    @Path('payoutId') String payoutId,
    @Part(name: 'Amount') double? amount,
    @Part(name: 'Currency') String currency,
    @Part(name: 'TransactionTimestamp') String transactionTimestamp,
    @Part(name: 'ExternalReference') String externalReference,
    @Part(name: 'RecipientIdentifier') String recipientIdentifier,
    @Part(name: 'EvidenceFile') MultipartFile evidenceFile,
  );

  @MultiPart()
  @POST('${ApiConstants.adminFinancial}/refunds/{refundId}/execute')
  Future<dynamic> executeAdminRefund(
    @Path('refundId') String refundId,
    @Part(name: 'Amount') double? amount,
    @Part(name: 'Currency') String currency,
    @Part(name: 'TransactionTimestamp') String transactionTimestamp,
    @Part(name: 'ExternalReference') String externalReference,
    @Part(name: 'RecipientIdentifier') String recipientIdentifier,
    @Part(name: 'EvidenceFile') MultipartFile evidenceFile,
  );

  @POST(ApiConstants.login)
  Future<LoginResponseModel> login(@Body() LoginRequestModel request);

  @POST(ApiConstants.register)
  Future<RegisterResponseModel> register(@Body() RegisterRequestModel request);

  @POST(ApiConstants.forgotPassword)
  Future<dynamic> forgotPassword(@Body() ForgotPasswordRequest request);

  @POST(ApiConstants.resetPassword)
  Future<dynamic> resetPassword(@Body() ResetPasswordRequest request);

  @POST(ApiConstants.logout)
  Future<void> logout();

  @POST(ApiConstants.verifyOtp)
  Future<dynamic> verifyOtp(@Body() VerifyOtpRequest request);

  @POST(ApiConstants.resendOtp)
  Future<dynamic> resendOtp(@Body() ResendOtpRequest request);

  @POST(ApiConstants.refresh)
  Future<RefreshResponseModel> refreshToken(
    @Body() RefreshRequestModel refreshToken,
  );

  @GET('${ApiConstants.properties}/host/{id}')
  Future<dynamic> getHostProperty(@Path('id') String propertyId);

  @PUT('${ApiConstants.properties}/{id}')
  Future<dynamic> updateProperty(
    @Path('id') String propertyId,
    @Body() UpdatePropertyRequest request,
  );

  @GET('${ApiConstants.properties}/{propertyId}/availability')
  Future<dynamic> getPropertyAvailability(
    @Path('propertyId') String propertyId,
    @Query('month') int month,
    @Query('year') int year,
  );

  @GET('${ApiConstants.adminIdentity}/pending')
  Future<dynamic> getAdminPendingIdentity(
    @Query('pageNumber') int pageNumber,
    @Query('pageSize') int pageSize,
  );

  @DELETE('${ApiConstants.properties}/{propertyId}/images/{imageId}')
  Future<void> deletePropertyImage(
    @Path('propertyId') String propertyId,
    @Path('imageId') String imageId,
  );

  @PUT('${ApiConstants.properties}/{propertyId}/images/{imageId}/cover')
  Future<bool> setPropertyCoverImage(
    @Path('propertyId') String propertyId,
    @Path('imageId') String imageId,
  );

  @PUT('${ApiConstants.properties}/{propertyId}/images/reorder')
  Future<bool> reorderPropertyImages(
    @Path('propertyId') String propertyId,
    @Body() ReorderPropertyImagesRequest request,
  );

  @GET('${ApiConstants.adminIdentity}/{userId}')
  Future<dynamic> getAdminIdentityDetails(@Path('userId') String userId);

  @POST('${ApiConstants.adminIdentity}/{userId}/approve')
  Future<dynamic> approveAdminIdentity(@Path('userId') String userId);

  @POST('${ApiConstants.adminIdentity}/{userId}/reject')
  Future<dynamic> rejectAdminIdentity(@Path('userId') String userId);

  @GET(ApiConstants.adminPendingProperties)
  Future<dynamic> getAdminPendingProperties(
    @Query('pageNumber') int pageNumber,
    @Query('pageSize') int pageSize,
  );

  @GET('${ApiConstants.adminProperties}/{id}')
  Future<dynamic> getAdminPropertyDetails(@Path('id') String propertyId);

  @POST('${ApiConstants.adminProperties}/{id}/approve')
  Future<dynamic> approveAdminProperty(@Path('id') String propertyId);

  @POST('${ApiConstants.adminProperties}/{id}/reject')
  Future<dynamic> rejectAdminProperty(@Path('id') String propertyId);

  @GET(ApiConstants.getProfile)
  Future<UserProfileModel> getProfile();

  @DELETE(ApiConstants.getProfile)
  Future<void> deleteAccount();

  @PUT(ApiConstants.getProfile)
  Future<dynamic> updateProfilePhone(@Body() UpdateProfilePhoneRequest request);

  @PUT(ApiConstants.changePassword)
  Future<dynamic> changePassword(@Body() ChangePasswordRequest request);

  @PUT(ApiConstants.updateInstapayIdentifier)
  Future<dynamic> updateInstapayIdentifier(
    @Body() UpdateInstapayIdentifierRequest request,
  );

  @POST(ApiConstants.activateHost)
  Future<void> activateHost();

  @GET(ApiConstants.hostProperties)
  Future<HostPropertiesPage> getHostProperties(
    @Query('pageNumber') int pageNumber,
    @Query('pageSize') int pageSize,
  );

  @GET(ApiConstants.searchProperties)
  Future<SearchPropertiesPage> searchProperties(
    @Queries() Map<String, dynamic> filters,
  );

  @GET(ApiConstants.amenities)
  Future<dynamic> getAmenities();

  @POST(ApiConstants.properties)
  Future<dynamic> createProperty(@Body() Map<String, dynamic> request);

  @MultiPart()
  @POST('${ApiConstants.properties}/{propertyId}/images')
  Future<dynamic> uploadPropertyImages(
    @Path('propertyId') String propertyId,
    @Part(name: 'Files') List<MultipartFile> files,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  @POST('${ApiConstants.properties}/{id}/submit')
  Future<dynamic> submitProperty(@Path('id') String propertyId);

  @GET('${ApiConstants.properties}/{id}')
  Future<dynamic> getProperty(@Path('id') String propertyId);

  @POST(ApiConstants.disputes)
  Future<dynamic> raiseDispute(@Body() RaiseDisputeRequest request);

  @GET('${ApiConstants.media}/{mediaPath}')
  @DioResponseType(ResponseType.bytes)
  Future<List<int>> getMedia(@Path('mediaPath') String mediaPath);

  @POST(ApiConstants.bookings)
  Future<CreateBookingResponse> createBooking(
    @Body() CreateBookingRequest request,
  );

  @GET(ApiConstants.bookings)
  Future<BookingPage> getGuestBookings(
    @Query('pageNumber') int pageNumber,
    @Query('pageSize') int pageSize,
  );

  @GET('${ApiConstants.bookings}/{id}')
  Future<BookingDetails> getBookingDetails(@Path('id') String bookingId);

  @GET(ApiConstants.hostBookings)
  Future<HostBookingPage> getHostBookings(
    @Query('pageNumber') int pageNumber,
    @Query('pageSize') int pageSize, {
    @Query('status') String? status,
  });

  @POST('${ApiConstants.hostBookings}/{id}/accept')
  Future<BookingDecisionResponse> acceptHostBooking(
    @Path('id') String bookingId,
  );

  @POST('${ApiConstants.hostBookings}/{id}/reject')
  Future<BookingDecisionResponse> rejectHostBooking(
    @Path('id') String bookingId,
  );

  @MultiPart()
  @POST('${ApiConstants.bookings}/{id}/payment-receipt')
  Future<dynamic> submitPaymentReceipt(
    @Path('id') String bookingId,
    @Part(name: 'file') MultipartFile file,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  @GET(ApiConstants.adminPendingPayments)
  Future<dynamic> getAdminPendingPayments();

  @GET(ApiConstants.adminManualReviewPayments)
  Future<dynamic> getAdminManualReviewPayments();

  @GET('${ApiConstants.adminPayments}/{bookingId}/receipt')
  @DioResponseType(ResponseType.bytes)
  Future<HttpResponse<List<int>>> getAdminPaymentReceipt(
    @Path('bookingId') String bookingId,
  );

  @POST('${ApiConstants.adminPayments}/{bookingId}/approve')
  Future<dynamic> approveAdminPayment(
    @Path('bookingId') String bookingId,
    @Body() ConfirmReceiptRequest request,
  );

  @POST('${ApiConstants.adminPayments}/{bookingId}/reject')
  Future<dynamic> rejectAdminPayment(
    @Path('bookingId') String bookingId,
    @Body() RejectReceiptRequest request,
  );

  @POST('${ApiConstants.adminManualReviewPayments}/{bookingId}/accept')
  Future<dynamic> acceptAdminManualReview(
    @Path('bookingId') String bookingId,
    @Body() AcceptManualReviewRequest request,
  );

  @POST('${ApiConstants.adminManualReviewPayments}/{bookingId}/reject')
  Future<dynamic> rejectAdminManualReview(
    @Path('bookingId') String bookingId,
    @Body() RejectManualFinancialReviewRequest request,
  );

  @MultiPart()
  @POST(ApiConstants.identity)
  Future<void> submitIdentityVerification(
    @Part(name: 'Selfie') MultipartFile selfie,
    @Part(name: 'NationalIdFront') MultipartFile nationalIdFront,
    @Part(name: 'NationalIdBack') MultipartFile nationalIdBack,
    @SendProgress() ProgressCallback? onSendProgress,
  );

  @GET(ApiConstants.identityStatus)
  Future<dynamic> getIdentityVerificationStatus();
}
