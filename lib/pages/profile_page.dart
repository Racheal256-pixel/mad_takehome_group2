import 'package:material_ui/material_ui.dart';

// TAB 3: PROFILE (starter page - make it your own!)
//
// This page shows the profile of the person using the app
// (the account owner).
class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  // A Map stores information as key: value pairs.
  // TODO (Profile tab): Replace these with the account owner's details.
  static const Map<String, String> userProfile = {
    'Name': 'Student Name',
    'Student ID': '0000000',
    'Course': 'Your Course',
    'Year of study': 'Year 1',
  };

  @override
  Widget build(BuildContext context) {
    // ListView (not Column) so the page can scroll on small screens
    return ListView(
      padding: const EdgeInsets.all(16.0),
      children: [
        const Center(
          child: CircleAvatar(radius: 40, child: Icon(Icons.person, size: 40)),
        ),
        const SizedBox(height: 10),

        // Read one value from the Map using its key
        Text(
          userProfile['Name']!,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 20),

        // A loop that creates one row for every entry in the Map
        for (var entry in userProfile.entries)
          ListTile(title: Text(entry.key), subtitle: Text(entry.value)),

        // TODO (Your ideas): Add more details to the Map (email, phone,
        // favourite subject), add a profile picture, or let the user
        // edit their name.
      ],
    );
  }
}
