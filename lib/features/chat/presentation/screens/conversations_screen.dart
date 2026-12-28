// Owner: M4.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../core/widgets/error_state.dart';
import '../../../../core/widgets/loading_state.dart';
import '../../../../core/widgets/theme_toggle_button.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../notifications/presentation/widgets/notifications_bell.dart';
import '../providers/chat_providers.dart';
import '../widgets/conversation_tile.dart';

/// The Messages tab: your chats, newest first. Pull down to refresh.
class ConversationsScreen extends ConsumerWidget {
  /// Creates the screen.
  const ConversationsScreen({super.key});

  // Loads the chats again.
  Future<void> _refresh(WidgetRef ref) async {
    ref.invalidate(conversationsProvider);
    try {
      await ref.read(conversationsProvider.future);
    } catch (_) {
      // The screen shows the error.
    }
  }

  /// Draws the title row, then the list or its loading, empty or error state.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final chats = ref.watch(conversationsProvider);
    final list = chats.value;

    Widget body;
    if (chats.isLoading && list == null) {
      body = const LoadingState();
    } else if (chats.hasError && list == null) {
      body = ErrorState(onRetry: () => ref.invalidate(conversationsProvider));
    } else if (list == null || list.isEmpty) {
      body = EmptyState(
        icon: Icons.chat_bubble_outline,
        message: l10n.noChatsYet,
      );
    } else {
      body = RefreshIndicator(
        onRefresh: () => _refresh(ref),
        child: ListView.builder(
          padding: const EdgeInsets.all(AppSpacing.md),
          itemCount: list.length,
          itemBuilder: (context, i) => ConversationTile(conversation: list[i]),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: AppSizes.pageWidth),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsetsDirectional.fromSTEB(
                    AppSpacing.md,
                    AppSpacing.md,
                    AppSpacing.md,
                    0,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.messagesTitle,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      const NotificationsBell(),
                      const ThemeToggleButton(),
                    ],
                  ),
                ),
                Expanded(child: body),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
