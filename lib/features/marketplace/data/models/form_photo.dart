// Owner: M1.
import 'listing_image.dart';

/// A photo in the listing form: already uploaded, or still only on the phone.
class FormPhoto {
  /// Creates a photo. [image] is null until it has been uploaded.
  FormPhoto({required this.path, this.image});

  final String path; // a file on the phone, or the uploaded photo's path
  final ListingImage? image;
}
