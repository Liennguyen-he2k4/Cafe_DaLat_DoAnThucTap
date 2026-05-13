import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/theme/app_theme.dart';
import 'providers/auth_provider.dart';
import 'providers/review_provider.dart';
import 'cubits/cafe/cafe_cubit.dart';
import 'cubits/favorite/favorite_cubit.dart';
import 'cubits/filter/filter_cubit.dart';
import 'cubits/map/map_cubit.dart';
import 'presentation/screens/home/home_screen.dart';
import 'presentation/screens/onboarding/onboarding_screen.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Force luôn hiển thị onboarding (bỏ qua SharedPreferences) để tiện test
  runApp(const MyApp(showOnboarding: true));
}

class MyApp extends StatelessWidget {
  final bool showOnboarding;
  const MyApp({super.key, this.showOnboarding = false});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
        ChangeNotifierProvider(create: (_) => ReviewProvider()),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => CafeCubit()),
          BlocProvider(create: (_) => FilterCubit()),
          BlocProvider(create: (_) => MapCubit()),
          BlocProvider(create: (_) => FavoriteCubit()),
        ],
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'Cafe Đà Lạt Map',
          theme: AppTheme.lightTheme,
          home: showOnboarding ? const OnboardingScreen() : const HomeScreen(),
        ),
      ),
    );
  }
}