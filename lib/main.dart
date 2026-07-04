import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'utils/theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const InclusiveTalentApp());
}

class InclusiveTalentApp extends StatelessWidget {
  const InclusiveTalentApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => AuthProvider(),
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          final seed = auth.isCompany
              ? AppColors.companyPrimary
              : AppColors.userPrimary;
          return MaterialApp(
            title: 'Inclusive Talent Pool',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.buildTheme(seed),
            home: const SplashScreen(),
          );
        },
      ),
    );
  }
}
