
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

// TAB 3: STUDENT PROFILE
class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final Map<String, String> userProfile = {
    'Name': 'Jimia Kideni',
    'Student ID': '2024/dsc/0041/ss',
    'Course': 'Diploma in Computer Science',
    'Year of Study': 'Year 2',
  };

  String avatarUrl = '';

  final Map<String, IconData> profileIcons = {
    'Name': Icons.person,
    'Student ID': Icons.badge,
    'Course': Icons.school,
    'Year of Study': Icons.calendar_month,
  };

  Future<void> editProfile() async {
    final controllers = {
      for (final entry in userProfile.entries)
        entry.key: TextEditingController(text: entry.value),
    };

    final avatarController = TextEditingController(text: avatarUrl);

    final shouldSave = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (final entry in controllers.entries)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: TextField(
                    controller: entry.value,
                    decoration: InputDecoration(
                      labelText: entry.key,
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
              TextField(
                controller: avatarController,
                decoration: const InputDecoration(
                  labelText: 'Avatar Image URL (Optional)',
                  hintText: 'Paste an image URL',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.image),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );

    if (!mounted) return;

    if (shouldSave == true) {
      setState(() {
        for (final entry in controllers.entries) {
          userProfile[entry.key] = entry.value.text.trim();
        }
        avatarUrl = avatarController.text.trim();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile updated successfully!')),
      );
    }

    for (final controller in controllers.values) {
      controller.dispose();
    }
    avatarController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppTheme.pagePadding),
      children: [
        const SizedBox(height: 20),

        // Optional profile avatar
        Center(
          child: CircleAvatar(
            radius: 48,
            backgroundColor: AppTheme.primarySoft,
            child: avatarUrl.isEmpty
                ? const Icon(
                    Icons.person,
                    size: 55,
                    color: AppTheme.primary,
                  )
                : ClipOval(
                    child: Image.network(
                      avatarUrl,
                      width: 96,
                      height: 96,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) {
                        return const Icon(
                          Icons.person,
                          size: 55,
                          color: AppTheme.primary,
                        );
                      },
                    ),
                  ),
          ),
        ),

        const SizedBox(height: 16),

        Text(
          userProfile['Name']!,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineSmall,
        ),

        const SizedBox(height: 6),

        const Text(
          'StudyFlow Student Profile',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppTheme.textSecondary),
        ),

        const SizedBox(height: 12),

        // Edit profile button
        Center(
          child: OutlinedButton.icon(
            onPressed: editProfile,
            icon: const Icon(Icons.edit),
            label: const Text('Edit Profile'),
          ),
        ),

        const SizedBox(height: 24),

        const Text(
          'Personal Information',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppTheme.primaryDark,
          ),
        ),

        const SizedBox(height: 12),

        // Profile information cards
        for (final entry in userProfile.entries)
          Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: AppTheme.primarySoft,
                child: Icon(
                  profileIcons[entry.key],
                  color: AppTheme.primary,
                ),
              ),
              title: Text(
                entry.key,
                style: const TextStyle(
                  color: AppTheme.textSecondary,
                  fontSize: 13,
                ),
              ),
              subtitle: Text(
                entry.value,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textPrimary,
                  fontSize: 15,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
