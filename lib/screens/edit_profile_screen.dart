import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/chat_app_state.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _nameController = TextEditingController();
  final _statusController = TextEditingController();
  final _photoController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final user = context.read<ChatAppState>().currentUser;
    if (user != null) {
      _nameController.text = user.name;
      _statusController.text = user.status;
      _photoController.text = user.photoUrl;
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _statusController.dispose();
    _photoController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    await context.read<ChatAppState>().updateProfile(
          name: _nameController.text,
          status: _statusController.text,
          photoUrl: _photoController.text,
        );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Profile updated successfully.')),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'Your full name',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _statusController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Status',
                hintText: 'Tell people what you are up to',
              ),
            ),
            const SizedBox(height: 14),
            TextField(
              controller: _photoController,
              decoration: const InputDecoration(
                labelText: 'Photo URL',
                hintText: 'Optional image URL',
              ),
            ),
            const SizedBox(height: 22),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _save,
                child: const Text('Save Changes'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
