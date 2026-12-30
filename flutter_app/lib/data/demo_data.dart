import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// DEMO DATA ONLY — every value here is preview data (بيانات معاينة).
/// TODO(codex): replace this whole file with repositories backed by
/// Supabase (products, stores, categories, orders, conversations...).
/// See README.md "Backend wiring map" and panda-platform-db-plan.md §16.
/// Category rail photos are demo Unsplash URLs (بيانات معاينة).
/// TODO(codex): replace imageUrl values with real category images from
/// Supabase Storage / backend before launch; keep the photo-rail UI.

class Product {
  const Product({
    required this.id,
    required this.name,
    required this.storeName,
    required this.price,
    required this.oldPrice,
    required this.rating,
    required this.sold,
    required this.icon,
    required this.tint,
    required this.imageUrl,
    this.sponsored = false,
    this.freeShipping = false,
  });

  final String id;
  final String name;
  final String storeName;
  final double price;
  final double oldPrice;
  final double rating;
  final int sold;
  final IconData icon;
  final Color tint;
  final String imageUrl;
  final bool sponsored;
  final bool freeShipping;

  int get discountPercent =>
      oldPrice <= price ? 0 : ((1 - price / oldPrice) * 100).round();
}

class Store {
  const Store({
    required this.id,
    required this.name,
    required this.city,
    required this.rating,
    required this.ratingCount,
    required this.completedOrders,
    required this.onTimePercent,
    required this.responseLabel,
    required this.yearsLabel,
    required this.recommendationReason,
    this.isNew = false,
  });

  final String id;
  final String name;
  final String city;
  final double rating;
  final int ratingCount;
  final int completedOrders;
  final int onTimePercent;
  final String responseLabel;
  final String yearsLabel;
  final String recommendationReason;
  final bool isNew;
}

class SubCategory {
  const SubCategory(this.name, this.countLabel, this.icon);
  final String name;
  final String countLabel;
  final IconData icon;
}

class Category {
  const Category({
    required this.name,
    required this.icon,
    required this.imageUrl,
    required this.tagline,
    required this.countLabel,
    required this.tint,
    required this.picks,
    required this.subs,
  });

  final String name;
  final IconData icon;

  /// Demo category photo for the VIP rail (بيانات معاينة).
  /// TODO(codex): real category image from backend/storage.
  final String imageUrl;
  final String tagline;
  final String countLabel;

  /// Preview tint variant vt1..vt5 for the pane header orb.
  final int tint;

  /// Indices into DemoData.products for «مختارات من الفئة».
  final List<int> picks;
  final List<SubCategory> subs;

  List<String> get subcategories => subs.map((s) => s.name).toList();
  int get productCount =>
      int.tryParse(countLabel.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
}

abstract final class DemoData {
  static const bannerLabel = 'بيانات معاينة — مش منشورة';

  static final categories = <Category>[
    Category(
        name: 'هواتف',
        icon: PhosphorIcons.deviceMobile(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-phones.jpg',
        tagline: 'أحدث الهواتف وإكسسواراتها',
        countLabel: '3,240 منتج',
        tint: 1,
        picks: const [
          0,
          1,
          4,
          5
        ],
        subs: [
          SubCategory('هواتف ذكية', '1,120 منتج',
              PhosphorIcons.deviceMobile(PhosphorIconsStyle.duotone)),
          SubCategory('شواحن وباور بانك', '640 منتج',
              PhosphorIcons.batteryCharging(PhosphorIconsStyle.duotone)),
          SubCategory('سماعات', '520 منتج',
              PhosphorIcons.headphones(PhosphorIconsStyle.duotone)),
          SubCategory('ساعات ذكية', '310 منتج',
              PhosphorIcons.watch(PhosphorIconsStyle.duotone)),
          SubCategory('أغطية وحماية', '890 منتج',
              PhosphorIcons.shieldCheck(PhosphorIconsStyle.duotone)),
          SubCategory('كابلات وإكسسوارات', '760 منتج',
              PhosphorIcons.plug(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'صوتيات',
        icon: PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-audio.jpg',
        tagline: 'صوت نقي لكل لحظة',
        countLabel: '1,480 منتج',
        tint: 2,
        picks: const [
          0,
          5,
          1,
          3
        ],
        subs: [
          SubCategory('سماعات عزل ضوضاء', '420 منتج',
              PhosphorIcons.headphones(PhosphorIconsStyle.duotone)),
          SubCategory('مكبرات صوت', '260 منتج',
              PhosphorIcons.speakerHigh(PhosphorIconsStyle.duotone)),
          SubCategory('ميكروفونات', '140 منتج',
              PhosphorIcons.microphone(PhosphorIconsStyle.duotone)),
          SubCategory('أجهزة صوت', '180 منتج',
              PhosphorIcons.radio(PhosphorIconsStyle.duotone)),
          SubCategory('كابلات صوت', '320 منتج',
              PhosphorIcons.plug(PhosphorIconsStyle.duotone)),
          SubCategory('إكسسوارات موسيقى', '160 منتج',
              PhosphorIcons.musicNotes(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'ملابس',
        icon: PhosphorIcons.tShirt(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-clothes.jpg',
        tagline: 'جديد الموسم أول بأول',
        countLabel: '4,610 منتج',
        tint: 3,
        picks: const [
          3,
          2,
          4,
          1
        ],
        subs: [
          SubCategory('تيشيرتات وقمصان', '1,340 منتج',
              PhosphorIcons.tShirt(PhosphorIconsStyle.duotone)),
          SubCategory('فساتين', '720 منتج',
              PhosphorIcons.dress(PhosphorIconsStyle.duotone)),
          SubCategory('أحذية', '980 منتج',
              PhosphorIcons.sneaker(PhosphorIconsStyle.duotone)),
          SubCategory('هوديز وجاكيتات', '560 منتج',
              PhosphorIcons.hoodie(PhosphorIconsStyle.duotone)),
          SubCategory('ملابس رياضية', '610 منتج',
              PhosphorIcons.barbell(PhosphorIconsStyle.duotone)),
          SubCategory('نظارات وإكسسوارات', '400 منتج',
              PhosphorIcons.sunglasses(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'حقائب',
        icon: PhosphorIcons.handbag(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-bags.jpg',
        tagline: 'جلد طبيعي وصناعة يدوية',
        countLabel: '1,090 منتج',
        tint: 4,
        picks: const [
          2,
          3,
          4,
          1
        ],
        subs: [
          SubCategory('حقائب يد', '380 منتج',
              PhosphorIcons.handbag(PhosphorIconsStyle.duotone)),
          SubCategory('حقائب ظهر', '290 منتج',
              PhosphorIcons.backpack(PhosphorIconsStyle.duotone)),
          SubCategory('محافظ', '240 منتج',
              PhosphorIcons.wallet(PhosphorIconsStyle.duotone)),
          SubCategory('حقائب سفر', '180 منتج',
              PhosphorIcons.suitcase(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'البيت',
        icon: PhosphorIcons.house(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-home.jpg',
        tagline: 'بيت أريح وأجمل',
        countLabel: '2,870 منتج',
        tint: 5,
        picks: const [
          4,
          1,
          5,
          2
        ],
        subs: [
          SubCategory('أثاث', '840 منتج',
              PhosphorIcons.armchair(PhosphorIconsStyle.duotone)),
          SubCategory('إضاءة البيت', '460 منتج',
              PhosphorIcons.lamp(PhosphorIconsStyle.duotone)),
          SubCategory('غرف نوم', '520 منتج',
              PhosphorIcons.bed(PhosphorIconsStyle.duotone)),
          SubCategory('شاشات وترفيه', '310 منتج',
              PhosphorIcons.television(PhosphorIconsStyle.duotone)),
          SubCategory('ديكور ونباتات', '390 منتج',
              PhosphorIcons.plant(PhosphorIconsStyle.duotone)),
          SubCategory('تنظيف وعناية بالبيت', '350 منتج',
              PhosphorIcons.broom(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'عناية',
        icon: PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-beauty.jpg',
        tagline: 'عناية وعطور مختارة',
        countLabel: '1,960 منتج',
        tint: 3,
        picks: const [
          4,
          2,
          3,
          1
        ],
        subs: [
          SubCategory('عطور', '480 منتج',
              PhosphorIcons.drop(PhosphorIconsStyle.duotone)),
          SubCategory('عناية بالبشرة', '620 منتج',
              PhosphorIcons.flower(PhosphorIconsStyle.duotone)),
          SubCategory('عناية بالشعر', '340 منتج',
              PhosphorIcons.scissors(PhosphorIconsStyle.duotone)),
          SubCategory('حماية من الشمس', '210 منتج',
              PhosphorIcons.sun(PhosphorIconsStyle.duotone)),
          SubCategory('مكياج', '310 منتج',
              PhosphorIcons.sparkle(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'ألعاب',
        icon: PhosphorIcons.gameController(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-games.jpg',
        tagline: 'للاعبين بكل المستويات',
        countLabel: '1,730 منتج',
        tint: 2,
        picks: const [
          5,
          0,
          1,
          3
        ],
        subs: [
          SubCategory('أجهزة وتحكم', '390 منتج',
              PhosphorIcons.gameController(PhosphorIconsStyle.duotone)),
          SubCategory('لوحات مفاتيح', '280 منتج',
              PhosphorIcons.keyboard(PhosphorIconsStyle.duotone)),
          SubCategory('فأرات ألعاب', '240 منتج',
              PhosphorIcons.mouse(PhosphorIconsStyle.duotone)),
          SubCategory('شاشات ألعاب', '190 منتج',
              PhosphorIcons.monitor(PhosphorIconsStyle.duotone)),
          SubCategory('ألعاب عائلية', '330 منتج',
              PhosphorIcons.puzzlePiece(PhosphorIconsStyle.duotone)),
          SubCategory('بطولات وجوائز', '300 منتج',
              PhosphorIcons.trophy(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'أطفال',
        icon: PhosphorIcons.baby(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-kids.jpg',
        tagline: 'كل ما يحتاجه صغيرك',
        countLabel: '1,540 منتج',
        tint: 4,
        picks: const [
          3,
          1,
          5,
          2
        ],
        subs: [
          SubCategory('رضّع', '460 منتج',
              PhosphorIcons.baby(PhosphorIconsStyle.duotone)),
          SubCategory('ملابس أطفال', '520 منتج',
              PhosphorIcons.tShirt(PhosphorIconsStyle.duotone)),
          SubCategory('أحذية أطفال', '280 منتج',
              PhosphorIcons.sneaker(PhosphorIconsStyle.duotone)),
          SubCategory('كتب وقصص', '160 منتج',
              PhosphorIcons.bookOpen(PhosphorIconsStyle.duotone)),
          SubCategory('ألعاب تعليمية', '120 منتج',
              PhosphorIcons.smiley(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'ساعات',
        icon: PhosphorIcons.watch(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-watches.jpg',
        tagline: 'وقتك بأناقة',
        countLabel: '860 منتج',
        tint: 1,
        picks: const [
          1,
          0,
          3,
          5
        ],
        subs: [
          SubCategory('ساعات ذكية', '340 منتج',
              PhosphorIcons.watch(PhosphorIconsStyle.duotone)),
          SubCategory('ساعات كلاسيكية', '290 منتج',
              PhosphorIcons.clock(PhosphorIconsStyle.duotone)),
          SubCategory('ساعات رياضية', '140 منتج',
              PhosphorIcons.timer(PhosphorIconsStyle.duotone)),
          SubCategory('إكسسوارات ساعات', '90 منتج',
              PhosphorIcons.hourglass(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'إضاءة',
        icon: PhosphorIcons.lamp(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-lighting.jpg',
        tagline: 'نور يغيّر المكان',
        countLabel: '940 منتج',
        tint: 4,
        picks: const [
          4,
          1,
          5,
          3
        ],
        subs: [
          SubCategory('مصابيح مكتب', '260 منتج',
              PhosphorIcons.lamp(PhosphorIconsStyle.duotone)),
          SubCategory('إضاءة ذكية', '310 منتج',
              PhosphorIcons.lightbulb(PhosphorIconsStyle.duotone)),
          SubCategory('إضاءة ليلية', '150 منتج',
              PhosphorIcons.moon(PhosphorIconsStyle.duotone)),
          SubCategory('كشافات', '220 منتج',
              PhosphorIcons.flashlight(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'مطبخ',
        icon: PhosphorIcons.coffee(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-kitchen.jpg',
        tagline: 'مطبخ يلهمك كل يوم',
        countLabel: '2,210 منتج',
        tint: 5,
        picks: const [
          5,
          1,
          4,
          0
        ],
        subs: [
          SubCategory('قهوة وإسبريسو', '420 منتج',
              PhosphorIcons.coffee(PhosphorIconsStyle.duotone)),
          SubCategory('أواني طهي', '680 منتج',
              PhosphorIcons.cookingPot(PhosphorIconsStyle.duotone)),
          SubCategory('أدوات مائدة', '540 منتج',
              PhosphorIcons.forkKnife(PhosphorIconsStyle.duotone)),
          SubCategory('تقديم وضيافة', '330 منتج',
              PhosphorIcons.bowlFood(PhosphorIconsStyle.duotone)),
          SubCategory('سكاكين وتقطيع', '240 منتج',
              PhosphorIcons.knife(PhosphorIconsStyle.duotone))
        ]),
    Category(
        name: 'رياضة',
        icon: PhosphorIcons.bicycle(PhosphorIconsStyle.duotone),
        imageUrl: 'assets/images/cat-sport.jpg',
        tagline: 'حركة ونشاط كل يوم',
        countLabel: '1,680 منتج',
        tint: 1,
        picks: const [
          3,
          2,
          0,
          1
        ],
        subs: [
          SubCategory('دراجات', '310 منتج',
              PhosphorIcons.bicycle(PhosphorIconsStyle.duotone)),
          SubCategory('لياقة وأوزان', '520 منتج',
              PhosphorIcons.barbell(PhosphorIconsStyle.duotone)),
          SubCategory('كرة قدم', '280 منتج',
              PhosphorIcons.soccerBall(PhosphorIconsStyle.duotone)),
          SubCategory('تخييم ورحلات', '340 منتج',
              PhosphorIcons.tent(PhosphorIconsStyle.duotone)),
          SubCategory('حقائب رياضية', '230 منتج',
              PhosphorIcons.backpack(PhosphorIconsStyle.duotone))
        ]),
  ];

  static final products = <Product>[
    Product(
      id: 'p1',
      name: 'سماعات لاسلكية بعزل ضوضاء',
      storeName: 'متجر التقنية',
      price: 145,
      oldPrice: 220,
      rating: 4.8,
      sold: 1200,
      icon: PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
      tint: const Color(0xFFEAF7FD),
      imageUrl:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600&q=80&auto=format&fit=crop',
      freeShipping: true,
    ),
    Product(
      id: 'p2',
      name: 'ساعة ذكية بشاشة أموليد',
      storeName: 'ليبيا ستور',
      price: 289,
      oldPrice: 399,
      rating: 4.7,
      sold: 860,
      icon: PhosphorIcons.watch(PhosphorIconsStyle.duotone),
      tint: const Color(0xFFFFF3E0),
      imageUrl:
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600&q=80&auto=format&fit=crop',
    ),
    Product(
      id: 'p3',
      name: 'حقيبة ظهر مقاومة للماء',
      storeName: 'سوق طرابلس',
      price: 95,
      oldPrice: 140,
      rating: 4.6,
      sold: 540,
      icon: PhosphorIcons.bag(PhosphorIconsStyle.duotone),
      tint: const Color(0xFFE8F5E9),
      imageUrl:
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600&q=80&auto=format&fit=crop',
      sponsored: true,
    ),
    Product(
      id: 'p4',
      name: 'حذاء رياضي خفيف',
      storeName: 'سبورت ليبيا',
      price: 175,
      oldPrice: 250,
      rating: 4.9,
      sold: 2100,
      icon: PhosphorIcons.sneaker(PhosphorIconsStyle.duotone),
      tint: const Color(0xFFFCE4EC),
      imageUrl:
          'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600&q=80&auto=format&fit=crop',
      freeShipping: true,
    ),
    Product(
      id: 'p5',
      name: 'مصباح مكتب ذكي',
      storeName: 'بيت النور',
      price: 68,
      oldPrice: 99,
      rating: 4.5,
      sold: 320,
      icon: PhosphorIcons.lightbulb(PhosphorIconsStyle.duotone),
      tint: const Color(0xFFFFF8E1),
      imageUrl:
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=600&q=80&auto=format&fit=crop',
    ),
    Product(
      id: 'p6',
      name: 'باور بانك 20000 مللي أمبير',
      storeName: 'متجر التقنية',
      price: 110,
      oldPrice: 160,
      rating: 4.8,
      sold: 1750,
      icon: PhosphorIcons.batteryCharging(PhosphorIconsStyle.duotone),
      tint: const Color(0xFFE3F2FD),
      imageUrl:
          'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=600&q=80&auto=format&fit=crop',
    ),
  ];

  static const stores = <Store>[
    Store(
      id: 's1',
      name: 'متجر التقنية',
      city: 'طرابلس',
      rating: 4.8,
      ratingCount: 1320,
      completedOrders: 5400,
      onTimePercent: 96,
      responseLabel: 'يرد خلال ساعة',
      yearsLabel: 'على المنصة من 3 سنوات',
      recommendationReason: 'تقييم عالٍ وتسليم في الوقت ورد سريع',
    ),
    Store(
      id: 's2',
      name: 'ليبيا ستور',
      city: 'بنغازي',
      rating: 4.7,
      ratingCount: 860,
      completedOrders: 3100,
      onTimePercent: 93,
      responseLabel: 'يرد خلال ساعتين',
      yearsLabel: 'على المنصة من سنتين',
      recommendationReason: 'طلبات مكتملة هلبا وشكاوى قليلة',
    ),
    Store(
      id: 's3',
      name: 'بيت النور',
      city: 'مصراتة',
      rating: 0,
      ratingCount: 0,
      completedOrders: 0,
      onTimePercent: 0,
      responseLabel: 'متجر جديد',
      yearsLabel: 'انضم قريباً',
      recommendationReason: 'متجر جديد موثّق — جرّبه بحماية طلب كاملة',
      isNew: true,
    ),
  ];

  static const trendingSearches = <String>[
    'سماعات',
    'عطور',
    'ساعة ذكية',
    'حذاء رياضي',
    'باور بانك',
  ];
}
