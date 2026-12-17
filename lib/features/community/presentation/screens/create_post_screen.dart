// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/post.dart';
import '../providers/community_details_provider.dart';
import '../providers/post_providers.dart';
import '../widgets/community_messages.dart';
import '../widgets/post_photos_field.dart';

/// The form to write a new post in a community, or to edit [post].
class CreatePostScreen extends ConsumerStatefulWidget {
  /// Creates the form. Give [post] to edit it instead of writing a new one.
  const CreatePostScreen({
    super.key,
    required this.hobbyId,
    this.post,
    this.initialType = PostType.discussion,
  });

  final String hobbyId;
  final Post? post;
  final PostType initialType;

  /// Creates the state that holds the form.
  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.post?.title ?? '');
  late final _body = TextEditingController(text: widget.post?.body ?? '');
  late PostType _type = widget.post?.type ?? widget.initialType;
  List<String> _photos = [];
  bool _saving = false;

  bool get _isEditing => widget.post != null;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  // Checks the text against the posts table limits.
  String? _checkBody(String? value) {
    final l10n = AppLocalizations.of(context)!;
    final text = (value ?? '').trim();
    if (text.isEmpty) return l10n.communityTextRequired;
    if (text.length > Post.maxBody) {
      return l10n.communityTextTooLong(Post.maxBody);
    }
    return null;
  }

  // The title is optional but has a limit.
  String? _checkTitle(String? value) {
    final l10n = AppLocalizations.of(context)!;
    if ((value ?? '').trim().length > Post.maxTitle) {
      return l10n.communityTextTooLong(Post.maxTitle);
    }
    return null;
  }

  // Saves the post, says so and closes the form.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await ref
            .read(postDetailsProvider(widget.post!.id).notifier)
            .updatePost(
              type: _type,
              title: _title.text,
              body: _body.text,
            );
      } else {
        await ref
            .read(communityPostsProvider(widget.hobbyId).notifier)
            .createPost(
              type: _type,
              title: _title.text,
              body: _body.text,
              imagePaths: _photos,
            );
      }
      messenger.showSnackBar(SnackBar(
        content: Text(
          _isEditing ? l10n.communityPostUpdated : l10n.communityPosted,
        ),
      ));
      navigator.pop();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(communityErrorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // The type picker with a short explanation under it.
  Widget _buildTypeField(AppLocalizations l10n) {
    return DropdownButtonFormField<PostType>(
      initialValue: _type,
      decoration: InputDecoration(
        labelText: l10n.communityPostType,
        helperText: l10n.communityTypeHelp,
        helperMaxLines: 2,
      ),
      items: [
        DropdownMenuItem(
          value: PostType.discussion,
          child: Text(l10n.communityTypeDiscussion),
        ),
        DropdownMenuItem(
          value: PostType.question,
          child: Text(l10n.communityTypeQuestion),
        ),
        DropdownMenuItem(
          value: PostType.showcase,
          child: Text(l10n.communityTypeShowcase),
        ),
      ],
      onChanged: (value) => setState(() => _type = value ?? _type),
    );
  }

  /// Draws the form.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      appBar: AppBar(
        title:
            Text(_isEditing ? l10n.communityEditPost : l10n.communityNewPost),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _buildTypeField(l10n),
              gap,
              TextFormField(
                controller: _title,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.communityPostTitle),
                validator: _checkTitle,
              ),
              gap,
              TextFormField(
                controller: _body,
                minLines: 4,
                maxLines: 10,
                decoration: InputDecoration(
                  labelText: l10n.communityPostBody,
                  alignLabelWithHint: true,
                ),
                validator: _checkBody,
              ),
              gap,
              if (_isEditing)
                Text(
                  l10n.communityPhotosLocked,
                  style: Theme.of(context).textTheme.bodySmall,
                )
              else
                PostPhotosField(
                  photos: _photos,
                  onChanged: (photos) => setState(() => _photos = photos),
                ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: _isEditing ? l10n.saveChanges : l10n.communityPublish,
                icon: _isEditing ? Icons.check : Icons.send,
                isLoading: _saving,
                onPressed: _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
