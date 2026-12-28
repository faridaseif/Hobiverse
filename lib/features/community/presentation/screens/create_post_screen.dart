// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../drafts/data/models/draft.dart';
import '../../../drafts/presentation/widgets/draft_button.dart';
import '../../../drafts/presentation/widgets/draft_guard.dart';
import '../../../drafts/presentation/widgets/save_draft.dart';
import '../../data/models/post.dart';
import '../providers/community_details_provider.dart';
import '../providers/post_providers.dart';
import '../widgets/community_messages.dart';
import '../widgets/post_photos_field.dart';

/// The form to write a new post in a community, or to edit [post].
class CreatePostScreen extends ConsumerStatefulWidget {
  /// Creates the form. Give [post] to edit it instead of writing a new one, or
  /// [draft] to go on with one.
  const CreatePostScreen({
    super.key,
    required this.hobbyId,
    this.post,
    this.draft,
    this.initialType = PostType.discussion,
  });

  final String hobbyId;
  final Post? post;
  final Draft? draft;
  final PostType initialType;

  /// Creates the state that holds the form.
  @override
  ConsumerState<CreatePostScreen> createState() => _CreatePostScreenState();
}

class _CreatePostScreenState extends ConsumerState<CreatePostScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _body = TextEditingController();
  late PostType _type = widget.post?.type ?? widget.initialType;
  List<String> _photos = [];
  int? _draftId;
  late String _unchanged; // the form as it was opened or last saved
  bool _saving = false;

  bool get _isEditing => widget.post != null;

  // Fills the fields from the post or the draft.
  @override
  void initState() {
    super.initState();
    _title.text = widget.post?.title ?? '';
    _body.text = widget.post?.body ?? '';
    final draft = widget.draft;
    if (draft != null) {
      _draftId = draft.id;
      _title.text = draft.data['title'] as String;
      _body.text = draft.data['body'] as String;
      _type = PostType.values.byName(draft.data['type'] as String);
      _photos = draft.photos;
    }
    _unchanged = _content();
  }

  // Everything in the form as one text, to see whether something changed.
  String _content() =>
      [_type.name, _title.text, _body.text, ..._photos].join('\n');

  // Keeps the form as a draft on this device. False when that failed.
  Future<bool> _saveDraft() async {
    final content = _content();
    final id = await saveDraft(
      context,
      ref,
      Draft(
        id: _draftId,
        kind: DraftKind.post,
        title: _title.text.trim().isEmpty ? _body.text.trim() : _title.text,
        data: {
          'hobby_id': widget.hobbyId,
          'type': _type.name,
          'title': _title.text,
          'body': _body.text,
        },
        photos: _photos,
        updatedAt: DateTime.now(),
      ),
    );
    if (id == null) return false;
    _draftId = id;
    _unchanged = content;
    return true;
  }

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
        await dropPublishedDraft(ref, _draftId);
      }
      messenger.showSnackBar(SnackBar(
        content: Text(
          _isEditing ? l10n.communityPostUpdated : l10n.communityPosted,
        ),
      ));
      navigator.pop(_type); // the community shows the tab it is in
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
    // Keeps the community's posts loaded while publishing, also when the form
    // was opened from the drafts instead of from the community.
    if (!_isEditing) ref.watch(communityPostsProvider(widget.hobbyId));
    final l10n = AppLocalizations.of(context)!;
    return DraftGuard(
      enabled: !_isEditing,
      hasChanges: () => _content() != _unchanged,
      onSave: _saveDraft,
      child: _buildScaffold(l10n),
    );
  }

  // The title bar and the fields.
  Widget _buildScaffold(AppLocalizations l10n) {
    const gap = SizedBox(height: AppSpacing.md);
    return Scaffold(
      appBar: AppBar(
        title:
            Text(_isEditing ? l10n.communityEditPost : l10n.communityNewPost),
        actions: [
          if (!_isEditing) DraftButton(onPressed: _saving ? null : _saveDraft),
        ],
      ),
      body: SafeArea(
        child: PageWidth(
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
        )),
      ),
    );
  }
}
