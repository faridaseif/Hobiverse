// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../location/data/services/location_service.dart';
import '../../../location/presentation/providers/location_providers.dart';
import '../../data/models/profile.dart';
import '../providers/profile_providers.dart';
import '../widgets/profile_avatar.dart';

/// Changes your photo, name, username, bio and governorate.
class EditProfileScreen extends ConsumerStatefulWidget {
  /// Creates the screen, filled in with [profile].
  const EditProfileScreen({super.key, required this.profile});

  final Profile profile;

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  static const _bioLimit = 160;

  final _formKey = GlobalKey<FormState>();
  late final _fullName = TextEditingController(text: widget.profile.fullName);
  late final _username = TextEditingController(text: widget.profile.username);
  late final _bio = TextEditingController(text: widget.profile.bio);
  late String? _avatarUrl = widget.profile.avatarUrl;
  late int? _governorateId = widget.profile.governorateId;
  bool _isSaving = false;
  bool _isUploading = false;
  bool _isLocating = false;

  @override
  void dispose() {
    _fullName.dispose();
    _username.dispose();
    _bio.dispose();
    super.dispose();
  }

  // Shows a message at the bottom of the screen.
  void _show(String message) {
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  // The repository's own message, or a general one.
  String _errorText(AppLocalizations l10n, Object error) {
    final text = error.toString();
    if (!text.startsWith('Exception: ')) return l10n.somethingWentWrong;
    return text.substring('Exception: '.length);
  }

  // Picks a photo from the gallery and uploads it right away.
  // It becomes your avatar only when you press Save.
  Future<void> _changePhoto() async {
    final l10n = AppLocalizations.of(context)!;
    try {
      final path = await ref.read(avatarPickerProvider).pick();
      if (path == null) return;
      setState(() => _isUploading = true);
      final url = await ref.read(myProfileProvider.notifier).uploadAvatar(path);
      if (mounted) setState(() => _avatarUrl = url);
    } catch (e) {
      _show(_errorText(l10n, e));
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  // Checks the form, saves, then goes back to the profile.
  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    try {
      final old = widget.profile;
      final bio = _bio.text.trim();
      final fullName = _fullName.text.trim();
      await ref.read(myProfileProvider.notifier).save(
            Profile(
              id: old.id,
              username: _username.text.trim(),
              fullName: fullName.isEmpty ? null : fullName,
              avatarUrl: _avatarUrl,
              bio: bio.isEmpty ? null : bio,
              governorateId: _governorateId,
              createdAt: old.createdAt,
            ),
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.profileSaved)));
      navigator.pop();
    } catch (e) {
      _show(_errorText(l10n, e));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // The photo with a small camera button on its corner.
  Widget _buildPhoto(AppLocalizations l10n) {
    return Center(
      child: Stack(
        children: [
          ProfileAvatar(url: _avatarUrl, name: _fullName.text),
          PositionedDirectional(
            end: 0,
            bottom: 0,
            child: IconButton.filled(
              tooltip: l10n.changePhoto,
              onPressed: _isUploading ? null : _changePhoto,
              icon: _isUploading
                  ? const SizedBox.square(
                      dimension: AppSizes.spinner,
                      child: CircularProgressIndicator(
                        strokeWidth: AppSizes.spinnerStroke,
                      ),
                    )
                  : const Icon(Icons.photo_camera_outlined),
            ),
          ),
        ],
      ),
    );
  }

  // Finds the governorate from the phone's location and picks it.
  Future<void> _useMyLocation() async {
    final l10n = AppLocalizations.of(context)!;
    final language = Localizations.localeOf(context).languageCode;
    setState(() => _isLocating = true);
    try {
      final id = await ref.read(locationServiceProvider).detectGovernorateId();
      final places = await ref.read(governoratesProvider.future);
      var name = '';
      for (final place in places) {
        if (place.id == id) name = place.nameFor(language);
      }
      if (!mounted) return;
      setState(() => _governorateId = id);
      _show(l10n.locationFound(name));
    } on LocationOffException {
      _show(l10n.locationOff);
    } on LocationDeniedException {
      _show(l10n.locationDenied);
    } catch (_) {
      _show(l10n.somethingWentWrong);
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  // The governorate menu, in the app's language.
  Widget _buildGovernorate(AppLocalizations l10n) {
    final language = Localizations.localeOf(context).languageCode;
    final places = ref.watch(governoratesProvider).value ?? [];
    return DropdownButtonFormField<int>(
      // A new key redraws the menu when "Use my location" changes it.
      key: ValueKey(_governorateId),
      initialValue: _governorateId,
      menuMaxHeight: AppSizes.menuHeight,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.governorate,
        prefixIcon: const Icon(Icons.location_on_outlined),
      ),
      items: [
        for (final place in places)
          DropdownMenuItem(
              value: place.id, child: Text(place.nameFor(language))),
      ],
      onChanged: (id) => setState(() => _governorateId = id),
    );
  }

  /// Draws the photo, the form and the Save button.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l10n.editProfile)),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
            child: Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  _buildPhoto(l10n),
                  const SizedBox(height: AppSpacing.lg),
                  TextFormField(
                    controller: _fullName,
                    textInputAction: TextInputAction.next,
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? l10n.enterYourName : null,
                    decoration: InputDecoration(
                      labelText: l10n.fullName,
                      prefixIcon: const Icon(Icons.badge_outlined),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _username,
                    textInputAction: TextInputAction.next,
                    validator: (v) => RegExp(r'^[a-zA-Z0-9_]{3,20}$')
                            .hasMatch((v ?? '').trim())
                        ? null
                        : l10n.usernameRule,
                    decoration: InputDecoration(
                      labelText: l10n.username,
                      prefixIcon: const Icon(Icons.alternate_email),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  _buildGovernorate(l10n),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      onPressed: _isLocating ? null : _useMyLocation,
                      icon: _isLocating
                          ? const SizedBox.square(
                              dimension: AppSizes.spinner,
                              child: CircularProgressIndicator(
                                strokeWidth: AppSizes.spinnerStroke,
                              ),
                            )
                          : const Icon(Icons.my_location),
                      label: Text(l10n.useMyLocation),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  TextFormField(
                    controller: _bio,
                    maxLines: 3,
                    maxLength: _bioLimit,
                    validator: (v) => (v ?? '').trim().length > _bioLimit
                        ? l10n.bioTooLong
                        : null,
                    decoration: InputDecoration(
                      labelText: l10n.bio,
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  AppButton(
                    label: l10n.saveChanges,
                    isLoading: _isSaving,
                    onPressed: _isUploading ? null : _save,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
