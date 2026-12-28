// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/section_header.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/comment.dart';
import '../../data/models/post.dart';
import '../providers/community_repository_providers.dart';
import '../providers/community_session_provider.dart';
import '../providers/post_providers.dart';
import '../widgets/comment_composer.dart';
import '../widgets/comment_tile.dart';
import '../widgets/community_dialogs.dart';
import '../widgets/community_messages.dart';
import '../widgets/post_tile.dart';
import '../widgets/report_dialog.dart';
import 'create_post_screen.dart';

/// One post with its likes, comments, replies and best answer.
class PostDetailsScreen extends ConsumerStatefulWidget {
  /// Creates the page for the post with [postId].
  const PostDetailsScreen({super.key, required this.postId});

  final String postId;

  /// Creates the state that remembers which comment you reply to.
  @override
  ConsumerState<PostDetailsScreen> createState() => _PostDetailsScreenState();
}

class _PostDetailsScreenState extends ConsumerState<PostDetailsScreen> {
  Comment? _replyTo;

  // Runs an action and shows a SnackBar with [done] or the error.
  // Returns true when the action worked.
  Future<bool> _run(Future<void> Function() action, {String? done}) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      await action();
      if (done != null) {
        messenger.hideCurrentSnackBar();
        messenger.showSnackBar(SnackBar(content: Text(done)));
      }
      return true;
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(communityErrorMessage(l10n, error))),
      );
      return false;
    }
  }

  // Asks first, then deletes the post and goes back.
  Future<void> _deletePost() async {
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    final ok = await confirmDelete(
      context,
      title: l10n.communityDeletePostQuestion,
      message: l10n.communityDeletePostWarning,
    );
    if (!ok) return;
    final deleted = await _run(
      () => ref.read(postDetailsProvider(widget.postId).notifier).deletePost(),
      done: l10n.communityPostDeleted,
    );
    if (deleted) navigator.pop();
  }

  // Opens the form filled with the post.
  void _editPost(Post post) {
    Navigator.of(context).push(MaterialPageRoute(
      builder: (_) => CreatePostScreen(hobbyId: post.hobbyId, post: post),
    ));
  }

  // Saves a comment, or a reply if one was chosen.
  Future<bool> _send(String text) async {
    final saved = await _run(() => ref
        .read(postCommentsProvider(widget.postId).notifier)
        .addComment(text, parentId: _replyTo?.id));
    if (saved && mounted) setState(() => _replyTo = null);
    return saved;
  }

  // Asks for the new text, then saves it.
  Future<void> _editComment(Comment comment) async {
    final text = await editCommentText(context, comment.body);
    if (text == null || text == comment.body) return;
    await _run(() => ref
        .read(postCommentsProvider(widget.postId).notifier)
        .updateComment(comment.id, text));
  }

  // Asks first, then deletes the comment and its replies.
  Future<void> _deleteComment(Comment comment) async {
    final l10n = AppLocalizations.of(context)!;
    final ok = await confirmDelete(
      context,
      title: l10n.communityDeleteCommentQuestion,
      message: l10n.communityDeleteCommentWarning,
    );
    if (!ok) return;
    if (_replyTo?.id == comment.id) setState(() => _replyTo = null);
    await _run(
      () => ref
          .read(postCommentsProvider(widget.postId).notifier)
          .deleteComment(comment.id),
      done: l10n.communityCommentDeleted,
    );
  }

  /// Draws the loading, error, deleted or full page.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final details = ref.watch(postDetailsProvider(widget.postId));

    if (details.hasError && !details.isLoading) {
      return Scaffold(
        appBar: AppBar(),
        body: ErrorState(
          onRetry: () => ref.invalidate(postDetailsProvider(widget.postId)),
        ),
      );
    }
    if (!details.hasValue) {
      return Scaffold(appBar: AppBar(), body: const LoadingState());
    }
    final post = details.value;
    if (post == null) {
      return Scaffold(
        appBar: AppBar(),
        body: EmptyState(
          icon: Icons.delete_outline,
          message: l10n.communityPostNotFound,
        ),
      );
    }
    return _buildPage(l10n, post);
  }

  // The post, the comments and the composer.
  Widget _buildPage(AppLocalizations l10n, Post post) {
    final isMine = post.authorId == ref.watch(communityCurrentUserProvider);
    final repository = ref.watch(postsRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        actions: [
          // Edit and Delete for your own post, Report for anyone else's.
          PopupMenuButton<VoidCallback>(
            tooltip: l10n.communityMoreActions,
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              if (isMine) ...[
                PopupMenuItem(
                  value: () => _editPost(post),
                  child: Text(l10n.edit),
                ),
                PopupMenuItem(value: _deletePost, child: Text(l10n.delete)),
              ] else
                PopupMenuItem(
                  value: () => showReportDialog(
                    context,
                    targetType: ReportTarget.post,
                    targetId: post.id,
                    title: l10n.communityReportPost,
                  ),
                  child: Text(l10n.communityReport),
                ),
            ],
          ),
        ],
      ),
      body: PageWidth(
          child: Column(
        children: [
          Expanded(
            child: RefreshIndicator(
              onRefresh: () async {
                ref.invalidate(postCommentsProvider(widget.postId));
                ref.invalidate(postDetailsProvider(widget.postId));
                await ref.read(postDetailsProvider(widget.postId).future);
              },
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  PostTile(
                    expanded: true,
                    post: post,
                    imageUrl: repository.getImageUrl,
                    onLike: () => _run(() => ref
                        .read(postDetailsProvider(widget.postId).notifier)
                        .toggleLike()),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  SectionHeader(
                    title: post.isQuestion
                        ? l10n.communityAnswersTitle
                        : l10n.communityCommentsTitle,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ..._buildComments(l10n, post, isMine),
                ],
              ),
            ),
          ),
          CommentComposer(
            hint: post.isQuestion
                ? l10n.communityWriteAnswer
                : l10n.communityWriteComment,
            replyingTo: _replyTo == null
                ? null
                : ref.watch(memberNameProvider(_replyTo!.authorId)),
            onCancelReply: () => setState(() => _replyTo = null),
            onSend: _send,
          ),
        ],
      )),
    );
  }

  // Each top-level comment followed by its replies. On a question the
  // best answer comes first.
  List<Widget> _buildComments(AppLocalizations l10n, Post post, bool isMine) {
    final comments = ref.watch(postCommentsProvider(widget.postId));
    if (comments.hasError && !comments.isLoading) {
      return [
        ErrorState(
          onRetry: () => ref.invalidate(postCommentsProvider(widget.postId)),
        ),
      ];
    }
    final all = comments.value;
    if (all == null) return const [LoadingState()];
    if (all.isEmpty) {
      return [
        EmptyState(
          icon: Icons.chat_bubble_outline,
          message: post.isQuestion
              ? l10n.communityNoAnswers
              : l10n.communityNoComments,
        ),
      ];
    }

    final topLevel = all.where((c) => !c.isReply).toList();
    if (post.isQuestion) {
      // A stable sort: the best answer first, the rest stay oldest first.
      final best = topLevel.where((c) => c.isBestAnswer).toList();
      topLevel.removeWhere((c) => c.isBestAnswer);
      topLevel.insertAll(0, best);
    }
    final me = ref.watch(communityCurrentUserProvider);
    return [
      for (final parent in topLevel) ...[
        _buildTile(parent, post, isMine, me),
        for (final reply in all.where((c) => c.parentId == parent.id))
          _buildTile(reply, post, isMine, me),
      ],
    ];
  }

  // One comment with only the actions this user may take.
  Widget _buildTile(Comment comment, Post post, bool isMyPost, String me) {
    final isMyComment = comment.authorId == me;
    final notifier = ref.read(postCommentsProvider(widget.postId).notifier);
    return CommentTile(
      key: ValueKey(comment.id),
      comment: comment,
      onReply:
          comment.isReply ? null : () => setState(() => _replyTo = comment),
      onEdit: isMyComment ? () => _editComment(comment) : null,
      onDelete: isMyComment ? () => _deleteComment(comment) : null,
      onToggleBest: isMyPost && post.isQuestion
          ? () => _run(() => notifier.toggleBestAnswer(comment))
          : null,
      onReport: isMyComment
          ? null
          : () => showReportDialog(
                context,
                targetType: ReportTarget.comment,
                targetId: comment.id,
                title: AppLocalizations.of(context)!.communityReportComment,
              ),
    );
  }
}
