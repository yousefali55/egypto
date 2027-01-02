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
//الجيست لما يودي الايصال بيبقى فيه مشكلة واضحة الا وهي ايه بقا ؟
// ان بيوصلني على اكسرينة اسمها حجوزاتي و دي مفيهاش رجعة ف عايزين ان الابليكشن يبقى فيه انه يرجع منها على الاسكرينة الرئيسية
