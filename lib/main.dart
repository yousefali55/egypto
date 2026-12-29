import 'package:egypto/core/di/dependency_injection.dart';
import 'package:egypto/egypto_app.dart';
import 'package:egypto/utils/prefs_helper.dart';
import 'package:flutter/material.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  setupDependencies();
  await PrefsHelper.init();
  runApp(EgyptoApp(showOnboarding: !PrefsHelper.hasCompletedOnboarding()));
}
// بالفعل رجع 201 يعني كريت خلاص 
//مدة otp هتتغير ل 5 دقايق
//app بيكراش لما اخرج من ختة الانستا باي
//remove insatapay
// add delete account>>>>
//PendingReview


// عنوان العقار port said , tarh elbahr
// tarh ebah ganb elsox وصف
// tarh elbahr عنوان
//تواريخ الفلتر i not valid
// flutter ( 6842): [Auth] Access token read (present=true).
// I/flutter ( 6842): 
// I/flutter ( 6842): ╔╣ DioError ║ Status: 400 Bad Request ║ Time: 321 ms
// I/flutter ( 6842): ║  https://api.egyptoasset.com/api/v1/search/properties?city=port&checkIn=%D9%A2%D9%A0%D9%A2%D9%A6-%D9%A1%D9%A2-%D9%A3%D9%A1&checkOut=%D9%A2%D9%A0%D9%A2%D9%A7-%D9%A0%D9%A1-%D9%A2%D9%A7&pageNumber=1&pageSize=20
// I/flutter ( 6842): ╚══════════════════════════════════════════════════════════════════════════════════════════╝
// I/flutter ( 6842): ╔ DioExceptionType.badResponse
// I/flutter ( 6842): ║    {
// I/flutter ( 6842): ║         "type": "https://tools.ietf.org/html/rfc9110#section-15.5.1",
// I/flutter ( 6842): ║         "title": "One or more validation errors occurred.",
// I/flutter ( 6842): ║         "status": 400,
// I/flutter ( 6842): ║         "errors": {
// I/flutter ( 6842): ║             "checkIn": [The value '٢٠٢٦-١٢-٣١' is not valid.]
// I/flutter ( 6842): ║             "checkOut": [The value '٢٠٢٧-٠١-٢٧' is not valid.]
// I/flutter ( 6842): ║        }
// I/flutter ( 6842): ║         "traceId": "00-ea45df046514fc6e7c98e9daa64f8ba8-8b98095155d3f238-00"
// I/flutter ( 6842): ║    }
// I/flutter ( 6842): ╚══════════════════════════════════════════════════════════════════════════════════════════╝