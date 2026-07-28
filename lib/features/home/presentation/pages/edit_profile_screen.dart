import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:telegram_bot/features/home/presentation/pages/avatar_cropper_screen.dart';
import '../../../../core/providers/user_provider.dart';
import '../../../../core/providers/language_provider.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/localization/app_localizations.dart';

class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _usernameController;
  late TextEditingController _emailController;
  File? _avatarFile;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    final userProvider = context.read<UserProvider>();
    _usernameController = TextEditingController(text: userProvider.displayName);
    _emailController = TextEditingController(text: userProvider.email);
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      if (!mounted) return;
      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => AvatarCropperScreen(
                imagePath: pickedFile.path,
                onCropComplete: (croppedPath) {
                  setState(() {
                    _avatarFile = File(croppedPath);
                  });
                },
              ),
        ),
      );
    }
  }

  /// Shows a bottom sheet with "Change Photo" and, if a photo already
  /// exists (either newly picked or the current server avatar), "View Photo".
  Future<void> _showAvatarOptions() async {
    final currentLanguage = context.read<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);

    final userProvider = context.read<UserProvider>();
    final currentAvatar = userProvider.currentUser?.avatar;
    final hasCurrentImage =
        _avatarFile != null ||
        (currentAvatar != null &&
            currentAvatar != '-' &&
            currentAvatar.isNotEmpty);

    if (!mounted) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF0F1D32),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 12),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.white24,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              const SizedBox(height: 12),
              ListTile(
                leading: const Icon(
                  Icons.photo_library_outlined,
                  color: Color(0xFF00CED1),
                ),
                title: Text(
                  localizations.changePhoto,
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickImage();
                },
              ),
              if (hasCurrentImage)
                ListTile(
                  leading: const Icon(
                    Icons.visibility_outlined,
                    color: Color(0xFF00CED1),
                  ),
                  title: Text(
                    localizations.viewPhoto,
                    style: const TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _viewAvatar();
                  },
                ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  /// Opens the current avatar (local pending file or network image) in a
  /// full-screen, pinch-to-zoom viewer.
  void _viewAvatar() {
    final userProvider = context.read<UserProvider>();
    final currentAvatar = userProvider.currentUser?.avatar;

    final ImageProvider imageProvider =
        _avatarFile != null
            ? FileImage(_avatarFile!)
            : NetworkImage(
              currentAvatar!.startsWith('http')
                  ? currentAvatar
                  : 'https://testapi.chanceflip.com/$currentAvatar',
            );

    Navigator.push(
      context,
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (context) => AvatarViewerScreen(imageProvider: imageProvider),
      ),
    );
  }

  Future<void> _saveProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    final userProvider = context.read<UserProvider>();

    final response = await ApiService.instance.setProfile(
      userName: _usernameController.text.trim(),
      email: _emailController.text.trim(),
      avatarPath: _avatarFile?.path,
    );

    debugPrint('📥 set_profile response: ${response.data}');

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (response.success) {
      String newAvatar = userProvider.currentUser?.avatar ?? '';
      if (response.data != null) {
        if (response.data['data'] != null &&
            response.data['data']['avatar'] != null) {
          newAvatar = response.data['data']['avatar'];
        } else if (response.data['avatar'] != null) {
          newAvatar = response.data['avatar'];
        }
      }

      final updatedUser = userProvider.currentUser!.copyWith(
        userName: _usernameController.text.trim(),
        email: _emailController.text.trim(),
        avatar: newAvatar,
      );

      await userProvider.updateUser(updatedUser);

      if (mounted) {
        final localizations = AppLocalizations(
          context.read<LanguageProvider>().currentLanguage,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.profileUpdatedSuccessfully),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentLanguage = context.watch<LanguageProvider>().currentLanguage;
    final localizations = AppLocalizations(currentLanguage);
    final userProvider = context.watch<UserProvider>();
    final displayName = userProvider.displayName;
    final currentAvatar = userProvider.currentUser?.avatar;

    return Scaffold(
      extendBodyBehindAppBar: true,
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        title: Text(
          localizations.editProfileTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF07101E), Color(0xFF0A1628), Color(0xFF0F1D32)],
            stops: [0.0, 0.45, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 20),

                  GestureDetector(
                    onTap: _showAvatarOptions,
                    child: Container(
                      width: 120,
                      height: 120,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          colors: [Color(0xFF3B82F6), Color(0xFF8B5CF6)],
                        ),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.2),
                          width: 3,
                        ),
                      ),
                      child:
                          _avatarFile != null
                              ? ClipOval(
                                child: Image.file(
                                  _avatarFile!,
                                  fit: BoxFit.cover,
                                ),
                              )
                              : currentAvatar != null &&
                                  currentAvatar != '-' &&
                                  currentAvatar.isNotEmpty
                              ? ClipOval(
                                child: Image.network(
                                  currentAvatar.startsWith('http')
                                      ? currentAvatar
                                      : 'https://testapi.chanceflip.com/$currentAvatar',

                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) {
                                    return Center(
                                      child: Text(
                                        displayName.isNotEmpty
                                            ? displayName[0].toUpperCase()
                                            : 'U',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 48,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              )
                              : Center(
                                child: Text(
                                  displayName.isNotEmpty
                                      ? displayName[0].toUpperCase()
                                      : 'U',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    localizations.tapToChangeAvatar,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.6),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 32),

                  TextFormField(
                    controller: _usernameController,
                    style: const TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      labelText: localizations.username,
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(
                        Icons.person_outline,
                        color: Color(0xFF00CED1),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return localizations.pleaseEnterUsername;
                      if (value.length < 3)
                        return localizations.usernameMinLength;
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  TextFormField(
                    controller: _emailController,
                    style: const TextStyle(color: Colors.white),
                    keyboardType: TextInputType.emailAddress,
                    decoration: InputDecoration(
                      labelText: localizations.email,
                      labelStyle: const TextStyle(color: Colors.white70),
                      prefixIcon: const Icon(
                        Icons.email_outlined,
                        color: Color(0xFF00CED1),
                      ),
                      filled: true,
                      fillColor: Colors.white.withOpacity(0.05),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty)
                        return localizations.pleaseEnterEmail;
                      if (!value.contains('@'))
                        return localizations.pleaseEnterValidEmail;
                      return null;
                    },
                  ),
                  const SizedBox(height: 32),

                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _saveProfile,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF00CED1),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        elevation: 8,
                      ),
                      child:
                          _isLoading
                              ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor: AlwaysStoppedAnimation<Color>(
                                    Colors.white,
                                  ),
                                ),
                              )
                              : Text(
                                localizations.saveChanges,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                    ),
                  ),
                  const SizedBox(height: 80),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Full-screen, pinch-to-zoom viewer for the profile avatar.
/// Accepts any ImageProvider so it works for both a freshly-picked local
/// file (FileImage) and the current server avatar (NetworkImage).
class AvatarViewerScreen extends StatelessWidget {
  final ImageProvider imageProvider;

  const AvatarViewerScreen({super.key, required this.imageProvider});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: InteractiveViewer(
          minScale: 1.0,
          maxScale: 4.0,
          child: Image(
            image: imageProvider,
            fit: BoxFit.contain,
            loadingBuilder: (context, child, progress) {
              if (progress == null) return child;
              return const CircularProgressIndicator(color: Color(0xFF00CED1));
            },
            errorBuilder: (context, error, stackTrace) {
              return const Icon(
                Icons.broken_image_outlined,
                color: Colors.white38,
                size: 64,
              );
            },
          ),
        ),
      ),
    );
  }
}
