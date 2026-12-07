// Owner: M1.
import 'dart:io';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../core/constants/enums.dart';
import '../../../../core/constants/storage_buckets.dart';
import '../models/hobby_option.dart';
import '../models/listing.dart';
import '../models/listing_image.dart';
import '../models/review.dart';
import '../models/swap_offer.dart';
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
    int limit = 20,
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
      if (governorateId != null) {
        query = query.eq('governorate_id', governorateId);
      }
      // Characters that would break the filter match any single character.
      final search =
          (searchText ?? '').trim().replaceAll(RegExp(r'[,()"\\%*]'), '_');
      if (search.isNotEmpty) {
        query = query.or('title.ilike.%$search%,description.ilike.%$search%');
      }
      final rows =
          await query.order('created_at', ascending: false).limit(limit);
      return rows.map(Listing.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load listings');
    }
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
  Future<Listing> createListing(Listing listing) async {
    // The database fills in the id, status and date.
    final values = listing.toMap()
      ..remove('id')
      ..remove('status')
      ..remove('created_at');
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
      ..remove('created_at');
    final Map<String, dynamic>? row;
    try {
      row = await _client
          .from('listings')
          .update(values)
          .eq('id', listing.id)
          .select(_columns)
          .maybeSingle();
    } catch (e) {
      throw _error(e, 'Could not save the listing. Check the title and price');
    }
    // Nothing changes if the listing is not yours.
    if (row == null) throw Exception('This is not your listing');
    return Listing.fromMap(row);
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
    final extension = filePath.split('.').last.toLowerCase();
    final name = '${DateTime.now().microsecondsSinceEpoch}.$extension';
    final path = '$currentUserId/$listingId/$name';
    try {
      await _client.storage
          .from(StorageBuckets.listingImages)
          .upload(path, File(filePath));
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
      await _removeFiles([path]);
      throw _error(e, 'Could not upload the photo. Use a JPEG, PNG or WebP');
    }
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
  Future<List<SwapOffer>> getSwapOffers() async {
    try {
      // The database only returns offers you sent or received.
      final rows = await _client
          .from('swap_offers')
          .select()
          .order('created_at', ascending: false);
      return rows.map(SwapOffer.fromMap).toList();
    } catch (e) {
      throw _error(e, 'Could not load swap offers');
    }
  }

  @override
  Future<SwapOffer> sendSwapOffer({
    required String listingId,
    String? offeredListingId,
    String? message,
  }) async {
    final text = (message ?? '').trim();
    if (offeredListingId == null && text.isEmpty) {
      throw Exception('Offer one of your listings or write a message');
    }
    final me = currentUserId;
    try {
      final row = await _client
          .from('swap_offers')
          .insert({
            'listing_id': listingId,
            'offerer_id': me,
            'offered_listing_id': offeredListingId,
            'message': text.isEmpty ? null : text,
          })
          .select()
          .single();
      return SwapOffer.fromMap(row);
    } catch (e) {
      throw _error(e, 'You cannot offer a swap on this listing',
          duplicate: 'You already have a pending offer on this listing');
    }
  }

  @override
  Future<SwapOffer> respondToSwapOffer(
      String offerId, SwapOfferStatus status) async {
    final Map<String, dynamic>? row;
    try {
      // Only pending offers can change.
      row = await _client
          .from('swap_offers')
          .update({'status': status.name})
          .eq('id', offerId)
          .eq('status', 'pending')
          .select()
          .maybeSingle();
    } catch (e) {
      throw _error(e, 'You are not allowed to do this');
    }
    if (row == null) throw Exception('This offer cannot be changed');
    return SwapOffer.fromMap(row);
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
