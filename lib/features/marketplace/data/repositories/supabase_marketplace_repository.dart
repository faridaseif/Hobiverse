// Owner: M1.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/constants/storage_buckets.dart';
import '../../../../core/utils/photo_upload.dart';
import '../models/deal_person.dart';
import '../models/governorate_option.dart';
import '../models/hobby_option.dart';
import '../models/listing.dart';
import '../models/listing_image.dart';
import '../models/review.dart';
import '../models/offer.dart';
import 'marketplace_repository.dart';

/// The real marketplace, stored in Supabase. The database enforces the rules.
/// Every error is thrown as an Exception with a message to show in a SnackBar.
class SupabaseMarketplaceRepository implements MarketplaceRepository {
  /// Creates the repository with the app's Supabase client.
  SupabaseMarketplaceRepository(this._client);

  final SupabaseClient _client;

  // A listing together with its photos.
  static const _columns = '*, listing_images(*)';

  @override
  String get currentUserId {
    final user = _client.auth.currentUser;
    if (user == null) throw Exception('Please sign in first');
    return user.id;
  }

  @override
  Future<List<Listing>> getListings({
    List<String>? hobbyIds,
    double? maxPrice,
    ListingType? type,
    int? governorateId,
    String? searchText,
    String? sellerId,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      var query =
          _client.from('listings').select(_columns).eq('status', 'active');
      if (hobbyIds != null && hobbyIds.isNotEmpty) {
        query = query.inFilter('hobby_id', hobbyIds);
      }
      // Swaps have no price, so this filter drops them.
      if (maxPrice != null) query = query.lte('price', maxPrice);
      if (type != null) query = query.eq('type', type.name);
      if (sellerId != null) query = query.eq('seller_id', sellerId);
      if (governorateId != null) {
        query = query.eq('governorate_id', governorateId);
      }
      // Characters that would break the filter match any single character.
      final search =
          (searchText ?? '').trim().replaceAll(RegExp(r'[,()"\\%*]'), '_');
      if (search.isNotEmpty) {
        var filter = 'title.ilike.%$search%,description.ilike.%$search%';
        // Also match the hobby's name, in either language.
        final hobbies = await _client
            .from('hobbies')
            .select('id')
            .or('name_en.ilike.%$search%,name_ar.ilike.%$search%');
        if (hobbies.isNotEmpty) {
          final ids = hobbies.map((row) => row['id']).join(',');
          filter = '$filter,hobby_id.in.($ids)';
        }
        query = query.or(filter);
      }
      // The id decides between equal dates, so pages never overlap.
      final rows = await query
          .order('created_at', ascending: false)
          .order('id', ascending: true)
          .range(offset, offset + limit - 1);
      return rows.map(Listing.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load listings');
    }
  }

  @override
  Future<List<GovernorateOption>> getGovernorates() async {
    final rows = await _client
        .from('governorates')
        .select()
        .order('id', ascending: true);
    return [for (final row in rows) GovernorateOption.fromMap(row)];
  }

  @override
  Future<Listing?> getListingById(String id) async {
    try {
      final row = await _client
          .from('listings')
          .select(_columns)
          .eq('id', id)
          .maybeSingle();
      return row == null ? null : Listing.fromMap(row);
    } catch (e) {
      throw _error(e, 'Could not load this listing');
    }
  }

  @override
  Future<List<Listing>> getMyActiveListings() async {
    final me = currentUserId;
    try {
      final rows = await _client
          .from('listings')
          .select(_columns)
          .eq('seller_id', me)
          .eq('status', 'active')
          .order('created_at', ascending: false);
      return rows.map(Listing.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load your listings');
    }
  }

  @override
  Future<List<Listing>> getMyListings() async {
    final me = currentUserId;
    try {
      final rows = await _client
          .from('listings')
          .select(_columns)
          .eq('seller_id', me)
          .order('created_at', ascending: false);
      return rows.map(Listing.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load your listings');
    }
  }

  @override
  Future<List<Listing>> getMyPurchases() async {
    final me = currentUserId;
    try {
      final rows = await _client
          .from('listings')
          .select(_columns)
          .eq('buyer_id', me)
          .inFilter('status', ['reserved', 'sold']).order('created_at',
              ascending: false);
      return rows.map(Listing.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load your purchases');
    }
  }

  @override
  Future<Listing> createListing(Listing listing) async {
    // The database fills in the id, status and date.
    final values = listing.toMap()
      ..remove('id')
      ..remove('status')
      ..remove('created_at')
      ..remove('buyer_id');
    values['seller_id'] = currentUserId;
    try {
      final row = await _client
          .from('listings')
          .insert(values)
          .select(_columns)
          .single();
      return Listing.fromMap(row);
    } catch (e) {
      throw _error(
          e, 'Could not create the listing. Check the title and price');
    }
  }

  @override
  Future<Listing> updateListing(Listing listing) async {
    final values = listing.toMap()
      ..remove('id')
      ..remove('seller_id')
      ..remove('created_at')
      ..remove('buyer_id');
    final List<Map<String, dynamic>> rows;
    try {
      rows = await _client
          .from('listings')
          .update(values)
          .eq('id', listing.id)
          .select(_columns);
    } catch (e) {
      throw _error(e, 'Could not save the listing. Check the title and price');
    }
    // Nothing changes if the listing is not yours.
    if (rows.isEmpty) throw Exception('This is not your listing');
    return Listing.fromMap(rows.first);
  }

  // A database function, because the chats belong to the chat feature.
  @override
  Future<List<DealPerson>> getBuyerCandidates(String listingId) async {
    try {
      final rows = await _client.rpc<List<dynamic>>(
        'listing_buyer_candidates',
        params: {'about_listing_id': listingId},
      );
      return [
        for (final row in rows) DealPerson.fromMap(row as Map<String, dynamic>),
      ];
    } catch (e) {
      throw _error(e, 'Could not load the people who messaged you');
    }
  }

  @override
  Future<Listing> completeListing(String listingId, {String? buyerId}) async {
    final List<Map<String, dynamic>> rows;
    try {
      rows = await _client
          .from('listings')
          .update({'status': 'sold', 'buyer_id': buyerId})
          .eq('id', listingId)
          .neq('status', 'sold')
          .select(_columns);
    } catch (e) {
      throw _error(e, 'Could not complete this deal');
    }
    if (rows.isEmpty) throw Exception('This deal cannot be changed');
    return Listing.fromMap(rows.first);
  }

  // A database function: in a swap, one of the two listings is not yours.
  @override
  Future<void> completeOffer(String offerId) async {
    try {
      await _client.rpc<void>('complete_offer', params: {'offer_id': offerId});
    } catch (e) {
      throw _error(e, 'Could not complete this deal');
    }
  }

  @override
  Future<void> deleteListing(String id) async {
    final listing = await getListingById(id);
    final List<Map<String, dynamic>> deleted;
    try {
      deleted = await _client.from('listings').delete().eq('id', id).select();
    } catch (e) {
      throw _error(e, 'Could not delete the listing');
    }
    if (deleted.isEmpty) throw Exception('This is not your listing');
    await _removeFiles([for (final image in listing!.images) image.path]);
  }

  @override
  Future<ListingImage> uploadListingImage(
      String listingId, String filePath) async {
    final listing = await getListingById(listingId);
    if (listing == null || listing.sellerId != currentUserId) {
      throw Exception('This is not your listing');
    }
    final name = DateTime.now().microsecondsSinceEpoch;
    String? path;
    try {
      path = await uploadPhoto(
        _client,
        StorageBuckets.listingImages,
        '$currentUserId/$listingId/$name',
        filePath,
      );
      final row = await _client
          .from('listing_images')
          .insert({
            'listing_id': listingId,
            'path': path,
            'position':
                listing.images.isEmpty ? 0 : listing.images.last.position + 1,
          })
          .select()
          .single();
      return ListingImage.fromMap(row);
    } catch (e) {
      if (path != null) await _removeFiles([path]);
      throw _error(e, 'Could not upload the photo. Use a JPEG, PNG or WebP');
    }
  }

  @override
  Future<void> deleteListingImage(ListingImage image) async {
    final List<Map<String, dynamic>> deleted;
    try {
      deleted = await _client
          .from('listing_images')
          .delete()
          .eq('id', image.id)
          .select();
    } catch (e) {
      throw _error(e, 'Could not remove the photo');
    }
    if (deleted.isEmpty) throw Exception('This is not your listing');
    await _removeFiles([image.path]);
  }

  @override
  String getImageUrl(String path) {
    return _client.storage
        .from(StorageBuckets.listingImages)
        .getPublicUrl(path);
  }

  @override
  Future<List<HobbyOption>> getHobbies() async {
    try {
      final rows = await _client
          .from('hobbies')
          .select()
          .order('name_en', ascending: true);
      return rows.map(HobbyOption.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load hobbies');
    }
  }

  @override
  Future<List<Listing>> getSavedListings() async {
    final me = currentUserId;
    try {
      final rows = await _client
          .from('saved_listings')
          .select('listings($_columns)')
          .eq('user_id', me)
          .order('created_at', ascending: false);
      return [
        for (final row in rows)
          Listing.fromMap(row['listings'] as Map<String, dynamic>),
      ];
    } catch (e) {
      throw _error(e, 'Could not load saved listings');
    }
  }

  @override
  Future<bool> toggleSaved(String listingId) async {
    final saved = {'user_id': currentUserId, 'listing_id': listingId};
    try {
      final removed =
          await _client.from('saved_listings').delete().match(saved).select();
      if (removed.isNotEmpty) return false;
      await _client.from('saved_listings').insert(saved);
      return true;
    } catch (e) {
      throw _error(e, 'Could not update your saved listings');
    }
  }

  @override
  Future<List<Offer>> getOffers() async {
    try {
      // The database only returns offers you sent or received.
      final rows = await _client
          .from('offers')
          .select()
          .order('created_at', ascending: false);
      return rows.map(Offer.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load offers');
    }
  }

  @override
  Future<Offer> sendOffer({
    required String listingId,
    required OfferType type,
    String? offeredListingId,
    String? message,
  }) async {
    final text = (message ?? '').trim();
    if (type == OfferType.swap && offeredListingId == null && text.isEmpty) {
      throw Exception('Offer one of your listings or write a message');
    }
    final me = currentUserId;
    try {
      final row = await _client
          .from('offers')
          .insert({
            'listing_id': listingId,
            'type': type.name,
            'offerer_id': me,
            'offered_listing_id': offeredListingId,
            'message': text.isEmpty ? null : text,
          })
          .select()
          .single();
      return Offer.fromMap(row);
    } catch (e) {
      throw _error(e, 'You cannot make an offer on this listing',
          duplicate: 'You already have a pending offer on this listing');
    }
  }

  @override
  Future<Offer> respondToOffer(String offerId, OfferStatus status) async {
    final List<Map<String, dynamic>> rows;
    try {
      // Only pending offers can change.
      rows = await _client
          .from('offers')
          .update({'status': status.name})
          .eq('id', offerId)
          .eq('status', 'pending')
          .select();
    } catch (e) {
      throw _error(e, 'You are not allowed to do this');
    }
    if (rows.isEmpty) throw Exception('This offer cannot be changed');
    return Offer.fromMap(rows.first);
  }

  @override
  Future<List<Review>> getReviewsForUser(String userId) async {
    try {
      final rows = await _client
          .from('reviews')
          .select()
          .eq('reviewee_id', userId)
          .order('created_at', ascending: false);
      return rows.map(Review.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load reviews');
    }
  }

  @override
  Future<List<Review>> getMyReviews() async {
    final me = currentUserId;
    try {
      final rows = await _client.from('reviews').select().eq('reviewer_id', me);
      return rows.map(Review.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load reviews');
    }
  }

  @override
  Future<Review> addReview({
    required String revieweeId,
    required String listingId,
    required int rating,
    String? comment,
  }) async {
    if (rating < 1 || rating > 5) throw Exception('Rating must be 1 to 5');
    final me = currentUserId;
    try {
      final row = await _client
          .from('reviews')
          .insert({
            'reviewer_id': me,
            'reviewee_id': revieweeId,
            'listing_id': listingId,
            'rating': rating,
            'comment': comment,
          })
          .select()
          .single();
      return Review.fromMap(row);
    } catch (e) {
      throw _error(e, 'You can only review someone after a deal with them',
          duplicate: 'You already reviewed this deal');
    }
  }

  // Deletes photos from storage. A leftover file is harmless, so errors are ignored.
  Future<void> _removeFiles(List<String> paths) async {
    if (paths.isEmpty) return;
    try {
      await _client.storage.from(StorageBuckets.listingImages).remove(paths);
    } catch (_) {}
  }

  // Turns a database or network error into a message for the user.
  Exception _error(Object error, String refused, {String? duplicate}) {
    if (error is PostgrestException) {
      // P0001 is a message written by our own database rules.
      if (error.code == 'P0001') return Exception(error.message);
      if (error.code == '23505' && duplicate != null) {
        return Exception(duplicate);
      }
      return Exception(refused);
    }
    if (error is StorageException) return Exception(refused);
    return Exception('Something went wrong. Check your connection');
  }
}
