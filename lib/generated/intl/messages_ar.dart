// DO NOT EDIT. This is code generated via package:intl/generate_localized.dart
// This is a library that provides messages for a ar locale. All the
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
  String get localeName => 'ar';

  static String m0(seconds) =>
      "طلبات كثيرة جدًا. يُرجى الانتظار ${seconds} ثانية قبل المحاولة مرة أخرى.";

  static String m1(count) =>
      "${Intl.plural(count, zero: 'لا توجد ليالٍ', one: 'ليلة واحدة', two: 'ليلتان', few: '${count} ليالٍ', many: '${count} ليلة', other: '${count} ليلة')}";

  static String m2(action) =>
      "هل تريد المتابعة في ${action}؟ سيُرسل هذا الطلب إلى الخادم.";

  static String m3(count) =>
      "${Intl.plural(count, one: 'ضيف واحد', two: 'ضيفان', few: '${count} ضيوف', many: '${count} ضيفًا', other: '${count} ضيف')}";

  static String m4(status, paymentStatus) =>
      "حالة الحجز: ${status}. حالة الدفع: ${paymentStatus}.";

  static String m5(count) =>
      "${Intl.plural(count, zero: 'لا توجد محاولات متبقية', one: 'تبقت محاولة واحدة للإيصال', two: 'تبقت محاولتان للإيصال', few: 'تبقت ${count} محاولات للإيصال', many: 'تبقت ${count} محاولة للإيصال', other: 'تبقت ${count} محاولة للإيصال')}";

  static String m6(count) =>
      "${Intl.plural(count, zero: 'لا يستقبل ضيوفًا', one: 'يتسع لضيف واحد', two: 'يتسع لضيفين', few: 'يتسع لـ ${count} ضيوف', many: 'يتسع لـ ${count} ضيفًا', other: 'يتسع لـ ${count} ضيف')}";

  static String m7(number) => "الصورة ${number}";

  final messages = _notInlinedMessages(_notInlinedMessages);
  static Map<String, Function> _notInlinedMessages(_) => <String, Function>{
    "MyAccount": MessageLookupByLibrary.simpleMessage("حسابي"),
    "acceptBooking": MessageLookupByLibrary.simpleMessage("قبول"),
    "acceptBookingConfirmation": MessageLookupByLibrary.simpleMessage(
      "اجتاز هذا الحجز مراجعة الدفع من المسؤول. سيؤكد قبوله الحجز.",
    ),
    "acceptBookingTitle": MessageLookupByLibrary.simpleMessage(
      "هل تريد قبول طلب الحجز؟",
    ),
    "accountDeletionBlockedByBookings": MessageLookupByLibrary.simpleMessage(
      "لا يمكنك حذف حسابك أثناء وجود حجوزات نشطة أو قادمة بصفتك ضيفًا أو مضيفًا.",
    ),
    "accountDeletionCleanupFailed": MessageLookupByLibrary.simpleMessage(
      "تم حذف حسابك، لكن تعذّر مسح بيانات تسجيل الدخول المحفوظة بالكامل. تم حظر جلسة التطبيق الحالية.",
    ),
    "accountType": MessageLookupByLibrary.simpleMessage("نوع الحساب"),
    "accountWaiting": MessageLookupByLibrary.simpleMessage(
      "مرحبًا بك في إيجيبتو",
    ),
    "accountWelcomeText": MessageLookupByLibrary.simpleMessage(
      "سجّل الدخول لإدارة حجوزاتك ومضيفيك وملفك الشخصي.",
    ),
    "actualAmountReceivedLabel": MessageLookupByLibrary.simpleMessage(
      "المبلغ المستلم فعليًا",
    ),
    "addPhoneNumber": MessageLookupByLibrary.simpleMessage("أضف رقم هاتف"),
    "addPropertyTitle": MessageLookupByLibrary.simpleMessage("إضافة عقار"),
    "addPropertyUnauthorized": MessageLookupByLibrary.simpleMessage(
      "إضافة العقارات متاحة لحسابات المُضيف فقط.",
    ),
    "addToFavorites": MessageLookupByLibrary.simpleMessage("أضف إلى المفضلة"),
    "addressLabel": MessageLookupByLibrary.simpleMessage("العنوان"),
    "adminActionError": MessageLookupByLibrary.simpleMessage(
      "تعذر إكمال الطلب. سيظل ظاهرًا ضمن قائمة الانتظار.",
    ),
    "adminApprove": MessageLookupByLibrary.simpleMessage("موافقة"),
    "adminApproveConfirmation": MessageLookupByLibrary.simpleMessage(
      "هل تريد الموافقة على هذا الطلب؟",
    ),
    "adminApproveSuccess": MessageLookupByLibrary.simpleMessage(
      "تمت الموافقة على الطلب.",
    ),
    "adminBookingDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "تفاصيل الحجز",
    ),
    "adminBookingGuestLabel": MessageLookupByLibrary.simpleMessage("الضيف"),
    "adminBookingPaymentRejectionLabel": MessageLookupByLibrary.simpleMessage(
      "سبب رفض الدفع",
    ),
    "adminBookingPaymentWindowLabel": MessageLookupByLibrary.simpleMessage(
      "انتهاء نافذة الدفع",
    ),
    "adminBookingReceiptAttemptsLabel": MessageLookupByLibrary.simpleMessage(
      "محاولات إيصال الدفع",
    ),
    "adminBookingStatusLabel": MessageLookupByLibrary.simpleMessage(
      "حالة الحجز",
    ),
    "adminBookingsEmpty": MessageLookupByLibrary.simpleMessage(
      "لا توجد حجوزات.",
    ),
    "adminBookingsLoadError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل الحجوزات. حاول مرة أخرى.",
    ),
    "adminBookingsTab": MessageLookupByLibrary.simpleMessage("الحجوزات"),
    "adminBookingsTitle": MessageLookupByLibrary.simpleMessage("الحجوزات"),
    "adminConflictError": MessageLookupByLibrary.simpleMessage(
      "تم تغيير حالة هذا الدفع بالفعل. حدّث قائمة الانتظار ثم حاول مرة أخرى.",
    ),
    "adminDashboardTitle": MessageLookupByLibrary.simpleMessage(
      "إحصاءات لوحة الإدارة",
    ),
    "adminDetailsError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل التفاصيل. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "adminDocumentMissing": MessageLookupByLibrary.simpleMessage(
      "لم يتم تقديم هذا المستند.",
    ),
    "adminFinancialLoadError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل قائمة العمليات المالية.",
    ),
    "adminFinancialQueueEmpty": MessageLookupByLibrary.simpleMessage(
      "لم يُرجع الخادم بيانات لقائمة العمليات المالية.",
    ),
    "adminFinancialQueueTitle": MessageLookupByLibrary.simpleMessage(
      "قائمة العمليات المالية",
    ),
    "adminFinancialStatusFilter": MessageLookupByLibrary.simpleMessage(
      "الحالة (اختياري)",
    ),
    "adminFinancialTypeFilter": MessageLookupByLibrary.simpleMessage(
      "النوع (اختياري)",
    ),
    "adminGuestEmailLabel": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني للضيف",
    ),
    "adminIdentityTab": MessageLookupByLibrary.simpleMessage("الهوية"),
    "adminIdentityTitle": MessageLookupByLibrary.simpleMessage(
      "طلبات التحقق المعلقة",
    ),
    "adminImageLoadError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل الصورة. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "adminInvalidImageUrl": MessageLookupByLibrary.simpleMessage(
      "أعاد الخادم عنوانًا غير صالح لصورة الإيصال.",
    ),
    "adminLoadError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل طلبات المراجعة. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "adminManualReviewEmpty": MessageLookupByLibrary.simpleMessage(
      "لا توجد مدفوعات بانتظار المراجعة اليدوية.",
    ),
    "adminManualReviewTab": MessageLookupByLibrary.simpleMessage(
      "المراجعة اليدوية",
    ),
    "adminNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذر الاتصال بالخادم. تحقق من اتصالك ثم أعد المحاولة.",
    ),
    "adminNoIdentityRequests": MessageLookupByLibrary.simpleMessage(
      "لا توجد طلبات تحقق معلقة.",
    ),
    "adminNoPendingPayments": MessageLookupByLibrary.simpleMessage(
      "لا توجد إيصالات دفع بانتظار المراجعة.",
    ),
    "adminNoPendingProperties": MessageLookupByLibrary.simpleMessage(
      "لا توجد عقارات معلقة.",
    ),
    "adminNotFoundError": MessageLookupByLibrary.simpleMessage(
      "تعذر العثور على هذا الدفع أو الإيصال.",
    ),
    "adminPaymentReviewTitle": MessageLookupByLibrary.simpleMessage(
      "مراجعة الدفع",
    ),
    "adminPaymentStatusLabel": MessageLookupByLibrary.simpleMessage(
      "حالة الدفع",
    ),
    "adminPendingPaymentsTab": MessageLookupByLibrary.simpleMessage(
      "المدفوعات",
    ),
    "adminPendingPropertiesTab": MessageLookupByLibrary.simpleMessage(
      "العقارات المعلقة",
    ),
    "adminProfileTab": MessageLookupByLibrary.simpleMessage("الملف الشخصي"),
    "adminPropertiesTitle": MessageLookupByLibrary.simpleMessage(
      "العقارات المعلقة",
    ),
    "adminPropertyLabel": MessageLookupByLibrary.simpleMessage("العقار"),
    "adminReference": MessageLookupByLibrary.simpleMessage("المعرّف"),
    "adminReject": MessageLookupByLibrary.simpleMessage("رفض"),
    "adminRejectConfirmation": MessageLookupByLibrary.simpleMessage(
      "هل تريد رفض هذا الطلب؟",
    ),
    "adminRejectSuccess": MessageLookupByLibrary.simpleMessage("تم رفض الطلب."),
    "adminReviewDetails": MessageLookupByLibrary.simpleMessage(
      "مراجعة التفاصيل",
    ),
    "adminRole": MessageLookupByLibrary.simpleMessage("مسؤول"),
    "adminServerError": MessageLookupByLibrary.simpleMessage(
      "خدمة مراجعة المدفوعات غير متاحة مؤقتًا. حاول مرة أخرى.",
    ),
    "adminSessionExpired": MessageLookupByLibrary.simpleMessage(
      "انتهت صلاحية جلسة المسؤول. سجّل الدخول مجددًا ثم حاول مرة أخرى.",
    ),
    "adminStatusLabel": MessageLookupByLibrary.simpleMessage("الحالة"),
    "adminSubmittedAt": MessageLookupByLibrary.simpleMessage("تاريخ الإرسال"),
    "adminUnauthorized": MessageLookupByLibrary.simpleMessage(
      "حسابك غير مخول لاستخدام أدوات المسؤول.",
    ),
    "adminUnsupportedReceiptFormat": MessageLookupByLibrary.simpleMessage(
      "لا يمكن معاينة تنسيق الإيصال هذا داخل التطبيق.",
    ),
    "adminValidationError": MessageLookupByLibrary.simpleMessage(
      "رفض الخادم هذا القرار. حدّث تفاصيل الدفع ثم حاول مرة أخرى.",
    ),
    "alreadyHaveAccount": MessageLookupByLibrary.simpleMessage(
      "هل لديك حساب بالفعل؟",
    ),
    "amenitiesLabel": MessageLookupByLibrary.simpleMessage("المرافق"),
    "amenitiesLoadError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل المرافق.",
    ),
    "anyGuests": MessageLookupByLibrary.simpleMessage("أي عدد"),
    "apiNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذر الاتصال بالإنترنت، حاول مرة أخرى.",
    ),
    "apiRateLimited": m0,
    "apiServerError": MessageLookupByLibrary.simpleMessage(
      "الخدمة غير متاحة مؤقتًا. يُرجى المحاولة لاحقًا.",
    ),
    "apiTimeoutError": MessageLookupByLibrary.simpleMessage(
      "انتهت مهلة الطلب. يُرجى المحاولة مرة أخرى.",
    ),
    "apiUnknownError": MessageLookupByLibrary.simpleMessage(
      "تعذر إكمال الطلب. يُرجى المحاولة مرة أخرى.",
    ),
    "applyFilters": MessageLookupByLibrary.simpleMessage("تطبيق الفلاتر"),
    "applyFinancialFilters": MessageLookupByLibrary.simpleMessage(
      "تطبيق التصفية",
    ),
    "applyStatusFilter": MessageLookupByLibrary.simpleMessage(
      "تطبيق تصفية الحالة",
    ),
    "availabilityEmpty": MessageLookupByLibrary.simpleMessage(
      "لم يُرجع الخادم بيانات إتاحة لهذا الشهر.",
    ),
    "availabilityLoadError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل بيانات الإتاحة.",
    ),
    "availabilityReadOnlyNote": MessageLookupByLibrary.simpleMessage(
      "الإتاحة للعرض فقط؛ توفر الواجهة الخلفية الاستعلام دون نقطة لتعديل الإتاحة.",
    ),
    "awaitingHostDecision": MessageLookupByLibrary.simpleMessage(
      "حجزك بانتظار الدفع.",
    ),
    "back": MessageLookupByLibrary.simpleMessage("رجوع"),
    "bathroomsLabel": MessageLookupByLibrary.simpleMessage("الحمامات"),
    "becomeHost": MessageLookupByLibrary.simpleMessage("كن مُضيفًا"),
    "becomeHostConfirmation": MessageLookupByLibrary.simpleMessage(
      "سيتم تفعيل حسابك لاستضافة العقارات.",
    ),
    "becomeHostTitle": MessageLookupByLibrary.simpleMessage(
      "هل تريد أن تصبح مُضيفًا؟",
    ),
    "bedsLabel": MessageLookupByLibrary.simpleMessage("الأسرّة"),
    "bookingAwaitingPayment": MessageLookupByLibrary.simpleMessage(
      "بانتظار الدفع",
    ),
    "bookingCancelled": MessageLookupByLibrary.simpleMessage("ملغي"),
    "bookingCheckInPast": MessageLookupByLibrary.simpleMessage(
      "لا يمكن أن يكون تسجيل الوصول قبل اليوم.",
    ),
    "bookingConfirmationTitle": MessageLookupByLibrary.simpleMessage(
      "طلب الحجز",
    ),
    "bookingConfirmed": MessageLookupByLibrary.simpleMessage("مؤكد"),
    "bookingCreatedAt": MessageLookupByLibrary.simpleMessage("تاريخ الطلب"),
    "bookingCreatedMessage": MessageLookupByLibrary.simpleMessage(
      "تم إنشاء الحجز. يجب إتمام الدفع قبل إرساله للمراجعة.",
    ),
    "bookingDatesLabel": MessageLookupByLibrary.simpleMessage(
      "اختر مدة الإقامة",
    ),
    "bookingDatesUnavailable": MessageLookupByLibrary.simpleMessage(
      "لم تعد هذه التواريخ متاحة. اختر مدة أخرى.",
    ),
    "bookingDecidedAt": MessageLookupByLibrary.simpleMessage("تاريخ القرار"),
    "bookingDetailsTitle": MessageLookupByLibrary.simpleMessage("تفاصيل الحجز"),
    "bookingExpired": MessageLookupByLibrary.simpleMessage("منتهي الصلاحية"),
    "bookingExpiresAt": MessageLookupByLibrary.simpleMessage(
      "انتهاء صلاحية الطلب",
    ),
    "bookingGenericError": MessageLookupByLibrary.simpleMessage(
      "تعذر إكمال طلب الحجز. حاول مرة أخرى.",
    ),
    "bookingNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذر الاتصال. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "bookingNights": m1,
    "bookingNightsLabel": MessageLookupByLibrary.simpleMessage("عدد الليالي"),
    "bookingNotFound": MessageLookupByLibrary.simpleMessage(
      "تعذر العثور على هذا الحجز.",
    ),
    "bookingPaymentFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر إتمام حجز مبلغ الدفع. حاول مرة أخرى.",
    ),
    "bookingPaymentRejectionReason": MessageLookupByLibrary.simpleMessage(
      "سبب رفض الإيصال",
    ),
    "bookingPending": MessageLookupByLibrary.simpleMessage("قيد الانتظار"),
    "bookingPendingPaymentReview": MessageLookupByLibrary.simpleMessage(
      "إيصال الدفع قيد المراجعة",
    ),
    "bookingReferenceLabel": MessageLookupByLibrary.simpleMessage("مرجع الحجز"),
    "bookingRejected": MessageLookupByLibrary.simpleMessage("مرفوض"),
    "bookingRejectionReason": MessageLookupByLibrary.simpleMessage(
      "سبب رفض الحجز",
    ),
    "bookingServerError": MessageLookupByLibrary.simpleMessage(
      "خدمة الحجز غير متاحة مؤقتًا. حاول مرة أخرى لاحقًا.",
    ),
    "bookingStateNoLongerValid": MessageLookupByLibrary.simpleMessage(
      "لم يعد طلب الحجز متاحًا لاتخاذ قرار بشأنه.",
    ),
    "bookingStatusLabel": MessageLookupByLibrary.simpleMessage("حالة الحجز"),
    "bookingStayLengthInvalid": MessageLookupByLibrary.simpleMessage(
      "اختر إقامة من ليلة واحدة إلى 30 ليلة.",
    ),
    "bookingUnauthorized": MessageLookupByLibrary.simpleMessage(
      "لا تملك صلاحية عرض هذا الحجز.",
    ),
    "bookingValidationFailed": MessageLookupByLibrary.simpleMessage(
      "تعذر قبول بيانات الحجز. راجع التواريخ وحاول مجددًا.",
    ),
    "buildingNumberLabel": MessageLookupByLibrary.simpleMessage(
      "رقم المبنى (اختياري)",
    ),
    "cancel": MessageLookupByLibrary.simpleMessage("إلغاء"),
    "cancelLocationSelection": MessageLookupByLibrary.simpleMessage(
      "إلغاء تحديد الموقع",
    ),
    "cannotBookOwnProperty": MessageLookupByLibrary.simpleMessage(
      "لا يمكنك حجز عقارك الخاص.",
    ),
    "changePassword": MessageLookupByLibrary.simpleMessage("تغيير كلمة المرور"),
    "changePasswordDescription": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة المرور الحالية واختر كلمة مرور جديدة.",
    ),
    "changePasswordGenericError": MessageLookupByLibrary.simpleMessage(
      "تعذّر تغيير كلمة المرور. يُرجى المحاولة مرة أخرى.",
    ),
    "changePasswordNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذّر الاتصال. تحقّق من اتصالك وحاول مرة أخرى.",
    ),
    "changePasswordServerError": MessageLookupByLibrary.simpleMessage(
      "الخدمة غير متاحة مؤقتًا. حاول مرة أخرى لاحقًا.",
    ),
    "changePasswordSuccess": MessageLookupByLibrary.simpleMessage(
      "تم تغيير كلمة المرور بنجاح.",
    ),
    "changePasswordValidationError": MessageLookupByLibrary.simpleMessage(
      "لم يتم قبول تغيير كلمة المرور. تحقّق من كلمة المرور وحاول مرة أخرى.",
    ),
    "checkInDate": MessageLookupByLibrary.simpleMessage("تسجيل الوصول"),
    "checkOtp": MessageLookupByLibrary.simpleMessage(
      "تحقق من الرسالة المرسلة إلى بريدك الإلكتروني",
    ),
    "checkOutDate": MessageLookupByLibrary.simpleMessage("تسجيل المغادرة"),
    "choosePropertyImages": MessageLookupByLibrary.simpleMessage(
      "اختيار الصور",
    ),
    "choosePropertyLocationOnMap": MessageLookupByLibrary.simpleMessage(
      "لا، سأحدد موقع العقار على الخريطة",
    ),
    "chooseTransactionTimestamp": MessageLookupByLibrary.simpleMessage(
      "اختيار تاريخ ووقت المعاملة",
    ),
    "chooseYourRole": MessageLookupByLibrary.simpleMessage("اختر دورك"),
    "cityFieldHint": MessageLookupByLibrary.simpleMessage(
      "اختر مدينة أو أدخل اسمها",
    ),
    "cityLabel": MessageLookupByLibrary.simpleMessage("المدينة"),
    "clearFilters": MessageLookupByLibrary.simpleMessage("مسح الفلاتر والبحث"),
    "clearStatusFilter": MessageLookupByLibrary.simpleMessage("مسح التصفية"),
    "closeImageViewer": MessageLookupByLibrary.simpleMessage(
      "إغلاق عارض الصور",
    ),
    "comingSoon": MessageLookupByLibrary.simpleMessage("قريبًا"),
    "completeIdentityVerification": MessageLookupByLibrary.simpleMessage(
      "أكمل التحقق من الهوية",
    ),
    "completePayment": MessageLookupByLibrary.simpleMessage("إتمام الدفع"),
    "confirm": MessageLookupByLibrary.simpleMessage("تأكيد"),
    "confirmBooking": MessageLookupByLibrary.simpleMessage("تأكيد الطلب"),
    "confirmBookingTitle": MessageLookupByLibrary.simpleMessage(
      "راجع طلب الحجز",
    ),
    "confirmFinancialActionMessage": m2,
    "confirmFinancialActionTitle": MessageLookupByLibrary.simpleMessage(
      "تأكيد الإجراء المالي",
    ),
    "confirmNewPassword": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة المرور الجديدة",
    ),
    "confirmPassword": MessageLookupByLibrary.simpleMessage(
      "تأكيد كلمة المرور",
    ),
    "confirmPropertyLocation": MessageLookupByLibrary.simpleMessage(
      "تأكيد الموقع",
    ),
    "continueButton": MessageLookupByLibrary.simpleMessage("متابعة"),
    "continueLabel": MessageLookupByLibrary.simpleMessage("متابعة"),
    "copyInstapayAddress": MessageLookupByLibrary.simpleMessage(
      "نسخ عنوان إنستاباي",
    ),
    "countryLabel": MessageLookupByLibrary.simpleMessage("الدولة"),
    "coverPhoto": MessageLookupByLibrary.simpleMessage("صورة الغلاف"),
    "createAccount": MessageLookupByLibrary.simpleMessage("إنشاء حساب"),
    "currentPassword": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور الحالية",
    ),
    "currentPropertyLocationLoading": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحديد موقعك الحالي…",
    ),
    "currentPropertyLocationSelected": MessageLookupByLibrary.simpleMessage(
      "تم اختيار موقعك الحالي للعقار.",
    ),
    "currentPropertyLocationUnavailable": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديد موقعك الحالي. تحقق من خدمات الموقع وحاول مرة أخرى.",
    ),
    "dashboardStatsEmpty": MessageLookupByLibrary.simpleMessage(
      "لم يُرجع الخادم إحصاءات للوحة الإدارة.",
    ),
    "datesLabel": MessageLookupByLibrary.simpleMessage("تواريخ الإقامة"),
    "decreaseGuests": MessageLookupByLibrary.simpleMessage("تقليل عدد الضيوف"),
    "deleteAccount": MessageLookupByLibrary.simpleMessage("حذف الحساب"),
    "deleteAccountConfirmationMessage": MessageLookupByLibrary.simpleMessage(
      "حذف حسابك نهائي. ستتم إزالة بياناتك الشخصية ولن تتمكن من تسجيل الدخول مرة أخرى.",
    ),
    "deleteAccountFailure": MessageLookupByLibrary.simpleMessage(
      "تعذّر حذف الحساب. يُرجى المحاولة مرة أخرى.",
    ),
    "deleteAccountFinalConfirmationMessage":
        MessageLookupByLibrary.simpleMessage(
          "لا يمكن التراجع عن هذا الإجراء. هل تريد حذف حسابك الآن؟",
        ),
    "deleteAccountFinalConfirmationTitle": MessageLookupByLibrary.simpleMessage(
      "تأكيد الحذف النهائي",
    ),
    "deletePropertyImage": MessageLookupByLibrary.simpleMessage("حذف الصورة"),
    "deletePropertyImageConfirmation": MessageLookupByLibrary.simpleMessage(
      "ستُحذف هذه الصورة نهائيًا من العقار.",
    ),
    "deletePropertyImageTitle": MessageLookupByLibrary.simpleMessage(
      "حذف صورة العقار",
    ),
    "detailedPropertyAddressLabel": MessageLookupByLibrary.simpleMessage(
      "عنوان العقار بالتفصيل",
    ),
    "disputeDialogTitle": MessageLookupByLibrary.simpleMessage(
      "الإبلاغ عن مشكلة في الحجز",
    ),
    "disputeIdLabel": MessageLookupByLibrary.simpleMessage("معرّف النزاع"),
    "disputeNotesLabel": MessageLookupByLibrary.simpleMessage("ملاحظات القرار"),
    "disputeRequired": MessageLookupByLibrary.simpleMessage(
      "أدخل سببًا قبل الإرسال.",
    ),
    "disputeResolutionLabel": MessageLookupByLibrary.simpleMessage("القرار"),
    "disputeSubmitted": MessageLookupByLibrary.simpleMessage("تم إرسال بلاغك."),
    "districtLabel": MessageLookupByLibrary.simpleMessage("الحي (اختياري)"),
    "done": MessageLookupByLibrary.simpleMessage("تم"),
    "dontHaveAccount": MessageLookupByLibrary.simpleMessage("ليس لديك حساب؟"),
    "duplicateRequestError": MessageLookupByLibrary.simpleMessage(
      "تم إرسال هذا الطلب بالفعل أو لم يعد صالحًا.",
    ),
    "editPhoneDescription": MessageLookupByLibrary.simpleMessage(
      "أضف رقم هاتفك لحفظ بيانات حسابك وتحديثها.",
    ),
    "editPhoneNumber": MessageLookupByLibrary.simpleMessage("تعديل رقم الهاتف"),
    "editPhoneTitle": MessageLookupByLibrary.simpleMessage("رقم هاتفك"),
    "editPropertyTab": MessageLookupByLibrary.simpleMessage("التفاصيل"),
    "egp": MessageLookupByLibrary.simpleMessage("جنيه مصري"),
    "egyptMobileHint": MessageLookupByLibrary.simpleMessage(
      "أدخل رقم هاتف محمول مصريًا، مع أو بدون ‎+20.",
    ),
    "email": MessageLookupByLibrary.simpleMessage("البريد الإلكتروني"),
    "emailAlreadyRegistered": MessageLookupByLibrary.simpleMessage(
      "هذا البريد الإلكتروني مسجل بالفعل.",
    ),
    "emailNotVerified": MessageLookupByLibrary.simpleMessage(
      "بريدك الإلكتروني غير مُتحقق منه. تحقّق منه للمتابعة.",
    ),
    "emailRequired": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني.",
    ),
    "enterData": MessageLookupByLibrary.simpleMessage("أدخل بياناتك للمتابعة"),
    "enterVerficationCode": MessageLookupByLibrary.simpleMessage(
      "أدخل رمز التأكيد",
    ),
    "evidenceFileRequired": MessageLookupByLibrary.simpleMessage(
      "اختر ملف إثبات قبل الإرسال.",
    ),
    "evidenceSelectionError": MessageLookupByLibrary.simpleMessage(
      "تعذر فتح ملف الإثبات.",
    ),
    "executePayout": MessageLookupByLibrary.simpleMessage("تنفيذ دفعة"),
    "executeRefund": MessageLookupByLibrary.simpleMessage("تنفيذ استرداد"),
    "expiredSessionError": MessageLookupByLibrary.simpleMessage(
      "انتهت صلاحية جلستك. يُرجى تسجيل الدخول مرة أخرى.",
    ),
    "expiredVerificationCode": MessageLookupByLibrary.simpleMessage(
      "انتهت صلاحية رمز التحقق. اطلب رمزًا جديدًا.",
    ),
    "explore": MessageLookupByLibrary.simpleMessage("إكتشف"),
    "externalPaymentDoesNotConfirm": MessageLookupByLibrary.simpleMessage(
      "فتح إنستاباي لا يؤكد إتمام عملية الدفع.",
    ),
    "externalTransactionReference": MessageLookupByLibrary.simpleMessage(
      "مرجع المعاملة الخارجي",
    ),
    "fieldRequired": MessageLookupByLibrary.simpleMessage("هذا الحقل مطلوب."),
    "filters": MessageLookupByLibrary.simpleMessage("الفلاتر"),
    "financialActionSucceeded": MessageLookupByLibrary.simpleMessage(
      "تم تنفيذ الإجراء المالي بنجاح.",
    ),
    "financialAmountInvalid": MessageLookupByLibrary.simpleMessage(
      "أدخل مبلغًا لا يقل عن 0.01 أو اترك الحقل فارغًا.",
    ),
    "financialAmountOptionalLabel": MessageLookupByLibrary.simpleMessage(
      "المبلغ (اختياري)",
    ),
    "financialQueueSchemaNote": MessageLookupByLibrary.simpleMessage(
      "لا يوثق الخادم حقول استجابة القائمة. تُعرض البيانات كما وردت؛ انسخ المعرّف كما هو إلى نموذج الإجراء.",
    ),
    "financialRecipientIdentifierLabel": MessageLookupByLibrary.simpleMessage(
      "معرّف المستلم",
    ),
    "financialResourceId": MessageLookupByLibrary.simpleMessage(
      "معرّف الدفعة أو الاسترداد",
    ),
    "financialSnapshotTitle": MessageLookupByLibrary.simpleMessage(
      "الملخص المالي للحجز",
    ),
    "firstName": MessageLookupByLibrary.simpleMessage("الاسم الأول"),
    "forbiddenRequestError": MessageLookupByLibrary.simpleMessage(
      "ليس لديك صلاحية لتنفيذ هذا الإجراء.",
    ),
    "forgotPassword": MessageLookupByLibrary.simpleMessage("نسيت كلمة المرور؟"),
    "forgotPasswordDescription": MessageLookupByLibrary.simpleMessage(
      "أدخل بريدك الإلكتروني وسنرسل إليك رمزًا لإعادة تعيين كلمة المرور.",
    ),
    "forgotPasswordGenericError": MessageLookupByLibrary.simpleMessage(
      "تعذر إرسال رمز إعادة التعيين. تحقق من بياناتك وحاول مجددًا.",
    ),
    "forgotPasswordNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذر الاتصال. تحقق من اتصالك وحاول مجددًا.",
    ),
    "forgotPasswordServerError": MessageLookupByLibrary.simpleMessage(
      "الخدمة غير متاحة مؤقتًا. حاول مجددًا لاحقًا.",
    ),
    "forgotPasswordTitle": MessageLookupByLibrary.simpleMessage(
      "نسيت كلمة المرور",
    ),
    "fullName": MessageLookupByLibrary.simpleMessage("الاسم الكامل"),
    "getStarted": MessageLookupByLibrary.simpleMessage("ابدأ الآن"),
    "governorateLabel": MessageLookupByLibrary.simpleMessage("المحافظة"),
    "grossAmountLabel": MessageLookupByLibrary.simpleMessage("الإجمالي"),
    "guest": MessageLookupByLibrary.simpleMessage("ضيف"),
    "guestBookingOnly": MessageLookupByLibrary.simpleMessage(
      "طلبات الحجز متاحة للضيوف فقط",
    ),
    "guestBookingsTitle": MessageLookupByLibrary.simpleMessage("حجوزاتي"),
    "bookingsLoginRequiredTitle": MessageLookupByLibrary.simpleMessage(
      "سجّل دخولك لمتابعة حجوزاتك",
    ),
    "bookingsLoginRequiredDescription": MessageLookupByLibrary.simpleMessage(
      "سجّل الدخول عشان تقدر تشوف حجوزاتك وتتابع حالتها بسهولة.",
    ),
    "bookingsEmptyTitle": MessageLookupByLibrary.simpleMessage(
      "لا توجد حجوزات حتى الآن",
    ),
    "bookingsEmptyDescription": MessageLookupByLibrary.simpleMessage(
      "لما تعمل أول حجز ليك، هتلاقيه ظاهر هنا.",
    ),
    "guestBookingsUnauthorized": MessageLookupByLibrary.simpleMessage(
      "الحجوزات غير متاحة لهذا الحساب.",
    ),
    "guestCount": m3,
    "guestNameLabel": MessageLookupByLibrary.simpleMessage("الضيف"),
    "hostNameLabel": MessageLookupByLibrary.simpleMessage("المضيف"),
    "guestsLabel": MessageLookupByLibrary.simpleMessage("الضيوف"),
    "hidePassword": MessageLookupByLibrary.simpleMessage("إخفاء كلمة المرور"),
    "home": MessageLookupByLibrary.simpleMessage("الرئيسية"),
    "homeLocationDetecting": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحديد موقعك…",
    ),
    "homeLocationLookupFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديد موقعك. تحقق من اتصالك ثم حاول مرة أخرى.",
    ),
    "homeLocationPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "تم رفض إذن الموقع. اضغط للمحاولة مرة أخرى.",
    ),
    "homeLocationPermissionPermanentlyDenied":
        MessageLookupByLibrary.simpleMessage(
          "اسمح بالوصول إلى الموقع من إعدادات التطبيق لتحديد منطقتك.",
        ),
    "homeLocationServicesDisabled": MessageLookupByLibrary.simpleMessage(
      "فعّل خدمات الموقع لتحديد منطقتك.",
    ),
    "homeLocationUnavailable": MessageLookupByLibrary.simpleMessage(
      "الموقع غير متاح",
    ),
    "host": MessageLookupByLibrary.simpleMessage("مُضيف"),
    "hostActivationFailure": MessageLookupByLibrary.simpleMessage(
      "تعذر تفعيل حساب المُضيف. حاول مرة أخرى.",
    ),
    "hostActivationSuccess": MessageLookupByLibrary.simpleMessage(
      "تم تفعيل حسابك كمُضيف.",
    ),
    "hostAmountLabel": MessageLookupByLibrary.simpleMessage("مستحق المضيف"),
    "hostBookingStatusHint": MessageLookupByLibrary.simpleMessage(
      "أدخل الحالة الدقيقة للتصفية",
    ),
    "hostBookingStatusLabel": MessageLookupByLibrary.simpleMessage(
      "حالة الحجز",
    ),
    "hostBookingsTitle": MessageLookupByLibrary.simpleMessage("طلبات الحجز"),
    "hostBookingsUnauthorized": MessageLookupByLibrary.simpleMessage(
      "طلبات الحجز متاحة للمضيفين فقط.",
    ),
    "hostDecisionSuccess": m4,
    "hostPropertiesTitle": MessageLookupByLibrary.simpleMessage("عقاراتي"),
    "identityAuthError": MessageLookupByLibrary.simpleMessage(
      "ربما انتهت صلاحية جلستك. سجّل الدخول مجددًا قبل الإرسال.",
    ),
    "identityCamera": MessageLookupByLibrary.simpleMessage("التقاط صورة"),
    "identityChooseImage": MessageLookupByLibrary.simpleMessage("اختيار صورة"),
    "identityConfirmSubmit": MessageLookupByLibrary.simpleMessage(
      "تأكيد وإرسال",
    ),
    "identityConfirmation": MessageLookupByLibrary.simpleMessage(
      "أؤكد أن هذه الصور تخصني وأنها جاهزة للإرسال لمراجعة الهوية.",
    ),
    "identityDocument": MessageLookupByLibrary.simpleMessage(
      "صورة بطاقة الرقم القومي",
    ),
    "identityExistingRequest": MessageLookupByLibrary.simpleMessage(
      "يوجد طلب تحقق سابق لحسابك. تظهر حالته الحالية أعلاه.",
    ),
    "identityFlowTitle": MessageLookupByLibrary.simpleMessage(
      "التحقق من الهوية",
    ),
    "identityGallery": MessageLookupByLibrary.simpleMessage(
      "الاختيار من المعرض",
    ),
    "identityGenericError": MessageLookupByLibrary.simpleMessage(
      "تعذّر إرسال مستندات الهوية. يُرجى المحاولة مرة أخرى.",
    ),
    "identityIdBack": MessageLookupByLibrary.simpleMessage(
      "الوجه الخلفي للبطاقة",
    ),
    "identityIdBackInstructions": MessageLookupByLibrary.simpleMessage(
      "صوّر الوجه الخلفي لبطاقة الرقم القومي. أظهر البطاقة كاملة واجعل النص واضحًا.",
    ),
    "identityIdFront": MessageLookupByLibrary.simpleMessage(
      "الوجه الأمامي للبطاقة",
    ),
    "identityIdFrontInstructions": MessageLookupByLibrary.simpleMessage(
      "صوّر الوجه الأمامي لبطاقة الرقم القومي. أظهر البطاقة كاملة واجعل النص واضحًا.",
    ),
    "identityImageEmpty": MessageLookupByLibrary.simpleMessage(
      "الصورة المحددة فارغة. اختر صورة أخرى.",
    ),
    "identityImageReady": MessageLookupByLibrary.simpleMessage(
      "تمت إضافة الصورة",
    ),
    "identityImageTooLarge": MessageLookupByLibrary.simpleMessage(
      "يجب ألا يتجاوز حجم كل صورة 5 ميجابايت.",
    ),
    "identityImageUnavailable": MessageLookupByLibrary.simpleMessage(
      "تعذّر فتح هذه الصورة. يُرجى اختيارها مرة أخرى.",
    ),
    "identityImageUnsupported": MessageLookupByLibrary.simpleMessage(
      "اختر صورة بصيغة JPEG أو PNG أو WebP.",
    ),
    "identityNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذّر الاتصال. صورك المحددة ما زالت محفوظة في هذه الشاشة؛ حاول مرة أخرى.",
    ),
    "identityNotSubmitted": MessageLookupByLibrary.simpleMessage(
      "لم يتم تقديم طلب التحقق",
    ),
    "identityNotVerifiedForBooking": MessageLookupByLibrary.simpleMessage(
      "يجب التحقق من الهوية قبل الحجز.",
    ),
    "identityPending": MessageLookupByLibrary.simpleMessage("قيد المراجعة"),
    "identityPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "تم رفض الوصول إلى الكاميرا أو الصور. اسمح بالوصول من إعدادات الجهاز ثم حاول مجددًا.",
    ),
    "identityPrivacyNote": MessageLookupByLibrary.simpleMessage(
      "سيتم رفع صورك بأمان بعد مراجعتها وتأكيد الإرسال فقط.",
    ),
    "identityRejected": MessageLookupByLibrary.simpleMessage(
      "تم رفض التحقق من الهوية",
    ),
    "identityRejectedRetryPrompt": MessageLookupByLibrary.simpleMessage(
      "تم رفض التحقق من هويتك. يمكنك المحاولة مرة أخرى عن طريق رفع صور الهوية من جديد.",
    ),
    "identityReplaceImage": MessageLookupByLibrary.simpleMessage(
      "إعادة التصوير أو الاستبدال",
    ),
    "identityReview": MessageLookupByLibrary.simpleMessage("مراجعة"),
    "identityReviewDescription": MessageLookupByLibrary.simpleMessage(
      "تأكد من وضوح الصور الثلاث وإمكانية قراءة البيانات قبل الإرسال.",
    ),
    "identityReviewTitle": MessageLookupByLibrary.simpleMessage("راجع صورك"),
    "identitySelfie": MessageLookupByLibrary.simpleMessage("صورة شخصية"),
    "identitySelfieInstructions": MessageLookupByLibrary.simpleMessage(
      "التقط صورة واضحة لوجهك في إضاءة جيدة، وتأكد من ظهور وجهك بالكامل.",
    ),
    "identityServerError": MessageLookupByLibrary.simpleMessage(
      "الخدمة غير متاحة مؤقتًا. صورك ما زالت محفوظة هنا؛ حاول لاحقًا.",
    ),
    "identityStatusEmpty": MessageLookupByLibrary.simpleMessage(
      "لم تُرجع الخدمة حالة تحقق صالحة. حاول مرة أخرى.",
    ),
    "identityStatusLoading": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحميل حالة التحقق من الهوية…",
    ),
    "identityStatusUnavailable": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل حالة التحقق من الهوية. حاول مرة أخرى.",
    ),
    "identitySubmissionPending": MessageLookupByLibrary.simpleMessage(
      "تم إرسال مستنداتك بنجاح. لا يعني الإرسال الموافقة على هويتك.",
    ),
    "identitySubmissionReceived": MessageLookupByLibrary.simpleMessage(
      "تم استلام الطلب",
    ),
    "identityTryAgain": MessageLookupByLibrary.simpleMessage(
      "المحاولة مرة أخرى",
    ),
    "identityUnknown": MessageLookupByLibrary.simpleMessage("غير معروف"),
    "identityUploadTooLarge": MessageLookupByLibrary.simpleMessage(
      "يتجاوز إجمالي حجم الصور الحد المسموح به للرفع. اختر صورًا أصغر ثم حاول مجددًا.",
    ),
    "identityUploading": MessageLookupByLibrary.simpleMessage("جارٍ الرفع…"),
    "identityValidationError": MessageLookupByLibrary.simpleMessage(
      "تعذّر على الخادم قبول الصور. تحقق منها ثم حاول مرة أخرى.",
    ),
    "identityVerification": MessageLookupByLibrary.simpleMessage(
      "التحقق من الهوية",
    ),
    "identityVerified": MessageLookupByLibrary.simpleMessage(
      "تم التحقق من الهوية",
    ),
    "imageSelectionCount": MessageLookupByLibrary.simpleMessage("صور محددة"),
    "incorrectCurrentPassword": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور الحالية غير صحيحة.",
    ),
    "increaseGuests": MessageLookupByLibrary.simpleMessage("زيادة عدد الضيوف"),
    "instapayAddressCopied": MessageLookupByLibrary.simpleMessage(
      "تم نسخ عنوان إنستاباي.",
    ),
    "instapayIdentifierLabel": MessageLookupByLibrary.simpleMessage(
      "معرّف إنستاباي الخاص بك",
    ),
    "instapayIdentifierSaved": MessageLookupByLibrary.simpleMessage(
      "تم تحديث معرّف إنستاباي.",
    ),
    "instapayInstructions": MessageLookupByLibrary.simpleMessage(
      "حوّل إجمالي المبلغ الموضح أعلاه إلى عنوان المستلم على إنستاباي، ثم ارفع لقطة شاشة واضحة للإيصال.",
    ),
    "instapayRecipientAddress": MessageLookupByLibrary.simpleMessage(
      "عنوان المستلم على إنستاباي",
    ),
    "invalidAmountNumber": MessageLookupByLibrary.simpleMessage(
      "أدخل مبلغًا صالحًا.",
    ),
    "invalidCount": MessageLookupByLibrary.simpleMessage("أدخل عددًا صحيحًا."),
    "invalidCredentials": MessageLookupByLibrary.simpleMessage(
      "البريد الإلكتروني أو كلمة المرور غير صحيحة.",
    ),
    "invalidDateRange": MessageLookupByLibrary.simpleMessage(
      "يجب أن يكون تسجيل المغادرة بعد تسجيل الوصول.",
    ),
    "invalidEgyptianMobile": MessageLookupByLibrary.simpleMessage(
      "أدخل رقم هاتف محمول مصريًا صحيحًا.",
    ),
    "invalidEmail": MessageLookupByLibrary.simpleMessage(
      "أدخل عنوان بريد إلكتروني وكلمة المرور صالحًا.",
    ),
    "invalidImageOrder": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديث ترتيب الصور. حدّث القائمة وحاول مرة أخرى.",
    ),
    "invalidLatitude": MessageLookupByLibrary.simpleMessage(
      "يجب أن يكون خط العرض بين ‎-90 و90.",
    ),
    "invalidLongitude": MessageLookupByLibrary.simpleMessage(
      "يجب أن يكون خط الطول بين ‎-180 و180.",
    ),
    "invalidPositiveNumber": MessageLookupByLibrary.simpleMessage(
      "أدخل رقمًا صحيحًا أكبر من صفر.",
    ),
    "invalidPropertyCoordinates": MessageLookupByLibrary.simpleMessage(
      "إحداثيات الموقع غير صالحة.",
    ),
    "invalidResetCode": MessageLookupByLibrary.simpleMessage(
      "رمز إعادة تعيين كلمة المرور غير صحيح أو انتهت صلاحيته. يرجى طلب رمز جديد.",
    ),
    "invalidTransactionTimestamp": MessageLookupByLibrary.simpleMessage(
      "أدخل تاريخًا ووقتًا صالحين.",
    ),
    "invalidUuid": MessageLookupByLibrary.simpleMessage(
      "أدخل معرّف UUID صالحًا.",
    ),
    "invalidVerificationCode": MessageLookupByLibrary.simpleMessage(
      "رمز التحقق غير صحيح.",
    ),
    "lastName": MessageLookupByLibrary.simpleMessage("الاسم الأخير"),
    "latitudeLabel": MessageLookupByLibrary.simpleMessage("خط العرض"),
    "loadMore": MessageLookupByLibrary.simpleMessage("تحميل المزيد"),
    "loadingAccount": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحميل حسابك...",
    ),
    "location": MessageLookupByLibrary.simpleMessage("الموقع"),
    "login": MessageLookupByLibrary.simpleMessage("تسجيل الدخول"),
    "loginSuccessfull": MessageLookupByLibrary.simpleMessage(
      "تم تسجيل دخولك بنجاح",
    ),
    "loginToBook": MessageLookupByLibrary.simpleMessage(
      "سجّل الدخول لطلب الحجز",
    ),
    "logout": MessageLookupByLibrary.simpleMessage("تسجيل الخروج"),
    "logoutConfirmation": MessageLookupByLibrary.simpleMessage(
      "هل أنت متأكد أنك تريد تسجيل الخروج؟",
    ),
    "logoutFailed": MessageLookupByLibrary.simpleMessage(
      "تعذّر تسجيل الخروج. يُرجى المحاولة مرة أخرى.",
    ),
    "longitudeLabel": MessageLookupByLibrary.simpleMessage("خط الطول"),
    "manageAvailabilityTab": MessageLookupByLibrary.simpleMessage("الإتاحة"),
    "manageHostPropertyTitle": MessageLookupByLibrary.simpleMessage(
      "إدارة العقار",
    ),
    "managePropertyImagesTab": MessageLookupByLibrary.simpleMessage("الصور"),
    "map": MessageLookupByLibrary.simpleMessage("الخريطة"),
    "maximumPropertyImages": MessageLookupByLibrary.simpleMessage(
      "لا يمكن أن يحتوي العقار على أكثر من ١٠ صور.",
    ),
    "messages": MessageLookupByLibrary.simpleMessage("الرسائل"),
    "messagesComingSoonDescription": MessageLookupByLibrary.simpleMessage(
      "نعمل على تجهيز تجربة تواصل أسهل بين الضيوف والمضيفين. ترقبوا إطلاق الرسائل قريبًا.",
    ),
    "messagesComingSoonTitle": MessageLookupByLibrary.simpleMessage(
      "قريبًا في Egypto!",
    ),
    "minimumImagesRequired": MessageLookupByLibrary.simpleMessage(
      "الحد الأدنى ٤ صور",
    ),
    "missingRequiredFields": MessageLookupByLibrary.simpleMessage(
      "يرجى استكمال جميع الحقول المطلوبة.",
    ),
    "monthly": MessageLookupByLibrary.simpleMessage("شهريًا"),
    "movePhotoEarlier": MessageLookupByLibrary.simpleMessage(
      "نقل الصورة إلى موضع أسبق",
    ),
    "movePhotoLater": MessageLookupByLibrary.simpleMessage(
      "نقل الصورة إلى موضع لاحق",
    ),
    "myHome": MessageLookupByLibrary.simpleMessage("منزلي"),
    "newPassword": MessageLookupByLibrary.simpleMessage("كلمة المرور الجديدة"),
    "next": MessageLookupByLibrary.simpleMessage("التالي"),
    "nextMonth": MessageLookupByLibrary.simpleMessage("الشهر التالي"),
    "night": MessageLookupByLibrary.simpleMessage("لليلة"),
    "nightlyPriceLabel": MessageLookupByLibrary.simpleMessage("السعر لليلة"),
    "noAmenitiesAvailable": MessageLookupByLibrary.simpleMessage(
      "لا توجد مرافق متاحة.",
    ),
    "noGuestBookings": MessageLookupByLibrary.simpleMessage(
      "ليس لديك حجوزات حتى الآن.",
    ),
    "noHostBookings": MessageLookupByLibrary.simpleMessage(
      "لا توجد طلبات حجز معلقة.",
    ),
    "noHostBookingsForFilter": MessageLookupByLibrary.simpleMessage(
      "لا توجد طلبات حجز تطابق هذه الحالة.",
    ),
    "noHostProperties": MessageLookupByLibrary.simpleMessage(
      "لم تضف أي عقارات بعد.",
    ),
    "noPropertiesFound": MessageLookupByLibrary.simpleMessage(
      "لا توجد عقارات مطابقة لبحثك",
    ),
    "noPropertyImages": MessageLookupByLibrary.simpleMessage(
      "لم تتم إضافة صور للعقار بعد.",
    ),
    "notAvailable": MessageLookupByLibrary.simpleMessage("غير متاح"),
    "onBoardingDescription": MessageLookupByLibrary.simpleMessage(
      "اكتشف أفضل السكنات المتاحة في منطقتك بكل سهولة وسرعة",
    ),
    "onBoardingDescription2": MessageLookupByLibrary.simpleMessage(
      "تواصل مع المالك مباشرة واحجز السكن المناسب لك بأمان",
    ),
    "onBoardingDescription3": MessageLookupByLibrary.simpleMessage(
      "استمتع بإقامتك في السكن الذي اخترته واستمتع بتجربة لا تُنسى",
    ),
    "onBoardingTitle": MessageLookupByLibrary.simpleMessage("ابحث بسهولة"),
    "onBoardingTitle2": MessageLookupByLibrary.simpleMessage("احجز بكل ثقة"),
    "onBoardingTitle3": MessageLookupByLibrary.simpleMessage("استمتع بإقامتك"),
    "onboardingSaveError": MessageLookupByLibrary.simpleMessage(
      "تعذر حفظ تقدمك. حاول مجددًا.",
    ),
    "openAppSettingsLabel": MessageLookupByLibrary.simpleMessage(
      "إعدادات التطبيق",
    ),
    "openLocationSettingsLabel": MessageLookupByLibrary.simpleMessage(
      "إعدادات الموقع",
    ),
    "otpCodeRequired": MessageLookupByLibrary.simpleMessage(
      "أدخل الرمز المكوّن من ستة أرقام كاملًا.",
    ),
    "otpGenericError": MessageLookupByLibrary.simpleMessage(
      "تعذر إكمال الطلب. حاول مجددًا.",
    ),
    "otpInvalidOrExpired": MessageLookupByLibrary.simpleMessage(
      "الرمز غير صحيح أو انتهت صلاحيته. تحقق منه وحاول مجددًا.",
    ),
    "otpNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذر الاتصال. تحقق من اتصالك وحاول مجددًا.",
    ),
    "otpResendAvailableIn": MessageLookupByLibrary.simpleMessage(
      "يمكنك إعادة إرسال الرمز خلال",
    ),
    "otpResendSuccess": MessageLookupByLibrary.simpleMessage(
      "تم إرسال رمز تحقق جديد.",
    ),
    "otpResending": MessageLookupByLibrary.simpleMessage(
      "جارٍ إرسال رمز جديد...",
    ),
    "otpServerError": MessageLookupByLibrary.simpleMessage(
      "الخدمة غير متاحة مؤقتًا. حاول مجددًا لاحقًا.",
    ),
    "otpVerificationSuccess": MessageLookupByLibrary.simpleMessage(
      "تم التحقق من البريد الإلكتروني. سجّل الدخول للمتابعة.",
    ),
    "otpVerificationTimerExpired": MessageLookupByLibrary.simpleMessage(
      "انتهى مؤقت التحقق. اطلب رمزًا جديدًا للمتابعة.",
    ),
    "paidUploadReceipt": MessageLookupByLibrary.simpleMessage(
      "دفعت، ارفع الإيصال",
    ),
    "password": MessageLookupByLibrary.simpleMessage("كلمة المرور"),
    "passwordMismatch": MessageLookupByLibrary.simpleMessage(
      "كلمتا المرور غير متطابقتين.",
    ),
    "passwordRequired": MessageLookupByLibrary.simpleMessage(
      "أدخل كلمة المرور.",
    ),
    "passwordResetSuccess": MessageLookupByLibrary.simpleMessage(
      "تمت إعادة تعيين كلمة المرور. سجّل الدخول باستخدام كلمة المرور الجديدة.",
    ),
    "passwordTooShort": MessageLookupByLibrary.simpleMessage(
      "استخدم 8 أحرف على الأقل.",
    ),
    "passwordValidationError": MessageLookupByLibrary.simpleMessage(
      "كلمة المرور لا تستوفي الشروط المطلوبة. استخدم 8 أحرف على الأقل.",
    ),
    "payWithInstapay": MessageLookupByLibrary.simpleMessage(
      "ادفع باستخدام إنستاباي",
    ),
    "paymentAwaitingReceipt": MessageLookupByLibrary.simpleMessage(
      "بانتظار الإيصال",
    ),
    "paymentCollected": MessageLookupByLibrary.simpleMessage("تم تحصيل الدفع"),
    "paymentDestinationUnavailable": MessageLookupByLibrary.simpleMessage(
      "لم يقدّم الخادم عنوان الدفع.",
    ),
    "paymentExpired": MessageLookupByLibrary.simpleMessage("انتهت مهلة الدفع"),
    "paymentGalleryAccessError": MessageLookupByLibrary.simpleMessage(
      "تعذر فتح معرض الصور. حاول مرة أخرى.",
    ),
    "paymentGalleryOpening": MessageLookupByLibrary.simpleMessage(
      "جارٍ فتح المعرض...",
    ),
    "paymentGalleryPermissionDenied": MessageLookupByLibrary.simpleMessage(
      "تم رفض الوصول إلى الصور. اسمح بالوصول من إعدادات الجهاز ثم حاول مرة أخرى.",
    ),
    "paymentHeld": MessageLookupByLibrary.simpleMessage("معلّق"),
    "paymentInstructionsTitle": MessageLookupByLibrary.simpleMessage(
      "الدفع عبر إنستاباي",
    ),
    "paymentLinkOpenError": MessageLookupByLibrary.simpleMessage(
      "تعذر فتح إنستاباي. حاول مرة أخرى.",
    ),
    "paymentLinkUnavailable": MessageLookupByLibrary.simpleMessage(
      "لم يقدّم الخادم رابط دفع صالحًا على إنستاباي.",
    ),
    "paymentManualReview": MessageLookupByLibrary.simpleMessage("مراجعة يدوية"),
    "paymentPendingReview": MessageLookupByLibrary.simpleMessage(
      "الإيصال قيد المراجعة",
    ),
    "paymentReceiptAttemptsRemaining": m5,
    "paymentReceiptAwaitingReview": MessageLookupByLibrary.simpleMessage(
      "حجزك الآن بانتظار مراجعة الدفع من الإدارة.",
    ),
    "paymentReceiptChoose": MessageLookupByLibrary.simpleMessage(
      "اختيار صورة الإيصال",
    ),
    "paymentReceiptConflictError": MessageLookupByLibrary.simpleMessage(
      "لم يعد هذا الحجز مؤهلًا لرفع الإيصال. حدّث الحالة وأعد المحاولة إذا كان الدفع مستحقًا.",
    ),
    "paymentReceiptFileReadError": MessageLookupByLibrary.simpleMessage(
      "تعذرت قراءة الصورة المحددة. اخترها مرة أخرى ثم أعد المحاولة.",
    ),
    "paymentReceiptFormatError": MessageLookupByLibrary.simpleMessage(
      "صور الإيصال المدعومة هي JPG وPNG فقط.",
    ),
    "paymentReceiptImageError": MessageLookupByLibrary.simpleMessage(
      "تعذر فتح الصورة المحددة.",
    ),
    "paymentReceiptLabel": MessageLookupByLibrary.simpleMessage("إيصال الدفع"),
    "paymentReceiptMissing": MessageLookupByLibrary.simpleMessage(
      "لم يتم إرجاع صورة إيصال لهذا الدفع.",
    ),
    "paymentReceiptMultipartError": MessageLookupByLibrary.simpleMessage(
      "تعذر تجهيز الإيصال للرفع. اختر الصورة مرة أخرى ثم أعد المحاولة.",
    ),
    "paymentReceiptNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذر الاتصال لإرسال الإيصال. تحقق من اتصالك ثم أعد المحاولة.",
    ),
    "paymentReceiptNotEligibleError": MessageLookupByLibrary.simpleMessage(
      "لا يمكن لهذا الحجز قبول إيصال آخر في الوقت الحالي.",
    ),
    "paymentReceiptNotFoundError": MessageLookupByLibrary.simpleMessage(
      "تعذر العثور على هذا الحجز أو إيصال الدفع.",
    ),
    "paymentReceiptOpenBookings": MessageLookupByLibrary.simpleMessage(
      "الانتقال إلى حجوزاتي",
    ),
    "paymentReceiptPayloadTooLargeError": MessageLookupByLibrary.simpleMessage(
      "لم يتمكن الخادم من قبول صورة بهذا الحجم. اختر صورة أصغر.",
    ),
    "paymentReceiptRemove": MessageLookupByLibrary.simpleMessage(
      "إزالة الإيصال المحدد",
    ),
    "paymentReceiptReplace": MessageLookupByLibrary.simpleMessage(
      "استبدال صورة الإيصال",
    ),
    "paymentReceiptSelectFirst": MessageLookupByLibrary.simpleMessage(
      "اختر صورة الإيصال أولًا.",
    ),
    "paymentReceiptSelectImage": MessageLookupByLibrary.simpleMessage(
      "اختر لقطة شاشة من إنستاباي",
    ),
    "paymentReceiptServerError": MessageLookupByLibrary.simpleMessage(
      "خدمة الإيصالات غير متاحة مؤقتًا. حاول مرة أخرى لاحقًا.",
    ),
    "paymentReceiptSizeError": MessageLookupByLibrary.simpleMessage(
      "يجب ألا يتجاوز حجم صورة الإيصال 10 ميجابايت.",
    ),
    "paymentReceiptStatusRefreshError": MessageLookupByLibrary.simpleMessage(
      "تم إرسال الإيصال، لكن تعذر تحديث حالة الحجز. أعد فتح الحجز للتحقق من حالته.",
    ),
    "paymentReceiptResubmissionWindowExpired":
        MessageLookupByLibrary.simpleMessage(
          "انتهت مهلة إعادة رفع الإيصال البالغة 30 دقيقة. حدّث الحجز وتحقق من حالته الحالية.",
        ),
    "paymentReceiptRejectedResubmitMessage":
        MessageLookupByLibrary.simpleMessage(
          "تم رفض إيصال الدفع الخاص بك. يمكنك إعادة رفع إيصال جديد خلال المهلة المتاحة.",
        ),
    "paymentReceiptUploadReplacement": MessageLookupByLibrary.simpleMessage(
      "إعادة رفع إيصال الدفع",
    ),
    "paymentReceiptSubmit": MessageLookupByLibrary.simpleMessage(
      "إرسال الإيصال",
    ),
    "paymentReceiptSubmitted": MessageLookupByLibrary.simpleMessage(
      "تم إرسال الإيصال بنجاح. بانتظار مراجعة المسؤول.",
    ),
    "paymentReceiptSuccessTitle": MessageLookupByLibrary.simpleMessage(
      "تم رفع إيصال الدفع بنجاح",
    ),
    "paymentReceiptUnauthorizedError": MessageLookupByLibrary.simpleMessage(
      "ربما انتهت صلاحية جلستك. سجّل الدخول مجددًا ثم أعد المحاولة.",
    ),
    "paymentReceiptUnsupportedMediaError": MessageLookupByLibrary.simpleMessage(
      "تنسيق الصورة غير مدعوم من الخادم. اختر صورة JPG أو PNG.",
    ),
    "paymentReceiptUploadError": MessageLookupByLibrary.simpleMessage(
      "تعذر إرسال الإيصال. حاول مرة أخرى.",
    ),
    "paymentReceiptUploading": MessageLookupByLibrary.simpleMessage(
      "جارٍ رفع الإيصال...",
    ),
    "paymentReceiptValidationError": MessageLookupByLibrary.simpleMessage(
      "لم يتمكن الخادم من قبول الإيصال. تحقق من الصورة وحاول مرة أخرى.",
    ),
    "paymentRefunded": MessageLookupByLibrary.simpleMessage("مسترد"),
    "paymentRejected": MessageLookupByLibrary.simpleMessage("تم رفض الإيصال"),
    "paymentRequired": MessageLookupByLibrary.simpleMessage(
      "أرسل إيصال إنستاباي قبل انتهاء مهلة الدفع.",
    ),
    "paymentRequiredThroughInstapay": MessageLookupByLibrary.simpleMessage(
      "أكمل الدفع عبر إنستاباي، ثم عُد إلى هنا لرفع الإيصال.",
    ),
    "paymentStatusLabel": MessageLookupByLibrary.simpleMessage("حالة الدفع"),
    "paymentTimeRemaining": MessageLookupByLibrary.simpleMessage(
      "الوقت المتبقي",
    ),
    "paymentUploadButton": MessageLookupByLibrary.simpleMessage(
      "الدفع عبر إنستاباي",
    ),
    "personalInfo": MessageLookupByLibrary.simpleMessage("المعلومات الشخصية"),
    "phone": MessageLookupByLibrary.simpleMessage("رقم الهاتف"),
    "phoneAlreadyInUse": MessageLookupByLibrary.simpleMessage(
      "رقم الهاتف هذا مسجل لحساب آخر بالفعل.",
    ),
    "phoneProfileUnavailable": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحميل بيانات ملفك الشخصي. يُرجى المحاولة مرة أخرى قبل تحديث رقمك.",
    ),
    "phoneRequired": MessageLookupByLibrary.simpleMessage("أدخل رقم هاتفك."),
    "phoneUpdateAuthError": MessageLookupByLibrary.simpleMessage(
      "ربما انتهت صلاحية جلستك. سجّل الدخول ثم أعد المحاولة.",
    ),
    "phoneUpdateGenericError": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديث رقم الهاتف. يُرجى المحاولة مرة أخرى.",
    ),
    "phoneUpdateNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذّر الاتصال. تحقّق من اتصالك وحاول مرة أخرى.",
    ),
    "phoneUpdateServerError": MessageLookupByLibrary.simpleMessage(
      "الخدمة غير متاحة مؤقتًا. حاول مرة أخرى لاحقًا.",
    ),
    "phoneUpdateSuccess": MessageLookupByLibrary.simpleMessage(
      "تم تحديث رقم الهاتف بنجاح.",
    ),
    "phoneUpdateValidationError": MessageLookupByLibrary.simpleMessage(
      "لم يتم قبول رقم الهاتف. تحقّق منه وحاول مرة أخرى.",
    ),
    "previousMonth": MessageLookupByLibrary.simpleMessage("الشهر السابق"),
    "profileRefreshError": MessageLookupByLibrary.simpleMessage(
      "تعذّر تحديث ملفك الشخصي. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "propertiesLoadError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل العقارات. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "propertyAmenitiesNotReturned": MessageLookupByLibrary.simpleMessage(
      "لم يُرجع الخادم معرّفات المرافق الحالية؛ ستبقى المرافق دون تغيير.",
    ),
    "propertyBasicsSection": MessageLookupByLibrary.simpleMessage("عن العقار"),
    "propertyCapacity": m6,
    "propertyCapacityAndPricingSection": MessageLookupByLibrary.simpleMessage(
      "السعة والسعر",
    ),
    "propertyCoverUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث صورة الغلاف.",
    ),
    "propertyCreating": MessageLookupByLibrary.simpleMessage(
      "جارٍ إنشاء العقار…",
    ),
    "propertyCreationIdMissing": MessageLookupByLibrary.simpleMessage(
      "لم يُرجع الخادم معرّف العقار. لن تتم إعادة الإنشاء تلقائيًا.",
    ),
    "propertyDescriptionHint": MessageLookupByLibrary.simpleMessage(
      "اكتب وصفًا للعقار في ٢٠٠ حرف كحد أقصى.",
    ),
    "propertyDescriptionLabel": MessageLookupByLibrary.simpleMessage("الوصف"),
    "propertyDescriptionRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال وصف للعقار.",
    ),
    "propertyDetailsMapButton": MessageLookupByLibrary.simpleMessage(
      "موقع العقار",
    ),
    "propertyDetailsRefreshError": MessageLookupByLibrary.simpleMessage(
      "تعذر تحديث تفاصيل العقار.",
    ),
    "propertyDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "تفاصيل العقار",
    ),
    "propertyFamilyApartment": MessageLookupByLibrary.simpleMessage(
      "شقة عائلية للأسرة",
    ),
    "propertyFurnishedApartment": MessageLookupByLibrary.simpleMessage(
      "شقة مفروشة بالقرب من الخدمات",
    ),
    "propertyHostSection": MessageLookupByLibrary.simpleMessage("المُضيف"),
    "propertyImageDeleted": MessageLookupByLibrary.simpleMessage(
      "تم حذف صورة العقار.",
    ),
    "propertyImageManagementHint": MessageLookupByLibrary.simpleMessage(
      "اختر الصورة التي تريد أن يراها الزوار كصورة رئيسية للعقار.",
    ),
    "propertyImageNotFound": MessageLookupByLibrary.simpleMessage(
      "صورة أو أكثر لا تتبع هذا العقار. حدّث قائمة الصور ثم حاول مرة أخرى.",
    ),
    "propertyImageNumber": m7,
    "propertyImageRejected": MessageLookupByLibrary.simpleMessage(
      "استخدم صور JPEG أو PNG أو WebP صالحة، على ألا يتجاوز حجم الصورة ٥ ميجابايت.",
    ),
    "propertyImageReorderHint": MessageLookupByLibrary.simpleMessage(
      "اسحب الصور باستخدام المقبض لتغيير ترتيبها.",
    ),
    "propertyImagesLabel": MessageLookupByLibrary.simpleMessage("صور العقار"),
    "propertyImagesReordered": MessageLookupByLibrary.simpleMessage(
      "تم تحديث ترتيب صور العقار.",
    ),
    "propertyImagesUploaded": MessageLookupByLibrary.simpleMessage(
      "تم رفع صور العقار.",
    ),
    "propertyLocationGiza": MessageLookupByLibrary.simpleMessage("الجيزة، مصر"),
    "propertyLocationMapLoadFailure": MessageLookupByLibrary.simpleMessage(
      "تعذر تحميل الخريطة. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "propertyLocationMapLoading": MessageLookupByLibrary.simpleMessage(
      "جارٍ تحميل الخريطة…",
    ),
    "propertyLocationMapMarker": MessageLookupByLibrary.simpleMessage(
      "موقع العقار المحدد",
    ),
    "propertyLocationMapTapHint": MessageLookupByLibrary.simpleMessage(
      "اضغط على الخريطة لوضع دبوس في موقع العقار. اضغط على نقطة أخرى لتحريكه.",
    ),
    "propertyLocationMapTitle": MessageLookupByLibrary.simpleMessage(
      "تحديد موقع العقار على الخريطة",
    ),
    "propertyLocationNasrCity": MessageLookupByLibrary.simpleMessage(
      "مدينة نصر، مصر",
    ),
    "propertyLocationNewCairo": MessageLookupByLibrary.simpleMessage(
      "القاهرة الجديدة، مصر",
    ),
    "propertyLocationQuestion": MessageLookupByLibrary.simpleMessage(
      "هل العقار موجود في موقعك الحالي؟",
    ),
    "propertyLocationRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى تحديد موقع العقار قبل المتابعة.",
    ),
    "propertyLocationSection": MessageLookupByLibrary.simpleMessage("الموقع"),
    "propertyMapLocationSelected": MessageLookupByLibrary.simpleMessage(
      "تم تحديد موقع العقار.",
    ),
    "propertyMapLocationUnavailable": MessageLookupByLibrary.simpleMessage(
      "موقع العقار على الخريطة غير متاح.",
    ),
    "propertyModernApartment": MessageLookupByLibrary.simpleMessage(
      "شقة عصرية بإطلالة مميزة",
    ),
    "propertyRequestRejected": MessageLookupByLibrary.simpleMessage(
      "رفض الخادم بيانات العقار. تحقق من القيم المدخلة ثم حاول مرة أخرى.",
    ),
    "propertyStatusMissing": MessageLookupByLibrary.simpleMessage(
      "لم يُرجع الخادم الحالة النهائية للعقار.",
    ),
    "propertySubmissionSuccess": MessageLookupByLibrary.simpleMessage(
      "تم إرسال العقار بالحالة:",
    ),
    "propertySubmitting": MessageLookupByLibrary.simpleMessage(
      "جارٍ الإرسال للمراجعة…",
    ),
    "propertyTitleHint": MessageLookupByLibrary.simpleMessage(
      "اختر اسمًا واضحًا لعقارك.",
    ),
    "propertyTitleLabel": MessageLookupByLibrary.simpleMessage("عنوان العقار"),
    "propertyTitleRequired": MessageLookupByLibrary.simpleMessage(
      "يرجى إدخال عنوان للعقار.",
    ),
    "propertyUpdated": MessageLookupByLibrary.simpleMessage(
      "تم تحديث بيانات العقار.",
    ),
    "propertyUploadUnconfirmed": MessageLookupByLibrary.simpleMessage(
      "تعذر تأكيد نتيجة الرفع. لم نعد إرسال الصور لتجنب تكرارها؛ تحقق من العقار قبل المحاولة مجددًا.",
    ),
    "propertyUploading": MessageLookupByLibrary.simpleMessage(
      "جارٍ رفع الصور…",
    ),
    "propertyWorkflowError": MessageLookupByLibrary.simpleMessage(
      "تعذر تنفيذ إجراء العقار. تحقق من اتصالك وحاول مرة أخرى.",
    ),
    "raiseDispute": MessageLookupByLibrary.simpleMessage("الإبلاغ عن مشكلة"),
    "raiseDisputeReason": MessageLookupByLibrary.simpleMessage("اشرح المشكلة"),
    "receiptApprovalAmount": MessageLookupByLibrary.simpleMessage(
      "المبلغ المؤكد",
    ),
    "receiptApprovalDetailsTitle": MessageLookupByLibrary.simpleMessage(
      "تأكيد إيصال الدفع",
    ),
    "receiptRejectionReason": MessageLookupByLibrary.simpleMessage("سبب الرفض"),
    "refresh": MessageLookupByLibrary.simpleMessage("تحديث"),
    "refreshProfile": MessageLookupByLibrary.simpleMessage(
      "تحديث الملف الشخصي",
    ),
    "register": MessageLookupByLibrary.simpleMessage("إنشاء حساب"),
    "registerNewAcc": MessageLookupByLibrary.simpleMessage("تسجيل حساب جديد"),
    "rejectBooking": MessageLookupByLibrary.simpleMessage("رفض"),
    "rejectBookingConfirmation": MessageLookupByLibrary.simpleMessage(
      "سيتم رفض الحجز وسيتولى الخادم معالجة أي استرداد.",
    ),
    "rejectBookingTitle": MessageLookupByLibrary.simpleMessage(
      "هل تريد رفض طلب الحجز؟",
    ),
    "removeFromFavorites": MessageLookupByLibrary.simpleMessage(
      "إزالة من المفضلة",
    ),
    "removePropertyImage": MessageLookupByLibrary.simpleMessage("إزالة الصورة"),
    "reorderPropertyImagesConfirmation": MessageLookupByLibrary.simpleMessage(
      "هل تريد حفظ الترتيب الجديد لهذه الصور؟",
    ),
    "reorderPropertyImagesTitle": MessageLookupByLibrary.simpleMessage(
      "حفظ ترتيب الصور",
    ),
    "requestBooking": MessageLookupByLibrary.simpleMessage("طلب حجز"),
    "requiredField": MessageLookupByLibrary.simpleMessage("هذا الحقل مطلوب."),
    "resendCode": MessageLookupByLibrary.simpleMessage("إعادة إرسال الرمز"),
    "resetFilters": MessageLookupByLibrary.simpleMessage("إعادة ضبط الفلاتر"),
    "resetPassword": MessageLookupByLibrary.simpleMessage(
      "إعادة تعيين كلمة المرور",
    ),
    "resetPasswordDescription": MessageLookupByLibrary.simpleMessage(
      "اختر كلمة مرور جديدة لحسابك.",
    ),
    "resetPasswordGenericError": MessageLookupByLibrary.simpleMessage(
      "تعذرت إعادة تعيين كلمة المرور. حاول مجددًا.",
    ),
    "resetPasswordNetworkError": MessageLookupByLibrary.simpleMessage(
      "تعذر الاتصال. تحقق من اتصالك وحاول مجددًا.",
    ),
    "resetPasswordRejected": MessageLookupByLibrary.simpleMessage(
      "لم يُقبل الرمز أو كلمة المرور. تحقّق منهما وحاول مجددًا.",
    ),
    "resetPasswordServerError": MessageLookupByLibrary.simpleMessage(
      "الخدمة غير متاحة مؤقتًا. حاول مجددًا لاحقًا.",
    ),
    "resolveDispute": MessageLookupByLibrary.simpleMessage("حسم نزاع"),
    "resourceNotFoundError": MessageLookupByLibrary.simpleMessage(
      "تعذر العثور على المورد المطلوب.",
    ),
    "retry": MessageLookupByLibrary.simpleMessage("إعادة المحاولة"),
    "roleRequired": MessageLookupByLibrary.simpleMessage(
      "اختر نوع الحساب للمتابعة.",
    ),
    "roomsLabel": MessageLookupByLibrary.simpleMessage("الغرف"),
    "save": MessageLookupByLibrary.simpleMessage("حفظ"),
    "savePhoneNumber": MessageLookupByLibrary.simpleMessage("حفظ رقم الهاتف"),
    "savePropertyChanges": MessageLookupByLibrary.simpleMessage(
      "حفظ تعديلات العقار",
    ),
    "search": MessageLookupByLibrary.simpleMessage("بحث..."),
    "selectBookingDates": MessageLookupByLibrary.simpleMessage(
      "اختر تاريخي تسجيل الوصول والمغادرة.",
    ),
    "selectBothDates": MessageLookupByLibrary.simpleMessage(
      "اختر تاريخي تسجيل الوصول والمغادرة.",
    ),
    "selectDate": MessageLookupByLibrary.simpleMessage("اختر التاريخ"),
    "selectEvidenceFile": MessageLookupByLibrary.simpleMessage(
      "اختيار ملف إثبات",
    ),
    "sendResetCode": MessageLookupByLibrary.simpleMessage(
      "إرسال رمز إعادة التعيين",
    ),
    "serviceFeeLabel": MessageLookupByLibrary.simpleMessage("رسوم الخدمة"),
    "setCoverImage": MessageLookupByLibrary.simpleMessage("تعيين كصورة الغلاف"),
    "setPropertyCoverConfirmation": MessageLookupByLibrary.simpleMessage(
      "هل تريد تعيين هذه الصورة غلافًا للعقار؟",
    ),
    "setPropertyCoverTitle": MessageLookupByLibrary.simpleMessage(
      "تعيين صورة الغلاف",
    ),
    "showPassword": MessageLookupByLibrary.simpleMessage("إظهار كلمة المرور"),
    "skip": MessageLookupByLibrary.simpleMessage("تخطي"),
    "streetLabel": MessageLookupByLibrary.simpleMessage("الشارع (اختياري)"),
    "submitProperty": MessageLookupByLibrary.simpleMessage(
      "إنشاء وإرسال للمراجعة",
    ),
    "transactionCurrency": MessageLookupByLibrary.simpleMessage("العملة"),
    "transactionTimestamp": MessageLookupByLibrary.simpleMessage(
      "تاريخ ووقت المعاملة",
    ),
    "transactionTimestampRequired": MessageLookupByLibrary.simpleMessage(
      "اختر تاريخ ووقت المعاملة.",
    ),
    "unknownStatus": MessageLookupByLibrary.simpleMessage("حالة غير معروفة"),
    "updateInstapayIdentifier": MessageLookupByLibrary.simpleMessage(
      "تحديث معرّف إنستاباي",
    ),
    "uploadPropertyImages": MessageLookupByLibrary.simpleMessage("رفع الصور"),
    "useCurrentLocationForProperty": MessageLookupByLibrary.simpleMessage(
      "نعم، استخدم موقعي الحالي",
    ),
    "verify": MessageLookupByLibrary.simpleMessage("تحقق"),
  };
}
