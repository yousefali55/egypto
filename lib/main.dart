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