import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../core/ui/show_message.dart';
import '../settings/settings_model.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  Future<void> _pick(ImageSource source) async {
    final settings = context.read<SettingsModel>();
    try {
      final shot = await ImagePicker()
          .pickImage(source: source, maxWidth: 1024, imageQuality: 85);
      if (shot == null || !mounted) return;
      final dir = await getApplicationDocumentsDirectory();
      final saved = await File(shot.path).copy('${dir.path}/avatar.jpg');
      await FileImage(saved).evict();
      if (!mounted) return;
      await settings.setAvatar(saved.path);
      if (mounted) setState(() {});
    } catch (_) {
      if (mounted) showMessage(context, 'Could not save photo');
    }
  }

  Future<void> _takePhoto() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    switch (status) {
      case PermissionStatus.granted:
        await _pick(ImageSource.camera);
      case PermissionStatus.permanentlyDenied:
        final go = await showDialog<bool>(
          context: context,
          builder: (c) => AlertDialog(
            title: const Text('Camera is disabled'),
            content: const Text(
                'Allow camera access in Settings to take a profile photo.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Cancel')),
              FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Open settings')),
            ],
          ),
        );
        if (go == true) await openAppSettings();
      case PermissionStatus.denied:
        showMessage(context, 'Camera is needed to take a photo. Try again.');
      case PermissionStatus.restricted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        showMessage(context, 'Camera access is restricted or limited.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsModel>().avatar;
    final file = path == null ? null : File(path);
    final exists = file?.existsSync() ?? false;
    return Center(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        CircleAvatar(
          radius: 64,
          backgroundImage: exists && file != null ? FileImage(file) : null,
          child:
              exists ? null : const Text('U', style: TextStyle(fontSize: 44)),
        ),
        const SizedBox(height: 24),
        FilledButton.tonal(
            onPressed: () => _pick(ImageSource.gallery),
            child: const Text('Choose photo')),
        OutlinedButton(onPressed: _takePhoto, child: const Text('Take photo')),
      ]),
    );
  }
}
