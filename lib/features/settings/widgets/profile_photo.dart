import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:provider/provider.dart';

import '../settings_model.dart';

/// Avatar with gallery and camera. The camera permission is asked at the tap,
/// every status is handled, and the photo is copied to the documents
/// directory so it survives a restart.
class ProfilePhoto extends StatefulWidget {
  const ProfilePhoto({super.key});

  @override
  State<ProfilePhoto> createState() => _ProfilePhotoState();
}

class _ProfilePhotoState extends State<ProfilePhoto> {
  final _picker = ImagePicker();

  Future<XFile?> _pick(ImageSource source) async {
    try {
      return await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        imageQuality: 85,
      );
    } on PlatformException {
      if (mounted) _snack('Could not open the picker');
      return null;
    }
  }

  Future<void> _keep(XFile? picked) async {
    if (picked == null) return;
    final dir = await getApplicationDocumentsDirectory();
    final target = '${dir.path}/avatar.jpg';
    await File(picked.path).copy(target);
    await FileImage(File(target)).evict();
    if (!mounted) return;
    await context.read<SettingsModel>().setAvatarPath(target);
  }

  Future<void> _choose() async {
    final picked = await _pick(ImageSource.gallery);
    if (!mounted) return;
    await _keep(picked);
  }

  Future<void> _take() async {
    final status = await Permission.camera.request();
    if (!mounted) return;
    if (status.isGranted || status.isLimited) {
      final picked = await _pick(ImageSource.camera);
      if (!mounted) return;
      await _keep(picked);
    } else if (status.isPermanentlyDenied || status.isRestricted) {
      await _askToOpenSettings();
    } else {
      _snack(
        'Camera permission is needed to take a photo. '
        'You can still choose one from the gallery.',
      );
    }
  }

  Future<void> _askToOpenSettings() async {
    final open = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Camera access is off'),
        content: const Text(
          'To take a photo, allow the camera in the app settings.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Open settings'),
          ),
        ],
      ),
    );
    if (open ?? false) await openAppSettings();
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  @override
  Widget build(BuildContext context) {
    final path = context.select((SettingsModel s) => s.avatarPath);
    final file = path == null ? null : File(path);
    final image = file != null && file.existsSync() ? FileImage(file) : null;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          CircleAvatar(
            radius: 48,
            backgroundImage: image,
            child: image == null ? const Icon(Icons.person, size: 48) : null,
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              FilledButton.tonalIcon(
                onPressed: _choose,
                icon: const Icon(Icons.photo_library_outlined),
                label: const Text('Gallery'),
              ),
              OutlinedButton.icon(
                onPressed: _take,
                icon: const Icon(Icons.photo_camera_outlined),
                label: const Text('Camera'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
