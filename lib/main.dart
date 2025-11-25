import 'package:flutter/material.dart';
import 'package:upwrkz/features/introduction/presentation/pages/post_job.dart';

import 'core/theme/theme.dart';

// void main() {
//   runApp(
//     MultiProvider(
//       providers: [ChangeNotifierProvider(create: (_) => AuthProvider())],
//       child: const MyApp(),
//     ),
//   );
// }

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Upwrkz',
      theme: AppTheme.lightTheme,
      home: const PostJob(),
    );
  }
}
