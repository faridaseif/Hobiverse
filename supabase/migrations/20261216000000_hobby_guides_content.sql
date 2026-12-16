-- M3: beginner guides for every seeded hobby, plus a difficulty level.
-- Generated from lib/features/discovery/data/repositories/mock_discovery_data.dart,
-- so the mock and the real guides stay the same.
-- starter_items: [{name_en, name_ar, est_price, essential, keywords}];
-- keywords are optional words used to match marketplace listings.

alter table hobby_guides
  add column difficulty smallint not null default 1 check (difficulty between 1 and 3);

insert into hobby_guides
  (hobby_id, title_en, title_ar, body_en, body_ar, starter_items, difficulty, position)
select h.id, g.title_en, g.title_ar, g.body_en, g.body_ar, g.starter_items::jsonb, g.difficulty, 0
from (values
  ('photography', 'Start taking better photos', 'ابدأ في التقاط صور أجمل',
   'Learn the exposure triangle: aperture, shutter speed and ISO.
Shoot one walk a week, for example Al-Muizz Street at golden hour.
Edit your 5 best photos with a free app like Snapseed.
Share them in the Photography community and ask for feedback.',
   'تعلّم مثلث التعريض: فتحة العدسة وسرعة الغالق والـ ISO.
صوّر في جولة مرة كل أسبوع، مثلاً شارع المعز وقت الغروب.
عدّل أفضل ٥ صور بتطبيق مجاني مثل Snapseed.
شاركها في مجتمع التصوير واطلب آراء الأعضاء.',
   '[{"name_en":"Camera","name_ar":"كاميرا","est_price":9000.0,"essential":true,"keywords":["camera","canon","nikon","sony","كاميرا"]},{"name_en":"Memory card","name_ar":"كارت ذاكرة","est_price":350.0,"essential":true,"keywords":["memory card","sd card"]},{"name_en":"Camera bag","name_ar":"شنطة كاميرا","est_price":450.0,"essential":false,"keywords":["camera bag"]},{"name_en":"Tripod","name_ar":"حامل ثلاثي","est_price":700.0,"essential":false,"keywords":["tripod","ترايبود"]}]', 2),
  ('art', 'Paint your first watercolour', 'ارسم أول لوحة بالألوان المائية',
   'Practise simple washes and colour mixing on scrap paper.
Paint one small sketch a day, like a cup or a plant.
Follow a free beginner tutorial and copy it step by step.
Join a weekend workshop in Zamalek or Maadi to meet other artists.',
   'تدرّب على الطبقات البسيطة وخلط الألوان على ورق تجربة.
ارسم اسكتش صغير كل يوم، مثل كوب أو نبتة.
تابع درس مجاني للمبتدئين وقلّده خطوة بخطوة.
احضر ورشة في الزمالك أو المعادي وتعرّف على فنانين آخرين.',
   '[{"name_en":"Watercolour set","name_ar":"علبة ألوان مائية","est_price":850.0,"essential":true,"keywords":["watercolour","watercolor","paint","ألوان"]},{"name_en":"Brushes","name_ar":"فرش رسم","est_price":250.0,"essential":true,"keywords":["brush","فرشاة"]},{"name_en":"Sketchbook","name_ar":"كراسة رسم","est_price":200.0,"essential":true,"keywords":["sketchbook","paper","كراسة"]},{"name_en":"Easel","name_ar":"حامل لوحات","est_price":900.0,"essential":false,"keywords":["easel"]}]', 1),
  ('crochet', 'Crochet your first coaster', 'اعمل أول قاعدة أكواب بالكروشيه',
   'Learn the chain stitch and the single crochet stitch.
Make a small square coaster with thick cotton yarn.
Try a granny square once your stitches look even.
Post your first project in the Crochet community.',
   'تعلّم غرزة السلسلة والغرزة القصيرة.
اعمل قاعدة أكواب مربعة صغيرة بخيط قطن سميك.
جرّب مربع الجدة لما غرزك تبقى منتظمة.
انشر أول مشروع لك في مجتمع الكروشيه.',
   '[{"name_en":"Cotton yarn","name_ar":"خيط قطن","est_price":150.0,"essential":true,"keywords":["yarn","wool","خيط"]},{"name_en":"Crochet hooks","name_ar":"إبر كروشيه","est_price":120.0,"essential":true,"keywords":["hook","إبر"]},{"name_en":"Scissors and stitch markers","name_ar":"مقص وعلامات غرز","est_price":80.0,"essential":false,"keywords":["scissors","marker"]},{"name_en":"Pattern book","name_ar":"كتاب باترونات","est_price":200.0,"essential":false,"keywords":["pattern","book"]}]', 1),
  ('music', 'Play your first song on guitar', 'اعزف أول أغنية على الجيتار',
   'Tune your guitar and learn the chords G, C, D and Em.
Practise switching chords for 15 minutes every day.
Learn a simple song you love with those four chords.
Find a jam session or a music meetup near you.',
   'دوزن الجيتار واتعلم كوردات G وC وD وEm.
اتمرّن على التنقل بين الكوردات ١٥ دقيقة كل يوم.
اتعلم أغنية سهلة بتحبها بالأربع كوردات دول.
دوّر على جلسة عزف أو لقاء موسيقي قريب منك.',
   '[{"name_en":"Acoustic guitar","name_ar":"جيتار أكوستيك","est_price":4000.0,"essential":true,"keywords":["guitar","جيتار"]},{"name_en":"Tuner","name_ar":"جهاز دوزنة","est_price":250.0,"essential":true,"keywords":["tuner"]},{"name_en":"Capo","name_ar":"كابو","est_price":150.0,"essential":false,"keywords":["capo"]},{"name_en":"Guitar bag","name_ar":"شنطة جيتار","est_price":450.0,"essential":false,"keywords":["gig bag","guitar bag"]}]', 2),
  ('gaming', 'Build a small game library', 'كوّن مكتبة ألعاب صغيرة',
   'Pick one console and stick with it for a while.
Swap finished games with other players instead of buying new.
Try one story game and one game to play with friends.
Join the Gaming community to find people to play with.',
   'اختار جهاز واحد وكمّل عليه فترة.
بدّل الألعاب اللي خلصتها مع لاعبين تانيين بدل ما تشتري جديد.
جرّب لعبة قصة ولعبة تلعبها مع صحابك.
انضم لمجتمع الألعاب عشان تلاقي ناس تلعب معاهم.',
   '[{"name_en":"Console","name_ar":"جهاز ألعاب","est_price":12000.0,"essential":true,"keywords":["console","playstation","xbox","nintendo"]},{"name_en":"A game","name_ar":"لعبة","est_price":800.0,"essential":true,"keywords":["game","لعبة"]},{"name_en":"Extra controller","name_ar":"دراع إضافي","est_price":2500.0,"essential":false,"keywords":["controller","دراع"]}]', 1),
  ('baking', 'Bake your first loaf and cookies', 'اخبز أول رغيف وكوكيز',
   'Start with a no-knead bread: flour, water, yeast and salt.
Weigh your ingredients instead of using cups.
Bake a batch of cookies and note what to change next time.
Share your bake and recipe in the Baking community.',
   'ابدأ بعيش من غير عجن: دقيق ومية وخميرة وملح.
استخدم الميزان بدل الكوبايات.
اخبز صينية كوكيز واكتب اللي هتغيره المرة الجاية.
شارك وصفتك في مجتمع الخبز.',
   '[{"name_en":"Mixer","name_ar":"خلاط عجين","est_price":2500.0,"essential":true,"keywords":["mixer","خلاط"]},{"name_en":"Baking tins","name_ar":"صواني خبز","est_price":400.0,"essential":true,"keywords":["tin","tray","صينية"]},{"name_en":"Mixing bowls","name_ar":"بولات خلط","est_price":300.0,"essential":true,"keywords":["bowl","بول"]},{"name_en":"Kitchen scale","name_ar":"ميزان مطبخ","est_price":300.0,"essential":false,"keywords":["scale","ميزان"]}]', 2),
  ('plants', 'Keep your first plants alive', 'حافظ على أول نباتاتك',
   'Start with easy plants like pothos, snake plant or succulents.
Place them near a bright window, away from direct afternoon sun.
Water only when the top 2 cm of soil is dry.
Swap cuttings with neighbours in the Plants community.',
   'ابدأ بنباتات سهلة زي البوتس أو الصبار أو نبات الثعبان.
حطها جنب شباك فيه نور، بعيد عن شمس العصر المباشرة.
اسقيها بس لما أول ٢ سم من التربة ينشفوا.
بدّل العُقل مع جيرانك في مجتمع النباتات.',
   '[{"name_en":"Plants or cuttings","name_ar":"نباتات أو عُقل","est_price":100.0,"essential":true,"keywords":["plant","cutting","pothos","succulent","نبات"]},{"name_en":"Pots","name_ar":"أصص","est_price":150.0,"essential":true,"keywords":["pots","planter","أصيص"]},{"name_en":"Potting soil","name_ar":"تربة زراعة","est_price":120.0,"essential":true,"keywords":["soil","تربة"]},{"name_en":"Watering can","name_ar":"رشاشة مية","est_price":150.0,"essential":false,"keywords":["watering","رشاشة"]}]', 1),
  ('sports', 'Start playing padel', 'ابدأ تلعب بادل',
   'Book a beginner session at a club near you.
Learn the basic forehand, backhand and how the walls work.
Play doubles once a week with people at your level.
Find a padel partner through the Sports community.',
   'احجز حصة للمبتدئين في نادي قريب منك.
اتعلم الضربة الأمامية والخلفية وإزاي الحيطان بتشتغل.
العب زوجي مرة في الأسبوع مع ناس في نفس مستواك.
لاقي شريك بادل من مجتمع الرياضة.',
   '[{"name_en":"Padel racket","name_ar":"مضرب بادل","est_price":1500.0,"essential":true,"keywords":["racket","racquet","padel","مضرب"]},{"name_en":"Balls","name_ar":"كور","est_price":250.0,"essential":true,"keywords":["balls","كور"]},{"name_en":"Sports shoes","name_ar":"حذاء رياضي","est_price":1800.0,"essential":false,"keywords":["shoes","sneakers"]},{"name_en":"Sports bag","name_ar":"شنطة رياضة","est_price":500.0,"essential":false,"keywords":["sports bag"]}]', 2),
  ('lego', 'Build and swap LEGO sets', 'ركّب وبدّل مجموعات ليجو',
   'Start with a small Creator 3-in-1 set: three models in one box.
Sort pieces by colour in small boxes before you build.
Rebuild the other models, then try your own design.
Swap finished sets with other builders on the marketplace.',
   'ابدأ بمجموعة Creator 3 في 1 صغيرة: ٣ موديلات في علبة واحدة.
رتّب القطع حسب اللون في علب صغيرة قبل ما تبني.
ابني الموديلات التانية وبعدين جرّب تصميمك الخاص.
بدّل المجموعات اللي خلصتها مع بنّائين تانيين في السوق.',
   '[{"name_en":"LEGO set","name_ar":"مجموعة ليجو","est_price":1500.0,"essential":true,"keywords":["lego","ليجو"]},{"name_en":"Storage boxes","name_ar":"علب تخزين","est_price":200.0,"essential":false,"keywords":["storage","box"]},{"name_en":"Baseplate","name_ar":"لوحة قاعدة","est_price":250.0,"essential":false,"keywords":["baseplate"]}]', 1),
  ('crafts', 'Make your first resin coaster', 'اعمل أول قاعدة أكواب بالريزن',
   'Work in a room with open windows and wear gloves and a mask.
Mix resin and hardener slowly to avoid bubbles.
Pour into a silicone mould and add dried flowers or pigment.
Wait 24 hours, then sand the edges and show it off.',
   'اشتغل في أوضة شبابيكها مفتوحة والبس جوانتي وكمامة.
اخلط الريزن والمصلّب بالراحة عشان ما يطلعش فقاقيع.
صبّه في قالب سيليكون وضيف ورد مجفف أو ألوان.
استنى ٢٤ ساعة، وبعدين صنفر الأطراف وشاركه.',
   '[{"name_en":"Resin kit","name_ar":"طقم ريزن","est_price":900.0,"essential":true,"keywords":["resin","ريزن"]},{"name_en":"Silicone moulds","name_ar":"قوالب سيليكون","est_price":300.0,"essential":true,"keywords":["mould","mold","قالب"]},{"name_en":"Gloves and mask","name_ar":"جوانتي وكمامة","est_price":150.0,"essential":true,"keywords":["gloves","mask"]},{"name_en":"Dried flowers and pigments","name_ar":"ورد مجفف وألوان","est_price":200.0,"essential":false,"keywords":["pigment","flowers"]}]', 2)
) as g(slug, title_en, title_ar, body_en, body_ar, starter_items, difficulty)
join hobbies h on h.slug = g.slug
where not exists (select 1 from hobby_guides x where x.hobby_id = h.id);

