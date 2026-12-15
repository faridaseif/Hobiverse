// Owner: M4.
import '../models/governorate.dart';
import 'location_repository.dart';

/// The 27 governorates, in the same order (and ids) as supabase/seed.sql.
class MockLocationRepository implements LocationRepository {
  static const _names = [
    ['Cairo', 'القاهرة'],
    ['Giza', 'الجيزة'],
    ['Alexandria', 'الإسكندرية'],
    ['Qalyubia', 'القليوبية'],
    ['Dakahlia', 'الدقهلية'],
    ['Sharqia', 'الشرقية'],
    ['Gharbia', 'الغربية'],
    ['Monufia', 'المنوفية'],
    ['Beheira', 'البحيرة'],
    ['Kafr El Sheikh', 'كفر الشيخ'],
    ['Damietta', 'دمياط'],
    ['Port Said', 'بورسعيد'],
    ['Ismailia', 'الإسماعيلية'],
    ['Suez', 'السويس'],
    ['North Sinai', 'شمال سيناء'],
    ['South Sinai', 'جنوب سيناء'],
    ['Red Sea', 'البحر الأحمر'],
    ['Matrouh', 'مطروح'],
    ['New Valley', 'الوادي الجديد'],
    ['Faiyum', 'الفيوم'],
    ['Beni Suef', 'بني سويف'],
    ['Minya', 'المنيا'],
    ['Asyut', 'أسيوط'],
    ['Sohag', 'سوهاج'],
    ['Qena', 'قنا'],
    ['Luxor', 'الأقصر'],
    ['Aswan', 'أسوان'],
  ];

  @override
  Future<List<Governorate>> getGovernorates() async {
    return [
      for (var i = 0; i < _names.length; i++)
        Governorate(id: i + 1, nameEn: _names[i][0], nameAr: _names[i][1]),
    ];
  }
}
