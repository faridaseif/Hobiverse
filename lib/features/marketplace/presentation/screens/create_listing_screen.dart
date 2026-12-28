// Owner: M1.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/location_pill.dart';
import '../../../../core/widgets/pill_switcher.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../drafts/data/models/draft.dart';
import '../../../drafts/presentation/widgets/draft_button.dart';
import '../../../drafts/presentation/widgets/draft_guard.dart';
import '../../../drafts/presentation/widgets/save_draft.dart';
import '../../data/models/form_photo.dart';
import '../../data/models/listing.dart';
import '../../data/models/listing_image.dart';
import '../providers/governorate_options_provider.dart';
import '../providers/listings_provider.dart';
import '../providers/nearby_listings_provider.dart';
import '../widgets/details/bottom_bar.dart';
import '../widgets/details/details_helpers.dart';
import '../widgets/form/category_field.dart';
import '../widgets/form/condition_field.dart';
import '../widgets/form/form_section.dart';
import '../widgets/form/photos_field.dart';
import '../widgets/form/type_fields.dart';
import '../widgets/governorate_sheet.dart';
import 'listing_details_screen.dart';

/// The form for a new listing, or for editing [listing].
class CreateListingScreen extends ConsumerStatefulWidget {
  /// Creates the screen. Pass [listing] to edit it, or [draft] to go on with
  /// one.
  const CreateListingScreen({super.key, this.listing, this.draft});

  final Listing? listing;
  final Draft? draft;

  /// Creates the state that holds what the user typed.
  @override
  ConsumerState<CreateListingScreen> createState() =>
      _CreateListingScreenState();
}

class _CreateListingScreenState extends ConsumerState<CreateListingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _price = TextEditingController();
  final _swapFor = TextEditingController();
  final _description = TextEditingController();
  final List<FormPhoto> _photos = [];
  final List<ListingImage> _removed = []; // uploaded photos to delete on save
  var _type = ListingType.sell;
  String? _hobbyId;
  ListingCondition? _condition;
  late int _governorateId;
  // What is already in the database: set when editing, or after a first try.
  Listing? _stored;
  bool _dirty = false;
  bool _saving = false;
  int? _draftId;

  bool get _isEdit => widget.listing != null;

  // A listing that is already online, even without all its photos, is no draft.
  bool get _canBeDraft => _stored == null;

  // Fills the fields from the listing being edited.
  @override
  void initState() {
    super.initState();
    _governorateId = ref.read(homeGovernorateProvider);
    if (widget.draft != null) _fillFromDraft(widget.draft!);
    final old = widget.listing;
    if (old == null) return;
    _stored = old;
    _type = old.type;
    _hobbyId = old.hobbyId;
    _condition = old.condition;
    _governorateId = old.governorateId;
    _title.text = old.title;
    _description.text = old.description;
    _swapFor.text = old.swapFor ?? '';
    final price = old.price ?? 0;
    if (old.type == ListingType.sell) {
      _price.text = price == price.roundToDouble()
          ? price.toStringAsFixed(0)
          : price.toString();
    }
    for (final image in old.images) {
      _photos.add(FormPhoto(path: image.path, image: image));
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _price.dispose();
    _swapFor.dispose();
    _description.dispose();
    super.dispose();
  }

  // Fills the fields from a draft.
  void _fillFromDraft(Draft draft) {
    final data = draft.data;
    final condition = data['condition'] as String?;
    _draftId = draft.id;
    _type = ListingType.values.byName(data['type'] as String);
    _hobbyId = data['hobby_id'] as String?;
    _condition =
        condition == null ? null : ListingCondition.values.byName(condition);
    _governorateId = data['governorate_id'] as int;
    _title.text = data['title'] as String;
    _price.text = data['price'] as String;
    _swapFor.text = data['swap_for'] as String;
    _description.text = data['description'] as String;
    _photos.addAll([for (final path in draft.photos) FormPhoto(path: path)]);
  }

  // Keeps the form as a draft on this device. False when that failed.
  Future<bool> _saveDraft() async {
    final id = await saveDraft(
      context,
      ref,
      Draft(
        id: _draftId,
        kind: DraftKind.listing,
        title: _title.text.trim(),
        data: {
          'type': _type.name,
          'hobby_id': _hobbyId,
          'condition': _condition?.name,
          'governorate_id': _governorateId,
          'title': _title.text,
          'price': _price.text,
          'swap_for': _swapFor.text,
          'description': _description.text,
        },
        photos: [for (final photo in _photos) photo.path],
        updatedAt: DateTime.now(),
      ),
    );
    if (id == null) return false;
    _draftId = id;
    if (mounted) setState(() => _dirty = false);
    return true;
  }

  // Applies a change made outside the text fields.
  void _change(VoidCallback change) {
    setState(() {
      change();
      _dirty = true;
    });
  }

  // The listing as the form shows it now.
  Listing _draft() {
    final old = _stored;
    final samePlace = old?.governorateId == _governorateId;
    return Listing(
      id: old?.id ?? '', // empty means "not saved yet"
      sellerId: old?.sellerId ?? '',
      hobbyId: _hobbyId!,
      type: _type,
      condition: _condition!,
      status: old?.status ?? ListingStatus.active,
      title: _title.text.trim(),
      description: _description.text.trim(),
      price: parsePrice(_price.text),
      swapFor: _type == ListingType.swap ? _swapFor.text.trim() : null,
      governorateId: _governorateId,
      lat: samePlace ? old?.lat : null,
      lng: samePlace ? old?.lng : null,
      createdAt: old?.createdAt ?? DateTime.now(),
    );
  }

  // Scrolls to the highest field that has an error.
  void _showFirstError(Set<FormFieldState<Object?>> invalid) {
    double top(FormFieldState<Object?> field) {
      final box = field.context.findRenderObject() as RenderBox;
      return box.localToGlobal(Offset.zero).dy;
    }

    final first = invalid.reduce((a, b) => top(a) <= top(b) ? a : b);
    Scrollable.ensureVisible(
      first.context,
      alignment: 0.2,
      duration: const Duration(milliseconds: 300),
    );
  }

  // Checks the form, saves, then shows the listing.
  Future<void> _submit() async {
    final invalid = _formKey.currentState!.validateGranularly();
    if (invalid.isNotEmpty) return _showFirstError(invalid);
    // The hobbies may still be loading, so their field is not there yet.
    if (_hobbyId == null) return;

    final l10n = AppLocalizations.of(context)!;
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    FocusScope.of(context).unfocus();
    setState(() => _saving = true);
    try {
      final saved = await ref.read(listingsProvider.notifier).saveListing(
            _draft(),
            photos: _photos,
            removed: _removed,
            onStored: (listing) => _stored = listing,
          );
      if (mounted) await dropPublishedDraft(ref, _draftId);
      if (!mounted) return;
      showMessage(messenger, l10n.listingLive);
      if (_isEdit) {
        navigator.pop(); // back to the details, which reload
      } else {
        final images = [for (final photo in _photos) photo.image!];
        navigator.pushReplacement(MaterialPageRoute(
          builder: (_) =>
              ListingDetailsScreen(listing: saved.copyWith(images: images)),
        ));
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(messenger, errorText(l10n, e));
    }
  }

  // Before leaving: "Save as a draft?" or, for one that is already online,
  // "Discard changes?".
  Future<void> _askToLeave() async {
    if (_canBeDraft) {
      final keep = await askToKeepDraft(context);
      if (keep == null || (keep && !await _saveDraft())) return;
      if (mounted) Navigator.pop(context);
      return;
    }
    final l10n = AppLocalizations.of(context)!;
    final discard = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l10n.discardChanges),
        content: Text(l10n.discardWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(l10n.discard),
          ),
        ],
      ),
    );
    if (discard == true && mounted) Navigator.pop(context);
  }

  /// Draws the title bar, the form and the button fixed at the bottom.
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return PopScope(
      canPop: !_dirty && !_saving,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop && !_saving) _askToLeave();
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text(_isEdit ? l10n.editListing : l10n.createListingTitle),
          actions: [
            if (_canBeDraft)
              DraftButton(onPressed: _saving ? null : _saveDraft),
          ],
        ),
        body: AbsorbPointer(
          absorbing: _saving,
          // Not a ListView: every field must exist to be checked.
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: AppSizes.pageWidth,
                ),
                child: _buildForm(l10n),
              ),
            ),
          ),
        ),
        bottomNavigationBar: BottomBar(
          children: [
            Expanded(
              child: AppButton(
                label: _isEdit ? l10n.saveChanges : l10n.publishListing,
                isLoading: _saving,
                onPressed: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // The sections, top to bottom.
  Widget _buildForm(AppLocalizations l10n) {
    return Form(
      key: _formKey,
      onChanged: () => setState(() => _dirty = true),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          FormSection(
            label: l10n.photos,
            child: PhotosField(
              photos: _photos,
              onAdd: (paths) => _change(() {
                _photos.addAll([for (final p in paths) FormPhoto(path: p)]);
              }),
              onRemove: (photo) => _change(() {
                _photos.remove(photo);
                if (photo.image != null) _removed.add(photo.image!);
              }),
            ),
          ),
          FormSection(
            label: l10n.listingType,
            child: PillSwitcher(
              labels: [l10n.sellShort, l10n.priceSwap, l10n.priceFree],
              selectedIndex: _type.index,
              onSelected: (i) => _change(() => _type = ListingType.values[i]),
            ),
          ),
          FormSection(label: l10n.titleLabel, child: _buildTitle(l10n)),
          FormSection(
            label: l10n.category,
            child: CategoryField(
              selectedId: _hobbyId,
              onSelected: (id) => _change(() => _hobbyId = id),
            ),
          ),
          TypeFields(type: _type, price: _price, swapFor: _swapFor),
          FormSection(
            label: l10n.condition,
            child: ConditionField(
              selected: _condition,
              onSelected: (value) => _change(() => _condition = value),
            ),
          ),
          FormSection(
            label: l10n.descriptionLabel,
            child: TextFormField(
              key: const Key('descriptionField'),
              controller: _description,
              minLines: 3,
              maxLines: 6,
              maxLength: FormSizes.textMax,
              decoration: InputDecoration(hintText: l10n.descriptionHint),
            ),
          ),
          FormSection(label: l10n.location, child: _buildLocation()),
        ],
      ),
    );
  }

  // The title, 5 to 60 characters.
  Widget _buildTitle(AppLocalizations l10n) {
    return TextFormField(
      key: const Key('titleField'),
      controller: _title,
      maxLength: FormSizes.titleMax,
      textInputAction: TextInputAction.next,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      decoration: InputDecoration(hintText: l10n.titleHint, counterText: ''),
      validator: (text) {
        final length = (text ?? '').trim().length;
        final ok = length >= FormSizes.titleMin && length <= FormSizes.titleMax;
        return ok ? null : l10n.titleLength;
      },
    );
  }

  // The pill with the governorate; tapping it opens the list.
  Widget _buildLocation() {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    var name = '';
    for (final place in ref.watch(governorateOptionsProvider).value ?? []) {
      if (place.id == _governorateId) {
        name = isArabic ? place.nameAr : place.nameEn;
      }
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: LocationPill(
        label: name,
        onTap: () => showGovernorateSheet(
          context,
          selectedId: _governorateId,
          onSelected: (id) => _change(() => _governorateId = id),
        ),
      ),
    );
  }
}
