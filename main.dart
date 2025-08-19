import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'theme/theme_notifier.dart';
import 'widgets/navigation_wrapper.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const AvrupaRehberiApp());
}

class AvrupaRehberiApp extends StatelessWidget {
  const AvrupaRehberiApp({Key? key}) : super(key: key);
  
  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ThemeNotifier(),
      child: Consumer<ThemeNotifier>(
        builder: (context, themeNotifier, child) {
          return MaterialApp(
            title: 'Avrupa Rehberi',
            theme: themeNotifier.currentTheme,
            home: const NavigationWrapper(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}