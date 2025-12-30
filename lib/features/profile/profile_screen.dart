import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/user_profile_provider.dart';
import '../../providers/auth_provider.dart';
import '../../providers/minio_provider.dart';
import '../../providers/telemetry_provider.dart';
import '../../app/theme.dart';
import '../../domain/models/user_profile.dart';

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final cigsCtrl = TextEditingController(text: "0");
  bool saving = false;
  bool uploadingPicture = false;
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void dispose() {
    cigsCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final profileAsync = ref.watch(userProfileProvider);

    return profileAsync.when(
      data: (profile) {
        if (cigsCtrl.text == "0" && profile.cigarettesPerDay > 0) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            cigsCtrl.text = profile.cigarettesPerDay.toString();
          });
        }

        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text("Profile", style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 16),

              // Profile Picture Upload Widget
              Center(child: _buildProfilePictureWidget(context, ref, profile)),
              const SizedBox(height: 24),

              Text("Quit Date", style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: 10),
              Card(
                elevation: 0,
                child: ListTile(
                  title: Text(
                    profile.quitDateTime == null
                        ? "Not set"
                        : "${profile.quitDateTime!.day}/${profile.quitDateTime!.month}/${profile.quitDateTime!.year}",
                  ),
                  trailing: const Icon(Icons.calendar_today),
                  onTap: () =>
                      _pickQuitDate(context, ref, profile.quitDateTime),
                ),
              ),

              const SizedBox(height: 16),
              Text(
                "Cigarettes per Day",
                style: Theme.of(context).textTheme.labelLarge,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: cigsCtrl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: "0",
                ),
              ),

              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: saving ? null : () => _save(context, ref),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  foregroundColor: AppTheme.backgroundDark,
                ),
                child: saving
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text("Save"),
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: () {
                  ref.read(authProvider.notifier).logout();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red.shade50,
                  foregroundColor: Colors.red,
                  elevation: 0,
                ),
                child: const Text("Logout"),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Future<void> _pickQuitDate(
    BuildContext context,
    WidgetRef ref,
    DateTime? currentDate,
  ) async {
    final now = DateTime.now();
    final initial = currentDate ?? now;
    final d = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: now,
      initialDate: initial.isAfter(now) ? now : initial,
    );
    if (d == null) return;

    // Keep time simple for MVP: set at noon local
    final newDate = DateTime(d.year, d.month, d.day, 12);
    await ref.read(userProfileProvider.notifier).updateQuitDate(newDate);
  }

  Future<void> _save(BuildContext context, WidgetRef ref) async {
    setState(() => saving = true);

    final cigs = int.tryParse(cigsCtrl.text) ?? 0;
    await ref
        .read(userProfileProvider.notifier)
        .updateCigarettesPerDay(cigs.clamp(0, 200));

    if (!mounted) return;
    setState(() => saving = false);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Saved")));
  }

  Widget _buildProfilePictureWidget(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) {
    final profilePictureUrl = profile.profilePictureUrl;

    return Stack(
      children: [
        GestureDetector(
          onTap: uploadingPicture
              ? null
              : () => _showImageSourceDialog(context, ref, profile),
          child: Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppTheme.primary, width: 3),
              image: profilePictureUrl != null && profilePictureUrl.isNotEmpty
                  ? DecorationImage(
                      image: NetworkImage(profilePictureUrl),
                      fit: BoxFit.cover,
                      onError: (exception, stackTrace) {
                        // Handle image load error - could show placeholder
                      },
                    )
                  : null,
            ),
            child: profilePictureUrl == null || profilePictureUrl.isEmpty
                ? Icon(Icons.person, size: 60, color: Colors.grey.shade400)
                : null,
          ),
        ),
        if (uploadingPicture)
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.black.withValues(alpha: 0.5),
              ),
              child: const Center(
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              ),
            ),
          ),
        Positioned(
          bottom: 0,
          right: 0,
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppTheme.primary,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: Icon(Icons.camera_alt, size: 20, color: Colors.white),
          ),
        ),
      ],
    );
  }

  Future<void> _showImageSourceDialog(
    BuildContext context,
    WidgetRef ref,
    UserProfile profile,
  ) async {
    if (!mounted) return;

    final result = await showModalBottomSheet<String>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Choose from Gallery'),
              onTap: () => Navigator.pop(context, 'gallery'),
            ),
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Take Photo'),
              onTap: () => Navigator.pop(context, 'camera'),
            ),
            if (profile.profilePictureUrl != null &&
                profile.profilePictureUrl!.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.red),
                title: const Text(
                  'Remove Photo',
                  style: TextStyle(color: Colors.red),
                ),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
          ],
        ),
      ),
    );

    if (result == null) return;

    if (result == 'remove') {
      final shouldRemove = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Remove Photo'),
          content: const Text(
            'Are you sure you want to remove your profile picture?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Remove', style: TextStyle(color: Colors.red)),
            ),
          ],
        ),
      );
      if (shouldRemove == true) {
        await _removeProfilePicture(context, ref);
      }
      return;
    }

    final source = result == 'camera'
        ? ImageSource.camera
        : ImageSource.gallery;
    await _pickAndUploadImage(context, ref, source);
  }

  Future<void> _pickAndUploadImage(
    BuildContext context,
    WidgetRef ref,
    ImageSource source,
  ) async {
    try {
      final pickedFile = await _imagePicker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );

      if (pickedFile == null) return;

      setState(() => uploadingPicture = true);

      final telemetry = ref.read(telemetryServiceProvider);
      await telemetry.traceAction('profile_picture_upload', () async {
        final minioService = ref.read(minioServiceProvider);

        // Generate unique filename using timestamp and user ID
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final fileName = 'profile_$timestamp.jpg';

        // Upload to MinIO
        await minioService.uploadFile(fileName, pickedFile.path);

        // Get the URL
        final url = minioService.getFileUrl(fileName);

        // Save URL to profile
        await ref
            .read(userProfileProvider.notifier)
            .updateProfilePictureUrl(url);
      });

      if (!mounted) return;

      setState(() => uploadingPicture = false);

      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile picture updated')));
    } catch (e) {
      if (!mounted) return;

      setState(() => uploadingPicture = false);

      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error uploading picture: $e')));
    }
  }

  Future<void> _removeProfilePicture(
    BuildContext context,
    WidgetRef ref,
  ) async {
    try {
      setState(() => uploadingPicture = true);

      // Remove URL from profile (don't delete from MinIO for now - could be done later)
      await ref
          .read(userProfileProvider.notifier)
          .updateProfilePictureUrl(null);

      if (!mounted) return;

      setState(() => uploadingPicture = false);

      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Profile picture removed')));
    } catch (e) {
      if (!mounted) return;

      setState(() => uploadingPicture = false);

      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error removing picture: $e')));
    }
  }
}
