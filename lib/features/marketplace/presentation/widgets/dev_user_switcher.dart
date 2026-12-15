// Owner: M1.
// DEV ONLY: shown only in mock mode (useMockData)
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/repositories/mock_marketplace_data.dart';
import '../../../auth/presentation/providers/auth_provider.dart';

/// The person icon that opens the "Test as" sheet.
class DevUserSwitcher extends ConsumerWidget {
  /// Creates the button.
  const DevUserSwitcher({super.key});

  // Opens the sheet, then switches to the picked user.
  Future<void> _pickUser(BuildContext context, WidgetRef ref) async {
    final messenger = ScaffoldMessenger.of(context);
    final l10n = AppLocalizations.of(context)!;
    try {
      final userId = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        isScrollControlled: true,
        showDragHandle: true,
        builder: (_) => _buildSheet(l10n, ref.read(authProvider) ?? ''),
      );
      if (userId == null) return;
      ref.read(authProvider.notifier).testAs(userId);
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(
        SnackBar(
          content: Text(l10n.nowTestingAs(mockSellerNames[userId]!)),
        ),
      );
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.somethingWentWrong)));
    }
  }

  // The test users, with a check next to the current one.
  Widget _buildSheet(AppLocalizations l10n, String currentId) {
    const users = [mockFarida, mockSalma, mockOmar, mockYoussef];
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(title: Text(l10n.testAs)),
          for (final id in users)
            Builder(
              builder: (context) => ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppColors.sand,
                  foregroundColor: AppColors.darkBrown,
                  child: Text(mockSellerNames[id]!.substring(0, 1)),
                ),
                title: Text(mockSellerNames[id]!),
                trailing: id == currentId
                    ? const Icon(Icons.check, color: AppColors.sage)
                    : null,
                onTap: () => Navigator.pop(context, id),
              ),
            ),
        ],
      ),
    );
  }

  /// Draws the person icon.
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return IconButton(
      tooltip: AppLocalizations.of(context)!.testAs,
      icon: const Icon(Icons.person_outline),
      onPressed: () => _pickUser(context, ref),
    );
  }
}
