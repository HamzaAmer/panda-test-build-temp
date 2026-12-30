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

class Category {
  const Category({
    required this.name,
    required this.icon,
    required this.imageUrl,
    required this.subcategories,
    required this.productCount,
  });

  final String name;
  final IconData icon;

  /// Demo category photo for the VIP rail (بيانات معاينة).
  /// TODO(codex): real category image from backend/storage.
  final String imageUrl;
  final List<String> subcategories;
  final int productCount;
}

abstract final class DemoData {
  static const bannerLabel = 'بيانات معاينة — مش منشورة';

  static final categories = <Category>[
    Category(
      name: 'هواتف',
      icon: PhosphorIcons.deviceMobile(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1511707171634-5f897ff02aa9?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['هواتف ذكية', 'شواحن', 'باور بانك', 'أغطية', 'ساعات ذكية'],
      productCount: 1240,
    ),
    Category(
      name: 'صوتيات',
      icon: PhosphorIcons.headphones(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['سماعات', 'مكبرات صوت', 'ميكروفونات', 'سماعات لعب'],
      productCount: 620,
    ),
    Category(
      name: 'أزياء',
      icon: PhosphorIcons.tShirt(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1441986300917-64674bd600d8?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['رجالي', 'نسائي', 'أحذية', 'إكسسوارات'],
      productCount: 980,
    ),
    Category(
      name: 'حقائب',
      icon: PhosphorIcons.bag(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['حقائب يد', 'حقائب ظهر', 'محافظ', 'حقائب سفر'],
      productCount: 410,
    ),
    Category(
      name: 'المنزل',
      icon: PhosphorIcons.couch(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1586023492125-27b2c045efd7?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['أثاث', 'ديكور', 'تخزين', 'منسوجات'],
      productCount: 760,
    ),
    Category(
      name: 'عناية وجمال',
      icon: PhosphorIcons.sparkle(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1596462502278-27bfdc403348?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['عطور', 'عناية بالبشرة', 'شعر', 'مكياج'],
      productCount: 540,
    ),
    Category(
      name: 'ألعاب إلكترونية',
      icon: PhosphorIcons.gameController(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1606813907291-d86efa9b94db?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['أجهزة', 'يد تحكم', 'سماعات لعب', 'إكسسوارات'],
      productCount: 260,
    ),
    Category(
      name: 'أطفال',
      icon: PhosphorIcons.baby(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1558060370-d644479cb6f7?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['ألعاب', 'ملابس', 'مستلزمات', 'تعليم'],
      productCount: 390,
    ),
    Category(
      name: 'ساعات',
      icon: PhosphorIcons.watch(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['ساعات ذكية', 'ساعات يد', 'أساور', 'شواحن'],
      productCount: 330,
    ),
    Category(
      name: 'إضاءة وديكور',
      icon: PhosphorIcons.lightbulb(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['مصابيح', 'إضاءة ذكية', 'لوحات', 'شموع'],
      productCount: 290,
    ),
    Category(
      name: 'مطبخ وقهوة',
      icon: PhosphorIcons.coffee(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1495474472287-4d71bcdd2085?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['ماكينات قهوة', 'أدوات مطبخ', 'أواني', 'تنظيم'],
      productCount: 470,
    ),
    Category(
      name: 'رياضة ودراجات',
      icon: PhosphorIcons.bicycle(PhosphorIconsStyle.duotone),
      imageUrl:
          'https://images.unsplash.com/photo-1485965120184-e220f721d03e?w=240&q=80&auto=format&fit=crop',
      subcategories: const ['دراجات', 'لياقة', 'تخييم', 'ملابس رياضية'],
      productCount: 430,
    ),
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
      imageUrl: 'https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=600&q=80&auto=format&fit=crop',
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
      imageUrl: 'https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=600&q=80&auto=format&fit=crop',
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
      imageUrl: 'https://images.unsplash.com/photo-1548036328-c9fa89d128fa?w=600&q=80&auto=format&fit=crop',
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
      imageUrl: 'https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=600&q=80&auto=format&fit=crop',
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
      imageUrl: 'https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=600&q=80&auto=format&fit=crop',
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
      imageUrl: 'https://images.unsplash.com/photo-1609091839311-d5365f9ff1c5?w=600&q=80&auto=format&fit=crop',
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
