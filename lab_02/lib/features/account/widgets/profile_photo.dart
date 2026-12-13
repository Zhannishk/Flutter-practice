import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../../../core/ui/show_message.dart';
import '../state/settings_notifier.dart';

/// R31: the profile photo. Camera permission is requested AT THE TAP,
/// every status is handled; permanentlyDenied → our dialog → openAppSettings().
/// R32: the picture is copied to the documents directory (survives restarts).
class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key});

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  Future<void> _pick(ImageSource source) async {
    final settings = context.read<SettingsNotifier>();
    try {
      final shot = await ImagePicker()
          .pickImage(source: source, maxWidth: 1024, imageQuality: 85);
      if (shot == null || !mounted) return; // Cancel → null, handled
      final dir = await getApplicationDocumentsDirectory();
      final saved = await File(shot.path).copy('${dir.path}/avatar.jpg');
      await FileImage(saved).evict(); // same path, new picture
      await settings.setAvatar(saved.path);
      if (mounted) setState(() {});
    } on PlatformException catch (e) {
      if (mounted) showMessage(context, 'Could not open the picker: ${e.code}');
    } on FileSystemException {
      if (mounted) showMessage(context, 'Could not save the photo');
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
            title: const Text('Camera is turned off'),
            content: const Text(
                'Allow camera access in Settings to take a profile photo.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(c, false),
                  child: const Text('Not now')),
              FilledButton(
                  onPressed: () => Navigator.pop(c, true),
                  child: const Text('Open Settings')),
            ],
          ),
        );
        if (go ?? false) await openAppSettings();
      case PermissionStatus.denied:
        showMessage(context, 'The camera is needed to take a photo.');
      case PermissionStatus.restricted:
      case PermissionStatus.limited:
      case PermissionStatus.provisional:
        showMessage(context, 'Camera access is restricted on this device.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final path = context.watch<SettingsNotifier>().avatarPath;
    final file = path == null ? null : File(path);
    final image =
        (file != null && file.existsSync()) ? FileImage(file) : null;
    return Column(children: [
      CircleAvatar(
        radius: 52,
        backgroundImage: image,
        child: image == null ? const Icon(Icons.person, size: 48) : null,
      ),
      const SizedBox(height: 8),
      Wrap(spacing: 8, children: [
        FilledButton.tonalIcon(
          onPressed: () => _pick(ImageSource.gallery),
          icon: const Icon(Icons.photo_library_outlined),
          label: const Text('Choose'),
        ),
        OutlinedButton.icon(
          onPressed: _takePhoto,
          icon: const Icon(Icons.photo_camera_outlined),
          label: const Text('Take photo'),
        ),
      ]),
    ]);
  }
}
