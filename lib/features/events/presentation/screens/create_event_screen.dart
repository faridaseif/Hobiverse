// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/event_ticket.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../community/presentation/widgets/post_photos_field.dart';
import '../../data/models/event.dart';
import '../providers/events_provider.dart';
import '../widgets/event_text.dart';

/// The form to publish a workshop or meetup (local groups are meetups).
class CreateEventScreen extends ConsumerStatefulWidget {
  /// Creates the form.
  const CreateEventScreen({super.key});

  /// Creates the state that holds the form.
  @override
  ConsumerState<CreateEventScreen> createState() => _CreateEventScreenState();
}

class _CreateEventScreenState extends ConsumerState<CreateEventScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _venue = TextEditingController();
  final _capacity = TextEditingController();
  final _price = TextEditingController(text: '0');
  // The picked date and times are shown in read-only fields.
  final _dateText = TextEditingController();
  final _startText = TextEditingController();
  final _endText = TextEditingController();

  EventType _type = EventType.workshop;
  String? _hobbyId;
  int? _governorateId;
  DateTime? _date;
  TimeOfDay? _start;
  TimeOfDay? _end;
  List<String> _photo = [];
  bool _saving = false;

  @override
  void dispose() {
    for (final controller in [
      _title,
      _description,
      _venue,
      _capacity,
      _price,
      _dateText,
      _startText,
      _endText,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  // The picked date with a picked time, or null.
  DateTime? _at(TimeOfDay? time) {
    if (_date == null || time == null) return null;
    return DateTime(
        _date!.year, _date!.month, _date!.day, time.hour, time.minute);
  }

  // Opens the calendar.
  Future<void> _pickDate() async {
    final l10n = AppLocalizations.of(context)!;
    final today = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(today.year, today.month, today.day),
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked == null) return;
    setState(() {
      _date = picked;
      _dateText.text = intl.DateFormat.yMMMEd(l10n.localeName).format(picked);
    });
  }

  // Opens the clock for the start ([isStart]) or the end time.
  Future<void> _pickTime(bool isStart) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: (isStart ? _start : _end) ?? TimeOfDay.now(),
    );
    if (picked == null || !mounted) return;
    setState(() {
      if (isStart) {
        _start = picked;
        _startText.text = picked.format(context);
      } else {
        _end = picked;
        _endText.text = picked.format(context);
      }
    });
  }

  // Required text with a length limit.
  String? Function(String?) _required(int max, {bool optional = false}) {
    return (value) {
      final l10n = AppLocalizations.of(context)!;
      final text = (value ?? '').trim();
      if (text.isEmpty && !optional) return l10n.eventRequired;
      if (text.length > max) return l10n.communityTextTooLong(max);
      return null;
    };
  }

  // The start must be picked and in the future.
  String? _checkStart(String? _) {
    final l10n = AppLocalizations.of(context)!;
    final start = _at(_start);
    if (start == null) return l10n.eventRequired;
    if (start.isBefore(DateTime.now())) return l10n.eventStartInPast;
    return null;
  }

  // The end is optional, but must come after the start.
  String? _checkEnd(String? _) {
    final start = _at(_start);
    final end = _at(_end);
    if (end == null || start == null) return null;
    if (!end.isAfter(start)) {
      return AppLocalizations.of(context)!.eventEndBeforeStart;
    }
    return null;
  }

  // Empty, or a whole number above 0.
  String? _checkCapacity(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final number = int.tryParse(text);
    if (number == null || number <= 0) {
      return AppLocalizations.of(context)!.eventWholeNumber;
    }
    return null;
  }

  // A number, 0 or more.
  String? _checkPrice(String? value) {
    final number = double.tryParse((value ?? '').trim());
    if (number == null || number < 0) {
      return AppLocalizations.of(context)!.invalidPrice;
    }
    return null;
  }

  // Publishes the event, says so and closes the form.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final capacity = _capacity.text.trim();
      await ref.read(eventsProvider.notifier).createEvent(
            hobbyId: _hobbyId!,
            type: _type,
            title: _title.text,
            description: _description.text,
            governorateId: _governorateId!,
            venue: _venue.text,
            startsAt: _at(_start)!,
            endsAt: _at(_end),
            capacity: capacity.isEmpty ? null : int.parse(capacity),
            price: double.parse(_price.text.trim()),
            imagePath: _photo.isEmpty ? null : _photo.first,
          );
      messenger.showSnackBar(SnackBar(content: Text(l10n.eventCreated)));
      navigator.pop();
    } catch (error) {
      messenger.showSnackBar(
        SnackBar(content: Text(eventErrorMessage(l10n, error))),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  // The ticket people will see; it fills in while you type.
  Widget _buildPreview(AppLocalizations l10n, List<HobbyOption> hobbies) {
    var slug = '';
    for (final hobby in hobbies) {
      if (hobby.id == _hobbyId) slug = hobby.slug;
    }
    return ListenableBuilder(
      listenable: Listenable.merge([_title, _venue, _startText]),
      builder: (context, child) => ExcludeSemantics(
        child: SizedBox(
          height: MediaQuery.textScalerOf(context).scale(AppSizes.ticketHeight),
          child: EventTicket(
            startsAt: _date,
            kind: [
              _type == EventType.workshop
                  ? l10n.eventWorkshop
                  : l10n.eventMeetup,
              if (_startText.text.isNotEmpty) _startText.text,
            ].join(' · '),
            title: _title.text.isEmpty ? l10n.eventPreviewTitle : _title.text,
            place: _venue.text.isEmpty ? l10n.eventPreviewVenue : _venue.text,
            hobbySlug: slug,
            onTap: null,
          ),
        ),
      ),
    );
  }

  /// Draws the form.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final hobbies = ref.watch(communityHobbiesProvider).value ?? [];
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.eventsCreate)),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _buildPreview(l10n, hobbies),
              gap,
              DropdownButtonFormField<EventType>(
                initialValue: _type,
                decoration: InputDecoration(
                  labelText: l10n.eventFormType,
                  helperText: l10n.eventFormGroupHelp,
                  helperMaxLines: 3,
                ),
                items: [
                  DropdownMenuItem(
                    value: EventType.workshop,
                    child: Text(l10n.eventTypeWorkshop),
                  ),
                  DropdownMenuItem(
                    value: EventType.meetup,
                    child: Text(l10n.eventTypeMeetup),
                  ),
                ],
                onChanged: (value) => setState(() => _type = value ?? _type),
              ),
              gap,
              DropdownButtonFormField<String>(
                initialValue: _hobbyId,
                isExpanded: true,
                decoration: InputDecoration(labelText: l10n.eventsHobby),
                items: [
                  for (final hobby in hobbies)
                    DropdownMenuItem(
                      value: hobby.id,
                      child: Text(isArabic ? hobby.nameAr : hobby.nameEn),
                    ),
                ],
                validator: (value) => value == null ? l10n.eventPickOne : null,
                onChanged: (value) => setState(() => _hobbyId = value),
              ),
              gap,
              TextFormField(
                controller: _title,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(labelText: l10n.eventFormTitle),
                validator: _required(Event.maxTitle),
              ),
              gap,
              TextFormField(
                controller: _description,
                minLines: 2,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: l10n.eventFormDescription,
                  alignLabelWithHint: true,
                ),
                validator: _required(Event.maxDescription, optional: true),
              ),
              gap,
              DropdownButtonFormField<int>(
                initialValue: _governorateId,
                isExpanded: true,
                menuMaxHeight: AppSizes.menuHeight,
                decoration: InputDecoration(labelText: l10n.governorate),
                items: [
                  for (final place in places)
                    DropdownMenuItem(
                      value: place.id,
                      child: Text(isArabic ? place.nameAr : place.nameEn),
                    ),
                ],
                validator: (value) => value == null ? l10n.eventPickOne : null,
                onChanged: (value) => setState(() => _governorateId = value),
              ),
              gap,
              TextFormField(
                controller: _venue,
                decoration: InputDecoration(labelText: l10n.eventFormVenue),
                validator: _required(Event.maxVenue),
              ),
              gap,
              TextFormField(
                controller: _dateText,
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: l10n.eventFormDate,
                  suffixIcon: const Icon(Icons.calendar_today_outlined),
                ),
                validator: (_) => _date == null ? l10n.eventRequired : null,
              ),
              gap,
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _startText,
                      readOnly: true,
                      onTap: () => _pickTime(true),
                      decoration:
                          InputDecoration(labelText: l10n.eventFormStart),
                      validator: _checkStart,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: TextFormField(
                      controller: _endText,
                      readOnly: true,
                      onTap: () => _pickTime(false),
                      decoration: InputDecoration(labelText: l10n.eventFormEnd),
                      validator: _checkEnd,
                    ),
                  ),
                ],
              ),
              gap,
              TextFormField(
                controller: _capacity,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.eventFormCapacity,
                  helperText: l10n.eventFormCapacityHelp,
                ),
                validator: _checkCapacity,
              ),
              gap,
              TextFormField(
                controller: _price,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                decoration: InputDecoration(
                  labelText: l10n.eventFormPrice,
                  helperText: l10n.eventFormPriceHelp,
                ),
                validator: _checkPrice,
              ),
              gap,
              Text(l10n.eventFormPhoto,
                  style: Theme.of(context).textTheme.labelLarge),
              const SizedBox(height: AppSpacing.sm),
              PostPhotosField(
                photos: _photo,
                maxPhotos: 1,
                onChanged: (photos) => setState(() => _photo = photos),
              ),
              const SizedBox(height: AppSpacing.lg),
              AppButton(
                label: l10n.eventPublish,
                icon: Icons.event_available_outlined,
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
