// Owner: M2.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../../../core/widgets/page_width.dart';
import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/event_ticket.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../community/presentation/providers/community_session_provider.dart';
import '../../../community/presentation/widgets/post_photos_field.dart';
import '../../../drafts/data/models/draft.dart';
import '../../../drafts/presentation/widgets/draft_button.dart';
import '../../../drafts/presentation/widgets/draft_guard.dart';
import '../../../drafts/presentation/widgets/save_draft.dart';
import '../../../location/data/models/geo_point.dart';
import '../../../location/data/services/governorate_centers.dart';
import '../../data/models/event.dart';
import '../providers/event_details_provider.dart';
import '../providers/events_provider.dart';
import '../providers/events_repository_provider.dart';
import '../widgets/event_text.dart';
import 'pick_place_screen.dart';

/// The form to publish a workshop or meetup (local groups are meetups), or to
/// change one you organize.
class CreateEventScreen extends ConsumerStatefulWidget {
  /// Creates the form, filled in when there is an [event] to change or a
  /// [draft] to go on with.
  const CreateEventScreen({super.key, this.event, this.draft});

  final Event? event;
  final Draft? draft;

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
  GeoPoint? _pin;
  List<String> _photo = [];
  bool _saving = false;

  String? _oldPhoto; // the address of the photo the event already has
  bool _filled = false;
  int? _draftId;
  late String _unchanged; // the form as it was opened or last saved

  /// Fills in the event or draft, once the language is known.
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    if (widget.event != null) _fillFromEvent(widget.event!);
    if (widget.draft != null) _fillFromDraft(widget.draft!);
    _unchanged = _content();
  }

  // Fills the fields from a published event.
  void _fillFromEvent(Event event) {
    _title.text = event.title;
    _description.text = event.description;
    _venue.text = event.venue;
    _pin = event.point;
    _capacity.text = event.capacity?.toString() ?? '';
    _price.text = event.price == event.price.roundToDouble()
        ? event.price.toStringAsFixed(0)
        : event.price.toString();
    _type = event.type;
    _hobbyId = event.hobbyId;
    _governorateId = event.governorateId;
    _date = event.startsAt;
    _start = TimeOfDay.fromDateTime(event.startsAt);
    _dateText.text = _dateLabel(event.startsAt);
    _startText.text = _start!.format(context);
    if (event.endsAt != null) {
      _end = TimeOfDay.fromDateTime(event.endsAt!);
      _endText.text = _end!.format(context);
    }
    if (event.imagePath != null) {
      _oldPhoto =
          ref.read(eventsRepositoryProvider).getImageUrl(event.imagePath!);
      _photo = [_oldPhoto!];
    }
  }

  // Fills the fields from a draft. A time is saved as minutes since midnight.
  void _fillFromDraft(Draft draft) {
    final data = draft.data;
    TimeOfDay? time(String field) {
      final minutes = data[field] as int?;
      if (minutes == null) return null;
      return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
    }

    _draftId = draft.id;
    _title.text = data['title'] as String;
    _description.text = data['description'] as String;
    _venue.text = data['venue'] as String;
    if (data['lat'] != null) _pin = GeoPoint.fromMap(data);
    _capacity.text = data['capacity'] as String;
    _price.text = data['price'] as String;
    _type = EventType.values.byName(data['type'] as String);
    _hobbyId = data['hobby_id'] as String?;
    _governorateId = data['governorate_id'] as int?;
    final date = data['date'] as String?;
    _date = date == null ? null : DateTime.parse(date);
    _start = time('start');
    _end = time('end');
    if (_date != null) _dateText.text = _dateLabel(_date!);
    _startText.text = _start?.format(context) ?? '';
    _endText.text = _end?.format(context) ?? '';
    _photo = draft.photos;
  }

  // Everything typed so far, by field name.
  Map<String, dynamic> _toData() {
    int? minutes(TimeOfDay? time) =>
        time == null ? null : time.hour * 60 + time.minute;
    return {
      'type': _type.name,
      'hobby_id': _hobbyId,
      'title': _title.text,
      'description': _description.text,
      'governorate_id': _governorateId,
      'venue': _venue.text,
      'lat': _pin?.lat,
      'lng': _pin?.lng,
      'date': _date?.toIso8601String(),
      'start': minutes(_start),
      'end': minutes(_end),
      'capacity': _capacity.text,
      'price': _price.text,
    };
  }

  // The form as one text, to see whether something changed.
  String _content() => '${_toData()}$_photo';

  // Keeps the form as a draft on this device. False when that failed.
  Future<bool> _saveDraft() async {
    final content = _content();
    final id = await saveDraft(
      context,
      ref,
      Draft(
        id: _draftId,
        kind: DraftKind.event,
        title: _title.text.trim(),
        data: _toData(),
        photos: _photo,
        updatedAt: DateTime.now(),
      ),
    );
    if (id == null) return false;
    _draftId = id;
    _unchanged = content;
    return true;
  }

  // A date such as "Thu, Dec 31, 2026".
  String _dateLabel(DateTime date) {
    final locale = AppLocalizations.of(context)!.localeName;
    return intl.DateFormat.yMMMEd(locale).format(date);
  }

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

  // Opens the map to set the pin. The address found there fills an empty
  // venue field; what was already typed stays.
  Future<void> _pickPin() async {
    final center = governorateCenters[_governorateId];
    final picked = await Navigator.of(context).push<PickedPlace>(
      MaterialPageRoute(
        builder: (_) => PickPlaceScreen(
          pin: _pin,
          center:
              center == null ? null : GeoPoint(lat: center[0], lng: center[1]),
        ),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _pin = picked.point;
      _governorateId ??= nearestGovernorateId(
        picked.point.lat,
        picked.point.lng,
      );
      final address = picked.address;
      if (_venue.text.trim().isEmpty && address != null) {
        _venue.text = address.length > Event.maxVenue
            ? address.substring(0, Event.maxVenue)
            : address;
      }
    });
  }

  // The picked date with a picked time, or null.
  DateTime? _at(TimeOfDay? time) {
    if (_date == null || time == null) return null;
    return DateTime(
        _date!.year, _date!.month, _date!.day, time.hour, time.minute);
  }

  // Opens the calendar.
  Future<void> _pickDate() async {
    final today = DateTime.now();
    // An event being changed, or an old draft, may have a date in the past.
    final past = _date != null && _date!.isBefore(today);
    final first = past ? _date! : today;
    final picked = await showDatePicker(
      context: context,
      initialDate: _date ?? today,
      firstDate: DateTime(first.year, first.month, first.day),
      lastDate: DateTime(today.year + 1, today.month, today.day),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _date = picked;
      _dateText.text = _dateLabel(picked);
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
    // Fixing the text of a started event is fine if its time stays the same.
    if (start == widget.event?.startsAt) return null;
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

  // Empty, or a whole number that fits everyone already going.
  String? _checkCapacity(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) return null;
    final number = int.tryParse(text);
    if (number == null || number <= 0) {
      return AppLocalizations.of(context)!.eventWholeNumber;
    }
    final going = widget.event?.goingCount ?? 0;
    if (number < going) {
      return AppLocalizations.of(context)!.eventCapacityTooLow(going);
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

  // Publishes the event or saves the changes, says so and closes the form.
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _saving = true);
    try {
      final places = _capacity.text.trim();
      final capacity = places.isEmpty ? null : int.parse(places);
      final price = double.parse(_price.text.trim());
      final photo = _photo.isEmpty ? null : _photo.first;
      final event = widget.event;
      if (event == null) {
        await ref.read(eventsProvider.notifier).createEvent(
              hobbyId: _hobbyId!,
              type: _type,
              title: _title.text,
              description: _description.text,
              governorateId: _governorateId!,
              venue: _venue.text,
              lat: _pin?.lat,
              lng: _pin?.lng,
              startsAt: _at(_start)!,
              endsAt: _at(_end),
              capacity: capacity,
              price: price,
              imagePath: photo,
            );
        await dropPublishedDraft(ref, _draftId);
      } else {
        await ref.read(eventDetailsProvider(event.id).notifier).updateEvent(
              hobbyId: _hobbyId!,
              type: _type,
              title: _title.text,
              description: _description.text,
              governorateId: _governorateId!,
              venue: _venue.text,
              lat: _pin?.lat,
              lng: _pin?.lng,
              startsAt: _at(_start)!,
              endsAt: _at(_end),
              capacity: capacity,
              price: price,
              newImagePath: photo == _oldPhoto ? null : photo,
              removeImage: photo == null && _oldPhoto != null,
            );
      }
      messenger.showSnackBar(SnackBar(
        content: Text(event == null ? l10n.eventCreated : l10n.eventSaved),
      ));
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
    return DraftGuard(
      enabled: widget.event == null,
      hasChanges: () => _content() != _unchanged,
      onSave: _saveDraft,
      child: _buildScaffold(context),
    );
  }

  // The title bar and the fields.
  Widget _buildScaffold(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    final hobbies = ref.watch(communityHobbiesProvider).value ?? [];
    final places = ref.watch(communityGovernoratesProvider).value ?? [];
    const gap = SizedBox(height: AppSpacing.md);

    return Scaffold(
      appBar: AppBar(
          title:
              Text(widget.event == null ? l10n.eventsCreate : l10n.eventEdit),
          actions: [
            if (widget.event == null)
              DraftButton(onPressed: _saving ? null : _saveDraft),
          ]),
      body: SafeArea(
        child: PageWidth(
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
                // A new key redraws the menu when the pin fills it.
                key: ValueKey('place-$_governorateId'),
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
              const SizedBox(height: AppSpacing.xs),
              ListTile(
                leading: const Icon(Icons.pin_drop_outlined),
                title: Text(
                  _pin == null ? l10n.eventPinAdd : l10n.eventPinSet,
                ),
                subtitle: Text(l10n.eventPinHelp),
                onTap: _pickPin,
                trailing: _pin == null
                    ? const Icon(Icons.chevron_right_rounded)
                    : IconButton(
                        tooltip: l10n.eventPinRemove,
                        icon: const Icon(Icons.close),
                        onPressed: () => setState(() => _pin = null),
                      ),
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
                label:
                    widget.event == null ? l10n.eventPublish : l10n.saveChanges,
                icon: Icons.event_available_outlined,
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
