// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a en locale. All the
// messages from the main program should be duplicated here with the same
// function name.

// Ignore issues from commonly used lints in this file.
// ignore_for_file:unnecessary_brace_in_string_interps, unnecessary_new
// ignore_for_file:prefer_single_quotes,comment_references, directives_ordering
// ignore_for_file:annotate_overrides,prefer_generic_function_type_aliases
// ignore_for_file:unused_import, file_names, avoid_escaping_inner_quotes
// ignore_for_file:unnecessary_string_interpolations, unnecessary_string_escapes

import 'package:intl/intl.dart';
import 'package:intl/message_lookup_by_library.dart';

final messages = new MessageLookup();

typedef String MessageIfAbsent(String messageStr, List<dynamic> args);

class MessageLookup extends MessageLookupByLibrary {
  String get localeName => 'en';

  static String m0(seconds) =>
      "Too many requests. Please wait ${seconds} seconds before trying again.";

  static String m1(count) =>
      "${Intl.plural(count, one: '1 night', other: '${count} nights')}";

  static String m2(action) =>
      "Are you sure you want to ${action}? This request will be sent to the backend.";

  static String m3(count) =>
      "${Intl.plural(count, one: '1 guest', other: '${count} guests')}";

  static String m4(status, paymentStatus) =>
      "Booking status: ${status}. Payment status: ${paymentStatus}.";

  static String m5(count) =>
      "${Intl.plural(count, one: '1 receipt attempt remaining', other: '${count} receipt attempts remaining')}";

  static String m6(count) =>
      "${Intl.plural(count, one: 'Up to 1 guest', other: 'Up to ${count} guests')}";

  static String m7(number) => "Photo ${number}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "MyAccount": MessageLookupByLibrary.simpleMessage("Account"),
    "acceptBooking": MessageLookupByLibrary.simpleMessage("Accept"),
    "acceptBookingConfirmation": MessageLookupByLibrary.simpleMessage(
      "This booking has passed Admin payment review. Accepting it confirms the booking.",
    ),
    "acceptBookingTitle": MessageLookupByLibrary.simpleMessage(
      "Accept booking request?",
    ),
    "accountDeletionBlockedByBookings": MessageLookupByLibrary.simpleMessage(
      "You cannot delete your account while you have active or upcoming bookings as a guest or host.",
    ),
    "accountDeletionCleanupFailed": MessageLookupByLibrary.simpleMessage(
      "Your account was deleted, but saved sign-in data could not be fully cleared. The current app session has been blocked.",
    ),
    "accountType": MessageLookupByLibrary.simpleMessage("Account type"),
    "accountWaiting": MessageLookupByLibrary.simpleMessage("Welcome to Egypto"),
    "accountWelcomeText": MessageLookupByLibrary.simpleMessage(
      "Sign in to manage your reservations, hosts, and personal profile.",
    ),
    "actualAmountReceivedLabel": MessageLookupByLibrary.simpleMessage(
      "Actual amount received",
    ),
    "addPhoneNumber": MessageLookupByLibrary.simpleMessage("Add phone number"),
    "addPropertyTitle": MessageLookupByLibrary.simpleMessage("Add property"),
    "addPropertyUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Only Host accounts can add properties.",
    ),
    "addToFavorites": MessageLookupByLibrary.simpleMessage("Add to favorites"),
    "addressLabel": MessageLookupByLibrary.simpleMessage("Address"),
    "adminActionError": MessageLookupByLibrary.simpleMessage(
      "The request could not be completed. It remains in the pending queue.",
    ),
    "adminApprove": MessageLookupByLibrary.simpleMessage("Approve"),
    "adminApproveConfirmation": MessageLookupByLibrary.simpleMessage(
      "Approve this request?",
    ),
    "adminApproveSuccess": MessageLookupByLibrary.simpleMessage(
      "Request approved.",
    ),
    "adminBookingDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "Booking details",
    ),
    "adminBookingGuestLabel": MessageLookupByLibrary.simpleMessage("Guest"),
    "adminBookingPaymentRejectionLabel": MessageLookupByLibrary.simpleMessage(
      "Payment rejection reason",
    ),
    "adminBookingPaymentWindowLabel": MessageLookupByLibrary.simpleMessage(
      "Payment window expires",
    ),
    "adminBookingReceiptAttemptsLabel": MessageLookupByLibrary.simpleMessage(
      "Receipt attempts",
    ),
    "adminBookingStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Booking status",
    ),
    "adminBookingsEmpty": MessageLookupByLibrary.simpleMessage(
      "There are no bookings.",
    ),
    "adminBookingsLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load bookings. Please try again.",
    ),
    "adminBookingsTab": MessageLookupByLibrary.simpleMessage("Bookings"),
    "adminBookingsTitle": MessageLookupByLibrary.simpleMessage("Bookings"),
    "adminConflictError": MessageLookupByLibrary.simpleMessage(
      "This payment has already changed. Refresh the pending list and try again.",
    ),
    "adminDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "Dashboard statistics",
    ),
    "adminDetailsError": MessageLookupByLibrary.simpleMessage(
      "Could not load these details. Check your connection and try again.",
    ),
    "adminDocumentMissing": MessageLookupByLibrary.simpleMessage(
      "This document was not provided.",
    ),
    "adminFinancialLoadError": MessageLookupByLibrary.simpleMessage(
      "The financial queue could not be loaded.",
    ),
    "adminFinancialQueueEmpty": MessageLookupByLibrary.simpleMessage(
      "The backend returned no financial queue data.",
    ),
    "adminFinancialQueueTitle": MessageLookupByLibrary.simpleMessage(
      "Financial queue",
    ),
    "adminFinancialStatusFilter": MessageLookupByLibrary.simpleMessage(
      "Status (optional)",
    ),
    "adminFinancialTypeFilter": MessageLookupByLibrary.simpleMessage(
      "Type (optional)",
    ),
    "adminGuestEmailLabel": MessageLookupByLibrary.simpleMessage("Guest email"),
    "adminIdentityTab": MessageLookupByLibrary.simpleMessage("Identity"),
    "adminIdentityTitle": MessageLookupByLibrary.simpleMessage(
      "Pending identity requests",
    ),
    "adminImageLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load this image. Check your connection and retry.",
    ),
    "adminInvalidImageUrl": MessageLookupByLibrary.simpleMessage(
      "The server returned an invalid receipt image address.",
    ),
    "adminLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load review requests. Check your connection and try again.",
    ),
    "adminManualReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "There are no payments waiting for manual review.",
    ),
    "adminManualReviewTab": MessageLookupByLibrary.simpleMessage(
      "Manual review",
    ),
    "adminNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect to the server. Check your connection and retry.",
    ),
    "adminNoIdentityRequests": MessageLookupByLibrary.simpleMessage(
      "There are no pending identity requests.",
    ),
    "adminNoPendingPayments": MessageLookupByLibrary.simpleMessage(
      "There are no pending payment receipts.",
    ),
    "adminNoPendingProperties": MessageLookupByLibrary.simpleMessage(
      "There are no pending properties.",
    ),
    "adminNotFoundError": MessageLookupByLibrary.simpleMessage(
      "This payment or receipt could not be found.",
    ),
    "adminPaymentReviewTitle": MessageLookupByLibrary.simpleMessage(
      "Payment review",
    ),
    "adminPaymentStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Payment status",
    ),
    "adminPendingPaymentsTab": MessageLookupByLibrary.simpleMessage("Payments"),
    "adminPendingPropertiesTab": MessageLookupByLibrary.simpleMessage(
      "Pending Properties",
    ),
    "adminProfileTab": MessageLookupByLibrary.simpleMessage("Profile"),
    "adminPropertiesTitle": MessageLookupByLibrary.simpleMessage(
      "Pending properties",
    ),
    "adminPropertyLabel": MessageLookupByLibrary.simpleMessage("Property"),
    "adminReference": MessageLookupByLibrary.simpleMessage("Reference"),
    "adminReject": MessageLookupByLibrary.simpleMessage("Reject"),
    "adminRejectConfirmation": MessageLookupByLibrary.simpleMessage(
      "Reject this request?",
    ),
    "adminRejectSuccess": MessageLookupByLibrary.simpleMessage(
      "Request rejected.",
    ),
    "adminReviewDetails": MessageLookupByLibrary.simpleMessage(
      "Review details",
    ),
    "adminRole": MessageLookupByLibrary.simpleMessage("Administrator"),
    "adminServerError": MessageLookupByLibrary.simpleMessage(
      "The payment review service is temporarily unavailable. Please try again.",
    ),
    "adminSessionExpired": MessageLookupByLibrary.simpleMessage(
      "Your Admin session has expired. Sign in again and retry.",
    ),
    "adminStatusLabel": MessageLookupByLibrary.simpleMessage("Status"),
    "adminSubmittedAt": MessageLookupByLibrary.simpleMessage("Submitted at"),
    "adminUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Your account is not authorized to use Admin tools.",
    ),
    "adminUnsupportedReceiptFormat": MessageLookupByLibrary.simpleMessage(
      "This receipt format cannot be previewed in the app.",
    ),
    "adminValidationError": MessageLookupByLibrary.simpleMessage(
      "The server rejected this decision. Refresh the payment details and try again.",
    ),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Already have an account?",
    ),
    "amenitiesLabel": MessageLookupByLibrary.simpleMessage("Amenities"),
    "amenitiesLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load amenities.",
    ),
    "anyGuests": MessageLookupByLibrary.simpleMessage("Any number"),
    "apiNetworkError": MessageLookupByLibrary.simpleMessage(
      "Unable to connect. Please check your internet connection and try again.",
    ),
    "apiRateLimited": m0,
    "apiServerError": MessageLookupByLibrary.simpleMessage(
      "The service is temporarily unavailable. Please try again later.",
    ),
    "apiTimeoutError": MessageLookupByLibrary.simpleMessage(
      "The request timed out. Please try again.",
    ),
    "apiUnknownError": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t complete the request. Please try again.",
    ),
    "applyFilters": MessageLookupByLibrary.simpleMessage("Apply filters"),
    "applyFinancialFilters": MessageLookupByLibrary.simpleMessage(
      "Apply filters",
    ),
    "applyStatusFilter": MessageLookupByLibrary.simpleMessage(
      "Apply status filter",
    ),
    "availabilityEmpty": MessageLookupByLibrary.simpleMessage(
      "The backend returned no availability data for this month.",
    ),
    "availabilityLoadError": MessageLookupByLibrary.simpleMessage(
      "Availability could not be loaded.",
    ),
    "availabilityReadOnlyNote": MessageLookupByLibrary.simpleMessage(
      "Availability is read-only: the backend currently provides lookup only, with no availability update endpoint.",
    ),
    "awaitingHostDecision": MessageLookupByLibrary.simpleMessage(
      "Your booking is awaiting payment.",
    ),
    "back": MessageLookupByLibrary.simpleMessage("Back"),
    "bathroomsLabel": MessageLookupByLibrary.simpleMessage("Bathrooms"),
    "becomeHost": MessageLookupByLibrary.simpleMessage("Become a Host"),
    "becomeHostConfirmation": MessageLookupByLibrary.simpleMessage(
      "Your account will be activated for hosting.",
    ),
    "becomeHostTitle": MessageLookupByLibrary.simpleMessage("Become a Host?"),
    "bedsLabel": MessageLookupByLibrary.simpleMessage("Beds"),
    "bookingAwaitingPayment": MessageLookupByLibrary.simpleMessage(
      "Awaiting payment",
    ),
    "bookingCancelled": MessageLookupByLibrary.simpleMessage("Cancelled"),
    "bookingCheckInPast": MessageLookupByLibrary.simpleMessage(
      "Check-in cannot be before today.",
    ),
    "bookingConfirmationTitle": MessageLookupByLibrary.simpleMessage(
      "Booking request",
    ),
    "bookingConfirmed": MessageLookupByLibrary.simpleMessage("Confirmed"),
    "bookingCreatedAt": MessageLookupByLibrary.simpleMessage("Requested on"),
    "bookingCreatedMessage": MessageLookupByLibrary.simpleMessage(
      "Your booking was created. Payment is required before it can be sent for review.",
    ),
    "bookingDatesLabel": MessageLookupByLibrary.simpleMessage(
      "Choose your stay",
    ),
    "bookingDatesUnavailable": MessageLookupByLibrary.simpleMessage(
      "These dates are no longer available. Choose another range.",
    ),
    "bookingDecidedAt": MessageLookupByLibrary.simpleMessage("Decision time"),
    "bookingDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "Booking details",
    ),
    "bookingExpired": MessageLookupByLibrary.simpleMessage("Expired"),
    "bookingExpiresAt": MessageLookupByLibrary.simpleMessage("Request expires"),
    "bookingGenericError": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t complete this booking request. Please try again.",
    ),
    "bookingNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and try again.",
    ),
    "bookingNights": m1,
    "bookingNightsLabel": MessageLookupByLibrary.simpleMessage("Nights"),
    "bookingNotFound": MessageLookupByLibrary.simpleMessage(
      "This booking could not be found.",
    ),
    "bookingPaymentFailed": MessageLookupByLibrary.simpleMessage(
      "The payment hold could not be completed. Please try again.",
    ),
    "bookingPaymentRejectionReason": MessageLookupByLibrary.simpleMessage(
      "Receipt rejection reason",
    ),
    "bookingPending": MessageLookupByLibrary.simpleMessage("Pending"),
    "bookingPendingPaymentReview": MessageLookupByLibrary.simpleMessage(
      "Payment receipt under review",
    ),
    "bookingReferenceLabel": MessageLookupByLibrary.simpleMessage(
      "Booking reference",
    ),
    "bookingRejected": MessageLookupByLibrary.simpleMessage("Rejected"),
    "bookingRejectionReason": MessageLookupByLibrary.simpleMessage(
      "Booking rejection reason",
    ),
    "bookingServerError": MessageLookupByLibrary.simpleMessage(
      "The booking service is temporarily unavailable. Please try again later.",
    ),
    "bookingStateNoLongerValid": MessageLookupByLibrary.simpleMessage(
      "This booking request is no longer available to decide.",
    ),
    "bookingStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Booking status",
    ),
    "bookingStayLengthInvalid": MessageLookupByLibrary.simpleMessage(
      "Choose a stay between 1 and 30 nights.",
    ),
    "bookingUnauthorized": MessageLookupByLibrary.simpleMessage(
      "You are not authorized to view this booking.",
    ),
    "bookingValidationFailed": MessageLookupByLibrary.simpleMessage(
      "The booking details were rejected. Review the dates and try again.",
    ),
    "buildingNumberLabel": MessageLookupByLibrary.simpleMessage(
      "Building number (optional)",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("Cancel"),
    "cancelLocationSelection": MessageLookupByLibrary.simpleMessage(
      "Cancel location selection",
    ),
    "cannotBookOwnProperty": MessageLookupByLibrary.simpleMessage(
      "You cannot book your own property.",
    ),
    "changePassword": MessageLookupByLibrary.simpleMessage("Change Password"),
    "changePasswordDescription": MessageLookupByLibrary.simpleMessage(
      "Enter your current password and choose a new password.",
    ),
    "changePasswordGenericError": MessageLookupByLibrary.simpleMessage(
      "Could not change your password. Please try again.",
    ),
    "changePasswordNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and try again.",
    ),
    "changePasswordServerError": MessageLookupByLibrary.simpleMessage(
      "The service is temporarily unavailable. Please try again later.",
    ),
    "changePasswordSuccess": MessageLookupByLibrary.simpleMessage(
      "Password changed successfully.",
    ),
    "changePasswordValidationError": MessageLookupByLibrary.simpleMessage(
      "The password change was rejected. Check the password and try again.",
    ),
    "checkInDate": MessageLookupByLibrary.simpleMessage("Check-in"),
    "checkOtp": MessageLookupByLibrary.simpleMessage(
      "Check the message sent to your email",
    ),
    "checkOutDate": MessageLookupByLibrary.simpleMessage("Check-out"),
    "choosePropertyImages": MessageLookupByLibrary.simpleMessage(
      "Choose images",
    ),
    "choosePropertyLocationOnMap": MessageLookupByLibrary.simpleMessage(
      "No, I\'ll select the property location on the map",
    ),
    "chooseTransactionTimestamp": MessageLookupByLibrary.simpleMessage(
      "Choose transaction date and time",
    ),
    "chooseYourRole": MessageLookupByLibrary.simpleMessage("Choose your role"),
    "cityFieldHint": MessageLookupByLibrary.simpleMessage(
      "Choose or enter a city",
    ),
    "cityLabel": MessageLookupByLibrary.simpleMessage("City"),
    "clearFilters": MessageLookupByLibrary.simpleMessage(
      "Clear filters and search",
    ),
    "clearStatusFilter": MessageLookupByLibrary.simpleMessage("Clear filter"),
    "closeImageViewer": MessageLookupByLibrary.simpleMessage(
      "Close image viewer",
    ),
    "comingSoon": MessageLookupByLibrary.simpleMessage("Coming soon"),
    "completeIdentityVerification": MessageLookupByLibrary.simpleMessage(
      "Complete identity verification",
    ),
    "completePayment": MessageLookupByLibrary.simpleMessage("Complete payment"),
    "confirm": MessageLookupByLibrary.simpleMessage("Confirm"),
    "confirmBooking": MessageLookupByLibrary.simpleMessage("Confirm request"),
    "confirmBookingTitle": MessageLookupByLibrary.simpleMessage(
      "Review your booking request",
    ),
    "confirmFinancialActionMessage": m2,
    "confirmFinancialActionTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm financial action",
    ),
    "confirmNewPassword": MessageLookupByLibrary.simpleMessage(
      "Confirm New Password",
    ),
    "confirmPassword": MessageLookupByLibrary.simpleMessage("Confirm Password"),
    "confirmPropertyLocation": MessageLookupByLibrary.simpleMessage(
      "Confirm location",
    ),
    "continueButton": MessageLookupByLibrary.simpleMessage("Continue"),
    "continueLabel": MessageLookupByLibrary.simpleMessage("Continue"),
    "copyInstapayAddress": MessageLookupByLibrary.simpleMessage(
      "Copy InstaPay address",
    ),
    "countryLabel": MessageLookupByLibrary.simpleMessage("Country"),
    "coverPhoto": MessageLookupByLibrary.simpleMessage("Cover photo"),
    "createAccount": MessageLookupByLibrary.simpleMessage("Create account"),
    "currentPassword": MessageLookupByLibrary.simpleMessage("Current Password"),
    "currentPropertyLocationLoading": MessageLookupByLibrary.simpleMessage(
      "Getting your current location…",
    ),
    "currentPropertyLocationSelected": MessageLookupByLibrary.simpleMessage(
      "Your current location was selected for the property.",
    ),
    "currentPropertyLocationUnavailable": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t determine your current location. Check location services and try again.",
    ),
    "dashboardStatsEmpty": MessageLookupByLibrary.simpleMessage(
      "The backend returned no dashboard statistics.",
    ),
    "datesLabel": MessageLookupByLibrary.simpleMessage("Stay dates"),
    "decreaseGuests": MessageLookupByLibrary.simpleMessage("Decrease guests"),
    "deleteAccount": MessageLookupByLibrary.simpleMessage("Delete Account"),
    "deleteAccountConfirmationMessage": MessageLookupByLibrary.simpleMessage(
      "Deleting your account is permanent. Your personal data will be removed and you will no longer be able to sign in.",
    ),
    "deleteAccountFailure": MessageLookupByLibrary.simpleMessage(
      "Could not delete your account. Please try again.",
    ),
    "deleteAccountFinalConfirmationMessage":
        MessageLookupByLibrary.simpleMessage(
          "This action cannot be undone. Delete your account now?",
        ),
    "deleteAccountFinalConfirmationTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm permanent deletion",
    ),
    "deletePropertyImage": MessageLookupByLibrary.simpleMessage("Delete image"),
    "deletePropertyImageConfirmation": MessageLookupByLibrary.simpleMessage(
      "This image will be permanently removed from the property.",
    ),
    "deletePropertyImageTitle": MessageLookupByLibrary.simpleMessage(
      "Delete property image",
    ),
    "detailedPropertyAddressLabel": MessageLookupByLibrary.simpleMessage(
      "Detailed property address",
    ),
    "disputeDialogTitle": MessageLookupByLibrary.simpleMessage(
      "Report a booking problem",
    ),
    "disputeIdLabel": MessageLookupByLibrary.simpleMessage("Dispute ID"),
    "disputeNotesLabel": MessageLookupByLibrary.simpleMessage(
      "Resolution notes",
    ),
    "disputeRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a reason before submitting.",
    ),
    "disputeResolutionLabel": MessageLookupByLibrary.simpleMessage(
      "Resolution",
    ),
    "disputeSubmitted": MessageLookupByLibrary.simpleMessage(
      "Your report was submitted.",
    ),
    "districtLabel": MessageLookupByLibrary.simpleMessage(
      "District (optional)",
    ),
    "done": MessageLookupByLibrary.simpleMessage("Done"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage(
      "Don\'t have an account?",
    ),
    "duplicateRequestError": MessageLookupByLibrary.simpleMessage(
      "This request has already been submitted or is no longer valid.",
    ),
    "editPhoneDescription": MessageLookupByLibrary.simpleMessage(
      "Add a phone number to keep your account details up to date.",
    ),
    "editPhoneNumber": MessageLookupByLibrary.simpleMessage(
      "Edit phone number",
    ),
    "editPhoneTitle": MessageLookupByLibrary.simpleMessage("Your phone number"),
    "editPropertyTab": MessageLookupByLibrary.simpleMessage("Details"),
    "egp": MessageLookupByLibrary.simpleMessage("EGP"),
    "egyptMobileHint": MessageLookupByLibrary.simpleMessage(
      "Enter an Egyptian mobile number, with or without +20.",
    ),
    "email": MessageLookupByLibrary.simpleMessage("Email"),
    "emailAlreadyRegistered": MessageLookupByLibrary.simpleMessage(
      "This email is already registered.",
    ),
    "emailNotVerified": MessageLookupByLibrary.simpleMessage(
      "Your email is not verified. Verify it to continue.",
    ),
    "emailRequired": MessageLookupByLibrary.simpleMessage(
      "Enter your email address.",
    ),
    "enterData": MessageLookupByLibrary.simpleMessage(
      "Enter your data to continue",
    ),
    "enterVerficationCode": MessageLookupByLibrary.simpleMessage(
      "Enter Verification Code",
    ),
    "evidenceFileRequired": MessageLookupByLibrary.simpleMessage(
      "Select an evidence file before submitting.",
    ),
    "evidenceSelectionError": MessageLookupByLibrary.simpleMessage(
      "The evidence file could not be opened.",
    ),
    "executePayout": MessageLookupByLibrary.simpleMessage("Execute payout"),
    "executeRefund": MessageLookupByLibrary.simpleMessage("Execute refund"),
    "expiredSessionError": MessageLookupByLibrary.simpleMessage(
      "Your session has expired. Please sign in again.",
    ),
    "expiredVerificationCode": MessageLookupByLibrary.simpleMessage(
      "The verification code has expired. Request a new code.",
    ),
    "explore": MessageLookupByLibrary.simpleMessage("Explore"),
    "externalPaymentDoesNotConfirm": MessageLookupByLibrary.simpleMessage(
      "Opening InstaPay does not confirm that your payment was completed.",
    ),
    "externalTransactionReference": MessageLookupByLibrary.simpleMessage(
      "External transaction reference",
    ),
    "fieldRequired": MessageLookupByLibrary.simpleMessage(
      "This field is required.",
    ),
    "filters": MessageLookupByLibrary.simpleMessage("Filters"),
    "financialActionSucceeded": MessageLookupByLibrary.simpleMessage(
      "The financial action completed successfully.",
    ),
    "financialAmountInvalid": MessageLookupByLibrary.simpleMessage(
      "Enter an amount of at least 0.01, or leave it empty.",
    ),
    "financialAmountOptionalLabel": MessageLookupByLibrary.simpleMessage(
      "Amount (optional)",
    ),
    "financialQueueSchemaNote": MessageLookupByLibrary.simpleMessage(
      "The backend does not document the queue response fields. Data is shown as returned; copy the exact resource ID into an action form.",
    ),
    "financialRecipientIdentifierLabel": MessageLookupByLibrary.simpleMessage(
      "Recipient identifier",
    ),
    "financialResourceId": MessageLookupByLibrary.simpleMessage(
      "Payout or refund ID",
    ),
    "financialSnapshotTitle": MessageLookupByLibrary.simpleMessage(
      "Booking financial summary",
    ),
    "firstName": MessageLookupByLibrary.simpleMessage("First Name"),
    "forbiddenRequestError": MessageLookupByLibrary.simpleMessage(
      "You do not have permission to perform this action.",
    ),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("Forgot Password?"),
    "forgotPasswordDescription": MessageLookupByLibrary.simpleMessage(
      "Enter your email and we\'ll send you a code to reset your password.",
    ),
    "forgotPasswordGenericError": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t send a reset code. Check your details and try again.",
    ),
    "forgotPasswordNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and try again.",
    ),
    "forgotPasswordServerError": MessageLookupByLibrary.simpleMessage(
      "The service is temporarily unavailable. Please try again later.",
    ),
    "forgotPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "Forgot password",
    ),
    "fullName": MessageLookupByLibrary.simpleMessage("Full name"),
    "getStarted": MessageLookupByLibrary.simpleMessage("Get Started"),
    "governorateLabel": MessageLookupByLibrary.simpleMessage("Governorate"),
    "grossAmountLabel": MessageLookupByLibrary.simpleMessage("Gross amount"),
    "guest": MessageLookupByLibrary.simpleMessage("Guest"),
    "guestBookingOnly": MessageLookupByLibrary.simpleMessage(
      "Only Guests can request bookings",
    ),
    "guestBookingsTitle": MessageLookupByLibrary.simpleMessage("My bookings"),
    "bookingsLoginRequiredTitle": MessageLookupByLibrary.simpleMessage(
      "Sign in to view your bookings",
    ),
    "bookingsLoginRequiredDescription": MessageLookupByLibrary.simpleMessage(
      "Sign in to view and manage your bookings.",
    ),
    "bookingsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "No bookings yet",
    ),
    "bookingsEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "Your bookings will appear here once you make your first reservation.",
    ),
    "guestBookingsUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Guest bookings are not available for this account.",
    ),
    "guestCount": m3,
    "guestNameLabel": MessageLookupByLibrary.simpleMessage("Guest"),
    "hostNameLabel": MessageLookupByLibrary.simpleMessage("Host"),
    "guestsLabel": MessageLookupByLibrary.simpleMessage("Guests"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("Hide password"),
    "home": MessageLookupByLibrary.simpleMessage("Home"),
    "homeLocationDetecting": MessageLookupByLibrary.simpleMessage(
      "Detecting your location…",
    ),
    "homeLocationLookupFailed": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t determine your location. Check your connection and try again.",
    ),
    "homeLocationPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Location permission was denied. Tap to try again.",
    ),
    "homeLocationPermissionPermanentlyDenied":
        MessageLookupByLibrary.simpleMessage(
          "Allow location access in app settings to detect your area.",
        ),
    "homeLocationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "Turn on location services to detect your area.",
    ),
    "homeLocationUnavailable": MessageLookupByLibrary.simpleMessage(
      "Location unavailable",
    ),
    "host": MessageLookupByLibrary.simpleMessage("Host"),
    "hostActivationFailure": MessageLookupByLibrary.simpleMessage(
      "Host activation failed. Please try again.",
    ),
    "hostActivationSuccess": MessageLookupByLibrary.simpleMessage(
      "Your account is now a Host account.",
    ),
    "hostAmountLabel": MessageLookupByLibrary.simpleMessage("Host amount"),
    "hostBookingStatusHint": MessageLookupByLibrary.simpleMessage(
      "Enter the exact status to filter by",
    ),
    "hostBookingStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Booking status",
    ),
    "hostBookingsTitle": MessageLookupByLibrary.simpleMessage(
      "Booking requests",
    ),
    "hostBookingsUnauthorized": MessageLookupByLibrary.simpleMessage(
      "Host booking requests are only available to Hosts.",
    ),
    "hostDecisionSuccess": m4,
    "hostPropertiesTitle": MessageLookupByLibrary.simpleMessage(
      "My properties",
    ),
    "identityAuthError": MessageLookupByLibrary.simpleMessage(
      "Your session may have expired. Sign in again before submitting.",
    ),
    "identityCamera": MessageLookupByLibrary.simpleMessage("Take a photo"),
    "identityChooseImage": MessageLookupByLibrary.simpleMessage("Choose image"),
    "identityConfirmSubmit": MessageLookupByLibrary.simpleMessage(
      "Confirm and submit",
    ),
    "identityConfirmation": MessageLookupByLibrary.simpleMessage(
      "I confirm these images belong to me and are ready to submit for identity review.",
    ),
    "identityDocument": MessageLookupByLibrary.simpleMessage(
      "National ID photo",
    ),
    "identityExistingRequest": MessageLookupByLibrary.simpleMessage(
      "A verification submission already exists for your account. Its current status is shown above.",
    ),
    "identityFlowTitle": MessageLookupByLibrary.simpleMessage(
      "Identity verification",
    ),
    "identityGallery": MessageLookupByLibrary.simpleMessage(
      "Choose from gallery",
    ),
    "identityGenericError": MessageLookupByLibrary.simpleMessage(
      "Unable to submit your identity documents. Please try again.",
    ),
    "identityIdBack": MessageLookupByLibrary.simpleMessage(
      "National ID — back",
    ),
    "identityIdBackInstructions": MessageLookupByLibrary.simpleMessage(
      "Capture the back of your national ID. Keep the entire card in frame and the text readable.",
    ),
    "identityIdFront": MessageLookupByLibrary.simpleMessage(
      "National ID — front",
    ),
    "identityIdFrontInstructions": MessageLookupByLibrary.simpleMessage(
      "Capture the front of your national ID. Keep the entire card in frame and the text readable.",
    ),
    "identityImageEmpty": MessageLookupByLibrary.simpleMessage(
      "The selected image is empty. Please choose another image.",
    ),
    "identityImageReady": MessageLookupByLibrary.simpleMessage("Image added"),
    "identityImageTooLarge": MessageLookupByLibrary.simpleMessage(
      "Each image must be 5 MB or smaller.",
    ),
    "identityImageUnavailable": MessageLookupByLibrary.simpleMessage(
      "This image could not be opened. Please choose it again.",
    ),
    "identityImageUnsupported": MessageLookupByLibrary.simpleMessage(
      "Choose an image in JPEG, PNG, or WebP format.",
    ),
    "identityNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Your selected images are saved on this screen; please try again.",
    ),
    "identityNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "Verification not submitted",
    ),
    "identityNotVerifiedForBooking": MessageLookupByLibrary.simpleMessage(
      "Identity verification is required before booking.",
    ),
    "identityPending": MessageLookupByLibrary.simpleMessage("Under review"),
    "identityPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Camera or photo access was denied. Allow access in your device settings and try again.",
    ),
    "identityPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "Your images are uploaded securely only after you review and confirm them.",
    ),
    "identityRejected": MessageLookupByLibrary.simpleMessage(
      "Verification rejected",
    ),
    "identityRejectedRetryPrompt": MessageLookupByLibrary.simpleMessage(
      "Your identity verification was rejected. You can try again by uploading your documents again.",
    ),
    "identityReplaceImage": MessageLookupByLibrary.simpleMessage(
      "Retake or replace",
    ),
    "identityReview": MessageLookupByLibrary.simpleMessage("Review"),
    "identityReviewDescription": MessageLookupByLibrary.simpleMessage(
      "Make sure all three images are clear and readable before submitting.",
    ),
    "identityReviewTitle": MessageLookupByLibrary.simpleMessage(
      "Review your photos",
    ),
    "identitySelfie": MessageLookupByLibrary.simpleMessage("Selfie"),
    "identitySelfieInstructions": MessageLookupByLibrary.simpleMessage(
      "Take a clear photo of your face in good lighting. Make sure your face is fully visible.",
    ),
    "identityServerError": MessageLookupByLibrary.simpleMessage(
      "The service is temporarily unavailable. Your selected images are still here; try again later.",
    ),
    "identityStatusEmpty": MessageLookupByLibrary.simpleMessage(
      "The service returned no usable identity status. Please try again.",
    ),
    "identityStatusLoading": MessageLookupByLibrary.simpleMessage(
      "Loading your identity verification status…",
    ),
    "identityStatusUnavailable": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t load your identity status. Please try again.",
    ),
    "identitySubmissionPending": MessageLookupByLibrary.simpleMessage(
      "Your documents were sent successfully. Submission does not mean your identity has been approved.",
    ),
    "identitySubmissionReceived": MessageLookupByLibrary.simpleMessage(
      "Submission received",
    ),
    "identityTryAgain": MessageLookupByLibrary.simpleMessage("Try Again"),
    "identityUnknown": MessageLookupByLibrary.simpleMessage("Unknown"),
    "identityUploadTooLarge": MessageLookupByLibrary.simpleMessage(
      "The selected images exceed the server\'s total upload limit. Choose smaller images and try again.",
    ),
    "identityUploading": MessageLookupByLibrary.simpleMessage("Uploading…"),
    "identityValidationError": MessageLookupByLibrary.simpleMessage(
      "The server could not accept these images. Check them and try again.",
    ),
    "identityVerification": MessageLookupByLibrary.simpleMessage(
      "Identity verification",
    ),
    "identityVerified": MessageLookupByLibrary.simpleMessage("Verified"),
    "imageSelectionCount": MessageLookupByLibrary.simpleMessage(
      "images selected",
    ),
    "incorrectCurrentPassword": MessageLookupByLibrary.simpleMessage(
      "The current password is incorrect.",
    ),
    "increaseGuests": MessageLookupByLibrary.simpleMessage("Increase guests"),
    "instapayAddressCopied": MessageLookupByLibrary.simpleMessage(
      "InstaPay address copied.",
    ),
    "instapayIdentifierLabel": MessageLookupByLibrary.simpleMessage(
      "Your InstaPay identifier",
    ),
    "instapayIdentifierSaved": MessageLookupByLibrary.simpleMessage(
      "InstaPay identifier updated.",
    ),
    "instapayInstructions": MessageLookupByLibrary.simpleMessage(
      "Transfer the exact total shown above to this InstaPay recipient address, then upload a clear screenshot of your receipt.",
    ),
    "instapayRecipientAddress": MessageLookupByLibrary.simpleMessage(
      "InstaPay recipient address",
    ),
    "invalidAmountNumber": MessageLookupByLibrary.simpleMessage(
      "Enter a valid amount.",
    ),
    "invalidCount": MessageLookupByLibrary.simpleMessage(
      "Enter a valid whole-number count.",
    ),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "The email or password is incorrect.",
    ),
    "invalidDateRange": MessageLookupByLibrary.simpleMessage(
      "Check-out must be later than check-in.",
    ),
    "invalidEgyptianMobile": MessageLookupByLibrary.simpleMessage(
      "Enter a valid Egyptian mobile number.",
    ),
    "invalidEmail": MessageLookupByLibrary.simpleMessage(
      "Enter a valid email address.",
    ),
    "invalidImageOrder": MessageLookupByLibrary.simpleMessage(
      "Could not update the photo order. Refresh the list and try again.",
    ),
    "invalidLatitude": MessageLookupByLibrary.simpleMessage(
      "Latitude must be between -90 and 90.",
    ),
    "invalidLongitude": MessageLookupByLibrary.simpleMessage(
      "Longitude must be between -180 and 180.",
    ),
    "invalidPositiveNumber": MessageLookupByLibrary.simpleMessage(
      "Enter a valid number greater than zero.",
    ),
    "invalidPropertyCoordinates": MessageLookupByLibrary.simpleMessage(
      "The location coordinates are invalid.",
    ),
    "invalidResetCode": MessageLookupByLibrary.simpleMessage(
      "The password reset code is invalid or has expired. Please request a new code.",
    ),
    "invalidTransactionTimestamp": MessageLookupByLibrary.simpleMessage(
      "Enter a valid date and time.",
    ),
    "invalidUuid": MessageLookupByLibrary.simpleMessage("Enter a valid UUID."),
    "invalidVerificationCode": MessageLookupByLibrary.simpleMessage(
      "The verification code is incorrect.",
    ),
    "lastName": MessageLookupByLibrary.simpleMessage("Last Name"),
    "latitudeLabel": MessageLookupByLibrary.simpleMessage("Latitude"),
    "loadMore": MessageLookupByLibrary.simpleMessage("Load more"),
    "loadingAccount": MessageLookupByLibrary.simpleMessage(
      "Loading your account...",
    ),
    "location": MessageLookupByLibrary.simpleMessage("Location"),
    "login": MessageLookupByLibrary.simpleMessage("Login"),
    "loginSuccessfull": MessageLookupByLibrary.simpleMessage("Login Success"),
    "loginToBook": MessageLookupByLibrary.simpleMessage(
      "Log in to request booking",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("Log out"),
    "logoutConfirmation": MessageLookupByLibrary.simpleMessage(
      "Are you sure you want to log out?",
    ),
    "logoutFailed": MessageLookupByLibrary.simpleMessage(
      "Unable to log out. Please try again.",
    ),
    "longitudeLabel": MessageLookupByLibrary.simpleMessage("Longitude"),
    "manageAvailabilityTab": MessageLookupByLibrary.simpleMessage(
      "Availability",
    ),
    "manageHostPropertyTitle": MessageLookupByLibrary.simpleMessage(
      "Manage property",
    ),
    "managePropertyImagesTab": MessageLookupByLibrary.simpleMessage("Images"),
    "map": MessageLookupByLibrary.simpleMessage("Map"),
    "maximumPropertyImages": MessageLookupByLibrary.simpleMessage(
      "A property can have no more than 10 images.",
    ),
    "messages": MessageLookupByLibrary.simpleMessage("Messages"),
    "messagesComingSoonDescription": MessageLookupByLibrary.simpleMessage(
      "We're preparing a better way for guests and hosts to connect. Stay tuned!",
    ),
    "messagesComingSoonTitle": MessageLookupByLibrary.simpleMessage(
      "Coming Soon to Egypto!",
    ),
    "minimumImagesRequired": MessageLookupByLibrary.simpleMessage(
      "minimum 4 images",
    ),
    "missingRequiredFields": MessageLookupByLibrary.simpleMessage(
      "Please complete all required fields.",
    ),
    "monthly": MessageLookupByLibrary.simpleMessage("Monthly"),
    "movePhotoEarlier": MessageLookupByLibrary.simpleMessage(
      "Move photo earlier",
    ),
    "movePhotoLater": MessageLookupByLibrary.simpleMessage("Move photo later"),
    "myHome": MessageLookupByLibrary.simpleMessage("My Home"),
    "newPassword": MessageLookupByLibrary.simpleMessage("New Password"),
    "next": MessageLookupByLibrary.simpleMessage("Next"),
    "nextMonth": MessageLookupByLibrary.simpleMessage("Next month"),
    "night": MessageLookupByLibrary.simpleMessage("night"),
    "nightlyPriceLabel": MessageLookupByLibrary.simpleMessage("Nightly price"),
    "noAmenitiesAvailable": MessageLookupByLibrary.simpleMessage(
      "No amenities are available.",
    ),
    "noGuestBookings": MessageLookupByLibrary.simpleMessage(
      "You have no bookings yet.",
    ),
    "noHostBookings": MessageLookupByLibrary.simpleMessage(
      "There are no pending booking requests.",
    ),
    "noHostBookingsForFilter": MessageLookupByLibrary.simpleMessage(
      "No booking requests match this status.",
    ),
    "noHostProperties": MessageLookupByLibrary.simpleMessage(
      "You haven\'t listed any properties yet.",
    ),
    "noPropertiesFound": MessageLookupByLibrary.simpleMessage(
      "No properties match your search",
    ),
    "noPropertyImages": MessageLookupByLibrary.simpleMessage(
      "No property photos have been added yet.",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("Not available"),
    "onBoardingDescription": MessageLookupByLibrary.simpleMessage(
      "Discover the best housing available in your area with ease and speed",
    ),
    "onBoardingDescription2": MessageLookupByLibrary.simpleMessage(
      "Connect directly with the owner and book the perfect accommodation for you safely",
    ),
    "onBoardingDescription3": MessageLookupByLibrary.simpleMessage(
      "Enjoy your stay in the accommodation you chose and have an unforgettable experience",
    ),
    "onBoardingTitle": MessageLookupByLibrary.simpleMessage("Search Easily"),
    "onBoardingTitle2": MessageLookupByLibrary.simpleMessage(
      "Book with Confidence",
    ),
    "onBoardingTitle3": MessageLookupByLibrary.simpleMessage("Enjoy Your Stay"),
    "onboardingSaveError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t save your onboarding progress. Please try again.",
    ),
    "openAppSettingsLabel": MessageLookupByLibrary.simpleMessage(
      "App settings",
    ),
    "openLocationSettingsLabel": MessageLookupByLibrary.simpleMessage(
      "Location settings",
    ),
    "otpCodeRequired": MessageLookupByLibrary.simpleMessage(
      "Enter the complete six-digit code.",
    ),
    "otpGenericError": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t complete that request. Please try again.",
    ),
    "otpInvalidOrExpired": MessageLookupByLibrary.simpleMessage(
      "This code is invalid or expired. Check it and try again.",
    ),
    "otpNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and try again.",
    ),
    "otpResendAvailableIn": MessageLookupByLibrary.simpleMessage(
      "Resend code in",
    ),
    "otpResendSuccess": MessageLookupByLibrary.simpleMessage(
      "A new verification code has been sent.",
    ),
    "otpResending": MessageLookupByLibrary.simpleMessage(
      "Sending a new code...",
    ),
    "otpServerError": MessageLookupByLibrary.simpleMessage(
      "The service is temporarily unavailable. Please try again later.",
    ),
    "otpVerificationSuccess": MessageLookupByLibrary.simpleMessage(
      "Email verified. Please sign in to continue.",
    ),
    "otpVerificationTimerExpired": MessageLookupByLibrary.simpleMessage(
      "The verification timer has ended. Request a new code to continue.",
    ),
    "paidUploadReceipt": MessageLookupByLibrary.simpleMessage(
      "I\'ve paid, upload receipt",
    ),
    "password": MessageLookupByLibrary.simpleMessage("Password"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "The passwords do not match.",
    ),
    "passwordRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a password.",
    ),
    "passwordResetSuccess": MessageLookupByLibrary.simpleMessage(
      "Your password was reset. Sign in with your new password.",
    ),
    "passwordTooShort": MessageLookupByLibrary.simpleMessage(
      "Use at least 8 characters.",
    ),
    "passwordValidationError": MessageLookupByLibrary.simpleMessage(
      "The password does not meet the required rules. Use at least 8 characters.",
    ),
    "payWithInstapay": MessageLookupByLibrary.simpleMessage(
      "Pay with InstaPay",
    ),
    "paymentAwaitingReceipt": MessageLookupByLibrary.simpleMessage(
      "Awaiting receipt",
    ),
    "paymentCollected": MessageLookupByLibrary.simpleMessage(
      "Payment collected",
    ),
    "paymentDestinationUnavailable": MessageLookupByLibrary.simpleMessage(
      "The payment destination was not provided by the server.",
    ),
    "paymentExpired": MessageLookupByLibrary.simpleMessage(
      "Payment window expired",
    ),
    "paymentGalleryAccessError": MessageLookupByLibrary.simpleMessage(
      "Could not open the photo gallery. Please try again.",
    ),
    "paymentGalleryOpening": MessageLookupByLibrary.simpleMessage(
      "Opening gallery...",
    ),
    "paymentGalleryPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "Photo access was denied. Allow access in your device settings and try again.",
    ),
    "paymentHeld": MessageLookupByLibrary.simpleMessage("Held"),
    "paymentInstructionsTitle": MessageLookupByLibrary.simpleMessage(
      "InstaPay payment",
    ),
    "paymentLinkOpenError": MessageLookupByLibrary.simpleMessage(
      "Could not open InstaPay. Please try again.",
    ),
    "paymentLinkUnavailable": MessageLookupByLibrary.simpleMessage(
      "The server did not provide a valid InstaPay payment URL.",
    ),
    "paymentManualReview": MessageLookupByLibrary.simpleMessage(
      "Manual review",
    ),
    "paymentPendingReview": MessageLookupByLibrary.simpleMessage(
      "Receipt under review",
    ),
    "paymentReceiptAttemptsRemaining": m5,
    "paymentReceiptAwaitingReview": MessageLookupByLibrary.simpleMessage(
      "Your booking is now awaiting payment review by the administration.",
    ),
    "paymentReceiptChoose": MessageLookupByLibrary.simpleMessage(
      "Choose receipt image",
    ),
    "paymentReceiptConflictError": MessageLookupByLibrary.simpleMessage(
      "This booking is no longer eligible for receipt upload. Refresh its status and try again if payment is still due.",
    ),
    "paymentReceiptFileReadError": MessageLookupByLibrary.simpleMessage(
      "Could not read the selected image. Choose it again and retry.",
    ),
    "paymentReceiptFormatError": MessageLookupByLibrary.simpleMessage(
      "Only JPG and PNG receipt images are supported.",
    ),
    "paymentReceiptImageError": MessageLookupByLibrary.simpleMessage(
      "Could not open the selected image.",
    ),
    "paymentReceiptLabel": MessageLookupByLibrary.simpleMessage(
      "Payment receipt",
    ),
    "paymentReceiptMissing": MessageLookupByLibrary.simpleMessage(
      "No receipt image was returned for this payment.",
    ),
    "paymentReceiptMultipartError": MessageLookupByLibrary.simpleMessage(
      "The receipt could not be prepared for upload. Choose the image again and retry.",
    ),
    "paymentReceiptNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect to submit the receipt. Check your connection and retry.",
    ),
    "paymentReceiptNotEligibleError": MessageLookupByLibrary.simpleMessage(
      "This booking cannot accept another receipt right now.",
    ),
    "paymentReceiptNotFoundError": MessageLookupByLibrary.simpleMessage(
      "This booking or payment receipt could not be found.",
    ),
    "paymentReceiptOpenBookings": MessageLookupByLibrary.simpleMessage(
      "Go to my bookings",
    ),
    "paymentReceiptPayloadTooLargeError": MessageLookupByLibrary.simpleMessage(
      "The server could not accept an image this large. Choose a smaller image.",
    ),
    "paymentReceiptRemove": MessageLookupByLibrary.simpleMessage(
      "Remove selected receipt",
    ),
    "paymentReceiptReplace": MessageLookupByLibrary.simpleMessage(
      "Replace receipt image",
    ),
    "paymentReceiptSelectFirst": MessageLookupByLibrary.simpleMessage(
      "Select a receipt image first.",
    ),
    "paymentReceiptSelectImage": MessageLookupByLibrary.simpleMessage(
      "Select an InstaPay screenshot",
    ),
    "paymentReceiptServerError": MessageLookupByLibrary.simpleMessage(
      "The receipt service is temporarily unavailable. Please try again later.",
    ),
    "paymentReceiptSizeError": MessageLookupByLibrary.simpleMessage(
      "The receipt image must be 10 MB or smaller.",
    ),
    "paymentReceiptStatusRefreshError": MessageLookupByLibrary.simpleMessage(
      "The receipt was submitted, but the booking status could not be refreshed. Reopen this booking to check its status.",
    ),
    "paymentReceiptResubmissionWindowExpired":
        MessageLookupByLibrary.simpleMessage(
          "The 30-minute resubmission window for this receipt has expired. Please refresh the booking and check its latest status.",
        ),
    "paymentReceiptRejectedResubmitMessage":
        MessageLookupByLibrary.simpleMessage(
          "Your payment receipt was rejected. You can upload a new receipt during the available resubmission window.",
        ),
    "paymentReceiptUploadReplacement": MessageLookupByLibrary.simpleMessage(
      "Upload New Payment Receipt",
    ),
    "paymentReceiptSubmit": MessageLookupByLibrary.simpleMessage(
      "Submit receipt",
    ),
    "paymentReceiptSubmitted": MessageLookupByLibrary.simpleMessage(
      "Receipt submitted successfully. It is waiting for Admin review.",
    ),
    "paymentReceiptSuccessTitle": MessageLookupByLibrary.simpleMessage(
      "Payment receipt uploaded successfully",
    ),
    "paymentReceiptUnauthorizedError": MessageLookupByLibrary.simpleMessage(
      "Your session may have expired. Sign in again and retry.",
    ),
    "paymentReceiptUnsupportedMediaError": MessageLookupByLibrary.simpleMessage(
      "The server does not accept this image format. Choose a JPG or PNG image.",
    ),
    "paymentReceiptUploadError": MessageLookupByLibrary.simpleMessage(
      "Could not submit the receipt. Please try again.",
    ),
    "paymentReceiptUploading": MessageLookupByLibrary.simpleMessage(
      "Uploading receipt...",
    ),
    "paymentReceiptValidationError": MessageLookupByLibrary.simpleMessage(
      "The server could not accept this receipt. Check the image and try again.",
    ),
    "paymentRefunded": MessageLookupByLibrary.simpleMessage("Refunded"),
    "paymentRejected": MessageLookupByLibrary.simpleMessage("Receipt rejected"),
    "paymentRequired": MessageLookupByLibrary.simpleMessage(
      "Submit your InstaPay receipt before the payment window expires.",
    ),
    "paymentRequiredThroughInstapay": MessageLookupByLibrary.simpleMessage(
      "Complete the payment through InstaPay, then return here to upload your receipt.",
    ),
    "paymentStatusLabel": MessageLookupByLibrary.simpleMessage(
      "Payment status",
    ),
    "paymentTimeRemaining": MessageLookupByLibrary.simpleMessage(
      "Time remaining",
    ),
    "paymentUploadButton": MessageLookupByLibrary.simpleMessage(
      "Pay with InstaPay",
    ),
    "personalInfo": MessageLookupByLibrary.simpleMessage(
      "Personal information",
    ),
    "phone": MessageLookupByLibrary.simpleMessage("Phone"),
    "phoneAlreadyInUse": MessageLookupByLibrary.simpleMessage(
      "This phone number is already registered to another account.",
    ),
    "phoneProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t load your profile details. Please try again before updating your number.",
    ),
    "phoneRequired": MessageLookupByLibrary.simpleMessage(
      "Enter your phone number.",
    ),
    "phoneUpdateAuthError": MessageLookupByLibrary.simpleMessage(
      "Your session may have expired. Sign in again and retry.",
    ),
    "phoneUpdateGenericError": MessageLookupByLibrary.simpleMessage(
      "Could not update your phone number. Please try again.",
    ),
    "phoneUpdateNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and try again.",
    ),
    "phoneUpdateServerError": MessageLookupByLibrary.simpleMessage(
      "The service is temporarily unavailable. Try again later.",
    ),
    "phoneUpdateSuccess": MessageLookupByLibrary.simpleMessage(
      "Phone number updated successfully.",
    ),
    "phoneUpdateValidationError": MessageLookupByLibrary.simpleMessage(
      "The phone number was not accepted. Check it and try again.",
    ),
    "previousMonth": MessageLookupByLibrary.simpleMessage("Previous month"),
    "profileRefreshError": MessageLookupByLibrary.simpleMessage(
      "Couldn\'t refresh your profile. Check your connection and try again.",
    ),
    "propertiesLoadError": MessageLookupByLibrary.simpleMessage(
      "Could not load properties. Check your connection and try again.",
    ),
    "propertyAmenitiesNotReturned": MessageLookupByLibrary.simpleMessage(
      "Existing amenity IDs were not returned; amenities are left unchanged.",
    ),
    "propertyBasicsSection": MessageLookupByLibrary.simpleMessage(
      "About your property",
    ),
    "propertyCapacity": m6,
    "propertyCapacityAndPricingSection": MessageLookupByLibrary.simpleMessage(
      "Capacity and price",
    ),
    "propertyCoverUpdated": MessageLookupByLibrary.simpleMessage(
      "Cover image updated.",
    ),
    "propertyCreating": MessageLookupByLibrary.simpleMessage(
      "Creating property…",
    ),
    "propertyCreationIdMissing": MessageLookupByLibrary.simpleMessage(
      "The server did not return a property ID. The property will not be created again automatically.",
    ),
    "propertyDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "Describe your property in up to 200 characters.",
    ),
    "propertyDescriptionLabel": MessageLookupByLibrary.simpleMessage(
      "Description",
    ),
    "propertyDescriptionRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a property description.",
    ),
    "propertyDetailsMapButton": MessageLookupByLibrary.simpleMessage(
      "Property location",
    ),
    "propertyDetailsRefreshError": MessageLookupByLibrary.simpleMessage(
      "Property details could not be refreshed.",
    ),
    "propertyDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "Property details",
    ),
    "propertyFamilyApartment": MessageLookupByLibrary.simpleMessage(
      "Family apartment",
    ),
    "propertyFurnishedApartment": MessageLookupByLibrary.simpleMessage(
      "Furnished apartment near services",
    ),
    "propertyHostSection": MessageLookupByLibrary.simpleMessage("Host"),
    "propertyImageDeleted": MessageLookupByLibrary.simpleMessage(
      "Property image deleted.",
    ),
    "propertyImageManagementHint": MessageLookupByLibrary.simpleMessage(
      "Choose the photo visitors will see as the property\'s main image.",
    ),
    "propertyImageNotFound": MessageLookupByLibrary.simpleMessage(
      "One or more images do not belong to this property. Refresh the image list and try again.",
    ),
    "propertyImageNumber": m7,
    "propertyImageRejected": MessageLookupByLibrary.simpleMessage(
      "Use valid JPEG, PNG, or WebP images no larger than 5 MB each.",
    ),
    "propertyImageReorderHint": MessageLookupByLibrary.simpleMessage(
      "Drag photos using the handle to change their order.",
    ),
    "propertyImagesLabel": MessageLookupByLibrary.simpleMessage(
      "Property images",
    ),
    "propertyImagesReordered": MessageLookupByLibrary.simpleMessage(
      "Property image order updated.",
    ),
    "propertyImagesUploaded": MessageLookupByLibrary.simpleMessage(
      "Property images uploaded.",
    ),
    "propertyLocationGiza": MessageLookupByLibrary.simpleMessage("Giza, Egypt"),
    "propertyLocationMapLoadFailure": MessageLookupByLibrary.simpleMessage(
      "The map couldn\'t load. Check your connection and try again.",
    ),
    "propertyLocationMapLoading": MessageLookupByLibrary.simpleMessage(
      "Loading map…",
    ),
    "propertyLocationMapMarker": MessageLookupByLibrary.simpleMessage(
      "Selected property location",
    ),
    "propertyLocationMapTapHint": MessageLookupByLibrary.simpleMessage(
      "Tap the map to place a pin at the property. Tap another point to move it.",
    ),
    "propertyLocationMapTitle": MessageLookupByLibrary.simpleMessage(
      "Select property location",
    ),
    "propertyLocationNasrCity": MessageLookupByLibrary.simpleMessage(
      "Nasr City, Egypt",
    ),
    "propertyLocationNewCairo": MessageLookupByLibrary.simpleMessage(
      "New Cairo, Egypt",
    ),
    "propertyLocationQuestion": MessageLookupByLibrary.simpleMessage(
      "Is the property at your current location?",
    ),
    "propertyLocationRequired": MessageLookupByLibrary.simpleMessage(
      "Select the property\'s location before continuing.",
    ),
    "propertyLocationSection": MessageLookupByLibrary.simpleMessage("Location"),
    "propertyMapLocationSelected": MessageLookupByLibrary.simpleMessage(
      "The property location was selected.",
    ),
    "propertyMapLocationUnavailable": MessageLookupByLibrary.simpleMessage(
      "Map location isn\'t available for this property.",
    ),
    "propertyModernApartment": MessageLookupByLibrary.simpleMessage(
      "Modern apartment with a stunning view",
    ),
    "propertyRequestRejected": MessageLookupByLibrary.simpleMessage(
      "The server rejected the property details. Check the entered values and try again.",
    ),
    "propertyStatusMissing": MessageLookupByLibrary.simpleMessage(
      "The server did not return the resulting status.",
    ),
    "propertySubmissionSuccess": MessageLookupByLibrary.simpleMessage(
      "Property submitted with status:",
    ),
    "propertySubmitting": MessageLookupByLibrary.simpleMessage(
      "Submitting for review…",
    ),
    "propertyTitleHint": MessageLookupByLibrary.simpleMessage(
      "Choose a clear name for your property.",
    ),
    "propertyTitleLabel": MessageLookupByLibrary.simpleMessage(
      "Property title",
    ),
    "propertyTitleRequired": MessageLookupByLibrary.simpleMessage(
      "Enter a property title.",
    ),
    "propertyUpdated": MessageLookupByLibrary.simpleMessage(
      "Property details updated.",
    ),
    "propertyUploadUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "The upload result could not be confirmed. The images were not sent again to avoid duplicates; check the property before retrying.",
    ),
    "propertyUploading": MessageLookupByLibrary.simpleMessage(
      "Uploading images…",
    ),
    "propertyWorkflowError": MessageLookupByLibrary.simpleMessage(
      "The property action couldn\'t be completed. Check your connection and try again.",
    ),
    "raiseDispute": MessageLookupByLibrary.simpleMessage("Report a problem"),
    "raiseDisputeReason": MessageLookupByLibrary.simpleMessage(
      "Describe the problem",
    ),
    "receiptApprovalAmount": MessageLookupByLibrary.simpleMessage(
      "Confirmed amount",
    ),
    "receiptApprovalDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "Confirm payment receipt",
    ),
    "receiptRejectionReason": MessageLookupByLibrary.simpleMessage(
      "Rejection reason",
    ),
    "refresh": MessageLookupByLibrary.simpleMessage("Refresh"),
    "refreshProfile": MessageLookupByLibrary.simpleMessage("Refresh profile"),
    "register": MessageLookupByLibrary.simpleMessage("Create Account"),
    "registerNewAcc": MessageLookupByLibrary.simpleMessage(
      "Register New Account",
    ),
    "rejectBooking": MessageLookupByLibrary.simpleMessage("Reject"),
    "rejectBookingConfirmation": MessageLookupByLibrary.simpleMessage(
      "The booking will be rejected and the backend will handle any refund.",
    ),
    "rejectBookingTitle": MessageLookupByLibrary.simpleMessage(
      "Reject booking request?",
    ),
    "removeFromFavorites": MessageLookupByLibrary.simpleMessage(
      "Remove from favorites",
    ),
    "removePropertyImage": MessageLookupByLibrary.simpleMessage("Remove image"),
    "reorderPropertyImagesConfirmation": MessageLookupByLibrary.simpleMessage(
      "Save the new order of these photos?",
    ),
    "reorderPropertyImagesTitle": MessageLookupByLibrary.simpleMessage(
      "Save image order",
    ),
    "requestBooking": MessageLookupByLibrary.simpleMessage("Request booking"),
    "requiredField": MessageLookupByLibrary.simpleMessage(
      "This field is required.",
    ),
    "resendCode": MessageLookupByLibrary.simpleMessage("Resend code"),
    "resetFilters": MessageLookupByLibrary.simpleMessage("Reset filters"),
    "resetPassword": MessageLookupByLibrary.simpleMessage("Reset Password"),
    "resetPasswordDescription": MessageLookupByLibrary.simpleMessage(
      "Choose a new password for your account.",
    ),
    "resetPasswordGenericError": MessageLookupByLibrary.simpleMessage(
      "We couldn\'t reset your password. Please try again.",
    ),
    "resetPasswordNetworkError": MessageLookupByLibrary.simpleMessage(
      "Could not connect. Check your connection and try again.",
    ),
    "resetPasswordRejected": MessageLookupByLibrary.simpleMessage(
      "The code or password was not accepted. Check both and try again.",
    ),
    "resetPasswordServerError": MessageLookupByLibrary.simpleMessage(
      "The service is temporarily unavailable. Please try again later.",
    ),
    "resolveDispute": MessageLookupByLibrary.simpleMessage("Resolve dispute"),
    "resourceNotFoundError": MessageLookupByLibrary.simpleMessage(
      "The requested resource could not be found.",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("Retry"),
    "roleRequired": MessageLookupByLibrary.simpleMessage(
      "Choose an account type to continue.",
    ),
    "roomsLabel": MessageLookupByLibrary.simpleMessage("Rooms"),
    "save": MessageLookupByLibrary.simpleMessage("Save"),
    "savePhoneNumber": MessageLookupByLibrary.simpleMessage(
      "Save phone number",
    ),
    "savePropertyChanges": MessageLookupByLibrary.simpleMessage(
      "Save property changes",
    ),
    "search": MessageLookupByLibrary.simpleMessage("Search..."),
    "selectBookingDates": MessageLookupByLibrary.simpleMessage(
      "Select check-in and check-out dates.",
    ),
    "selectBothDates": MessageLookupByLibrary.simpleMessage(
      "Select both check-in and check-out dates.",
    ),
    "selectDate": MessageLookupByLibrary.simpleMessage("Select date"),
    "selectEvidenceFile": MessageLookupByLibrary.simpleMessage(
      "Select evidence file",
    ),
    "sendResetCode": MessageLookupByLibrary.simpleMessage("Send Reset Code"),
    "serviceFeeLabel": MessageLookupByLibrary.simpleMessage("Service fee"),
    "setCoverImage": MessageLookupByLibrary.simpleMessage("Set as cover"),
    "setPropertyCoverConfirmation": MessageLookupByLibrary.simpleMessage(
      "Set this image as the property\'s cover image?",
    ),
    "setPropertyCoverTitle": MessageLookupByLibrary.simpleMessage(
      "Set cover image",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("Show password"),
    "skip": MessageLookupByLibrary.simpleMessage("Skip"),
    "streetLabel": MessageLookupByLibrary.simpleMessage("Street (optional)"),
    "submitProperty": MessageLookupByLibrary.simpleMessage(
      "Create and submit for review",
    ),
    "transactionCurrency": MessageLookupByLibrary.simpleMessage("Currency"),
    "transactionTimestamp": MessageLookupByLibrary.simpleMessage(
      "Transaction date and time",
    ),
    "transactionTimestampRequired": MessageLookupByLibrary.simpleMessage(
      "Choose the transaction date and time.",
    ),
    "unknownStatus": MessageLookupByLibrary.simpleMessage("Unknown status"),
    "updateInstapayIdentifier": MessageLookupByLibrary.simpleMessage(
      "Update InstaPay identifier",
    ),
    "uploadPropertyImages": MessageLookupByLibrary.simpleMessage(
      "Upload images",
    ),
    "useCurrentLocationForProperty": MessageLookupByLibrary.simpleMessage(
      "Yes, use my current location",
    ),
    "verify": MessageLookupByLibrary.simpleMessage("Verify"),
  };
}
