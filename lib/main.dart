import 'package:material_ui/material_ui.dart';

import 'pages/home_page.dart';
import 'theme/app_theme.dart';

// ============================================================
//  STUDYFLOW - GROUP 2 STUDENT TASK MANAGER
// ============================================================
//  Entry point of the application.
//  Folder structure:
//    lib/theme/    -> AppTheme (branding, colours, typography)
//    lib/models/   -> Data classes (Task)
//    lib/pages/    -> App screens / tabs (Home, Tasks, Progress, Profile)
//    lib/widgets/  -> Reusable UI components
// ============================================================

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: AppTheme.appName,
      theme: AppTheme.lightTheme,
      home: const HomePage(),
    );
  }
}
