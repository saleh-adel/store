import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'login_screen.dart';
import 'home_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'متجر الشهاب',
      // هنا السر: نستخدم StreamBuilder لمراقبة حالة المستخدم بشكل حي
      home: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          // 1. إذا كان الفايربيس لا يزال يحمل البيانات، نظهر دائرة تحميل
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }
          // 2. إذا وجد مستخدم مسجل، نفتح الهوم تلقائياً
          if (snapshot.hasData) {
            return const HomeScreen();
          }
          // 3. إذا لم يجد مستخدم، نفتح صفحة الدخول
          return const LoginScreen();
        },
      ),
    );
  }
}