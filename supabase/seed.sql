-- Seed data. Run with: supabase db reset

insert into governorates (name_en, name_ar) values
  ('Cairo', 'القاهرة'),
  ('Giza', 'الجيزة'),
  ('Alexandria', 'الإسكندرية'),
  ('Qalyubia', 'القليوبية'),
  ('Dakahlia', 'الدقهلية'),
  ('Sharqia', 'الشرقية'),
  ('Gharbia', 'الغربية'),
  ('Monufia', 'المنوفية'),
  ('Beheira', 'البحيرة'),
  ('Kafr El Sheikh', 'كفر الشيخ'),
  ('Damietta', 'دمياط'),
  ('Port Said', 'بورسعيد'),
  ('Ismailia', 'الإسماعيلية'),
  ('Suez', 'السويس'),
  ('North Sinai', 'شمال سيناء'),
  ('South Sinai', 'جنوب سيناء'),
  ('Red Sea', 'البحر الأحمر'),
  ('Matrouh', 'مطروح'),
  ('New Valley', 'الوادي الجديد'),
  ('Faiyum', 'الفيوم'),
  ('Beni Suef', 'بني سويف'),
  ('Minya', 'المنيا'),
  ('Asyut', 'أسيوط'),
  ('Sohag', 'سوهاج'),
  ('Qena', 'قنا'),
  ('Luxor', 'الأقصر'),
  ('Aswan', 'أسوان');

-- TODO(all): confirm the final hobby list on day 1.
insert into hobbies (slug, name_en, name_ar) values
  ('photography', 'Photography', 'التصوير'),
  ('art', 'Art', 'الرسم والفن'),
  ('crochet', 'Crochet', 'الكروشيه'),
  ('music', 'Music', 'الموسيقى'),
  ('gaming', 'Gaming', 'الألعاب'),
  ('baking', 'Baking', 'الخبز'),
  ('plants', 'Plants', 'النباتات'),
  ('sports', 'Sports', 'الرياضة'),
  ('lego', 'LEGO', 'ليجو'),
  ('crafts', 'Crafts', 'الحرف اليدوية');
