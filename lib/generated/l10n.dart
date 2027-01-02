// GENERATED CODE - DO NOT MODIFY BY HAND
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'intl/messages_all.dart';

// **************************************************************************
// Generator: Flutter Intl IDE plugin
// Made by Localizely
// **************************************************************************

// ignore_for_file: non_constant_identifier_names, lines_longer_than_80_chars
// ignore_for_file: join_return_with_assignment, prefer_final_in_for_each
// ignore_for_file: avoid_redundant_argument_values, avoid_escaping_inner_quotes

class S {
  S();

  static S? _current;

  static S get current {
    assert(
      _current != null,
      'No instance of S was loaded. Try to initialize the S delegate before accessing S.current.',
    );
    return _current!;
  }

  static const AppLocalizationDelegate delegate = AppLocalizationDelegate();

  static Future<S> load(Locale locale) {
    final name = (locale.countryCode?.isEmpty ?? false)
        ? locale.languageCode
        : locale.toString();
    final localeName = Intl.canonicalizedLocale(name);
    return initializeMessages(localeName).then((_) {
      Intl.defaultLocale = localeName;
      final instance = S();
      S._current = instance;

      return instance;
    });
  }

  static S of(BuildContext context) {
    final instance = S.maybeOf(context);
    assert(
      instance != null,
      'No instance of S present in the widget tree. Did you add S.delegate in localizationsDelegates?',
    );
    return instance!;
  }

  static S? maybeOf(BuildContext context) {
    return Localizations.of<S>(context, S);
  }

  /// `Search Easily`
  String get onBoardingTitle {
    return Intl.message(
      'Search Easily',
      name: 'onBoardingTitle',
      desc: '',
      args: [],
    );
  }

  /// `Discover the best housing available in your area with ease and speed`
  String get onBoardingDescription {
    return Intl.message(
      'Discover the best housing available in your area with ease and speed',
      name: 'onBoardingDescription',
      desc: '',
      args: [],
    );
  }

  /// `Book with Confidence`
  String get onBoardingTitle2 {
    return Intl.message(
      'Book with Confidence',
      name: 'onBoardingTitle2',
      desc: '',
      args: [],
    );
  }

  /// `Connect directly with the owner and book the perfect accommodation for you safely`
  String get onBoardingDescription2 {
    return Intl.message(
      'Connect directly with the owner and book the perfect accommodation for you safely',
      name: 'onBoardingDescription2',
      desc: '',
      args: [],
    );
  }

  /// `Enjoy Your Stay`
  String get onBoardingTitle3 {
    return Intl.message(
      'Enjoy Your Stay',
      name: 'onBoardingTitle3',
      desc: '',
      args: [],
    );
  }

  /// `Enjoy your stay in the accommodation you chose and have an unforgettable experience`
  String get onBoardingDescription3 {
    return Intl.message(
      'Enjoy your stay in the accommodation you chose and have an unforgettable experience',
      name: 'onBoardingDescription3',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't save your onboarding progress. Please try again.`
  String get onboardingSaveError {
    return Intl.message(
      'Couldn\'t save your onboarding progress. Please try again.',
      name: 'onboardingSaveError',
      desc: '',
      args: [],
    );
  }

  /// `Skip`
  String get skip {
    return Intl.message('Skip', name: 'skip', desc: '', args: []);
  }

  /// `Next`
  String get next {
    return Intl.message('Next', name: 'next', desc: '', args: []);
  }

  /// `Get Started`
  String get getStarted {
    return Intl.message('Get Started', name: 'getStarted', desc: '', args: []);
  }

  /// `Login`
  String get login {
    return Intl.message('Login', name: 'login', desc: '', args: []);
  }

  /// `Enter your data to continue`
  String get enterData {
    return Intl.message(
      'Enter your data to continue',
      name: 'enterData',
      desc: '',
      args: [],
    );
  }

  /// `Email`
  String get email {
    return Intl.message('Email', name: 'email', desc: '', args: []);
  }

  /// `Password`
  String get password {
    return Intl.message('Password', name: 'password', desc: '', args: []);
  }

  /// `Register New Account`
  String get registerNewAcc {
    return Intl.message(
      'Register New Account',
      name: 'registerNewAcc',
      desc: '',
      args: [],
    );
  }

  /// `First Name`
  String get firstName {
    return Intl.message('First Name', name: 'firstName', desc: '', args: []);
  }

  /// `Last Name`
  String get lastName {
    return Intl.message('Last Name', name: 'lastName', desc: '', args: []);
  }

  /// `Create Account`
  String get register {
    return Intl.message('Create Account', name: 'register', desc: '', args: []);
  }

  /// `Forgot Password?`
  String get forgotPassword {
    return Intl.message(
      'Forgot Password?',
      name: 'forgotPassword',
      desc: '',
      args: [],
    );
  }

  /// `Forgot password`
  String get forgotPasswordTitle {
    return Intl.message(
      'Forgot password',
      name: 'forgotPasswordTitle',
      desc: '',
      args: [],
    );
  }

  /// `Enter your email and we'll send you a code to reset your password.`
  String get forgotPasswordDescription {
    return Intl.message(
      'Enter your email and we\'ll send you a code to reset your password.',
      name: 'forgotPasswordDescription',
      desc: '',
      args: [],
    );
  }

  /// `Send Reset Code`
  String get sendResetCode {
    return Intl.message(
      'Send Reset Code',
      name: 'sendResetCode',
      desc: '',
      args: [],
    );
  }

  /// `Enter your email address.`
  String get emailRequired {
    return Intl.message(
      'Enter your email address.',
      name: 'emailRequired',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid email address.`
  String get invalidEmail {
    return Intl.message(
      'Enter a valid email address.',
      name: 'invalidEmail',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Check your connection and try again.`
  String get forgotPasswordNetworkError {
    return Intl.message(
      'Could not connect. Check your connection and try again.',
      name: 'forgotPasswordNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The service is temporarily unavailable. Please try again later.`
  String get forgotPasswordServerError {
    return Intl.message(
      'The service is temporarily unavailable. Please try again later.',
      name: 'forgotPasswordServerError',
      desc: '',
      args: [],
    );
  }

  /// `We couldn't send a reset code. Check your details and try again.`
  String get forgotPasswordGenericError {
    return Intl.message(
      'We couldn\'t send a reset code. Check your details and try again.',
      name: 'forgotPasswordGenericError',
      desc: '',
      args: [],
    );
  }

  /// `Confirm Password`
  String get confirmPassword {
    return Intl.message(
      'Confirm Password',
      name: 'confirmPassword',
      desc: '',
      args: [],
    );
  }

  /// `Reset Password`
  String get resetPassword {
    return Intl.message(
      'Reset Password',
      name: 'resetPassword',
      desc: '',
      args: [],
    );
  }

  /// `Choose a new password for your account.`
  String get resetPasswordDescription {
    return Intl.message(
      'Choose a new password for your account.',
      name: 'resetPasswordDescription',
      desc: '',
      args: [],
    );
  }

  /// `New Password`
  String get newPassword {
    return Intl.message(
      'New Password',
      name: 'newPassword',
      desc: '',
      args: [],
    );
  }

  /// `Enter a password.`
  String get passwordRequired {
    return Intl.message(
      'Enter a password.',
      name: 'passwordRequired',
      desc: '',
      args: [],
    );
  }

  /// `Use at least 8 characters.`
  String get passwordTooShort {
    return Intl.message(
      'Use at least 8 characters.',
      name: 'passwordTooShort',
      desc: '',
      args: [],
    );
  }

  /// `The passwords do not match.`
  String get passwordMismatch {
    return Intl.message(
      'The passwords do not match.',
      name: 'passwordMismatch',
      desc: '',
      args: [],
    );
  }

  /// `Show password`
  String get showPassword {
    return Intl.message(
      'Show password',
      name: 'showPassword',
      desc: '',
      args: [],
    );
  }

  /// `Hide password`
  String get hidePassword {
    return Intl.message(
      'Hide password',
      name: 'hidePassword',
      desc: '',
      args: [],
    );
  }

  /// `Your password was reset. Sign in with your new password.`
  String get passwordResetSuccess {
    return Intl.message(
      'Your password was reset. Sign in with your new password.',
      name: 'passwordResetSuccess',
      desc: '',
      args: [],
    );
  }

  /// `The email or password is incorrect.`
  String get invalidCredentials {
    return Intl.message(
      'The email or password is incorrect.',
      name: 'invalidCredentials',
      desc: '',
      args: [],
    );
  }

  /// `This email is already registered.`
  String get emailAlreadyRegistered {
    return Intl.message(
      'This email is already registered.',
      name: 'emailAlreadyRegistered',
      desc: '',
      args: [],
    );
  }

  /// `Your email is not verified. Verify it to continue.`
  String get emailNotVerified {
    return Intl.message(
      'Your email is not verified. Verify it to continue.',
      name: 'emailNotVerified',
      desc: '',
      args: [],
    );
  }

  /// `The password reset code is invalid or has expired. Please request a new code.`
  String get invalidResetCode {
    return Intl.message(
      'The password reset code is invalid or has expired. Please request a new code.',
      name: 'invalidResetCode',
      desc: '',
      args: [],
    );
  }

  /// `The verification code is incorrect.`
  String get invalidVerificationCode {
    return Intl.message(
      'The verification code is incorrect.',
      name: 'invalidVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `The verification code has expired. Request a new code.`
  String get expiredVerificationCode {
    return Intl.message(
      'The verification code has expired. Request a new code.',
      name: 'expiredVerificationCode',
      desc: '',
      args: [],
    );
  }

  /// `The password does not meet the required rules. Use at least 8 characters.`
  String get passwordValidationError {
    return Intl.message(
      'The password does not meet the required rules. Use at least 8 characters.',
      name: 'passwordValidationError',
      desc: '',
      args: [],
    );
  }

  /// `Please complete all required fields.`
  String get missingRequiredFields {
    return Intl.message(
      'Please complete all required fields.',
      name: 'missingRequiredFields',
      desc: '',
      args: [],
    );
  }

  /// `This phone number is already registered to another account.`
  String get phoneAlreadyInUse {
    return Intl.message(
      'This phone number is already registered to another account.',
      name: 'phoneAlreadyInUse',
      desc: '',
      args: [],
    );
  }

  /// `Your session has expired. Please sign in again.`
  String get expiredSessionError {
    return Intl.message(
      'Your session has expired. Please sign in again.',
      name: 'expiredSessionError',
      desc: '',
      args: [],
    );
  }

  /// `You do not have permission to perform this action.`
  String get forbiddenRequestError {
    return Intl.message(
      'You do not have permission to perform this action.',
      name: 'forbiddenRequestError',
      desc: '',
      args: [],
    );
  }

  /// `The requested resource could not be found.`
  String get resourceNotFoundError {
    return Intl.message(
      'The requested resource could not be found.',
      name: 'resourceNotFoundError',
      desc: '',
      args: [],
    );
  }

  /// `This request has already been submitted or is no longer valid.`
  String get duplicateRequestError {
    return Intl.message(
      'This request has already been submitted or is no longer valid.',
      name: 'duplicateRequestError',
      desc: '',
      args: [],
    );
  }

  /// `Unable to connect. Please check your internet connection and try again.`
  String get apiNetworkError {
    return Intl.message(
      'Unable to connect. Please check your internet connection and try again.',
      name: 'apiNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The request timed out. Please try again.`
  String get apiTimeoutError {
    return Intl.message(
      'The request timed out. Please try again.',
      name: 'apiTimeoutError',
      desc: '',
      args: [],
    );
  }

  /// `The service is temporarily unavailable. Please try again later.`
  String get apiServerError {
    return Intl.message(
      'The service is temporarily unavailable. Please try again later.',
      name: 'apiServerError',
      desc: '',
      args: [],
    );
  }

  /// `We couldn't complete the request. Please try again.`
  String get apiUnknownError {
    return Intl.message(
      'We couldn\'t complete the request. Please try again.',
      name: 'apiUnknownError',
      desc: '',
      args: [],
    );
  }

  /// `Too many requests. Please wait {seconds} seconds before trying again.`
  String apiRateLimited(int seconds) {
    return Intl.message(
      'Too many requests. Please wait $seconds seconds before trying again.',
      name: 'apiRateLimited',
      desc: '',
      args: [seconds],
    );
  }

  /// `Change Password`
  String get changePassword {
    return Intl.message(
      'Change Password',
      name: 'changePassword',
      desc: '',
      args: [],
    );
  }

  /// `Enter your current password and choose a new password.`
  String get changePasswordDescription {
    return Intl.message(
      'Enter your current password and choose a new password.',
      name: 'changePasswordDescription',
      desc: '',
      args: [],
    );
  }

  /// `Current Password`
  String get currentPassword {
    return Intl.message(
      'Current Password',
      name: 'currentPassword',
      desc: '',
      args: [],
    );
  }

  /// `Confirm New Password`
  String get confirmNewPassword {
    return Intl.message(
      'Confirm New Password',
      name: 'confirmNewPassword',
      desc: '',
      args: [],
    );
  }

  /// `Password changed successfully.`
  String get changePasswordSuccess {
    return Intl.message(
      'Password changed successfully.',
      name: 'changePasswordSuccess',
      desc: '',
      args: [],
    );
  }

  /// `The current password is incorrect.`
  String get incorrectCurrentPassword {
    return Intl.message(
      'The current password is incorrect.',
      name: 'incorrectCurrentPassword',
      desc: '',
      args: [],
    );
  }

  /// `The password change was rejected. Check the password and try again.`
  String get changePasswordValidationError {
    return Intl.message(
      'The password change was rejected. Check the password and try again.',
      name: 'changePasswordValidationError',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Check your connection and try again.`
  String get changePasswordNetworkError {
    return Intl.message(
      'Could not connect. Check your connection and try again.',
      name: 'changePasswordNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The service is temporarily unavailable. Please try again later.`
  String get changePasswordServerError {
    return Intl.message(
      'The service is temporarily unavailable. Please try again later.',
      name: 'changePasswordServerError',
      desc: '',
      args: [],
    );
  }

  /// `Could not change your password. Please try again.`
  String get changePasswordGenericError {
    return Intl.message(
      'Could not change your password. Please try again.',
      name: 'changePasswordGenericError',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Check your connection and try again.`
  String get resetPasswordNetworkError {
    return Intl.message(
      'Could not connect. Check your connection and try again.',
      name: 'resetPasswordNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The service is temporarily unavailable. Please try again later.`
  String get resetPasswordServerError {
    return Intl.message(
      'The service is temporarily unavailable. Please try again later.',
      name: 'resetPasswordServerError',
      desc: '',
      args: [],
    );
  }

  /// `The code or password was not accepted. Check both and try again.`
  String get resetPasswordRejected {
    return Intl.message(
      'The code or password was not accepted. Check both and try again.',
      name: 'resetPasswordRejected',
      desc: '',
      args: [],
    );
  }

  /// `We couldn't reset your password. Please try again.`
  String get resetPasswordGenericError {
    return Intl.message(
      'We couldn\'t reset your password. Please try again.',
      name: 'resetPasswordGenericError',
      desc: '',
      args: [],
    );
  }

  /// `Don't have an account?`
  String get dontHaveAccount {
    return Intl.message(
      'Don\'t have an account?',
      name: 'dontHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Already have an account?`
  String get alreadyHaveAccount {
    return Intl.message(
      'Already have an account?',
      name: 'alreadyHaveAccount',
      desc: '',
      args: [],
    );
  }

  /// `Enter Verification Code`
  String get enterVerficationCode {
    return Intl.message(
      'Enter Verification Code',
      name: 'enterVerficationCode',
      desc: '',
      args: [],
    );
  }

  /// `Check the message sent to your email`
  String get checkOtp {
    return Intl.message(
      'Check the message sent to your email',
      name: 'checkOtp',
      desc: '',
      args: [],
    );
  }

  /// `Resend code`
  String get resendCode {
    return Intl.message('Resend code', name: 'resendCode', desc: '', args: []);
  }

  /// `Resend code in`
  String get otpResendAvailableIn {
    return Intl.message(
      'Resend code in',
      name: 'otpResendAvailableIn',
      desc: '',
      args: [],
    );
  }

  /// `Sending a new code...`
  String get otpResending {
    return Intl.message(
      'Sending a new code...',
      name: 'otpResending',
      desc: '',
      args: [],
    );
  }

  /// `A new verification code has been sent.`
  String get otpResendSuccess {
    return Intl.message(
      'A new verification code has been sent.',
      name: 'otpResendSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Email verified. Please sign in to continue.`
  String get otpVerificationSuccess {
    return Intl.message(
      'Email verified. Please sign in to continue.',
      name: 'otpVerificationSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Enter the complete six-digit code.`
  String get otpCodeRequired {
    return Intl.message(
      'Enter the complete six-digit code.',
      name: 'otpCodeRequired',
      desc: '',
      args: [],
    );
  }

  /// `This code is invalid or expired. Check it and try again.`
  String get otpInvalidOrExpired {
    return Intl.message(
      'This code is invalid or expired. Check it and try again.',
      name: 'otpInvalidOrExpired',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Check your connection and try again.`
  String get otpNetworkError {
    return Intl.message(
      'Could not connect. Check your connection and try again.',
      name: 'otpNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The service is temporarily unavailable. Please try again later.`
  String get otpServerError {
    return Intl.message(
      'The service is temporarily unavailable. Please try again later.',
      name: 'otpServerError',
      desc: '',
      args: [],
    );
  }

  /// `We couldn't complete that request. Please try again.`
  String get otpGenericError {
    return Intl.message(
      'We couldn\'t complete that request. Please try again.',
      name: 'otpGenericError',
      desc: '',
      args: [],
    );
  }

  /// `Choose an account type to continue.`
  String get roleRequired {
    return Intl.message(
      'Choose an account type to continue.',
      name: 'roleRequired',
      desc: '',
      args: [],
    );
  }

  /// `Continue`
  String get continueButton {
    return Intl.message('Continue', name: 'continueButton', desc: '', args: []);
  }

  /// `Verify`
  String get verify {
    return Intl.message('Verify', name: 'verify', desc: '', args: []);
  }

  /// `Location`
  String get location {
    return Intl.message('Location', name: 'location', desc: '', args: []);
  }

  /// `Detecting your location…`
  String get homeLocationDetecting {
    return Intl.message(
      'Detecting your location…',
      name: 'homeLocationDetecting',
      desc: '',
      args: [],
    );
  }

  /// `Location unavailable`
  String get homeLocationUnavailable {
    return Intl.message(
      'Location unavailable',
      name: 'homeLocationUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Location permission was denied. Tap to try again.`
  String get homeLocationPermissionDenied {
    return Intl.message(
      'Location permission was denied. Tap to try again.',
      name: 'homeLocationPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Allow location access in app settings to detect your area.`
  String get homeLocationPermissionPermanentlyDenied {
    return Intl.message(
      'Allow location access in app settings to detect your area.',
      name: 'homeLocationPermissionPermanentlyDenied',
      desc: '',
      args: [],
    );
  }

  /// `Turn on location services to detect your area.`
  String get homeLocationServicesDisabled {
    return Intl.message(
      'Turn on location services to detect your area.',
      name: 'homeLocationServicesDisabled',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't determine your location. Check your connection and try again.`
  String get homeLocationLookupFailed {
    return Intl.message(
      'Couldn\'t determine your location. Check your connection and try again.',
      name: 'homeLocationLookupFailed',
      desc: '',
      args: [],
    );
  }

  /// `Search...`
  String get search {
    return Intl.message('Search...', name: 'search', desc: '', args: []);
  }

  /// `Coming soon`
  String get comingSoon {
    return Intl.message('Coming soon', name: 'comingSoon', desc: '', args: []);
  }

  /// `Family apartment`
  String get propertyFamilyApartment {
    return Intl.message(
      'Family apartment',
      name: 'propertyFamilyApartment',
      desc: '',
      args: [],
    );
  }

  /// `Modern apartment with a stunning view`
  String get propertyModernApartment {
    return Intl.message(
      'Modern apartment with a stunning view',
      name: 'propertyModernApartment',
      desc: '',
      args: [],
    );
  }

  /// `Furnished apartment near services`
  String get propertyFurnishedApartment {
    return Intl.message(
      'Furnished apartment near services',
      name: 'propertyFurnishedApartment',
      desc: '',
      args: [],
    );
  }

  /// `Giza, Egypt`
  String get propertyLocationGiza {
    return Intl.message(
      'Giza, Egypt',
      name: 'propertyLocationGiza',
      desc: '',
      args: [],
    );
  }

  /// `New Cairo, Egypt`
  String get propertyLocationNewCairo {
    return Intl.message(
      'New Cairo, Egypt',
      name: 'propertyLocationNewCairo',
      desc: '',
      args: [],
    );
  }

  /// `Nasr City, Egypt`
  String get propertyLocationNasrCity {
    return Intl.message(
      'Nasr City, Egypt',
      name: 'propertyLocationNasrCity',
      desc: '',
      args: [],
    );
  }

  /// `Map`
  String get map {
    return Intl.message('Map', name: 'map', desc: '', args: []);
  }

  /// `Filters`
  String get filters {
    return Intl.message('Filters', name: 'filters', desc: '', args: []);
  }

  /// `Choose or enter a city`
  String get cityFieldHint {
    return Intl.message(
      'Choose or enter a city',
      name: 'cityFieldHint',
      desc: '',
      args: [],
    );
  }

  /// `Stay dates`
  String get datesLabel {
    return Intl.message('Stay dates', name: 'datesLabel', desc: '', args: []);
  }

  /// `Check-in`
  String get checkInDate {
    return Intl.message('Check-in', name: 'checkInDate', desc: '', args: []);
  }

  /// `Check-out`
  String get checkOutDate {
    return Intl.message('Check-out', name: 'checkOutDate', desc: '', args: []);
  }

  /// `Select date`
  String get selectDate {
    return Intl.message('Select date', name: 'selectDate', desc: '', args: []);
  }

  /// `Guests`
  String get guestsLabel {
    return Intl.message('Guests', name: 'guestsLabel', desc: '', args: []);
  }

  /// `Any number`
  String get anyGuests {
    return Intl.message('Any number', name: 'anyGuests', desc: '', args: []);
  }

  /// `{count, plural, one{1 guest} other{{count} guests}}`
  String guestCount(num count) {
    return Intl.plural(
      count,
      one: '1 guest',
      other: '$count guests',
      name: 'guestCount',
      desc: '',
      args: [count],
    );
  }

  /// `Increase guests`
  String get increaseGuests {
    return Intl.message(
      'Increase guests',
      name: 'increaseGuests',
      desc: '',
      args: [],
    );
  }

  /// `Decrease guests`
  String get decreaseGuests {
    return Intl.message(
      'Decrease guests',
      name: 'decreaseGuests',
      desc: '',
      args: [],
    );
  }

  /// `Apply filters`
  String get applyFilters {
    return Intl.message(
      'Apply filters',
      name: 'applyFilters',
      desc: '',
      args: [],
    );
  }

  /// `Reset filters`
  String get resetFilters {
    return Intl.message(
      'Reset filters',
      name: 'resetFilters',
      desc: '',
      args: [],
    );
  }

  /// `Clear filters and search`
  String get clearFilters {
    return Intl.message(
      'Clear filters and search',
      name: 'clearFilters',
      desc: '',
      args: [],
    );
  }

  /// `Select both check-in and check-out dates.`
  String get selectBothDates {
    return Intl.message(
      'Select both check-in and check-out dates.',
      name: 'selectBothDates',
      desc: '',
      args: [],
    );
  }

  /// `Check-out must be later than check-in.`
  String get invalidDateRange {
    return Intl.message(
      'Check-out must be later than check-in.',
      name: 'invalidDateRange',
      desc: '',
      args: [],
    );
  }

  /// `Add to favorites`
  String get addToFavorites {
    return Intl.message(
      'Add to favorites',
      name: 'addToFavorites',
      desc: '',
      args: [],
    );
  }

  /// `Remove from favorites`
  String get removeFromFavorites {
    return Intl.message(
      'Remove from favorites',
      name: 'removeFromFavorites',
      desc: '',
      args: [],
    );
  }

  /// `No properties match your search`
  String get noPropertiesFound {
    return Intl.message(
      'No properties match your search',
      name: 'noPropertiesFound',
      desc: '',
      args: [],
    );
  }

  /// `Property details`
  String get propertyDetailsTitle {
    return Intl.message(
      'Property details',
      name: 'propertyDetailsTitle',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{Up to 1 guest} other{Up to {count} guests}}`
  String propertyCapacity(num count) {
    return Intl.plural(
      count,
      one: 'Up to 1 guest',
      other: 'Up to $count guests',
      name: 'propertyCapacity',
      desc: '',
      args: [count],
    );
  }

  /// `Choose your stay`
  String get bookingDatesLabel {
    return Intl.message(
      'Choose your stay',
      name: 'bookingDatesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Log in to request booking`
  String get loginToBook {
    return Intl.message(
      'Log in to request booking',
      name: 'loginToBook',
      desc: '',
      args: [],
    );
  }

  /// `Only Guests can request bookings`
  String get guestBookingOnly {
    return Intl.message(
      'Only Guests can request bookings',
      name: 'guestBookingOnly',
      desc: '',
      args: [],
    );
  }

  /// `Complete identity verification`
  String get completeIdentityVerification {
    return Intl.message(
      'Complete identity verification',
      name: 'completeIdentityVerification',
      desc: '',
      args: [],
    );
  }

  /// `Request booking`
  String get requestBooking {
    return Intl.message(
      'Request booking',
      name: 'requestBooking',
      desc: '',
      args: [],
    );
  }

  /// `Select check-in and check-out dates.`
  String get selectBookingDates {
    return Intl.message(
      'Select check-in and check-out dates.',
      name: 'selectBookingDates',
      desc: '',
      args: [],
    );
  }

  /// `Check-in cannot be before today.`
  String get bookingCheckInPast {
    return Intl.message(
      'Check-in cannot be before today.',
      name: 'bookingCheckInPast',
      desc: '',
      args: [],
    );
  }

  /// `Choose a stay between 1 and 30 nights.`
  String get bookingStayLengthInvalid {
    return Intl.message(
      'Choose a stay between 1 and 30 nights.',
      name: 'bookingStayLengthInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Review your booking request`
  String get confirmBookingTitle {
    return Intl.message(
      'Review your booking request',
      name: 'confirmBookingTitle',
      desc: '',
      args: [],
    );
  }

  /// `Confirm request`
  String get confirmBooking {
    return Intl.message(
      'Confirm request',
      name: 'confirmBooking',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{1 night} other{{count} nights}}`
  String bookingNights(num count) {
    return Intl.plural(
      count,
      one: '1 night',
      other: '$count nights',
      name: 'bookingNights',
      desc: '',
      args: [count],
    );
  }

  /// `Nights`
  String get bookingNightsLabel {
    return Intl.message(
      'Nights',
      name: 'bookingNightsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Booking request`
  String get bookingConfirmationTitle {
    return Intl.message(
      'Booking request',
      name: 'bookingConfirmationTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your booking was created. Payment is required before it can be sent for review.`
  String get bookingCreatedMessage {
    return Intl.message(
      'Your booking was created. Payment is required before it can be sent for review.',
      name: 'bookingCreatedMessage',
      desc: '',
      args: [],
    );
  }

  /// `Complete the payment through InstaPay, then return here to upload your receipt.`
  String get paymentRequiredThroughInstapay {
    return Intl.message(
      'Complete the payment through InstaPay, then return here to upload your receipt.',
      name: 'paymentRequiredThroughInstapay',
      desc: '',
      args: [],
    );
  }

  /// `Pay with InstaPay`
  String get payWithInstapay {
    return Intl.message(
      'Pay with InstaPay',
      name: 'payWithInstapay',
      desc: '',
      args: [],
    );
  }

  /// `The server did not provide a valid InstaPay payment URL.`
  String get paymentLinkUnavailable {
    return Intl.message(
      'The server did not provide a valid InstaPay payment URL.',
      name: 'paymentLinkUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Could not open InstaPay. Please try again.`
  String get paymentLinkOpenError {
    return Intl.message(
      'Could not open InstaPay. Please try again.',
      name: 'paymentLinkOpenError',
      desc: '',
      args: [],
    );
  }

  /// `Time remaining`
  String get paymentTimeRemaining {
    return Intl.message(
      'Time remaining',
      name: 'paymentTimeRemaining',
      desc: '',
      args: [],
    );
  }

  /// `I've paid, upload receipt`
  String get paidUploadReceipt {
    return Intl.message(
      'I\'ve paid, upload receipt',
      name: 'paidUploadReceipt',
      desc: '',
      args: [],
    );
  }

  /// `Opening InstaPay does not confirm that your payment was completed.`
  String get externalPaymentDoesNotConfirm {
    return Intl.message(
      'Opening InstaPay does not confirm that your payment was completed.',
      name: 'externalPaymentDoesNotConfirm',
      desc: '',
      args: [],
    );
  }

  /// `Complete payment`
  String get completePayment {
    return Intl.message(
      'Complete payment',
      name: 'completePayment',
      desc: '',
      args: [],
    );
  }

  /// `Your booking is awaiting payment.`
  String get awaitingHostDecision {
    return Intl.message(
      'Your booking is awaiting payment.',
      name: 'awaitingHostDecision',
      desc: '',
      args: [],
    );
  }

  /// `You cannot book your own property.`
  String get cannotBookOwnProperty {
    return Intl.message(
      'You cannot book your own property.',
      name: 'cannotBookOwnProperty',
      desc: '',
      args: [],
    );
  }

  /// `Awaiting payment`
  String get bookingAwaitingPayment {
    return Intl.message(
      'Awaiting payment',
      name: 'bookingAwaitingPayment',
      desc: '',
      args: [],
    );
  }

  /// `Submit your InstaPay receipt before the payment window expires.`
  String get paymentRequired {
    return Intl.message(
      'Submit your InstaPay receipt before the payment window expires.',
      name: 'paymentRequired',
      desc: '',
      args: [],
    );
  }

  /// `This booking cannot accept another receipt right now.`
  String get paymentReceiptNotEligibleError {
    return Intl.message(
      'This booking cannot accept another receipt right now.',
      name: 'paymentReceiptNotEligibleError',
      desc: '',
      args: [],
    );
  }

  /// `Pending`
  String get bookingPending {
    return Intl.message('Pending', name: 'bookingPending', desc: '', args: []);
  }

  /// `Payment receipt under review`
  String get bookingPendingPaymentReview {
    return Intl.message(
      'Payment receipt under review',
      name: 'bookingPendingPaymentReview',
      desc: '',
      args: [],
    );
  }

  /// `Confirmed`
  String get bookingConfirmed {
    return Intl.message(
      'Confirmed',
      name: 'bookingConfirmed',
      desc: '',
      args: [],
    );
  }

  /// `Rejected`
  String get bookingRejected {
    return Intl.message(
      'Rejected',
      name: 'bookingRejected',
      desc: '',
      args: [],
    );
  }

  /// `Expired`
  String get bookingExpired {
    return Intl.message('Expired', name: 'bookingExpired', desc: '', args: []);
  }

  /// `Cancelled`
  String get bookingCancelled {
    return Intl.message(
      'Cancelled',
      name: 'bookingCancelled',
      desc: '',
      args: [],
    );
  }

  /// `Held`
  String get paymentHeld {
    return Intl.message('Held', name: 'paymentHeld', desc: '', args: []);
  }

  /// `Refunded`
  String get paymentRefunded {
    return Intl.message(
      'Refunded',
      name: 'paymentRefunded',
      desc: '',
      args: [],
    );
  }

  /// `Awaiting receipt`
  String get paymentAwaitingReceipt {
    return Intl.message(
      'Awaiting receipt',
      name: 'paymentAwaitingReceipt',
      desc: '',
      args: [],
    );
  }

  /// `Receipt under review`
  String get paymentPendingReview {
    return Intl.message(
      'Receipt under review',
      name: 'paymentPendingReview',
      desc: '',
      args: [],
    );
  }

  /// `Payment collected`
  String get paymentCollected {
    return Intl.message(
      'Payment collected',
      name: 'paymentCollected',
      desc: '',
      args: [],
    );
  }

  /// `Receipt rejected`
  String get paymentRejected {
    return Intl.message(
      'Receipt rejected',
      name: 'paymentRejected',
      desc: '',
      args: [],
    );
  }

  /// `Manual review`
  String get paymentManualReview {
    return Intl.message(
      'Manual review',
      name: 'paymentManualReview',
      desc: '',
      args: [],
    );
  }

  /// `Payment window expired`
  String get paymentExpired {
    return Intl.message(
      'Payment window expired',
      name: 'paymentExpired',
      desc: '',
      args: [],
    );
  }

  /// `{count, plural, one{1 receipt attempt remaining} other{{count} receipt attempts remaining}}`
  String paymentReceiptAttemptsRemaining(num count) {
    return Intl.plural(
      count,
      one: '1 receipt attempt remaining',
      other: '$count receipt attempts remaining',
      name: 'paymentReceiptAttemptsRemaining',
      desc: '',
      args: [count],
    );
  }

  /// `Gross amount`
  String get grossAmountLabel {
    return Intl.message(
      'Gross amount',
      name: 'grossAmountLabel',
      desc: '',
      args: [],
    );
  }

  /// `Service fee`
  String get serviceFeeLabel {
    return Intl.message(
      'Service fee',
      name: 'serviceFeeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Host amount`
  String get hostAmountLabel {
    return Intl.message(
      'Host amount',
      name: 'hostAmountLabel',
      desc: '',
      args: [],
    );
  }

  /// `Booking status`
  String get bookingStatusLabel {
    return Intl.message(
      'Booking status',
      name: 'bookingStatusLabel',
      desc: '',
      args: [],
    );
  }

  /// `Payment status`
  String get paymentStatusLabel {
    return Intl.message(
      'Payment status',
      name: 'paymentStatusLabel',
      desc: '',
      args: [],
    );
  }

  /// `Requested on`
  String get bookingCreatedAt {
    return Intl.message(
      'Requested on',
      name: 'bookingCreatedAt',
      desc: '',
      args: [],
    );
  }

  /// `Decision time`
  String get bookingDecidedAt {
    return Intl.message(
      'Decision time',
      name: 'bookingDecidedAt',
      desc: '',
      args: [],
    );
  }

  /// `Request expires`
  String get bookingExpiresAt {
    return Intl.message(
      'Request expires',
      name: 'bookingExpiresAt',
      desc: '',
      args: [],
    );
  }

  /// `My bookings`
  String get guestBookingsTitle {
    return Intl.message(
      'My bookings',
      name: 'guestBookingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Sign in to view your bookings`
  String get bookingsLoginRequiredTitle {
    return Intl.message(
      'Sign in to view your bookings',
      name: 'bookingsLoginRequiredTitle',
      desc: '',
      args: [],
    );
  }

  /// `Sign in to view and manage your bookings.`
  String get bookingsLoginRequiredDescription {
    return Intl.message(
      'Sign in to view and manage your bookings.',
      name: 'bookingsLoginRequiredDescription',
      desc: '',
      args: [],
    );
  }

  /// `No bookings yet`
  String get bookingsEmptyTitle {
    return Intl.message(
      'No bookings yet',
      name: 'bookingsEmptyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your bookings will appear here once you make your first reservation.`
  String get bookingsEmptyDescription {
    return Intl.message(
      'Your bookings will appear here once you make your first reservation.',
      name: 'bookingsEmptyDescription',
      desc: '',
      args: [],
    );
  }

  /// `Guest bookings are not available for this account.`
  String get guestBookingsUnauthorized {
    return Intl.message(
      'Guest bookings are not available for this account.',
      name: 'guestBookingsUnauthorized',
      desc: '',
      args: [],
    );
  }

  /// `You have no bookings yet.`
  String get noGuestBookings {
    return Intl.message(
      'You have no bookings yet.',
      name: 'noGuestBookings',
      desc: '',
      args: [],
    );
  }

  /// `Booking details`
  String get bookingDetailsTitle {
    return Intl.message(
      'Booking details',
      name: 'bookingDetailsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Booking financial summary`
  String get financialSnapshotTitle {
    return Intl.message(
      'Booking financial summary',
      name: 'financialSnapshotTitle',
      desc: '',
      args: [],
    );
  }

  /// `You are not authorized to view this booking.`
  String get bookingUnauthorized {
    return Intl.message(
      'You are not authorized to view this booking.',
      name: 'bookingUnauthorized',
      desc: '',
      args: [],
    );
  }

  /// `This booking could not be found.`
  String get bookingNotFound {
    return Intl.message(
      'This booking could not be found.',
      name: 'bookingNotFound',
      desc: '',
      args: [],
    );
  }

  /// `We couldn't complete this booking request. Please try again.`
  String get bookingGenericError {
    return Intl.message(
      'We couldn\'t complete this booking request. Please try again.',
      name: 'bookingGenericError',
      desc: '',
      args: [],
    );
  }

  /// `The booking service is temporarily unavailable. Please try again later.`
  String get bookingServerError {
    return Intl.message(
      'The booking service is temporarily unavailable. Please try again later.',
      name: 'bookingServerError',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Check your connection and try again.`
  String get bookingNetworkError {
    return Intl.message(
      'Could not connect. Check your connection and try again.',
      name: 'bookingNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `Identity verification is required before booking.`
  String get identityNotVerifiedForBooking {
    return Intl.message(
      'Identity verification is required before booking.',
      name: 'identityNotVerifiedForBooking',
      desc: '',
      args: [],
    );
  }

  /// `These dates are no longer available. Choose another range.`
  String get bookingDatesUnavailable {
    return Intl.message(
      'These dates are no longer available. Choose another range.',
      name: 'bookingDatesUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `The payment hold could not be completed. Please try again.`
  String get bookingPaymentFailed {
    return Intl.message(
      'The payment hold could not be completed. Please try again.',
      name: 'bookingPaymentFailed',
      desc: '',
      args: [],
    );
  }

  /// `The booking details were rejected. Review the dates and try again.`
  String get bookingValidationFailed {
    return Intl.message(
      'The booking details were rejected. Review the dates and try again.',
      name: 'bookingValidationFailed',
      desc: '',
      args: [],
    );
  }

  /// `This booking request is no longer available to decide.`
  String get bookingStateNoLongerValid {
    return Intl.message(
      'This booking request is no longer available to decide.',
      name: 'bookingStateNoLongerValid',
      desc: '',
      args: [],
    );
  }

  /// `Receipt rejection reason`
  String get bookingPaymentRejectionReason {
    return Intl.message(
      'Receipt rejection reason',
      name: 'bookingPaymentRejectionReason',
      desc: '',
      args: [],
    );
  }

  /// `Your payment receipt was rejected. You can upload a new receipt during the available resubmission window.`
  String get paymentReceiptRejectedResubmitMessage {
    return Intl.message(
      'Your payment receipt was rejected. You can upload a new receipt during the available resubmission window.',
      name: 'paymentReceiptRejectedResubmitMessage',
      desc: '',
      args: [],
    );
  }

  /// `Upload New Payment Receipt`
  String get paymentReceiptUploadReplacement {
    return Intl.message(
      'Upload New Payment Receipt',
      name: 'paymentReceiptUploadReplacement',
      desc: '',
      args: [],
    );
  }

  /// `Booking rejection reason`
  String get bookingRejectionReason {
    return Intl.message(
      'Booking rejection reason',
      name: 'bookingRejectionReason',
      desc: '',
      args: [],
    );
  }

  /// `The receipt was submitted, but the booking status could not be refreshed. Reopen this booking to check its status.`
  String get paymentReceiptStatusRefreshError {
    return Intl.message(
      'The receipt was submitted, but the booking status could not be refreshed. Reopen this booking to check its status.',
      name: 'paymentReceiptStatusRefreshError',
      desc: '',
      args: [],
    );
  }

  /// `The 30-minute resubmission window for this receipt has expired. Please refresh the booking and check its latest status.`
  String get paymentReceiptResubmissionWindowExpired {
    return Intl.message(
      'The 30-minute resubmission window for this receipt has expired. Please refresh the booking and check its latest status.',
      name: 'paymentReceiptResubmissionWindowExpired',
      desc: '',
      args: [],
    );
  }

  /// `Booking requests`
  String get hostBookingsTitle {
    return Intl.message(
      'Booking requests',
      name: 'hostBookingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Host booking requests are only available to Hosts.`
  String get hostBookingsUnauthorized {
    return Intl.message(
      'Host booking requests are only available to Hosts.',
      name: 'hostBookingsUnauthorized',
      desc: '',
      args: [],
    );
  }

  /// `There are no pending booking requests.`
  String get noHostBookings {
    return Intl.message(
      'There are no pending booking requests.',
      name: 'noHostBookings',
      desc: '',
      args: [],
    );
  }

  /// `Guest`
  String get guestNameLabel {
    return Intl.message('Guest', name: 'guestNameLabel', desc: '', args: []);
  }

  /// `Host`
  String get hostNameLabel {
    return Intl.message('Host', name: 'hostNameLabel', desc: '', args: []);
  }

  /// `Accept booking request?`
  String get acceptBookingTitle {
    return Intl.message(
      'Accept booking request?',
      name: 'acceptBookingTitle',
      desc: '',
      args: [],
    );
  }

  /// `Reject booking request?`
  String get rejectBookingTitle {
    return Intl.message(
      'Reject booking request?',
      name: 'rejectBookingTitle',
      desc: '',
      args: [],
    );
  }

  /// `This booking has passed Admin payment review. Accepting it confirms the booking.`
  String get acceptBookingConfirmation {
    return Intl.message(
      'This booking has passed Admin payment review. Accepting it confirms the booking.',
      name: 'acceptBookingConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `The booking will be rejected and the backend will handle any refund.`
  String get rejectBookingConfirmation {
    return Intl.message(
      'The booking will be rejected and the backend will handle any refund.',
      name: 'rejectBookingConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Accept`
  String get acceptBooking {
    return Intl.message('Accept', name: 'acceptBooking', desc: '', args: []);
  }

  /// `Reject`
  String get rejectBooking {
    return Intl.message('Reject', name: 'rejectBooking', desc: '', args: []);
  }

  /// `Booking status: {status}. Payment status: {paymentStatus}.`
  String hostDecisionSuccess(Object status, Object paymentStatus) {
    return Intl.message(
      'Booking status: $status. Payment status: $paymentStatus.',
      name: 'hostDecisionSuccess',
      desc: '',
      args: [status, paymentStatus],
    );
  }

  /// `Monthly`
  String get monthly {
    return Intl.message('Monthly', name: 'monthly', desc: '', args: []);
  }

  /// `Home`
  String get home {
    return Intl.message('Home', name: 'home', desc: '', args: []);
  }

  /// `Messages`
  String get messages {
    return Intl.message('Messages', name: 'messages', desc: '', args: []);
  }

  /// `Coming Soon to Egypto!`
  String get messagesComingSoonTitle {
    return Intl.message(
      'Coming Soon to Egypto!',
      name: 'messagesComingSoonTitle',
      desc: '',
      args: [],
    );
  }

  /// `We're preparing a better way for guests and hosts to connect. Stay tuned!`
  String get messagesComingSoonDescription {
    return Intl.message(
      "We're preparing a better way for guests and hosts to connect. Stay tuned!",
      name: 'messagesComingSoonDescription',
      desc: '',
      args: [],
    );
  }

  /// `Explore`
  String get explore {
    return Intl.message('Explore', name: 'explore', desc: '', args: []);
  }

  /// `My Home`
  String get myHome {
    return Intl.message('My Home', name: 'myHome', desc: '', args: []);
  }

  /// `Account`
  String get MyAccount {
    return Intl.message('Account', name: 'MyAccount', desc: '', args: []);
  }

  /// `Choose your role`
  String get chooseYourRole {
    return Intl.message(
      'Choose your role',
      name: 'chooseYourRole',
      desc: '',
      args: [],
    );
  }

  /// `Guest`
  String get guest {
    return Intl.message('Guest', name: 'guest', desc: '', args: []);
  }

  /// `Host`
  String get host {
    return Intl.message('Host', name: 'host', desc: '', args: []);
  }

  /// `Login Success`
  String get loginSuccessfull {
    return Intl.message(
      'Login Success',
      name: 'loginSuccessfull',
      desc: '',
      args: [],
    );
  }

  /// `Retry`
  String get retry {
    return Intl.message('Retry', name: 'retry', desc: '', args: []);
  }

  /// `Loading your account...`
  String get loadingAccount {
    return Intl.message(
      'Loading your account...',
      name: 'loadingAccount',
      desc: '',
      args: [],
    );
  }

  /// `Welcome to Egypto`
  String get accountWaiting {
    return Intl.message(
      'Welcome to Egypto',
      name: 'accountWaiting',
      desc: '',
      args: [],
    );
  }

  /// `Sign in to manage your reservations, hosts, and personal profile.`
  String get accountWelcomeText {
    return Intl.message(
      'Sign in to manage your reservations, hosts, and personal profile.',
      name: 'accountWelcomeText',
      desc: '',
      args: [],
    );
  }

  /// `Create account`
  String get createAccount {
    return Intl.message(
      'Create account',
      name: 'createAccount',
      desc: '',
      args: [],
    );
  }

  /// `Full name`
  String get fullName {
    return Intl.message('Full name', name: 'fullName', desc: '', args: []);
  }

  /// `Phone`
  String get phone {
    return Intl.message('Phone', name: 'phone', desc: '', args: []);
  }

  /// `Edit phone number`
  String get editPhoneNumber {
    return Intl.message(
      'Edit phone number',
      name: 'editPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Your phone number`
  String get editPhoneTitle {
    return Intl.message(
      'Your phone number',
      name: 'editPhoneTitle',
      desc: '',
      args: [],
    );
  }

  /// `Add a phone number to keep your account details up to date.`
  String get editPhoneDescription {
    return Intl.message(
      'Add a phone number to keep your account details up to date.',
      name: 'editPhoneDescription',
      desc: '',
      args: [],
    );
  }

  /// `Add phone number`
  String get addPhoneNumber {
    return Intl.message(
      'Add phone number',
      name: 'addPhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Save phone number`
  String get savePhoneNumber {
    return Intl.message(
      'Save phone number',
      name: 'savePhoneNumber',
      desc: '',
      args: [],
    );
  }

  /// `Enter your phone number.`
  String get phoneRequired {
    return Intl.message(
      'Enter your phone number.',
      name: 'phoneRequired',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid Egyptian mobile number.`
  String get invalidEgyptianMobile {
    return Intl.message(
      'Enter a valid Egyptian mobile number.',
      name: 'invalidEgyptianMobile',
      desc: '',
      args: [],
    );
  }

  /// `Enter an Egyptian mobile number, with or without +20.`
  String get egyptMobileHint {
    return Intl.message(
      'Enter an Egyptian mobile number, with or without +20.',
      name: 'egyptMobileHint',
      desc: '',
      args: [],
    );
  }

  /// `Phone number updated successfully.`
  String get phoneUpdateSuccess {
    return Intl.message(
      'Phone number updated successfully.',
      name: 'phoneUpdateSuccess',
      desc: '',
      args: [],
    );
  }

  /// `The phone number was not accepted. Check it and try again.`
  String get phoneUpdateValidationError {
    return Intl.message(
      'The phone number was not accepted. Check it and try again.',
      name: 'phoneUpdateValidationError',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Check your connection and try again.`
  String get phoneUpdateNetworkError {
    return Intl.message(
      'Could not connect. Check your connection and try again.',
      name: 'phoneUpdateNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `Your session may have expired. Sign in again and retry.`
  String get phoneUpdateAuthError {
    return Intl.message(
      'Your session may have expired. Sign in again and retry.',
      name: 'phoneUpdateAuthError',
      desc: '',
      args: [],
    );
  }

  /// `The service is temporarily unavailable. Try again later.`
  String get phoneUpdateServerError {
    return Intl.message(
      'The service is temporarily unavailable. Try again later.',
      name: 'phoneUpdateServerError',
      desc: '',
      args: [],
    );
  }

  /// `Could not update your phone number. Please try again.`
  String get phoneUpdateGenericError {
    return Intl.message(
      'Could not update your phone number. Please try again.',
      name: 'phoneUpdateGenericError',
      desc: '',
      args: [],
    );
  }

  /// `We couldn't load your profile details. Please try again before updating your number.`
  String get phoneProfileUnavailable {
    return Intl.message(
      'We couldn\'t load your profile details. Please try again before updating your number.',
      name: 'phoneProfileUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Account type`
  String get accountType {
    return Intl.message(
      'Account type',
      name: 'accountType',
      desc: '',
      args: [],
    );
  }

  /// `Identity verification`
  String get identityVerification {
    return Intl.message(
      'Identity verification',
      name: 'identityVerification',
      desc: '',
      args: [],
    );
  }

  /// `Not available`
  String get notAvailable {
    return Intl.message(
      'Not available',
      name: 'notAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Cancel`
  String get cancel {
    return Intl.message('Cancel', name: 'cancel', desc: '', args: []);
  }

  /// `Delete Account`
  String get deleteAccount {
    return Intl.message(
      'Delete Account',
      name: 'deleteAccount',
      desc: '',
      args: [],
    );
  }

  /// `Deleting your account is permanent. Your personal data will be removed and you will no longer be able to sign in.`
  String get deleteAccountConfirmationMessage {
    return Intl.message(
      'Deleting your account is permanent. Your personal data will be removed and you will no longer be able to sign in.',
      name: 'deleteAccountConfirmationMessage',
      desc: '',
      args: [],
    );
  }

  /// `Confirm permanent deletion`
  String get deleteAccountFinalConfirmationTitle {
    return Intl.message(
      'Confirm permanent deletion',
      name: 'deleteAccountFinalConfirmationTitle',
      desc: '',
      args: [],
    );
  }

  /// `This action cannot be undone. Delete your account now?`
  String get deleteAccountFinalConfirmationMessage {
    return Intl.message(
      'This action cannot be undone. Delete your account now?',
      name: 'deleteAccountFinalConfirmationMessage',
      desc: '',
      args: [],
    );
  }

  /// `Could not delete your account. Please try again.`
  String get deleteAccountFailure {
    return Intl.message(
      'Could not delete your account. Please try again.',
      name: 'deleteAccountFailure',
      desc: '',
      args: [],
    );
  }

  /// `You cannot delete your account while you have active or upcoming bookings as a guest or host.`
  String get accountDeletionBlockedByBookings {
    return Intl.message(
      'You cannot delete your account while you have active or upcoming bookings as a guest or host.',
      name: 'accountDeletionBlockedByBookings',
      desc: '',
      args: [],
    );
  }

  /// `Your account was deleted, but saved sign-in data could not be fully cleared. The current app session has been blocked.`
  String get accountDeletionCleanupFailed {
    return Intl.message(
      'Your account was deleted, but saved sign-in data could not be fully cleared. The current app session has been blocked.',
      name: 'accountDeletionCleanupFailed',
      desc: '',
      args: [],
    );
  }

  /// `The verification timer has ended. Request a new code to continue.`
  String get otpVerificationTimerExpired {
    return Intl.message(
      'The verification timer has ended. Request a new code to continue.',
      name: 'otpVerificationTimerExpired',
      desc: '',
      args: [],
    );
  }

  /// `Log out`
  String get logout {
    return Intl.message('Log out', name: 'logout', desc: '', args: []);
  }

  /// `Are you sure you want to log out?`
  String get logoutConfirmation {
    return Intl.message(
      'Are you sure you want to log out?',
      name: 'logoutConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Unable to log out. Please try again.`
  String get logoutFailed {
    return Intl.message(
      'Unable to log out. Please try again.',
      name: 'logoutFailed',
      desc: '',
      args: [],
    );
  }

  /// `Personal information`
  String get personalInfo {
    return Intl.message(
      'Personal information',
      name: 'personalInfo',
      desc: '',
      args: [],
    );
  }

  /// `Verification not submitted`
  String get identityNotSubmitted {
    return Intl.message(
      'Verification not submitted',
      name: 'identityNotSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Under review`
  String get identityPending {
    return Intl.message(
      'Under review',
      name: 'identityPending',
      desc: '',
      args: [],
    );
  }

  /// `Verified`
  String get identityVerified {
    return Intl.message(
      'Verified',
      name: 'identityVerified',
      desc: '',
      args: [],
    );
  }

  /// `Verification rejected`
  String get identityRejected {
    return Intl.message(
      'Verification rejected',
      name: 'identityRejected',
      desc: '',
      args: [],
    );
  }

  /// `Your identity verification was rejected. You can try again by uploading your documents again.`
  String get identityRejectedRetryPrompt {
    return Intl.message(
      'Your identity verification was rejected. You can try again by uploading your documents again.',
      name: 'identityRejectedRetryPrompt',
      desc: '',
      args: [],
    );
  }

  /// `Try Again`
  String get identityTryAgain {
    return Intl.message(
      'Try Again',
      name: 'identityTryAgain',
      desc: '',
      args: [],
    );
  }

  /// `Unknown`
  String get identityUnknown {
    return Intl.message('Unknown', name: 'identityUnknown', desc: '', args: []);
  }

  /// `Identity verification`
  String get identityFlowTitle {
    return Intl.message(
      'Identity verification',
      name: 'identityFlowTitle',
      desc: '',
      args: [],
    );
  }

  /// `Selfie`
  String get identitySelfie {
    return Intl.message('Selfie', name: 'identitySelfie', desc: '', args: []);
  }

  /// `National ID — front`
  String get identityIdFront {
    return Intl.message(
      'National ID — front',
      name: 'identityIdFront',
      desc: '',
      args: [],
    );
  }

  /// `National ID — back`
  String get identityIdBack {
    return Intl.message(
      'National ID — back',
      name: 'identityIdBack',
      desc: '',
      args: [],
    );
  }

  /// `Review`
  String get identityReview {
    return Intl.message('Review', name: 'identityReview', desc: '', args: []);
  }

  /// `Take a clear photo of your face in good lighting. Make sure your face is fully visible.`
  String get identitySelfieInstructions {
    return Intl.message(
      'Take a clear photo of your face in good lighting. Make sure your face is fully visible.',
      name: 'identitySelfieInstructions',
      desc: '',
      args: [],
    );
  }

  /// `Capture the front of your national ID. Keep the entire card in frame and the text readable.`
  String get identityIdFrontInstructions {
    return Intl.message(
      'Capture the front of your national ID. Keep the entire card in frame and the text readable.',
      name: 'identityIdFrontInstructions',
      desc: '',
      args: [],
    );
  }

  /// `Capture the back of your national ID. Keep the entire card in frame and the text readable.`
  String get identityIdBackInstructions {
    return Intl.message(
      'Capture the back of your national ID. Keep the entire card in frame and the text readable.',
      name: 'identityIdBackInstructions',
      desc: '',
      args: [],
    );
  }

  /// `Choose image`
  String get identityChooseImage {
    return Intl.message(
      'Choose image',
      name: 'identityChooseImage',
      desc: '',
      args: [],
    );
  }

  /// `Retake or replace`
  String get identityReplaceImage {
    return Intl.message(
      'Retake or replace',
      name: 'identityReplaceImage',
      desc: '',
      args: [],
    );
  }

  /// `Image added`
  String get identityImageReady {
    return Intl.message(
      'Image added',
      name: 'identityImageReady',
      desc: '',
      args: [],
    );
  }

  /// `Your images are uploaded securely only after you review and confirm them.`
  String get identityPrivacyNote {
    return Intl.message(
      'Your images are uploaded securely only after you review and confirm them.',
      name: 'identityPrivacyNote',
      desc: '',
      args: [],
    );
  }

  /// `Take a photo`
  String get identityCamera {
    return Intl.message(
      'Take a photo',
      name: 'identityCamera',
      desc: '',
      args: [],
    );
  }

  /// `Choose from gallery`
  String get identityGallery {
    return Intl.message(
      'Choose from gallery',
      name: 'identityGallery',
      desc: '',
      args: [],
    );
  }

  /// `National ID photo`
  String get identityDocument {
    return Intl.message(
      'National ID photo',
      name: 'identityDocument',
      desc: '',
      args: [],
    );
  }

  /// `Review your photos`
  String get identityReviewTitle {
    return Intl.message(
      'Review your photos',
      name: 'identityReviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Make sure all three images are clear and readable before submitting.`
  String get identityReviewDescription {
    return Intl.message(
      'Make sure all three images are clear and readable before submitting.',
      name: 'identityReviewDescription',
      desc: '',
      args: [],
    );
  }

  /// `I confirm these images belong to me and are ready to submit for identity review.`
  String get identityConfirmation {
    return Intl.message(
      'I confirm these images belong to me and are ready to submit for identity review.',
      name: 'identityConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Uploading…`
  String get identityUploading {
    return Intl.message(
      'Uploading…',
      name: 'identityUploading',
      desc: '',
      args: [],
    );
  }

  /// `Confirm and submit`
  String get identityConfirmSubmit {
    return Intl.message(
      'Confirm and submit',
      name: 'identityConfirmSubmit',
      desc: '',
      args: [],
    );
  }

  /// `Submission received`
  String get identitySubmissionReceived {
    return Intl.message(
      'Submission received',
      name: 'identitySubmissionReceived',
      desc: '',
      args: [],
    );
  }

  /// `Your documents were sent successfully. Submission does not mean your identity has been approved.`
  String get identitySubmissionPending {
    return Intl.message(
      'Your documents were sent successfully. Submission does not mean your identity has been approved.',
      name: 'identitySubmissionPending',
      desc: '',
      args: [],
    );
  }

  /// `A verification submission already exists for your account. Its current status is shown above.`
  String get identityExistingRequest {
    return Intl.message(
      'A verification submission already exists for your account. Its current status is shown above.',
      name: 'identityExistingRequest',
      desc: '',
      args: [],
    );
  }

  /// `Loading your identity verification status…`
  String get identityStatusLoading {
    return Intl.message(
      'Loading your identity verification status…',
      name: 'identityStatusLoading',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't load your identity status. Please try again.`
  String get identityStatusUnavailable {
    return Intl.message(
      'Couldn\'t load your identity status. Please try again.',
      name: 'identityStatusUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `The service returned no usable identity status. Please try again.`
  String get identityStatusEmpty {
    return Intl.message(
      'The service returned no usable identity status. Please try again.',
      name: 'identityStatusEmpty',
      desc: '',
      args: [],
    );
  }

  /// `This image could not be opened. Please choose it again.`
  String get identityImageUnavailable {
    return Intl.message(
      'This image could not be opened. Please choose it again.',
      name: 'identityImageUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `The selected image is empty. Please choose another image.`
  String get identityImageEmpty {
    return Intl.message(
      'The selected image is empty. Please choose another image.',
      name: 'identityImageEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Choose an image in JPEG, PNG, or WebP format.`
  String get identityImageUnsupported {
    return Intl.message(
      'Choose an image in JPEG, PNG, or WebP format.',
      name: 'identityImageUnsupported',
      desc: '',
      args: [],
    );
  }

  /// `Each image must be 5 MB or smaller.`
  String get identityImageTooLarge {
    return Intl.message(
      'Each image must be 5 MB or smaller.',
      name: 'identityImageTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `The selected images exceed the server's total upload limit. Choose smaller images and try again.`
  String get identityUploadTooLarge {
    return Intl.message(
      'The selected images exceed the server\'s total upload limit. Choose smaller images and try again.',
      name: 'identityUploadTooLarge',
      desc: '',
      args: [],
    );
  }

  /// `Camera or photo access was denied. Allow access in your device settings and try again.`
  String get identityPermissionDenied {
    return Intl.message(
      'Camera or photo access was denied. Allow access in your device settings and try again.',
      name: 'identityPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect. Your selected images are saved on this screen; please try again.`
  String get identityNetworkError {
    return Intl.message(
      'Could not connect. Your selected images are saved on this screen; please try again.',
      name: 'identityNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `Your session may have expired. Sign in again before submitting.`
  String get identityAuthError {
    return Intl.message(
      'Your session may have expired. Sign in again before submitting.',
      name: 'identityAuthError',
      desc: '',
      args: [],
    );
  }

  /// `The server could not accept these images. Check them and try again.`
  String get identityValidationError {
    return Intl.message(
      'The server could not accept these images. Check them and try again.',
      name: 'identityValidationError',
      desc: '',
      args: [],
    );
  }

  /// `The service is temporarily unavailable. Your selected images are still here; try again later.`
  String get identityServerError {
    return Intl.message(
      'The service is temporarily unavailable. Your selected images are still here; try again later.',
      name: 'identityServerError',
      desc: '',
      args: [],
    );
  }

  /// `Unable to submit your identity documents. Please try again.`
  String get identityGenericError {
    return Intl.message(
      'Unable to submit your identity documents. Please try again.',
      name: 'identityGenericError',
      desc: '',
      args: [],
    );
  }

  /// `Back`
  String get back {
    return Intl.message('Back', name: 'back', desc: '', args: []);
  }

  /// `Continue`
  String get continueLabel {
    return Intl.message('Continue', name: 'continueLabel', desc: '', args: []);
  }

  /// `Done`
  String get done {
    return Intl.message('Done', name: 'done', desc: '', args: []);
  }

  /// `Refresh profile`
  String get refreshProfile {
    return Intl.message(
      'Refresh profile',
      name: 'refreshProfile',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't refresh your profile. Check your connection and try again.`
  String get profileRefreshError {
    return Intl.message(
      'Couldn\'t refresh your profile. Check your connection and try again.',
      name: 'profileRefreshError',
      desc: '',
      args: [],
    );
  }

  /// `My properties`
  String get hostPropertiesTitle {
    return Intl.message(
      'My properties',
      name: 'hostPropertiesTitle',
      desc: '',
      args: [],
    );
  }

  /// `You haven't listed any properties yet.`
  String get noHostProperties {
    return Intl.message(
      'You haven\'t listed any properties yet.',
      name: 'noHostProperties',
      desc: '',
      args: [],
    );
  }

  /// `Load more`
  String get loadMore {
    return Intl.message('Load more', name: 'loadMore', desc: '', args: []);
  }

  /// `EGP`
  String get egp {
    return Intl.message('EGP', name: 'egp', desc: '', args: []);
  }

  /// `night`
  String get night {
    return Intl.message('night', name: 'night', desc: '', args: []);
  }

  /// `Unknown status`
  String get unknownStatus {
    return Intl.message(
      'Unknown status',
      name: 'unknownStatus',
      desc: '',
      args: [],
    );
  }

  /// `Become a Host`
  String get becomeHost {
    return Intl.message(
      'Become a Host',
      name: 'becomeHost',
      desc: '',
      args: [],
    );
  }

  /// `Become a Host?`
  String get becomeHostTitle {
    return Intl.message(
      'Become a Host?',
      name: 'becomeHostTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your account will be activated for hosting.`
  String get becomeHostConfirmation {
    return Intl.message(
      'Your account will be activated for hosting.',
      name: 'becomeHostConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Your account is now a Host account.`
  String get hostActivationSuccess {
    return Intl.message(
      'Your account is now a Host account.',
      name: 'hostActivationSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Host activation failed. Please try again.`
  String get hostActivationFailure {
    return Intl.message(
      'Host activation failed. Please try again.',
      name: 'hostActivationFailure',
      desc: '',
      args: [],
    );
  }

  /// `Add property`
  String get addPropertyTitle {
    return Intl.message(
      'Add property',
      name: 'addPropertyTitle',
      desc: '',
      args: [],
    );
  }

  /// `About your property`
  String get propertyBasicsSection {
    return Intl.message(
      'About your property',
      name: 'propertyBasicsSection',
      desc: '',
      args: [],
    );
  }

  /// `Capacity and price`
  String get propertyCapacityAndPricingSection {
    return Intl.message(
      'Capacity and price',
      name: 'propertyCapacityAndPricingSection',
      desc: '',
      args: [],
    );
  }

  /// `Location`
  String get propertyLocationSection {
    return Intl.message(
      'Location',
      name: 'propertyLocationSection',
      desc: '',
      args: [],
    );
  }

  /// `Property title`
  String get propertyTitleLabel {
    return Intl.message(
      'Property title',
      name: 'propertyTitleLabel',
      desc: '',
      args: [],
    );
  }

  /// `Choose a clear name for your property.`
  String get propertyTitleHint {
    return Intl.message(
      'Choose a clear name for your property.',
      name: 'propertyTitleHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter a property title.`
  String get propertyTitleRequired {
    return Intl.message(
      'Enter a property title.',
      name: 'propertyTitleRequired',
      desc: '',
      args: [],
    );
  }

  /// `Description`
  String get propertyDescriptionLabel {
    return Intl.message(
      'Description',
      name: 'propertyDescriptionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Describe your property in up to 200 characters.`
  String get propertyDescriptionHint {
    return Intl.message(
      'Describe your property in up to 200 characters.',
      name: 'propertyDescriptionHint',
      desc: '',
      args: [],
    );
  }

  /// `Enter a property description.`
  String get propertyDescriptionRequired {
    return Intl.message(
      'Enter a property description.',
      name: 'propertyDescriptionRequired',
      desc: '',
      args: [],
    );
  }

  /// `Beds`
  String get bedsLabel {
    return Intl.message('Beds', name: 'bedsLabel', desc: '', args: []);
  }

  /// `Rooms`
  String get roomsLabel {
    return Intl.message('Rooms', name: 'roomsLabel', desc: '', args: []);
  }

  /// `Bathrooms`
  String get bathroomsLabel {
    return Intl.message(
      'Bathrooms',
      name: 'bathroomsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Nightly price`
  String get nightlyPriceLabel {
    return Intl.message(
      'Nightly price',
      name: 'nightlyPriceLabel',
      desc: '',
      args: [],
    );
  }

  /// `Country`
  String get countryLabel {
    return Intl.message('Country', name: 'countryLabel', desc: '', args: []);
  }

  /// `Governorate`
  String get governorateLabel {
    return Intl.message(
      'Governorate',
      name: 'governorateLabel',
      desc: '',
      args: [],
    );
  }

  /// `City`
  String get cityLabel {
    return Intl.message('City', name: 'cityLabel', desc: '', args: []);
  }

  /// `Address`
  String get addressLabel {
    return Intl.message('Address', name: 'addressLabel', desc: '', args: []);
  }

  /// `Detailed property address`
  String get detailedPropertyAddressLabel {
    return Intl.message(
      'Detailed property address',
      name: 'detailedPropertyAddressLabel',
      desc: '',
      args: [],
    );
  }

  /// `Is the property at your current location?`
  String get propertyLocationQuestion {
    return Intl.message(
      'Is the property at your current location?',
      name: 'propertyLocationQuestion',
      desc: '',
      args: [],
    );
  }

  /// `Yes, use my current location`
  String get useCurrentLocationForProperty {
    return Intl.message(
      'Yes, use my current location',
      name: 'useCurrentLocationForProperty',
      desc: '',
      args: [],
    );
  }

  /// `No, I'll select the property location on the map`
  String get choosePropertyLocationOnMap {
    return Intl.message(
      'No, I\'ll select the property location on the map',
      name: 'choosePropertyLocationOnMap',
      desc: '',
      args: [],
    );
  }

  /// `Getting your current location…`
  String get currentPropertyLocationLoading {
    return Intl.message(
      'Getting your current location…',
      name: 'currentPropertyLocationLoading',
      desc: '',
      args: [],
    );
  }

  /// `Your current location was selected for the property.`
  String get currentPropertyLocationSelected {
    return Intl.message(
      'Your current location was selected for the property.',
      name: 'currentPropertyLocationSelected',
      desc: '',
      args: [],
    );
  }

  /// `Couldn't determine your current location. Check location services and try again.`
  String get currentPropertyLocationUnavailable {
    return Intl.message(
      'Couldn\'t determine your current location. Check location services and try again.',
      name: 'currentPropertyLocationUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Select property location`
  String get propertyLocationMapTitle {
    return Intl.message(
      'Select property location',
      name: 'propertyLocationMapTitle',
      desc: '',
      args: [],
    );
  }

  /// `Loading map…`
  String get propertyLocationMapLoading {
    return Intl.message(
      'Loading map…',
      name: 'propertyLocationMapLoading',
      desc: '',
      args: [],
    );
  }

  /// `The map couldn't load. Check your connection and try again.`
  String get propertyLocationMapLoadFailure {
    return Intl.message(
      'The map couldn\'t load. Check your connection and try again.',
      name: 'propertyLocationMapLoadFailure',
      desc: '',
      args: [],
    );
  }

  /// `Tap the map to place a pin at the property. Tap another point to move it.`
  String get propertyLocationMapTapHint {
    return Intl.message(
      'Tap the map to place a pin at the property. Tap another point to move it.',
      name: 'propertyLocationMapTapHint',
      desc: '',
      args: [],
    );
  }

  /// `Selected property location`
  String get propertyLocationMapMarker {
    return Intl.message(
      'Selected property location',
      name: 'propertyLocationMapMarker',
      desc: '',
      args: [],
    );
  }

  /// `Confirm location`
  String get confirmPropertyLocation {
    return Intl.message(
      'Confirm location',
      name: 'confirmPropertyLocation',
      desc: '',
      args: [],
    );
  }

  /// `Cancel location selection`
  String get cancelLocationSelection {
    return Intl.message(
      'Cancel location selection',
      name: 'cancelLocationSelection',
      desc: '',
      args: [],
    );
  }

  /// `The property location was selected.`
  String get propertyMapLocationSelected {
    return Intl.message(
      'The property location was selected.',
      name: 'propertyMapLocationSelected',
      desc: '',
      args: [],
    );
  }

  /// `Select the property's location before continuing.`
  String get propertyLocationRequired {
    return Intl.message(
      'Select the property\'s location before continuing.',
      name: 'propertyLocationRequired',
      desc: '',
      args: [],
    );
  }

  /// `The location coordinates are invalid.`
  String get invalidPropertyCoordinates {
    return Intl.message(
      'The location coordinates are invalid.',
      name: 'invalidPropertyCoordinates',
      desc: '',
      args: [],
    );
  }

  /// `Property location`
  String get propertyDetailsMapButton {
    return Intl.message(
      'Property location',
      name: 'propertyDetailsMapButton',
      desc: '',
      args: [],
    );
  }

  /// `Map location isn't available for this property.`
  String get propertyMapLocationUnavailable {
    return Intl.message(
      'Map location isn\'t available for this property.',
      name: 'propertyMapLocationUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Host`
  String get propertyHostSection {
    return Intl.message(
      'Host',
      name: 'propertyHostSection',
      desc: '',
      args: [],
    );
  }

  /// `Close image viewer`
  String get closeImageViewer {
    return Intl.message(
      'Close image viewer',
      name: 'closeImageViewer',
      desc: '',
      args: [],
    );
  }

  /// `App settings`
  String get openAppSettingsLabel {
    return Intl.message(
      'App settings',
      name: 'openAppSettingsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Location settings`
  String get openLocationSettingsLabel {
    return Intl.message(
      'Location settings',
      name: 'openLocationSettingsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Latitude`
  String get latitudeLabel {
    return Intl.message('Latitude', name: 'latitudeLabel', desc: '', args: []);
  }

  /// `Longitude`
  String get longitudeLabel {
    return Intl.message(
      'Longitude',
      name: 'longitudeLabel',
      desc: '',
      args: [],
    );
  }

  /// `Amenities`
  String get amenitiesLabel {
    return Intl.message(
      'Amenities',
      name: 'amenitiesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Property images`
  String get propertyImagesLabel {
    return Intl.message(
      'Property images',
      name: 'propertyImagesLabel',
      desc: '',
      args: [],
    );
  }

  /// `images selected`
  String get imageSelectionCount {
    return Intl.message(
      'images selected',
      name: 'imageSelectionCount',
      desc: '',
      args: [],
    );
  }

  /// `minimum 4 images`
  String get minimumImagesRequired {
    return Intl.message(
      'minimum 4 images',
      name: 'minimumImagesRequired',
      desc: '',
      args: [],
    );
  }

  /// `Choose images`
  String get choosePropertyImages {
    return Intl.message(
      'Choose images',
      name: 'choosePropertyImages',
      desc: '',
      args: [],
    );
  }

  /// `Remove image`
  String get removePropertyImage {
    return Intl.message(
      'Remove image',
      name: 'removePropertyImage',
      desc: '',
      args: [],
    );
  }

  /// `Create and submit for review`
  String get submitProperty {
    return Intl.message(
      'Create and submit for review',
      name: 'submitProperty',
      desc: '',
      args: [],
    );
  }

  /// `Creating property…`
  String get propertyCreating {
    return Intl.message(
      'Creating property…',
      name: 'propertyCreating',
      desc: '',
      args: [],
    );
  }

  /// `Uploading images…`
  String get propertyUploading {
    return Intl.message(
      'Uploading images…',
      name: 'propertyUploading',
      desc: '',
      args: [],
    );
  }

  /// `Submitting for review…`
  String get propertySubmitting {
    return Intl.message(
      'Submitting for review…',
      name: 'propertySubmitting',
      desc: '',
      args: [],
    );
  }

  /// `Could not load amenities.`
  String get amenitiesLoadError {
    return Intl.message(
      'Could not load amenities.',
      name: 'amenitiesLoadError',
      desc: '',
      args: [],
    );
  }

  /// `The property action couldn't be completed. Check your connection and try again.`
  String get propertyWorkflowError {
    return Intl.message(
      'The property action couldn\'t be completed. Check your connection and try again.',
      name: 'propertyWorkflowError',
      desc: '',
      args: [],
    );
  }

  /// `The server rejected the property details. Check the entered values and try again.`
  String get propertyRequestRejected {
    return Intl.message(
      'The server rejected the property details. Check the entered values and try again.',
      name: 'propertyRequestRejected',
      desc: '',
      args: [],
    );
  }

  /// `Use valid JPEG, PNG, or WebP images no larger than 5 MB each.`
  String get propertyImageRejected {
    return Intl.message(
      'Use valid JPEG, PNG, or WebP images no larger than 5 MB each.',
      name: 'propertyImageRejected',
      desc: '',
      args: [],
    );
  }

  /// `The upload result could not be confirmed. The images were not sent again to avoid duplicates; check the property before retrying.`
  String get propertyUploadUnconfirmed {
    return Intl.message(
      'The upload result could not be confirmed. The images were not sent again to avoid duplicates; check the property before retrying.',
      name: 'propertyUploadUnconfirmed',
      desc: '',
      args: [],
    );
  }

  /// `A property can have no more than 10 images.`
  String get maximumPropertyImages {
    return Intl.message(
      'A property can have no more than 10 images.',
      name: 'maximumPropertyImages',
      desc: '',
      args: [],
    );
  }

  /// `The server did not return a property ID. The property will not be created again automatically.`
  String get propertyCreationIdMissing {
    return Intl.message(
      'The server did not return a property ID. The property will not be created again automatically.',
      name: 'propertyCreationIdMissing',
      desc: '',
      args: [],
    );
  }

  /// `The server did not return the resulting status.`
  String get propertyStatusMissing {
    return Intl.message(
      'The server did not return the resulting status.',
      name: 'propertyStatusMissing',
      desc: '',
      args: [],
    );
  }

  /// `Property submitted with status:`
  String get propertySubmissionSuccess {
    return Intl.message(
      'Property submitted with status:',
      name: 'propertySubmissionSuccess',
      desc: '',
      args: [],
    );
  }

  /// `This field is required.`
  String get fieldRequired {
    return Intl.message(
      'This field is required.',
      name: 'fieldRequired',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid number greater than zero.`
  String get invalidPositiveNumber {
    return Intl.message(
      'Enter a valid number greater than zero.',
      name: 'invalidPositiveNumber',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid whole-number count.`
  String get invalidCount {
    return Intl.message(
      'Enter a valid whole-number count.',
      name: 'invalidCount',
      desc: '',
      args: [],
    );
  }

  /// `Latitude must be between -90 and 90.`
  String get invalidLatitude {
    return Intl.message(
      'Latitude must be between -90 and 90.',
      name: 'invalidLatitude',
      desc: '',
      args: [],
    );
  }

  /// `Longitude must be between -180 and 180.`
  String get invalidLongitude {
    return Intl.message(
      'Longitude must be between -180 and 180.',
      name: 'invalidLongitude',
      desc: '',
      args: [],
    );
  }

  /// `Only Host accounts can add properties.`
  String get addPropertyUnauthorized {
    return Intl.message(
      'Only Host accounts can add properties.',
      name: 'addPropertyUnauthorized',
      desc: '',
      args: [],
    );
  }

  /// `Could not load properties. Check your connection and try again.`
  String get propertiesLoadError {
    return Intl.message(
      'Could not load properties. Check your connection and try again.',
      name: 'propertiesLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Identity`
  String get adminIdentityTab {
    return Intl.message(
      'Identity',
      name: 'adminIdentityTab',
      desc: '',
      args: [],
    );
  }

  /// `Pending Properties`
  String get adminPendingPropertiesTab {
    return Intl.message(
      'Pending Properties',
      name: 'adminPendingPropertiesTab',
      desc: '',
      args: [],
    );
  }

  /// `Profile`
  String get adminProfileTab {
    return Intl.message('Profile', name: 'adminProfileTab', desc: '', args: []);
  }

  /// `Administrator`
  String get adminRole {
    return Intl.message('Administrator', name: 'adminRole', desc: '', args: []);
  }

  /// `Pending identity requests`
  String get adminIdentityTitle {
    return Intl.message(
      'Pending identity requests',
      name: 'adminIdentityTitle',
      desc: '',
      args: [],
    );
  }

  /// `Pending properties`
  String get adminPropertiesTitle {
    return Intl.message(
      'Pending properties',
      name: 'adminPropertiesTitle',
      desc: '',
      args: [],
    );
  }

  /// `There are no pending identity requests.`
  String get adminNoIdentityRequests {
    return Intl.message(
      'There are no pending identity requests.',
      name: 'adminNoIdentityRequests',
      desc: '',
      args: [],
    );
  }

  /// `There are no pending properties.`
  String get adminNoPendingProperties {
    return Intl.message(
      'There are no pending properties.',
      name: 'adminNoPendingProperties',
      desc: '',
      args: [],
    );
  }

  /// `Could not load review requests. Check your connection and try again.`
  String get adminLoadError {
    return Intl.message(
      'Could not load review requests. Check your connection and try again.',
      name: 'adminLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Could not load these details. Check your connection and try again.`
  String get adminDetailsError {
    return Intl.message(
      'Could not load these details. Check your connection and try again.',
      name: 'adminDetailsError',
      desc: '',
      args: [],
    );
  }

  /// `Review details`
  String get adminReviewDetails {
    return Intl.message(
      'Review details',
      name: 'adminReviewDetails',
      desc: '',
      args: [],
    );
  }

  /// `Approve`
  String get adminApprove {
    return Intl.message('Approve', name: 'adminApprove', desc: '', args: []);
  }

  /// `Reject`
  String get adminReject {
    return Intl.message('Reject', name: 'adminReject', desc: '', args: []);
  }

  /// `Approve this request?`
  String get adminApproveConfirmation {
    return Intl.message(
      'Approve this request?',
      name: 'adminApproveConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Reject this request?`
  String get adminRejectConfirmation {
    return Intl.message(
      'Reject this request?',
      name: 'adminRejectConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Request approved.`
  String get adminApproveSuccess {
    return Intl.message(
      'Request approved.',
      name: 'adminApproveSuccess',
      desc: '',
      args: [],
    );
  }

  /// `Request rejected.`
  String get adminRejectSuccess {
    return Intl.message(
      'Request rejected.',
      name: 'adminRejectSuccess',
      desc: '',
      args: [],
    );
  }

  /// `The request could not be completed. It remains in the pending queue.`
  String get adminActionError {
    return Intl.message(
      'The request could not be completed. It remains in the pending queue.',
      name: 'adminActionError',
      desc: '',
      args: [],
    );
  }

  /// `Reference`
  String get adminReference {
    return Intl.message(
      'Reference',
      name: 'adminReference',
      desc: '',
      args: [],
    );
  }

  /// `Your account is not authorized to use Admin tools.`
  String get adminUnauthorized {
    return Intl.message(
      'Your account is not authorized to use Admin tools.',
      name: 'adminUnauthorized',
      desc: '',
      args: [],
    );
  }

  /// `Your Admin session has expired. Sign in again and retry.`
  String get adminSessionExpired {
    return Intl.message(
      'Your Admin session has expired. Sign in again and retry.',
      name: 'adminSessionExpired',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect to the server. Check your connection and retry.`
  String get adminNetworkError {
    return Intl.message(
      'Could not connect to the server. Check your connection and retry.',
      name: 'adminNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `This payment or receipt could not be found.`
  String get adminNotFoundError {
    return Intl.message(
      'This payment or receipt could not be found.',
      name: 'adminNotFoundError',
      desc: '',
      args: [],
    );
  }

  /// `This payment has already changed. Refresh the pending list and try again.`
  String get adminConflictError {
    return Intl.message(
      'This payment has already changed. Refresh the pending list and try again.',
      name: 'adminConflictError',
      desc: '',
      args: [],
    );
  }

  /// `The server rejected this decision. Refresh the payment details and try again.`
  String get adminValidationError {
    return Intl.message(
      'The server rejected this decision. Refresh the payment details and try again.',
      name: 'adminValidationError',
      desc: '',
      args: [],
    );
  }

  /// `The payment review service is temporarily unavailable. Please try again.`
  String get adminServerError {
    return Intl.message(
      'The payment review service is temporarily unavailable. Please try again.',
      name: 'adminServerError',
      desc: '',
      args: [],
    );
  }

  /// `The server returned an invalid receipt image address.`
  String get adminInvalidImageUrl {
    return Intl.message(
      'The server returned an invalid receipt image address.',
      name: 'adminInvalidImageUrl',
      desc: '',
      args: [],
    );
  }

  /// `Guest email`
  String get adminGuestEmailLabel {
    return Intl.message(
      'Guest email',
      name: 'adminGuestEmailLabel',
      desc: '',
      args: [],
    );
  }

  /// `Payment status`
  String get adminPaymentStatusLabel {
    return Intl.message(
      'Payment status',
      name: 'adminPaymentStatusLabel',
      desc: '',
      args: [],
    );
  }

  /// `Booking status`
  String get adminBookingStatusLabel {
    return Intl.message(
      'Booking status',
      name: 'adminBookingStatusLabel',
      desc: '',
      args: [],
    );
  }

  /// `Bookings`
  String get adminBookingsTab {
    return Intl.message(
      'Bookings',
      name: 'adminBookingsTab',
      desc: '',
      args: [],
    );
  }

  /// `Bookings`
  String get adminBookingsTitle {
    return Intl.message(
      'Bookings',
      name: 'adminBookingsTitle',
      desc: '',
      args: [],
    );
  }

  /// `There are no bookings.`
  String get adminBookingsEmpty {
    return Intl.message(
      'There are no bookings.',
      name: 'adminBookingsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Could not load bookings. Please try again.`
  String get adminBookingsLoadError {
    return Intl.message(
      'Could not load bookings. Please try again.',
      name: 'adminBookingsLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Guest`
  String get adminBookingGuestLabel {
    return Intl.message(
      'Guest',
      name: 'adminBookingGuestLabel',
      desc: '',
      args: [],
    );
  }

  /// `Booking details`
  String get adminBookingDetailsTitle {
    return Intl.message(
      'Booking details',
      name: 'adminBookingDetailsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Receipt attempts`
  String get adminBookingReceiptAttemptsLabel {
    return Intl.message(
      'Receipt attempts',
      name: 'adminBookingReceiptAttemptsLabel',
      desc: '',
      args: [],
    );
  }

  /// `Payment window expires`
  String get adminBookingPaymentWindowLabel {
    return Intl.message(
      'Payment window expires',
      name: 'adminBookingPaymentWindowLabel',
      desc: '',
      args: [],
    );
  }

  /// `Payment rejection reason`
  String get adminBookingPaymentRejectionLabel {
    return Intl.message(
      'Payment rejection reason',
      name: 'adminBookingPaymentRejectionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Status`
  String get adminStatusLabel {
    return Intl.message('Status', name: 'adminStatusLabel', desc: '', args: []);
  }

  /// `Property`
  String get adminPropertyLabel {
    return Intl.message(
      'Property',
      name: 'adminPropertyLabel',
      desc: '',
      args: [],
    );
  }

  /// `This document was not provided.`
  String get adminDocumentMissing {
    return Intl.message(
      'This document was not provided.',
      name: 'adminDocumentMissing',
      desc: '',
      args: [],
    );
  }

  /// `Could not load this image. Check your connection and retry.`
  String get adminImageLoadError {
    return Intl.message(
      'Could not load this image. Check your connection and retry.',
      name: 'adminImageLoadError',
      desc: '',
      args: [],
    );
  }

  /// `This receipt format cannot be previewed in the app.`
  String get adminUnsupportedReceiptFormat {
    return Intl.message(
      'This receipt format cannot be previewed in the app.',
      name: 'adminUnsupportedReceiptFormat',
      desc: '',
      args: [],
    );
  }

  /// `Submitted at`
  String get adminSubmittedAt {
    return Intl.message(
      'Submitted at',
      name: 'adminSubmittedAt',
      desc: '',
      args: [],
    );
  }

  /// `Payments`
  String get adminPendingPaymentsTab {
    return Intl.message(
      'Payments',
      name: 'adminPendingPaymentsTab',
      desc: '',
      args: [],
    );
  }

  /// `There are no pending payment receipts.`
  String get adminNoPendingPayments {
    return Intl.message(
      'There are no pending payment receipts.',
      name: 'adminNoPendingPayments',
      desc: '',
      args: [],
    );
  }

  /// `Payment review`
  String get adminPaymentReviewTitle {
    return Intl.message(
      'Payment review',
      name: 'adminPaymentReviewTitle',
      desc: '',
      args: [],
    );
  }

  /// `Booking reference`
  String get bookingReferenceLabel {
    return Intl.message(
      'Booking reference',
      name: 'bookingReferenceLabel',
      desc: '',
      args: [],
    );
  }

  /// `Pay with InstaPay`
  String get paymentUploadButton {
    return Intl.message(
      'Pay with InstaPay',
      name: 'paymentUploadButton',
      desc: '',
      args: [],
    );
  }

  /// `InstaPay payment`
  String get paymentInstructionsTitle {
    return Intl.message(
      'InstaPay payment',
      name: 'paymentInstructionsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Transfer the exact total shown above to this InstaPay recipient address, then upload a clear screenshot of your receipt.`
  String get instapayInstructions {
    return Intl.message(
      'Transfer the exact total shown above to this InstaPay recipient address, then upload a clear screenshot of your receipt.',
      name: 'instapayInstructions',
      desc: '',
      args: [],
    );
  }

  /// `The payment destination was not provided by the server.`
  String get paymentDestinationUnavailable {
    return Intl.message(
      'The payment destination was not provided by the server.',
      name: 'paymentDestinationUnavailable',
      desc: '',
      args: [],
    );
  }

  /// `Payment receipt`
  String get paymentReceiptLabel {
    return Intl.message(
      'Payment receipt',
      name: 'paymentReceiptLabel',
      desc: '',
      args: [],
    );
  }

  /// `No receipt image was returned for this payment.`
  String get paymentReceiptMissing {
    return Intl.message(
      'No receipt image was returned for this payment.',
      name: 'paymentReceiptMissing',
      desc: '',
      args: [],
    );
  }

  /// `Choose receipt image`
  String get paymentReceiptChoose {
    return Intl.message(
      'Choose receipt image',
      name: 'paymentReceiptChoose',
      desc: '',
      args: [],
    );
  }

  /// `Replace receipt image`
  String get paymentReceiptReplace {
    return Intl.message(
      'Replace receipt image',
      name: 'paymentReceiptReplace',
      desc: '',
      args: [],
    );
  }

  /// `Remove selected receipt`
  String get paymentReceiptRemove {
    return Intl.message(
      'Remove selected receipt',
      name: 'paymentReceiptRemove',
      desc: '',
      args: [],
    );
  }

  /// `Payment receipt uploaded successfully`
  String get paymentReceiptSuccessTitle {
    return Intl.message(
      'Payment receipt uploaded successfully',
      name: 'paymentReceiptSuccessTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your booking is now awaiting payment review by the administration.`
  String get paymentReceiptAwaitingReview {
    return Intl.message(
      'Your booking is now awaiting payment review by the administration.',
      name: 'paymentReceiptAwaitingReview',
      desc: '',
      args: [],
    );
  }

  /// `Go to my bookings`
  String get paymentReceiptOpenBookings {
    return Intl.message(
      'Go to my bookings',
      name: 'paymentReceiptOpenBookings',
      desc: '',
      args: [],
    );
  }

  /// `Select an InstaPay screenshot`
  String get paymentReceiptSelectImage {
    return Intl.message(
      'Select an InstaPay screenshot',
      name: 'paymentReceiptSelectImage',
      desc: '',
      args: [],
    );
  }

  /// `Submit receipt`
  String get paymentReceiptSubmit {
    return Intl.message(
      'Submit receipt',
      name: 'paymentReceiptSubmit',
      desc: '',
      args: [],
    );
  }

  /// `Uploading receipt...`
  String get paymentReceiptUploading {
    return Intl.message(
      'Uploading receipt...',
      name: 'paymentReceiptUploading',
      desc: '',
      args: [],
    );
  }

  /// `Receipt submitted successfully. It is waiting for Admin review.`
  String get paymentReceiptSubmitted {
    return Intl.message(
      'Receipt submitted successfully. It is waiting for Admin review.',
      name: 'paymentReceiptSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Could not submit the receipt. Please try again.`
  String get paymentReceiptUploadError {
    return Intl.message(
      'Could not submit the receipt. Please try again.',
      name: 'paymentReceiptUploadError',
      desc: '',
      args: [],
    );
  }

  /// `Select a receipt image first.`
  String get paymentReceiptSelectFirst {
    return Intl.message(
      'Select a receipt image first.',
      name: 'paymentReceiptSelectFirst',
      desc: '',
      args: [],
    );
  }

  /// `Only JPG and PNG receipt images are supported.`
  String get paymentReceiptFormatError {
    return Intl.message(
      'Only JPG and PNG receipt images are supported.',
      name: 'paymentReceiptFormatError',
      desc: '',
      args: [],
    );
  }

  /// `The receipt image must be 10 MB or smaller.`
  String get paymentReceiptSizeError {
    return Intl.message(
      'The receipt image must be 10 MB or smaller.',
      name: 'paymentReceiptSizeError',
      desc: '',
      args: [],
    );
  }

  /// `Could not open the selected image.`
  String get paymentReceiptImageError {
    return Intl.message(
      'Could not open the selected image.',
      name: 'paymentReceiptImageError',
      desc: '',
      args: [],
    );
  }

  /// `Opening gallery...`
  String get paymentGalleryOpening {
    return Intl.message(
      'Opening gallery...',
      name: 'paymentGalleryOpening',
      desc: '',
      args: [],
    );
  }

  /// `Could not open the photo gallery. Please try again.`
  String get paymentGalleryAccessError {
    return Intl.message(
      'Could not open the photo gallery. Please try again.',
      name: 'paymentGalleryAccessError',
      desc: '',
      args: [],
    );
  }

  /// `Photo access was denied. Allow access in your device settings and try again.`
  String get paymentGalleryPermissionDenied {
    return Intl.message(
      'Photo access was denied. Allow access in your device settings and try again.',
      name: 'paymentGalleryPermissionDenied',
      desc: '',
      args: [],
    );
  }

  /// `Could not read the selected image. Choose it again and retry.`
  String get paymentReceiptFileReadError {
    return Intl.message(
      'Could not read the selected image. Choose it again and retry.',
      name: 'paymentReceiptFileReadError',
      desc: '',
      args: [],
    );
  }

  /// `The receipt could not be prepared for upload. Choose the image again and retry.`
  String get paymentReceiptMultipartError {
    return Intl.message(
      'The receipt could not be prepared for upload. Choose the image again and retry.',
      name: 'paymentReceiptMultipartError',
      desc: '',
      args: [],
    );
  }

  /// `Could not connect to submit the receipt. Check your connection and retry.`
  String get paymentReceiptNetworkError {
    return Intl.message(
      'Could not connect to submit the receipt. Check your connection and retry.',
      name: 'paymentReceiptNetworkError',
      desc: '',
      args: [],
    );
  }

  /// `The server could not accept this receipt. Check the image and try again.`
  String get paymentReceiptValidationError {
    return Intl.message(
      'The server could not accept this receipt. Check the image and try again.',
      name: 'paymentReceiptValidationError',
      desc: '',
      args: [],
    );
  }

  /// `Your session may have expired. Sign in again and retry.`
  String get paymentReceiptUnauthorizedError {
    return Intl.message(
      'Your session may have expired. Sign in again and retry.',
      name: 'paymentReceiptUnauthorizedError',
      desc: '',
      args: [],
    );
  }

  /// `This booking or payment receipt could not be found.`
  String get paymentReceiptNotFoundError {
    return Intl.message(
      'This booking or payment receipt could not be found.',
      name: 'paymentReceiptNotFoundError',
      desc: '',
      args: [],
    );
  }

  /// `This booking is no longer eligible for receipt upload. Refresh its status and try again if payment is still due.`
  String get paymentReceiptConflictError {
    return Intl.message(
      'This booking is no longer eligible for receipt upload. Refresh its status and try again if payment is still due.',
      name: 'paymentReceiptConflictError',
      desc: '',
      args: [],
    );
  }

  /// `The server could not accept an image this large. Choose a smaller image.`
  String get paymentReceiptPayloadTooLargeError {
    return Intl.message(
      'The server could not accept an image this large. Choose a smaller image.',
      name: 'paymentReceiptPayloadTooLargeError',
      desc: '',
      args: [],
    );
  }

  /// `The server does not accept this image format. Choose a JPG or PNG image.`
  String get paymentReceiptUnsupportedMediaError {
    return Intl.message(
      'The server does not accept this image format. Choose a JPG or PNG image.',
      name: 'paymentReceiptUnsupportedMediaError',
      desc: '',
      args: [],
    );
  }

  /// `The receipt service is temporarily unavailable. Please try again later.`
  String get paymentReceiptServerError {
    return Intl.message(
      'The receipt service is temporarily unavailable. Please try again later.',
      name: 'paymentReceiptServerError',
      desc: '',
      args: [],
    );
  }

  /// `InstaPay recipient address`
  String get instapayRecipientAddress {
    return Intl.message(
      'InstaPay recipient address',
      name: 'instapayRecipientAddress',
      desc: '',
      args: [],
    );
  }

  /// `Copy InstaPay address`
  String get copyInstapayAddress {
    return Intl.message(
      'Copy InstaPay address',
      name: 'copyInstapayAddress',
      desc: '',
      args: [],
    );
  }

  /// `InstaPay address copied.`
  String get instapayAddressCopied {
    return Intl.message(
      'InstaPay address copied.',
      name: 'instapayAddressCopied',
      desc: '',
      args: [],
    );
  }

  /// `Confirm payment receipt`
  String get receiptApprovalDetailsTitle {
    return Intl.message(
      'Confirm payment receipt',
      name: 'receiptApprovalDetailsTitle',
      desc: '',
      args: [],
    );
  }

  /// `Confirmed amount`
  String get receiptApprovalAmount {
    return Intl.message(
      'Confirmed amount',
      name: 'receiptApprovalAmount',
      desc: '',
      args: [],
    );
  }

  /// `Actual amount received`
  String get actualAmountReceivedLabel {
    return Intl.message(
      'Actual amount received',
      name: 'actualAmountReceivedLabel',
      desc: '',
      args: [],
    );
  }

  /// `Currency`
  String get transactionCurrency {
    return Intl.message(
      'Currency',
      name: 'transactionCurrency',
      desc: '',
      args: [],
    );
  }

  /// `Transaction date and time`
  String get transactionTimestamp {
    return Intl.message(
      'Transaction date and time',
      name: 'transactionTimestamp',
      desc: '',
      args: [],
    );
  }

  /// `External transaction reference`
  String get externalTransactionReference {
    return Intl.message(
      'External transaction reference',
      name: 'externalTransactionReference',
      desc: '',
      args: [],
    );
  }

  /// `Rejection reason`
  String get receiptRejectionReason {
    return Intl.message(
      'Rejection reason',
      name: 'receiptRejectionReason',
      desc: '',
      args: [],
    );
  }

  /// `This field is required.`
  String get requiredField {
    return Intl.message(
      'This field is required.',
      name: 'requiredField',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid date and time.`
  String get invalidTransactionTimestamp {
    return Intl.message(
      'Enter a valid date and time.',
      name: 'invalidTransactionTimestamp',
      desc: '',
      args: [],
    );
  }

  /// `Update InstaPay identifier`
  String get updateInstapayIdentifier {
    return Intl.message(
      'Update InstaPay identifier',
      name: 'updateInstapayIdentifier',
      desc: '',
      args: [],
    );
  }

  /// `Your InstaPay identifier`
  String get instapayIdentifierLabel {
    return Intl.message(
      'Your InstaPay identifier',
      name: 'instapayIdentifierLabel',
      desc: '',
      args: [],
    );
  }

  /// `InstaPay identifier updated.`
  String get instapayIdentifierSaved {
    return Intl.message(
      'InstaPay identifier updated.',
      name: 'instapayIdentifierSaved',
      desc: '',
      args: [],
    );
  }

  /// `Save`
  String get save {
    return Intl.message('Save', name: 'save', desc: '', args: []);
  }

  /// `Report a problem`
  String get raiseDispute {
    return Intl.message(
      'Report a problem',
      name: 'raiseDispute',
      desc: '',
      args: [],
    );
  }

  /// `Describe the problem`
  String get raiseDisputeReason {
    return Intl.message(
      'Describe the problem',
      name: 'raiseDisputeReason',
      desc: '',
      args: [],
    );
  }

  /// `Report a booking problem`
  String get disputeDialogTitle {
    return Intl.message(
      'Report a booking problem',
      name: 'disputeDialogTitle',
      desc: '',
      args: [],
    );
  }

  /// `Your report was submitted.`
  String get disputeSubmitted {
    return Intl.message(
      'Your report was submitted.',
      name: 'disputeSubmitted',
      desc: '',
      args: [],
    );
  }

  /// `Enter a reason before submitting.`
  String get disputeRequired {
    return Intl.message(
      'Enter a reason before submitting.',
      name: 'disputeRequired',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid amount.`
  String get invalidAmountNumber {
    return Intl.message(
      'Enter a valid amount.',
      name: 'invalidAmountNumber',
      desc: '',
      args: [],
    );
  }

  /// `Manual review`
  String get adminManualReviewTab {
    return Intl.message(
      'Manual review',
      name: 'adminManualReviewTab',
      desc: '',
      args: [],
    );
  }

  /// `There are no payments waiting for manual review.`
  String get adminManualReviewEmpty {
    return Intl.message(
      'There are no payments waiting for manual review.',
      name: 'adminManualReviewEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Manage property`
  String get manageHostPropertyTitle {
    return Intl.message(
      'Manage property',
      name: 'manageHostPropertyTitle',
      desc: '',
      args: [],
    );
  }

  /// `Details`
  String get editPropertyTab {
    return Intl.message('Details', name: 'editPropertyTab', desc: '', args: []);
  }

  /// `Images`
  String get managePropertyImagesTab {
    return Intl.message(
      'Images',
      name: 'managePropertyImagesTab',
      desc: '',
      args: [],
    );
  }

  /// `Availability`
  String get manageAvailabilityTab {
    return Intl.message(
      'Availability',
      name: 'manageAvailabilityTab',
      desc: '',
      args: [],
    );
  }

  /// `Property details updated.`
  String get propertyUpdated {
    return Intl.message(
      'Property details updated.',
      name: 'propertyUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Property image deleted.`
  String get propertyImageDeleted {
    return Intl.message(
      'Property image deleted.',
      name: 'propertyImageDeleted',
      desc: '',
      args: [],
    );
  }

  /// `Cover image updated.`
  String get propertyCoverUpdated {
    return Intl.message(
      'Cover image updated.',
      name: 'propertyCoverUpdated',
      desc: '',
      args: [],
    );
  }

  /// `Property image order updated.`
  String get propertyImagesReordered {
    return Intl.message(
      'Property image order updated.',
      name: 'propertyImagesReordered',
      desc: '',
      args: [],
    );
  }

  /// `Property images uploaded.`
  String get propertyImagesUploaded {
    return Intl.message(
      'Property images uploaded.',
      name: 'propertyImagesUploaded',
      desc: '',
      args: [],
    );
  }

  /// `Property details could not be refreshed.`
  String get propertyDetailsRefreshError {
    return Intl.message(
      'Property details could not be refreshed.',
      name: 'propertyDetailsRefreshError',
      desc: '',
      args: [],
    );
  }

  /// `No amenities are available.`
  String get noAmenitiesAvailable {
    return Intl.message(
      'No amenities are available.',
      name: 'noAmenitiesAvailable',
      desc: '',
      args: [],
    );
  }

  /// `Save property changes`
  String get savePropertyChanges {
    return Intl.message(
      'Save property changes',
      name: 'savePropertyChanges',
      desc: '',
      args: [],
    );
  }

  /// `District (optional)`
  String get districtLabel {
    return Intl.message(
      'District (optional)',
      name: 'districtLabel',
      desc: '',
      args: [],
    );
  }

  /// `Street (optional)`
  String get streetLabel {
    return Intl.message(
      'Street (optional)',
      name: 'streetLabel',
      desc: '',
      args: [],
    );
  }

  /// `Building number (optional)`
  String get buildingNumberLabel {
    return Intl.message(
      'Building number (optional)',
      name: 'buildingNumberLabel',
      desc: '',
      args: [],
    );
  }

  /// `Set cover image`
  String get setPropertyCoverTitle {
    return Intl.message(
      'Set cover image',
      name: 'setPropertyCoverTitle',
      desc: '',
      args: [],
    );
  }

  /// `Set this image as the property's cover image?`
  String get setPropertyCoverConfirmation {
    return Intl.message(
      'Set this image as the property\'s cover image?',
      name: 'setPropertyCoverConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Set as cover`
  String get setCoverImage {
    return Intl.message(
      'Set as cover',
      name: 'setCoverImage',
      desc: '',
      args: [],
    );
  }

  /// `Cover photo`
  String get coverPhoto {
    return Intl.message('Cover photo', name: 'coverPhoto', desc: '', args: []);
  }

  /// `Choose the photo visitors will see as the property's main image.`
  String get propertyImageManagementHint {
    return Intl.message(
      'Choose the photo visitors will see as the property\'s main image.',
      name: 'propertyImageManagementHint',
      desc: '',
      args: [],
    );
  }

  /// `Drag photos using the handle to change their order.`
  String get propertyImageReorderHint {
    return Intl.message(
      'Drag photos using the handle to change their order.',
      name: 'propertyImageReorderHint',
      desc: '',
      args: [],
    );
  }

  /// `Move photo earlier`
  String get movePhotoEarlier {
    return Intl.message(
      'Move photo earlier',
      name: 'movePhotoEarlier',
      desc: '',
      args: [],
    );
  }

  /// `Move photo later`
  String get movePhotoLater {
    return Intl.message(
      'Move photo later',
      name: 'movePhotoLater',
      desc: '',
      args: [],
    );
  }

  /// `Photo {number}`
  String propertyImageNumber(int number) {
    return Intl.message(
      'Photo $number',
      name: 'propertyImageNumber',
      desc: '',
      args: [number],
    );
  }

  /// `No property photos have been added yet.`
  String get noPropertyImages {
    return Intl.message(
      'No property photos have been added yet.',
      name: 'noPropertyImages',
      desc: '',
      args: [],
    );
  }

  /// `Delete property image`
  String get deletePropertyImageTitle {
    return Intl.message(
      'Delete property image',
      name: 'deletePropertyImageTitle',
      desc: '',
      args: [],
    );
  }

  /// `This image will be permanently removed from the property.`
  String get deletePropertyImageConfirmation {
    return Intl.message(
      'This image will be permanently removed from the property.',
      name: 'deletePropertyImageConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Delete image`
  String get deletePropertyImage {
    return Intl.message(
      'Delete image',
      name: 'deletePropertyImage',
      desc: '',
      args: [],
    );
  }

  /// `Could not update the photo order. Refresh the list and try again.`
  String get invalidImageOrder {
    return Intl.message(
      'Could not update the photo order. Refresh the list and try again.',
      name: 'invalidImageOrder',
      desc: '',
      args: [],
    );
  }

  /// `One or more images do not belong to this property. Refresh the image list and try again.`
  String get propertyImageNotFound {
    return Intl.message(
      'One or more images do not belong to this property. Refresh the image list and try again.',
      name: 'propertyImageNotFound',
      desc: '',
      args: [],
    );
  }

  /// `Save image order`
  String get reorderPropertyImagesTitle {
    return Intl.message(
      'Save image order',
      name: 'reorderPropertyImagesTitle',
      desc: '',
      args: [],
    );
  }

  /// `Save the new order of these photos?`
  String get reorderPropertyImagesConfirmation {
    return Intl.message(
      'Save the new order of these photos?',
      name: 'reorderPropertyImagesConfirmation',
      desc: '',
      args: [],
    );
  }

  /// `Upload images`
  String get uploadPropertyImages {
    return Intl.message(
      'Upload images',
      name: 'uploadPropertyImages',
      desc: '',
      args: [],
    );
  }

  /// `Availability is read-only: the backend currently provides lookup only, with no availability update endpoint.`
  String get availabilityReadOnlyNote {
    return Intl.message(
      'Availability is read-only: the backend currently provides lookup only, with no availability update endpoint.',
      name: 'availabilityReadOnlyNote',
      desc: '',
      args: [],
    );
  }

  /// `Previous month`
  String get previousMonth {
    return Intl.message(
      'Previous month',
      name: 'previousMonth',
      desc: '',
      args: [],
    );
  }

  /// `Next month`
  String get nextMonth {
    return Intl.message('Next month', name: 'nextMonth', desc: '', args: []);
  }

  /// `Availability could not be loaded.`
  String get availabilityLoadError {
    return Intl.message(
      'Availability could not be loaded.',
      name: 'availabilityLoadError',
      desc: '',
      args: [],
    );
  }

  /// `The backend returned no availability data for this month.`
  String get availabilityEmpty {
    return Intl.message(
      'The backend returned no availability data for this month.',
      name: 'availabilityEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Booking status`
  String get hostBookingStatusLabel {
    return Intl.message(
      'Booking status',
      name: 'hostBookingStatusLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter the exact status to filter by`
  String get hostBookingStatusHint {
    return Intl.message(
      'Enter the exact status to filter by',
      name: 'hostBookingStatusHint',
      desc: '',
      args: [],
    );
  }

  /// `Apply status filter`
  String get applyStatusFilter {
    return Intl.message(
      'Apply status filter',
      name: 'applyStatusFilter',
      desc: '',
      args: [],
    );
  }

  /// `Clear filter`
  String get clearStatusFilter {
    return Intl.message(
      'Clear filter',
      name: 'clearStatusFilter',
      desc: '',
      args: [],
    );
  }

  /// `No booking requests match this status.`
  String get noHostBookingsForFilter {
    return Intl.message(
      'No booking requests match this status.',
      name: 'noHostBookingsForFilter',
      desc: '',
      args: [],
    );
  }

  /// `Dashboard statistics`
  String get adminDashboardTitle {
    return Intl.message(
      'Dashboard statistics',
      name: 'adminDashboardTitle',
      desc: '',
      args: [],
    );
  }

  /// `The backend returned no dashboard statistics.`
  String get dashboardStatsEmpty {
    return Intl.message(
      'The backend returned no dashboard statistics.',
      name: 'dashboardStatsEmpty',
      desc: '',
      args: [],
    );
  }

  /// `Refresh`
  String get refresh {
    return Intl.message('Refresh', name: 'refresh', desc: '', args: []);
  }

  /// `Financial queue`
  String get adminFinancialQueueTitle {
    return Intl.message(
      'Financial queue',
      name: 'adminFinancialQueueTitle',
      desc: '',
      args: [],
    );
  }

  /// `The backend returned no financial queue data.`
  String get adminFinancialQueueEmpty {
    return Intl.message(
      'The backend returned no financial queue data.',
      name: 'adminFinancialQueueEmpty',
      desc: '',
      args: [],
    );
  }

  /// `The financial queue could not be loaded.`
  String get adminFinancialLoadError {
    return Intl.message(
      'The financial queue could not be loaded.',
      name: 'adminFinancialLoadError',
      desc: '',
      args: [],
    );
  }

  /// `Type (optional)`
  String get adminFinancialTypeFilter {
    return Intl.message(
      'Type (optional)',
      name: 'adminFinancialTypeFilter',
      desc: '',
      args: [],
    );
  }

  /// `Status (optional)`
  String get adminFinancialStatusFilter {
    return Intl.message(
      'Status (optional)',
      name: 'adminFinancialStatusFilter',
      desc: '',
      args: [],
    );
  }

  /// `Apply filters`
  String get applyFinancialFilters {
    return Intl.message(
      'Apply filters',
      name: 'applyFinancialFilters',
      desc: '',
      args: [],
    );
  }

  /// `The backend does not document the queue response fields. Data is shown as returned; copy the exact resource ID into an action form.`
  String get financialQueueSchemaNote {
    return Intl.message(
      'The backend does not document the queue response fields. Data is shown as returned; copy the exact resource ID into an action form.',
      name: 'financialQueueSchemaNote',
      desc: '',
      args: [],
    );
  }

  /// `Execute payout`
  String get executePayout {
    return Intl.message(
      'Execute payout',
      name: 'executePayout',
      desc: '',
      args: [],
    );
  }

  /// `Execute refund`
  String get executeRefund {
    return Intl.message(
      'Execute refund',
      name: 'executeRefund',
      desc: '',
      args: [],
    );
  }

  /// `Resolve dispute`
  String get resolveDispute {
    return Intl.message(
      'Resolve dispute',
      name: 'resolveDispute',
      desc: '',
      args: [],
    );
  }

  /// `Payout or refund ID`
  String get financialResourceId {
    return Intl.message(
      'Payout or refund ID',
      name: 'financialResourceId',
      desc: '',
      args: [],
    );
  }

  /// `Dispute ID`
  String get disputeIdLabel {
    return Intl.message(
      'Dispute ID',
      name: 'disputeIdLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter a valid UUID.`
  String get invalidUuid {
    return Intl.message(
      'Enter a valid UUID.',
      name: 'invalidUuid',
      desc: '',
      args: [],
    );
  }

  /// `Resolution`
  String get disputeResolutionLabel {
    return Intl.message(
      'Resolution',
      name: 'disputeResolutionLabel',
      desc: '',
      args: [],
    );
  }

  /// `Resolution notes`
  String get disputeNotesLabel {
    return Intl.message(
      'Resolution notes',
      name: 'disputeNotesLabel',
      desc: '',
      args: [],
    );
  }

  /// `Amount (optional)`
  String get financialAmountOptionalLabel {
    return Intl.message(
      'Amount (optional)',
      name: 'financialAmountOptionalLabel',
      desc: '',
      args: [],
    );
  }

  /// `Enter an amount of at least 0.01, or leave it empty.`
  String get financialAmountInvalid {
    return Intl.message(
      'Enter an amount of at least 0.01, or leave it empty.',
      name: 'financialAmountInvalid',
      desc: '',
      args: [],
    );
  }

  /// `Recipient identifier`
  String get financialRecipientIdentifierLabel {
    return Intl.message(
      'Recipient identifier',
      name: 'financialRecipientIdentifierLabel',
      desc: '',
      args: [],
    );
  }

  /// `Choose transaction date and time`
  String get chooseTransactionTimestamp {
    return Intl.message(
      'Choose transaction date and time',
      name: 'chooseTransactionTimestamp',
      desc: '',
      args: [],
    );
  }

  /// `Choose the transaction date and time.`
  String get transactionTimestampRequired {
    return Intl.message(
      'Choose the transaction date and time.',
      name: 'transactionTimestampRequired',
      desc: '',
      args: [],
    );
  }

  /// `Select evidence file`
  String get selectEvidenceFile {
    return Intl.message(
      'Select evidence file',
      name: 'selectEvidenceFile',
      desc: '',
      args: [],
    );
  }

  /// `Select an evidence file before submitting.`
  String get evidenceFileRequired {
    return Intl.message(
      'Select an evidence file before submitting.',
      name: 'evidenceFileRequired',
      desc: '',
      args: [],
    );
  }

  /// `The evidence file could not be opened.`
  String get evidenceSelectionError {
    return Intl.message(
      'The evidence file could not be opened.',
      name: 'evidenceSelectionError',
      desc: '',
      args: [],
    );
  }

  /// `Confirm financial action`
  String get confirmFinancialActionTitle {
    return Intl.message(
      'Confirm financial action',
      name: 'confirmFinancialActionTitle',
      desc: '',
      args: [],
    );
  }

  /// `Are you sure you want to {action}? This request will be sent to the backend.`
  String confirmFinancialActionMessage(Object action) {
    return Intl.message(
      'Are you sure you want to $action? This request will be sent to the backend.',
      name: 'confirmFinancialActionMessage',
      desc: '',
      args: [action],
    );
  }

  /// `The financial action completed successfully.`
  String get financialActionSucceeded {
    return Intl.message(
      'The financial action completed successfully.',
      name: 'financialActionSucceeded',
      desc: '',
      args: [],
    );
  }

  /// `Confirm`
  String get confirm {
    return Intl.message('Confirm', name: 'confirm', desc: '', args: []);
  }

  /// `Existing amenity IDs were not returned; amenities are left unchanged.`
  String get propertyAmenitiesNotReturned {
    return Intl.message(
      'Existing amenity IDs were not returned; amenities are left unchanged.',
      name: 'propertyAmenitiesNotReturned',
      desc: '',
      args: [],
    );
  }
}

class AppLocalizationDelegate extends LocalizationsDelegate<S> {
  const AppLocalizationDelegate();

  List<Locale> get supportedLocales {
    return const <Locale>[
      Locale.fromSubtags(languageCode: 'en'),
      Locale.fromSubtags(languageCode: 'ar'),
    ];
  }

  @override
  bool isSupported(Locale locale) => _isSupported(locale);
  @override
  Future<S> load(Locale locale) => S.load(locale);
  @override
  bool shouldReload(AppLocalizationDelegate old) => false;

  bool _isSupported(Locale locale) {
    for (var supportedLocale in supportedLocales) {
      if (supportedLocale.languageCode == locale.languageCode) {
        return true;
      }
    }
    return false;
  }
}
