// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../l10n/app_localizations.dart';
import '../../data/models/report.dart';
import '../providers/community_repository_providers.dart';
import 'community_messages.dart';

/// Asks for a reason, files the report, and shows a SnackBar with the
/// result. [title] says what is reported, e.g. "Report this post".
Future<void> showReportDialog(
  BuildContext context, {
  required ReportTarget targetType,
  required String targetId,
  required String title,
}) async {
  final messenger = ScaffoldMessenger.of(context);
  final message = await showDialog<String>(
    context: context,
    builder: (_) => ReportDialog(
      targetType: targetType,
      targetId: targetId,
      title: title,
    ),
  );
  if (message == null) return; // cancelled
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

/// The report form: a reason, optional details, Cancel and Send.
/// It closes with the message to show, or null when cancelled.
class ReportDialog extends ConsumerStatefulWidget {
  /// Creates the dialog for one target.
  const ReportDialog({
    super.key,
    required this.targetType,
    required this.targetId,
    required this.title,
  });

  final ReportTarget targetType;
  final String targetId;
  final String title;

  /// Creates the state that holds the form.
  @override
  ConsumerState<ReportDialog> createState() => _ReportDialogState();
}

class _ReportDialogState extends ConsumerState<ReportDialog> {
  final _formKey = GlobalKey<FormState>();
  final _details = TextEditingController();
  ReportReason? _reason;
  bool _sending = false;

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  // The label for each reason, in the app's language.
  String _label(AppLocalizations l10n, ReportReason reason) {
    switch (reason) {
      case ReportReason.spam:
        return l10n.communityReportSpam;
      case ReportReason.scam:
        return l10n.communityReportScam;
      case ReportReason.inappropriate:
        return l10n.communityReportInappropriate;
      case ReportReason.harassment:
        return l10n.communityReportHarassment;
      case ReportReason.other:
        return l10n.communityReportOther;
    }
  }

  // Files the report and closes with the message to show.
  Future<void> _send() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final navigator = Navigator.of(context);
    setState(() => _sending = true);
    String message;
    try {
      await ref.read(reportsRepositoryProvider).report(
            targetType: widget.targetType,
            targetId: widget.targetId,
            reason: _reason!,
            details: _details.text,
          );
      message = l10n.communityReportSent;
    } catch (error) {
      message = communityErrorMessage(l10n, error);
    }
    navigator.pop(message);
  }

  /// Draws the form inside an AlertDialog.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    return AlertDialog(
      title: Text(widget.title),
      content: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.communityReportHelp,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<ReportReason>(
                initialValue: _reason,
                isExpanded: true,
                decoration:
                    InputDecoration(labelText: l10n.communityReportReason),
                items: [
                  for (final reason in ReportReason.values)
                    DropdownMenuItem(
                      value: reason,
                      child: Text(_label(l10n, reason)),
                    ),
                ],
                validator: (value) => value == null ? l10n.eventPickOne : null,
                onChanged: (value) => setState(() => _reason = value),
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _details,
                minLines: 2,
                maxLines: 4,
                decoration:
                    InputDecoration(labelText: l10n.communityReportDetails),
                validator: (value) =>
                    (value ?? '').trim().length > Report.maxDetails
                        ? l10n.communityTextTooLong(Report.maxDetails)
                        : null,
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _sending ? null : () => Navigator.of(context).pop(),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: _sending ? null : _send,
          child: Text(l10n.communityReportSend),
        ),
      ],
    );
  }
}
