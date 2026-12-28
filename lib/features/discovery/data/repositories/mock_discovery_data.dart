// Owner: M3. Sample guides for the mock repository.
// The same guides are written to Supabase by the migration
// supabase/migrations/20261216000000_hobby_guides_content.sql.
import '../models/hobby.dart';
import '../models/hobby_guide.dart';
import '../models/starter_item.dart';

/// The same hobbies as supabase/seed.sql, with the marketplace's fake ids.
List<Hobby> mockDiscoveryHobbies() {
  const names = {
    'art': ['Art', 'الرسم والفن'],
    'baking': ['Baking', 'الخبز'],
    'crafts': ['Crafts', 'الحرف اليدوية'],
    'crochet': ['Crochet', 'الكروشيه'],
    'gaming': ['Gaming', 'الألعاب'],
    'lego': ['LEGO', 'ليجو'],
    'music': ['Music', 'الموسيقى'],
    'photography': ['Photography', 'التصوير'],
    'plants': ['Plants', 'النباتات'],
    'sports': ['Sports', 'الرياضة'],
  };
  return [
    for (final slug in names.keys)
      Hobby(
        id: 'hobby-$slug',
        slug: slug,
        nameEn: names[slug]![0],
        nameAr: names[slug]![1],
      ),
  ];
}

// A short way to write one starter item.
StarterItem _item(
  String nameEn,
  String nameAr,
  double price,
  List<String> keywords, {
  bool essential = true,
}) {
  return StarterItem(
    nameEn: nameEn,
    nameAr: nameAr,
    estPrice: price,
    essential: essential,
    keywords: keywords,
  );
}

// A short way to write one guide.
HobbyGuide _guide(
  String slug,
  int difficulty,
  String titleEn,
  String titleAr,
  List<String> stepsEn,
  List<String> stepsAr,
  List<StarterItem> items,
) {
  return HobbyGuide(
    id: 'guide-$slug',
    hobbyId: 'hobby-$slug',
    titleEn: titleEn,
    titleAr: titleAr,
    bodyEn: stepsEn.join('\n'),
    bodyAr: stepsAr.join('\n'),
    starterItems: items,
    difficulty: difficulty,
  );
}

/// One beginner guide per hobby, with prices in EGP.
List<HobbyGuide> mockGuides() {
  return [
    _guide(
      'photography',
      2,
      'Start taking better photos',
      'ابدأ في التقاط صور أجمل',
      [
        'Learn the exposure triangle: aperture, shutter speed and ISO.',
        'Shoot one walk a week, for example Al-Muizz Street at golden hour.',
        'Edit your 5 best photos with a free app like Snapseed.',
        'Share them in the Photography community and ask for feedback.',
      ],
      [
        'تعلّم مثلث التعريض: فتحة العدسة وسرعة الغالق والـ ISO.',
        'صوّر في جولة مرة كل أسبوع، مثلاً شارع المعز وقت الغروب.',
        'عدّل أفضل ٥ صور بتطبيق مجاني مثل Snapseed.',
        'شاركها في مجتمع التصوير واطلب آراء الأعضاء.',
      ],
      [
        _item('Camera', 'كاميرا', 9000,
            ['camera', 'canon', 'nikon', 'sony', 'كاميرا']),
        _item('Memory card', 'كارت ذاكرة', 350, ['memory card', 'sd card']),
        _item('Camera bag', 'شنطة كاميرا', 450, ['camera bag'],
            essential: false),
        _item('Tripod', 'حامل ثلاثي', 700, ['tripod', 'ترايبود'],
            essential: false),
      ],
    ),
    _guide(
      'art',
      1,
      'Paint your first watercolour',
      'ارسم أول لوحة بالألوان المائية',
      [
        'Practise simple washes and colour mixing on scrap paper.',
        'Paint one small sketch a day, like a cup or a plant.',
        'Follow a free beginner tutorial and copy it step by step.',
        'Join a weekend workshop in Zamalek or Maadi to meet other artists.',
      ],
      [
        'تدرّب على الطبقات البسيطة وخلط الألوان على ورق تجربة.',
        'ارسم اسكتش صغير كل يوم، مثل كوب أو نبتة.',
        'تابع درس مجاني للمبتدئين وقلّده خطوة بخطوة.',
        'احضر ورشة في الزمالك أو المعادي وتعرّف على فنانين آخرين.',
      ],
      [
        _item('Watercolour set', 'علبة ألوان مائية', 850,
            ['watercolour', 'watercolor', 'paint', 'ألوان']),
        _item('Brushes', 'فرش رسم', 250, ['brush', 'فرشاة']),
        _item('Sketchbook', 'كراسة رسم', 200, ['sketchbook', 'paper', 'كراسة']),
        _item('Easel', 'حامل لوحات', 900, ['easel'], essential: false),
      ],
    ),
    _guide(
      'crochet',
      1,
      'Crochet your first coaster',
      'اعمل أول قاعدة أكواب بالكروشيه',
      [
        'Learn the chain stitch and the single crochet stitch.',
        'Make a small square coaster with thick cotton yarn.',
        'Try a granny square once your stitches look even.',
        'Post your first project in the Crochet community.',
      ],
      [
        'تعلّم غرزة السلسلة والغرزة القصيرة.',
        'اعمل قاعدة أكواب مربعة صغيرة بخيط قطن سميك.',
        'جرّب مربع الجدة لما غرزك تبقى منتظمة.',
        'انشر أول مشروع لك في مجتمع الكروشيه.',
      ],
      [
        _item('Cotton yarn', 'خيط قطن', 150, ['yarn', 'wool', 'خيط']),
        _item('Crochet hooks', 'إبر كروشيه', 120, ['hook', 'إبر']),
        _item('Scissors and stitch markers', 'مقص وعلامات غرز', 80,
            ['scissors', 'marker'],
            essential: false),
        _item('Pattern book', 'كتاب باترونات', 200, ['pattern', 'book'],
            essential: false),
      ],
    ),
    _guide(
      'music',
      2,
      'Play your first song on guitar',
      'اعزف أول أغنية على الجيتار',
      [
        'Tune your guitar and learn the chords G, C, D and Em.',
        'Practise switching chords for 15 minutes every day.',
        'Learn a simple song you love with those four chords.',
        'Find a jam session or a music meetup near you.',
      ],
      [
        'دوزن الجيتار واتعلم كوردات G وC وD وEm.',
        'اتمرّن على التنقل بين الكوردات ١٥ دقيقة كل يوم.',
        'اتعلم أغنية سهلة بتحبها بالأربع كوردات دول.',
        'دوّر على جلسة عزف أو لقاء موسيقي قريب منك.',
      ],
      [
        _item('Acoustic guitar', 'جيتار أكوستيك', 4000, ['guitar', 'جيتار']),
        _item('Tuner', 'جهاز دوزنة', 250, ['tuner']),
        _item('Capo', 'كابو', 150, ['capo'], essential: false),
        _item('Guitar bag', 'شنطة جيتار', 450, ['gig bag', 'guitar bag'],
            essential: false),
      ],
    ),
    _guide(
      'gaming',
      1,
      'Build a small game library',
      'كوّن مكتبة ألعاب صغيرة',
      [
        'Pick one console and stick with it for a while.',
        'Swap finished games with other players instead of buying new.',
        'Try one story game and one game to play with friends.',
        'Join the Gaming community to find people to play with.',
      ],
      [
        'اختار جهاز واحد وكمّل عليه فترة.',
        'بدّل الألعاب اللي خلصتها مع لاعبين تانيين بدل ما تشتري جديد.',
        'جرّب لعبة قصة ولعبة تلعبها مع صحابك.',
        'انضم لمجتمع الألعاب عشان تلاقي ناس تلعب معاهم.',
      ],
      [
        _item('Console', 'جهاز ألعاب', 12000,
            ['console', 'playstation', 'xbox', 'nintendo']),
        _item('A game', 'لعبة', 800, ['game', 'لعبة']),
        _item('Extra controller', 'دراع إضافي', 2500, ['controller', 'دراع'],
            essential: false),
      ],
    ),
    _guide(
      'baking',
      2,
      'Bake your first loaf and cookies',
      'اخبز أول رغيف وكوكيز',
      [
        'Start with a no-knead bread: flour, water, yeast and salt.',
        'Weigh your ingredients instead of using cups.',
        'Bake a batch of cookies and note what to change next time.',
        'Share your bake and recipe in the Baking community.',
      ],
      [
        'ابدأ بعيش من غير عجن: دقيق ومية وخميرة وملح.',
        'استخدم الميزان بدل الكوبايات.',
        'اخبز صينية كوكيز واكتب اللي هتغيره المرة الجاية.',
        'شارك وصفتك في مجتمع الخبز.',
      ],
      [
        _item('Mixer', 'خلاط عجين', 2500, ['mixer', 'خلاط']),
        _item('Baking tins', 'صواني خبز', 400, ['tin', 'tray', 'صينية']),
        _item('Mixing bowls', 'بولات خلط', 300, ['bowl', 'بول']),
        _item('Kitchen scale', 'ميزان مطبخ', 300, ['scale', 'ميزان'],
            essential: false),
      ],
    ),
    _guide(
      'plants',
      1,
      'Keep your first plants alive',
      'حافظ على أول نباتاتك',
      [
        'Start with easy plants like pothos, snake plant or succulents.',
        'Place them near a bright window, away from direct afternoon sun.',
        'Water only when the top 2 cm of soil is dry.',
        'Swap cuttings with neighbours in the Plants community.',
      ],
      [
        'ابدأ بنباتات سهلة زي البوتس أو الصبار أو نبات الثعبان.',
        'حطها جنب شباك فيه نور، بعيد عن شمس العصر المباشرة.',
        'اسقيها بس لما أول ٢ سم من التربة ينشفوا.',
        'بدّل العُقل مع جيرانك في مجتمع النباتات.',
      ],
      [
        _item('Plants or cuttings', 'نباتات أو عُقل', 100,
            ['plant', 'cutting', 'pothos', 'succulent', 'نبات']),
        _item('Pots', 'أصص', 150, ['pots', 'planter', 'أصيص']),
        _item('Potting soil', 'تربة زراعة', 120, ['soil', 'تربة']),
        _item('Watering can', 'رشاشة مية', 150, ['watering', 'رشاشة'],
            essential: false),
      ],
    ),
    _guide(
      'sports',
      2,
      'Start playing padel',
      'ابدأ تلعب بادل',
      [
        'Book a beginner session at a club near you.',
        'Learn the basic forehand, backhand and how the walls work.',
        'Play doubles once a week with people at your level.',
        'Find a padel partner through the Sports community.',
      ],
      [
        'احجز حصة للمبتدئين في نادي قريب منك.',
        'اتعلم الضربة الأمامية والخلفية وإزاي الحيطان بتشتغل.',
        'العب زوجي مرة في الأسبوع مع ناس في نفس مستواك.',
        'لاقي شريك بادل من مجتمع الرياضة.',
      ],
      [
        _item('Padel racket', 'مضرب بادل', 1500,
            ['racket', 'racquet', 'padel', 'مضرب']),
        _item('Balls', 'كور', 250, ['balls', 'كور']),
        _item('Sports shoes', 'حذاء رياضي', 1800, ['shoes', 'sneakers'],
            essential: false),
        _item('Sports bag', 'شنطة رياضة', 500, ['sports bag'],
            essential: false),
      ],
    ),
    _guide(
      'lego',
      1,
      'Build and swap LEGO sets',
      'ركّب وبدّل مجموعات ليجو',
      [
        'Start with a small Creator 3-in-1 set: three models in one box.',
        'Sort pieces by colour in small boxes before you build.',
        'Rebuild the other models, then try your own design.',
        'Swap finished sets with other builders on the marketplace.',
      ],
      [
        'ابدأ بمجموعة Creator 3 في 1 صغيرة: ٣ موديلات في علبة واحدة.',
        'رتّب القطع حسب اللون في علب صغيرة قبل ما تبني.',
        'ابني الموديلات التانية وبعدين جرّب تصميمك الخاص.',
        'بدّل المجموعات اللي خلصتها مع بنّائين تانيين في السوق.',
      ],
      [
        _item('LEGO set', 'مجموعة ليجو', 1500, ['lego', 'ليجو']),
        _item('Storage boxes', 'علب تخزين', 200, ['storage', 'box'],
            essential: false),
        _item('Baseplate', 'لوحة قاعدة', 250, ['baseplate'], essential: false),
      ],
    ),
    _guide(
      'crafts',
      2,
      'Make your first resin coaster',
      'اعمل أول قاعدة أكواب بالريزن',
      [
        'Work in a room with open windows and wear gloves and a mask.',
        'Mix resin and hardener slowly to avoid bubbles.',
        'Pour into a silicone mould and add dried flowers or pigment.',
        'Wait 24 hours, then sand the edges and show it off.',
      ],
      [
        'اشتغل في أوضة شبابيكها مفتوحة والبس جوانتي وكمامة.',
        'اخلط الريزن والمصلّب بالراحة عشان ما يطلعش فقاقيع.',
        'صبّه في قالب سيليكون وضيف ورد مجفف أو ألوان.',
        'استنى ٢٤ ساعة، وبعدين صنفر الأطراف وشاركه.',
      ],
      [
        _item('Resin kit', 'طقم ريزن', 900, ['resin', 'ريزن']),
        _item(
            'Silicone moulds', 'قوالب سيليكون', 300, ['mould', 'mold', 'قالب']),
        _item('Gloves and mask', 'جوانتي وكمامة', 150, ['gloves', 'mask']),
        _item('Dried flowers and pigments', 'ورد مجفف وألوان', 200,
            ['pigment', 'flowers'],
            essential: false),
      ],
    ),
  ];
}
