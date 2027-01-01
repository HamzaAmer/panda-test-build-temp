import 'package:flutter/material.dart';
import 'package:phosphor_flutter/phosphor_flutter.dart';

/// ATLAS bilingual AR/EN. Arabic is source; English dictionary below.
/// Directional icons: Arabic back points right / forward left; English opposite.
final atlasLanguage = ValueNotifier<String>('ar');
bool get isEnglish => atlasLanguage.value == 'en';
String tr(String ar) => isEnglish ? (_en[ar] ?? ar) : ar;
IconData backArrowIcon() =>
    isEnglish ? PhosphorIcons.arrowLeft() : PhosphorIcons.arrowRight();
IconData forwardArrowIcon() =>
    isEnglish ? PhosphorIcons.arrowRight() : PhosphorIcons.arrowLeft();
IconData forwardCaretIcon() =>
    isEnglish ? PhosphorIcons.caretRight() : PhosphorIcons.caretLeft();
IconData backCaretIcon() =>
    isEnglish ? PhosphorIcons.caretLeft() : PhosphorIcons.caretRight();

/// Arabic check direction (Hamza, 2027-01-01): in Arabic the check
/// glyph itself mirrors — short arm on the right, long arm rising to
/// the left. English keeps the standard glyph. Use everywhere a check
/// is drawn in the customer app instead of a raw check icon.
class AtlasCheckIcon extends StatelessWidget {
  const AtlasCheckIcon(
      {super.key, this.size = 20, this.color, this.bold = false});
  final double size;
  final Color? color;
  final bool bold;
  @override
  Widget build(BuildContext context) {
    final icon = Icon(
        PhosphorIcons.check(
            bold ? PhosphorIconsStyle.bold : PhosphorIconsStyle.fill),
        size: size,
        color: color);
    return isEnglish
        ? icon
        : Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()..scale(-1.0, 1.0, 1.0),
            child: icon);
  }
}

/// Mirrors any check-bearing glyph (sealCheck / checkCircle) the same
/// Arabic way; English unchanged.
Widget atlasMirrorCheck(Widget child) => isEnglish
    ? child
    : Transform(
        alignment: Alignment.center,
        transform: Matrix4.identity()..scale(-1.0, 1.0, 1.0),
        child: child);
const _en = <String, String>{
  'ألعاب': 'Games',
  'عناية': 'Care',
  'حقائب': 'Bags',
  'ملابس': 'Clothes',
  'صوتيات': 'Audio',
  'هواتف': 'Phones',
  'كل الفئات': 'All categories',
  'منتجات ليك': 'Products for you',
  'بكرة بين 5 و8 مساءً': 'Tomorrow 5–8 PM',
  'التوصيل إلى: البيت — حي الأندلس، طرابلس':
      'Delivery to: Home — Hai Al-Andalus, Tripoli',
  'أهــلاً بيــك في أطـــلـــس للتوصيــل': 'Welcome to ATLAS Courier',
  'حسابك واحد في أطـــلـــس برقم هاتفك.':
      'One ATLAS account with your phone number.',
  'رقم هاتفك': 'Your phone number',
  'ابعث الرمز': 'Send the code',
  'اكتب رقمك الليبي كامل.': 'Enter your full Libyan number.',
  'وصل لرقمك': 'Sent to',
  'تأكيد': 'Confirm',
  'ابعث من جديد': 'Send again',
  'اكتب الرمز كامل.': 'Enter the full code.',
  'تم، بعثنا رمز جديد لرقمك.': 'Done, we sent a new code to your number.',
  'من المتجر لين بابك': 'From the store to your door',
  'حسابك للتسوّق في أطـــلـــس': 'Your ATLAS shopping account',
  'مجدول — غدوة 6–9 مساءً · الأوفر': 'Scheduled — tomorrow 6–9 pm · best value',
  'سريع — اليوم خلال ساعتين': 'Fast — today within 2 hours',
  'كاش عند الاستلام': 'Cash on delivery',
  'دفع إلكتروني': 'Electronic payment',
  'ادفع الآن داخل التطبيق': 'Pay now in the app',
  'ادفع للمندوب عند التسليم': 'Pay the courier on delivery',
  'طريقة الدفع': 'Payment method',
  'الإجمالي عند الاستلام': 'Total on delivery',
  'الإجمالي للدفع الآن': 'Total to pay now',
  'أكّد الطلب': 'Confirm order',
  'ادفع وأكّد الطلب': 'Pay & confirm order',
  'الرئيسية': 'Home',
  'الفئات': 'Categories',
  'الرسائل': 'Messages',
  'العربة': 'Cart',
  'حسابي': 'Account',
  'الإعدادات': 'Settings',
  'اللغة': 'Language',
  'العربية': 'Arabic',
  'الإنجليزية': 'English',
  'اختر لغة التطبيق': 'Choose app language',
  'تسجيل الدخول': 'Log in',
  'إنشاء حساب جديد': 'Create account',
  'إنشاء حساب': 'Sign up',
  'رجوع': 'Back',
  'إلغاء': 'Cancel',
  'تمام': 'OK',
  'حفظ': 'Save',
  'تعديل': 'Edit',
  'حذف': 'Delete',
  'بحث': 'Search',
  'ابحث': 'Search',
  'شوف الكل': 'See all',
  'الكل': 'All',
  'جديد': 'New',
  'إعلان': 'Ad',
  'معاينة': 'Preview',
  'المفضلة': 'Favorites',
  'السجل': 'History',
  'الكوبونات': 'Coupons',
  'طلبي': 'My orders',
  'كل الطلبات': 'All orders',
  'تتبع': 'Track',
  'تتبع الطلبية': 'Track order',
  'الفاتورة': 'Invoice',
  'إعادة الطلب': 'Reorder',
  'المدفوعات والمحفظة': 'Payments & wallet',
  'بطاقاتي ومحافظي': 'My cards & wallets',
  'الفواتير والإيصالات': 'Invoices & receipts',
  'عناويني': 'My addresses',
  'عنوان التوصيل': 'Delivery address',
  'الحماية والدعم': 'Protection & support',
  'دعم ATLAS': 'ATLAS Support',
  'الخصوصية والموقع': 'Privacy & location',
  'إعدادات الحساب': 'Account settings',
  'تسجيل الخروج': 'Log out',
  'حذف الحساب': 'Delete account',
  'حذف حسابي': 'Delete my account',
  'الإشعارات': 'Notifications',
  'إشعارات الطلبات والعروض': 'Order & offer notifications',
  'تنبيه عند كل خطوة في طلبك': 'Alerts at every step of your order',
  'تنبيه نقص السعر': 'Price-drop alerts',
  'لمنتجات مفضلتك': 'For your favorite products',
  'ترجمة رسائل المتاجر': 'Translate store messages',
  'مع إظهار النص الأصلي دائماً': 'Original text always shown',
  'حذف نهائي لبياناتك وطلباتك السابقة':
      'Permanently delete your data and past orders',
  'عروض خاطفة': 'Flash offers',
  'وصل جديد من متاجر موثقة': 'New from verified stores',
  'وصل جديد': 'Just arrived',
  'ينتهي قريباً': 'Ending soon',
  'الأكثر مبيعاً': 'Best sellers',
  'أكبر خصم': 'Biggest discount',
  'مختار ليك': 'Picked for you',
  'رائج توا:': 'Trending now:',
  'كوبونات ونقاط': 'Coupons & points',
  'تسجيلك اليومي': 'Daily check-in',
  'طلبك في الطريق': 'Your order is on its way',
  'في الطريق': 'On the way',
  'قيد التجهيز': 'Preparing',
  'قيد الدفع': 'Awaiting payment',
  'قيد التقييم': 'Awaiting review',
  'تم الاستلام': 'Delivered',
  'مسترجع': 'Refunded',
  'عضو VIP': 'VIP member',
  'أطـــلـــس': 'Atlas',
  'طرابلس': 'Tripoli',
  'بنغازي': 'Benghazi',
  'مصراتة': 'Misrata',
  'متجر': 'Store',
  'زبون': 'Customer',
  'مندوب': 'Courier',
  'مدير': 'Manager',
  'تقييم': 'Rating',
  'أسود': 'Black',
  'أبيض': 'White',
  'إتمام الطلب والدفع': 'Checkout & pay',
  'تفاصيل المنتج': 'Product details',
  'زيد للعربة': 'Add to cart',
  'اشري توا': 'Buy now',
  'الكمية': 'Quantity',
  'اللون': 'Color',
  'التغليف': 'Packaging',
  'حماية طلب': 'Order protection',
  'اعرف حمايتك بالتفصيل': 'Learn about your protection',
  'السوق العكسي': 'Reverse market',
  'بحث وفلاتر': 'Search & filters',
  'الأكثر بحثاً': 'Most searched',
  'متاجر موثقة': 'Verified stores',
  'متجر موثق': 'Verified store',
  'قيّم المتجر': 'Rate the store',
  'منتجات المتجر': 'Store products',
  'محفظتي': 'My wallet',
  'النقاط': 'Points',
  'الرصيد': 'Balance',
  'الدفع': 'Payment',
  'التوصيل': 'Delivery',
  'المجموع': 'Total',
  'العنوان': 'Address',
  'البيت': 'Home',
  'العمل': 'Work',
  'زيد عنوان': 'Add address',
  'شكوى واسترجاع': 'Complaint & refund',
  'إلغاء وإرجاع واسترجاع': 'Cancel, return & refund',
  'حالات الشاشات': 'Screen states',
  'المتاجر اللي نتابعها': 'Stores I follow',
  'الدخول وتسجيل الحساب': 'Login & account',
  'الخروج وحذف الحساب': 'Log out & delete account',
  'آخر طلبية · #A-1042': 'Latest order · #A-1042',
  'اختيار ATLAS': 'ATLAS Choice',
  'توصيل متتبع': 'Tracked delivery',
  'دفع داخل التطبيق': 'In-app payment',
  'حماية طلبات ATLAS': 'ATLAS order protection',
  'جديد الموسم وصل توا': 'New season just arrived',
  'تتحول لخصم على طلبك': 'Turns into a discount on your order',
  'نقاطي: 240': 'My points: 240',
  'ساعة ذكية': 'Smart watch',
  'سماعات عزل ضوضاء': 'Noise-cancelling headphones',
  'باور بانك': 'Power bank',
  'طلباتي': 'My orders',
  'تنبيهاتي': 'My alerts',
  'عروض المتاجر': 'Store offers',
  'كلّم المتجر': 'Message store',
  'اسأل فريق المتجر': 'Ask the store team',
  'نبّهني لو نقص السعر': 'Alert me if price drops',
  'نفس المنتج عند متاجر ثانية': 'Same product at other stores',
  'قارن': 'Compare',
  'ابحث عن المشابه': 'Find similar',
  'أسعار الكمية': 'Quantity pricing',
  'كوبون المتجر': 'Store coupon',
  'اجمعه': 'Collect',
  'وصف المنتج': 'Product description',
  'تقييمات الزبائن': 'Customer reviews',
  'اكتب تعليقك': 'Write your review',
  'انشر التقييم': 'Publish review',
  'إرسال': 'Send',
  'اكتب رسالتك': 'Write your message',
  'طلب مبدئي': 'Preliminary request',
  'تفاوض': 'Negotiate',
  'عرض سعر': 'Quote',
  'انشر الطلب': 'Publish request',
  'اختر هذا العرض': 'Choose this offer',
  'احفظ العروض': 'Save offers',
  'إتمام الطلب': 'Checkout',
  'توصيل مجمّع': 'Grouped delivery',
  'المحفظة': 'Wallet',
  'طلبك في جولة مجمّعة — أنت الوقفة الجاية':
      'Your order is on a grouped round — you are the next stop',
  'ادفع داخل التطبيق قبل التوصيل': 'Pay in the app before delivery',
  'أكّد الطلب — كاش عند الاستلام': 'Confirm order — cash on delivery',
  'رسوم التوصيل': 'Delivery fee',
  'الوصول المتوقع': 'Expected arrival',
  'عنوان البيت': 'Home address',
  'عنوان العمل': 'Work address',
  'توصيل عادي': 'Standard delivery',
  'توصيل سريع': 'Express delivery',
  'فشل الدفع': 'Payment failed',
  'حاول من جديد': 'Try again',
  'رمز الاستلام': 'Delivery code',
  'المندوب': 'Courier',
  'اتصل': 'Call',
  'راسل': 'Message',
  'مشكلة في الطلب': 'Order issue',
  'إلغاء الطلب': 'Cancel order',
  'إرجاع': 'Return',
  'استرجاع': 'Refund',
  'سبب الشكوى': 'Complaint reason',
  'أدلة': 'Evidence',
  'أرسل الشكوى': 'Send complaint',
  'تحميل': 'Loading',
  'لا توجد نتائج': 'No results',
  'حدث خطأ': 'Something went wrong',
  'إعادة المحاولة': 'Retry',
  'اللغة العربية': 'Arabic',
  'English': 'English',
  // --- Entry flow (choice / login / signup OTP) ---
  'أهلاً بيـك فـي أطـــلـــس': 'Welcome to ATLAS',
  'أهلاً بيك من جديد': 'Welcome back',
  'ادخل برقم هاتفك الليبي بس، بلا كلمة سر — نبعثولك رمز تأكيد من 6 أرقام برسالة نصية. طلباتك وعناوينك ومفضلتك في حسابك.':
      'Enter with just your Libyan phone number, no password — we text you a 6-digit confirmation code. Your orders, addresses and favorites are in your account.',
  'حساب واحد يكفيك للتسوّق وطلباتك وعناوينك ومفضلتك — بلا كلمة سر، ورمز تأكيد برقم هاتفك.':
      'One account for your shopping, orders, addresses and favorites — no password, just a confirmation code to your phone.',
  'رقم الهاتف': 'Phone number',
  'بياناتك': 'Your details',
  'رمز التأكيد': 'Confirmation code',
  'الاسم': 'Name',
  'مثال: حمزة عامر': 'Example: Hamza Amer',
  'رقم الهاتف الليبي': 'Libyan phone number',
  'ليبيا': 'Libya',
  'اكتب رقمك بلا صفر البداية — مثال: \u200e91 234 5678\u200e.':
      'Enter your number without the leading zero — example: \u200e91 234 5678\u200e.',
  'اكتب رقمك بلا صفر البداية — مثال: \u200e91 234 5678\u200e. الرقم هو وسيلة دخولك.':
      'Enter your number without the leading zero — example: \u200e91 234 5678\u200e. This number is how you sign in.',
  'أوافق على ': 'I agree to the ',
  ' و': ' and ',
  'شروط الاستخدام': 'Terms of Use',
  'سياسة الخصوصية': 'Privacy Policy',
  '، ونفهم إن الكلام والدفع داخل التطبيق بس باش يقعد حقي محفوظ.':
      ', and I understand that chat and payment stay inside the app so my rights are protected.',
  'الموافقة على شروط الاستخدام وسياسة الخصوصية':
      'Agree to the Terms of Use and Privacy Policy',
  'اكتب اسمك أولاً — الاسم اللي بيظهر في حسابك وطلباتك.':
      'Enter your name first — the name shown on your account and orders.',
  'رقم الهاتف مش صحيح. اكتب رقماً ليبياً من 9 أرقام يبدأ بـ 9 بعد \u200e+218\u200e — مثال: \u200e91 234 5678\u200e.':
      'That phone number is not right. Enter a 9-digit Libyan number starting with 9 after \u200e+218\u200e — example: \u200e91 234 5678\u200e.',
  'لازم توافق على الشروط أولاً — علّم على خانة الموافقة على شروط الاستخدام وسياسة الخصوصية باش نكملوا.':
      'You need to agree to the terms first — tick the box for the Terms of Use and Privacy Policy to continue.',
  'ابعث رمز التأكيد': 'Send confirmation code',
  'عاود إرسال رمز التأكيد': 'Resend confirmation code',
  'جاري إرسال الرمز...': 'Sending the code...',
  'الرمز 6 أرقام ويصلح 5 دقائق. ما تشاركه مع حد — دعم ATLAS ما يطلبه منك أبداً.':
      'The code is 6 digits and valid for 5 minutes. Never share it — ATLAS support will never ask for it.',
  'الرمز 6 أرقام ويصلح 5 دقائق، ويوصلك برسالة نصية على رقمك. ما تشاركه مع حد.':
      'The code is 6 digits, valid for 5 minutes, and arrives by text message. Never share it.',
  'اكتب رمز التأكيد اللي وصلك على ': 'Enter the confirmation code sent to ',
  'تأكيد ودخول': 'Confirm & log in',
  'تأكيد وإنشاء الحساب': 'Confirm & create account',
  'جاري التحقق...': 'Verifying...',
  'عاود إرسال الرمز': 'Resend the code',
  'اطلب رمزاً جديداً': 'Request a new code',
  'حسابك جاهز للتسوّق': 'Your account is ready for shopping',
  'سلتك وعناوينك ومشترياتك الشخصية محفوظة في حسابك، وتقدر تتابع طلباتك وتكلّم المتاجر من داخل التطبيق بس.':
      'Your cart, addresses and personal purchases are saved in your account, and you can track orders and message stores inside the app only.',
  'ما عندكش حساب؟ ': 'No account yet? ',
  'عندك حساب من قبل؟ ': 'Already have an account? ',
  'بدخولك توافق على ': 'By logging in you agree to the ',
  ': الكلام والدفع داخل التطبيق بس، وبكذا حقك مضمون.':
      ': chat and payment stay inside the app, so your rights are guaranteed.',
  'ابعث رمز التأكيد لرقمك أولاً، وبعدها اكتب الأرقام الستة اللي توصلك.':
      'Send the confirmation code to your number first, then enter the six digits you receive.',
  'اكتب رمز التأكيد كامل — 6 أرقام.':
      'Enter the full confirmation code — 6 digits.',
  'انتهت صلاحية الرمز — الرموز تصلح 5 دقائق بس. اطلب رمزاً جديداً وعاود المحاولة.':
      'The code has expired — codes are valid for 5 minutes only. Request a new code and try again.',
  'انتهت صلاحية رمز التأكيد — اطلب رمزاً جديداً.':
      'The confirmation code has expired — request a new code.',
  'تم التحقق من رقمك بنجاح.': 'Your number was verified successfully.',
  'رمز التأكيد مش صحيح — عاود المحاولة.':
      'That confirmation code is not right — try again.',
  'محاولات هلبا على نفس الرمز — اطلب رمزاً جديداً بعد العدّاد.':
      'Too many attempts on this code — request a new code after the countdown.',
  'أهلاً بيك في ATLAS.': 'Welcome to ATLAS.',
  'رمز التأكيد: ': 'Confirmation code: ',
  'تمام، فهمت': 'OK, got it',
  'باستخدامك ATLAS توافق على القواعد هذي:':
      'By using ATLAS you agree to these rules:',
  'الكلام والدفع داخل التطبيق بس — برا التطبيق ما نقدروش نحموك.':
      'Chat and payment stay inside the app only — outside the app we cannot protect you.',
  'كل متجر مسؤول على بضاعته وتغليفه من مخزونه هو، والمندوب يستلم منه ويوصّل ليك.':
      'Each store is responsible for its goods and packaging from its own stock; the courier collects from the store and delivers to you.',
  'حسابك للتسوّق وطلباتك وعناوينك ومفضلتك.':
      'Your account is for shopping, your orders, addresses and favorites.',
  'رمز التأكيد ليك انت بس — دعم ATLAS ما يطلبه منك أبداً.':
      'Your confirmation code is for you only — ATLAS support will never ask for it.',
  'بياناتك عندنا بأقل قدر ممكن:': 'We keep your data to the minimum:',
  'رقم هاتفك وسيلة دخولك، وما يظهرش للمتاجر ولا المندوبين — التواصل داخل التطبيق بس.':
      'Your phone number is how you sign in and is never shown to stores or couriers — contact stays inside the app.',
  'عنوانك للتوصيل بس، وما نتتبعوش حركتك.':
      'Your address is for delivery only, and we do not track your movement.',
  'موقع المندوب بموافقته وبس أثناء توصيل جارٍ، ويوقف فوراً لو طلع من التطبيق.':
      'The courier location is shared with their consent, only during an active delivery, and stops immediately if they leave the app.',
  'بياناتك ما تنباع ولا تنشارك للإعلانات.':
      'Your data is never sold or shared for advertising.',
  'جارٍ الاتصال…': 'Connecting…',
  '5 الوقفات بالترتيب': '5 stops in order',
  'ما فيش مهمة توا': 'No task right now',
  'خليك متاح، وأول مهمة قريبة منك حتطلع هنا بأرباحها ومسافتها قبل ما تقبل.':
      'Stay available and the first nearby task will appear here with its earnings and distance before you accept.',
  'فعّل روحك الأول': 'Activate yourself first',
  'وافق على مشاركة الموقع وفعّل الإتاحة باش توصلك المهام.':
      'Consent to location sharing and turn availability on so tasks can reach you.',
  'تمام، رفضت المهمة — حتوصلك غيرها وانت متاح.':
      "OK, you declined the task — another will arrive while you're available.",
  'تفعّلت — المهام القريبة حتوصلك هنا.':
      "You're live — nearby tasks will arrive here.",
  'طفيت الإتاحة — مشاركة موقعك وقفت.':
      'Availability off — location sharing stopped.',
  'تأكيد قبول الجولة': 'Confirm accepting the round',
  'غداً 5:00 – 8:00 مساءً · استلامان وثلاثة تسليمات · الأجر 35 د.ل · تحصيل كاش 584 د.ل.':
      'Tomorrow 5:00 – 8:00 PM · two pickups, three deliveries · wage 35 LYD · collect 584 LYD cash.',
  'تمام، اقبل الجولة': 'Yes, accept the round',
  'استرجاع من الزبون': 'Customer return',
  'تستلم الطرد من الزبون وتوصله لمتجر النور غداً 10:00 صباحاً.':
      'Collect the parcel from the customer and deliver it to Al-Noor Store tomorrow at 10:00 AM.',
  'تمام، اقبل الاسترجاع': 'Yes, accept the return',
  'قبلت الاسترجاع — حيطلع لك غداً 10:00 صباحاً.':
      'Return accepted — it appears tomorrow at 10:00 AM.',
  'سلام، أحمد': 'Hi, Ahmed',
  'مندوب معتمد — طرابلس': 'Approved courier — Tripoli',
  'متاح للشغل': 'Available for work',
  'متاح — المهام توصلك هنا': 'Available — tasks will arrive here',
  'مش متاح — ما توصلكش مهام': 'Not available — no tasks will arrive',
  'متصل الآن': 'Online now',
  'غير متصل': 'Offline',
  'استلام': 'Pickup',
  'تسليم': 'Delivery',
  'أرباح اليوم': 'Today’s earnings',
  'رحلات اليوم': 'Trips today',
  'كاش محصّل': 'Cash collected',
  'أرباح الأسبوع': 'This week’s earnings',
  'نسبة القبول': 'Acceptance',
  'الالتزام بالوقت': 'On-time',
  'تقييمك': 'Your rating',
  'ساعات الشغل': 'Hours worked',
  'جولة مجدولة': 'Scheduled round',
  '5 وقفات': '5 stops',
  'غداً · 5:00 – 8:00 مساءً': 'Tomorrow · 5:00 – 8:00 PM',
  'استلام من متجرين وتوصيل لثلاثة زبائن، منهم طلب مجمع برسوم توصيل واحدة.':
      'Pick up from two stores, deliver to three customers — one grouped order, one delivery fee.',
  'أجر الجولة': 'Round wage',
  'مسافة الجولة': 'Round distance',
  'وقت الجولة': 'Round time',
  'كم': 'km',
  'دقيقة': 'min',
  'الوقفات بالترتيب': 'Stops in order',
  'الخطوة الجاية': 'Next step',
  'مدفوع إلكترونياً': 'Paid electronically',
  'تحصيل كاش · 584 د.ل': 'Collect cash · 584 LYD',
  'أجر الجولة 35 د.ل في أرباحك، وكاش الطلب المجمع 584 د.ل تحصّله من الزبون ويتسجل بروحه.':
      'The 35 LYD round wage goes to your earnings; the grouped order’s 584 LYD cash is collected from the customer and recorded separately.',
  'فعّل «متاح للشغل» الأول باش تقبل الجولة.':
      'Turn on “Available for work” first to accept the round.',
  'اقبل الجولة': 'Accept the round',
  'مش مناسبة، ارفض': 'Not for me, decline',
  'ما فيش جولة توا': 'No round right now',
  'أول ما توصلك جولة جديدة تطلع هنا.':
      'A new round will appear here as soon as it arrives.',
  'الجولة الجارية': 'Active round',
  'الوقفة الجاية': 'Next stop',
  'كمّل الجولة': 'Continue the round',
  'مهمة استرجاع': 'Return pickup',
  'غداً 10:00 صباحاً — استلم مرتجعاً من زبون في حي الأندلس وسلّمه لمتجر النور.':
      'Tomorrow 10:00 AM — collect a return from a customer in Hay Al-Andalus and hand it to Al-Noor Store.',
  'أجرها 12 د.ل': 'Wage 12 LYD',
  'اقبل الاسترجاع': 'Accept the return',
  'مقبول — يطلع لك في وقته': 'Accepted — it appears at its time',
  'متجر النور للإلكترونيات': 'Al-Noor Electronics',
  'استلام السماعات + طرد باب بن غشير':
      'Collect the headphones + the Bab Ben Ghashir parcel',
  'دار الأناقة': 'Dar Al-Anaqa',
  'استلام حقيبة الجلد + طرد عين زارة':
      'Collect the leather bag + the Ain Zara parcel',
  'زبون — باب بن غشير': 'Customer — Bab Ben Ghashir',
  'قرب جزيرة الدوران، عمارة 4': 'Near the roundabout, Building 4',
  'زبون — حي الأندلس · طلب مجمع': 'Customer — Hay Al-Andalus · grouped order',
  'سماعات + حقيبة — حي الأندلس': 'Headphones + bag — Hay Al-Andalus',
  'زبون — عين زارة': 'Customer — Ain Zara',
  'طريق الشوك، عمارة النور': 'Al-Shouk Road, Al-Noor Building',
  // --- PAGE 3: route + stop (scr-route / scr-stop / returning / done) ---
  'مساري': 'My route',
  'مسار رحلتك الحالية في طرابلس.': 'Your current trip route in Tripoli.',
  'ما عندكش رحلة نشطة توا — أول ما تقبل مهمة يطلع مسارها هنا.':
      'No active trip right now — accept a task and its route appears here.',
  'بعد 14 دقيقة تقريباً': 'In about 14 minutes',
  'ارجع لموقعي': 'Back to my location',
  'تابع موقعي': 'Follow my location',
  'ارجع للجولة': 'Back to the round',
  'استلام من المتجر': 'Collect from the store',
  'تسليم للزبون': 'Deliver to the customer',
  'الوقفة': 'Stop',
  'من': 'of',
  'حصّل من الزبون كاش': 'Collect cash from the customer',
  'استلمت الكاش وسجّلته': 'Cash received & recorded',
  'مدفوع إلكترونياً بالكامل — ما تحصّل شي من الزبون، سلّم وخلاص.':
      'Paid electronically in full — collect nothing from the customer, just hand over.',
  'صوّر الطرد عند الاستلام': 'Photograph parcel at pickup',
  'صوّر الطرد عند التسليم': 'Photograph parcel at delivery',
  'تم تصوير الطرد': 'Parcel photographed',
  'رمز الاستلام من المتجر': 'Pickup code from the store',
  'رمز الزبون': 'Customer code',
  'أكّد الاستلام': 'Confirm pickup',
  'أكّد التسليم': 'Confirm delivery',
  'صوّر الطرد واكتب رمز الاستلام الصحيح الأول.':
      'Photograph the parcel and enter the correct pickup code first.',
  'استلم الكاش وسجّله الأول قبل إغلاق التسليم.':
      'Receive and record the cash first before closing this delivery.',
  'اكتب رمز الزبون الصحيح أو صوّر الطرد الأول.':
      'Enter the correct customer code or photograph the parcel first.',
  'التواصل مع الزبون مقفل توا': 'Customer contact is locked for now',
  'ينفتح بعد ما يتأكد الطلب ويندفع وتستلم الطرد — وبعدها داخل التطبيق بس، بلا أرقام شخصية.':
      'It unlocks after the order is confirmed, paid and collected — then inside the app only, no personal numbers.',
  'راسل الزبون': 'Message the customer',
  'اتصال داخل التطبيق': 'In-app call',
  'الاتصال داخل التطبيق — رقمك ورقم الزبون ما يبانوش لبعضكم.':
      'In-app call — your number and the customer’s stay hidden from each other.',
  'تعذّر التسليم': 'Delivery failed',
  'علاش تعذّر التسليم؟': 'Why did delivery fail?',
  'اختار السبب، والطرد يرجع معاك لنفس المتجر، وبعدها تكمّل باقي وقفات الجولة.':
      'Pick the reason, take the parcel back to the same store, then continue the round’s remaining stops.',
  'الزبون ما ردش': 'Customer didn’t answer',
  'العنوان غلط أو ناقص': 'Address wrong or incomplete',
  'الزبون رفض الاستلام': 'Customer refused the parcel',
  'أكّد الرجوع للمتجر': 'Confirm return to store',
  'باقي وقفات الجولة': 'Remaining stops in the round',
  'رجّع الطرد للمتجر': 'Return the parcel to the store',
  'امشِ لنفس المتجر وسلّم الطرد، وبعدها أكّد بالضغط المطوّل.':
      'Head to the same store, hand over the parcel, then press-and-hold to confirm.',
  'نقطة الاستلام: حي الأندلس، طرابلس': 'Pickup point: Hay Al-Andalus, Tripoli',
  'سلّمت الرجعة للمتجر': 'Handed the return to the store',
  'رجّعت الطرد للمتجر — الرحلة تسكّرت.':
      'Parcel returned to the store — trip closed.',
  'تمت الرحلة': 'Trip complete',
  'يعطيك الصحة! أرباح الرحلة تزادت في أرباحي، وعنوان الزبون اختفى من عندك.':
      'Well done! The trip earnings were added to My earnings, and the customer’s address disappeared from your side.',
  'أرباح الرحلة': 'Trip earnings',
  'كاش محصّل في الجولة': 'Cash collected on the round',
  'ارجع لمهامي': 'Back to my tasks',
  'قبلت الجولة — أول خطوة: استلم من متجر النور.':
      'Round accepted — first step: collect from Al-Noor Store.',
  'تمت الوقفة — الخطوة الجاية تبان توا.':
      'Stop done — the next step is showing now.',
  'كملت الجولة كلها — يعطيك الصحة!': 'Whole round complete — well done!',
  'جولتك شغالة': 'Your round is running',
  // --- PAGE 4: messages (scr-msgs / scr-chat) ---
  'الزبون والمتجر والدعم — داخل التطبيق بس، بلا أرقام شخصية.':
      'Customer, store and support — inside the app only, no personal numbers.',
  'زبون — رحلة باب بن غشير': 'Customer — Bab Ben Ghashir trip',
  'تمام، نستنى فيك عند العمارة': "OK, I'm waiting for you at the building",
  'متجر النور — حي الأندلس': 'Al-Noor Store — Hay Al-Andalus',
  'الطرد جاهز عند الكاشير': 'The parcel is ready at the till',
  'دعم أطـــلـــس': 'ATLAS Support',
  'أهلاً بيك، كيف نقدروا نعاونوك؟': 'Welcome, how can we help you?',
  'توا': 'Now',
  'رحلة نشطة — التواصل داخل التطبيق بس، والأرقام والروابط تتمنع':
      'Active trip — in-app contact only; numbers and links are blocked',
  'متجر رحلتك الحالية': "Your current trip's store",
  'يرد عليك فريق أطـــلـــس': 'The ATLAS team replies to you',
  'سلام، أنا المندوب واستلمت طلبك من المتجر.':
      "Hi, I'm the courier and I've collected your order from the store.",
  'تمام، نستنى فيك عند العمارة. الباب الرئيسي مفتوح.':
      "Great, I'm waiting at the building. The main door is open.",
  'تمام، قربت نوصل. خلي رمز التسليم جاهز عندك.':
      'Almost there. Please keep your delivery code ready.',
  'سلام، الطرد جاهز عند الكاشير ورمز الاستلام مع الموظف.':
      'Hi, the parcel is ready at the till and the pickup code is with the staff.',
  'تمام، أنا في الطريق للمتجر.': 'OK, I am on my way to the store.',
  'أهلاً بيك في دعم أطـــلـــس، كيف نقدروا نعاونوك؟':
      'Welcome to ATLAS Support, how can we help you?',
  'اكتب رسالتك…': 'Write your message…',
  'تمنعت الرسالة: الأرقام والروابط ما تتبعثش داخل المحادثة، خلي التواصل هنا في التطبيق.':
      "Message blocked: numbers and links can't be sent in chat — keep contact here in the app.",
  // --- PAGE 5: earnings + account (scr-earn / scr-account) ---
  'مهامي': 'My tasks',
  'أرباحي': 'My earnings',
  'د.ل': 'LYD',
  'رصيدك القابل للسحب': 'Balance available to withdraw',
  'اسحب أرباحك': 'Withdraw my earnings',
  'سحب الأرباح': 'Withdraw earnings',
  'المبلغ يتحوّل لحسابك المسجل عندنا. أكّد بالضغط المطوّل.':
      'The amount transfers to your registered account. Press-and-hold to confirm.',
  'المبلغ': 'Amount',
  'اضغط مطوّلاً': 'Press and hold',
  'كمّل الضغط...': 'Keep holding...',
  'اضغط مطولاً للتأكيد، وسيّب باش تلغي':
      'Press and hold to confirm, release to cancel',
  'تم طلب السحب — حيوصلك تأكيد في الرسائل.':
      'Withdrawal requested — confirmation will arrive in Messages.',
  'آخر الحركات': 'Recent activity',
  'أجر جولة مجدولة — 5 وقفات': 'Scheduled round wage — 5 stops',
  'رحلة توصيل — باب بن غشير': 'Delivery trip — Bab Ben Ghashir',
  'رحلة توصيل — حي الأندلس': 'Delivery trip — Hay Al-Andalus',
  'سحب لحسابك': 'Withdrawal to your account',
  'رحلة توصيل — الفرناج': 'Delivery trip — Al-Fernaj',
  'اليوم': 'Today',
  'أمس': 'Yesterday',
  'تم': 'Done',
  'مركبتي': 'My vehicle',
  'هيونداي أكسنت — لوحة 5-12345': 'Hyundai Accent — plate 5-12345',
  'أوراقي': 'My documents',
  'الهوية والرخصة معتمدات — التجديد بعد 8 شهور':
      'ID and licence approved — renewal in 8 months',
  'لغة التطبيق': 'App language',
  'تبدلت اللغة.': 'Language changed.',
  'خصوصية الموقع': 'Location privacy',
  'إمتى يتشغّل موقعك وإمتى يوقف': 'When your location runs and when it stops',
  'اسحب موافقة الموقع': 'Revoke location consent',
  'يوقف التتبع طول وتطفي إتاحتك':
      'Tracking stops immediately and availability turns off',
  'سحبت موافقة الموقع — التتبع وقف وإتاحتك طفت. تقدر توافق من جديد في أي وقت.':
      'Location consent revoked — tracking stopped and availability is off. You can consent again any time.',
  'أوافق على مشاركة الموقع': 'Consent to location sharing',
  'بلا موافقة ما نقدروش نفعّلوك ولا نبعثولك مهام':
      "Without consent we can't activate you or send you tasks",
  'خصوصية موقعك': 'Your location privacy',
  'موقعك يتشغّل بس في حالتين مع بعض: انت متاح للشغل، وعندك مهمة نشطة قبلتها.':
      "Your location runs only when both are true: you're available for work, and you have an active accepted task.",
  'يوقف طول لما تسكّر التطبيق بالكامل، أو تطفي الإتاحة، أو تسحب موافقتك من هنا. الزبون وقتها يشوف «توقف التتبع» وآخر وقت تحديث، مش موقعك.':
      'It stops immediately when you fully close the app, turn availability off, or revoke consent here. The customer then sees “Tracking stopped” and the last update time, not your location.',
  'عنوان الزبون: منطقة بس قبل الاستلام، كامل بعد الاستلام، ويختفي بعد التسليم أو الرجعة.':
      'Customer address: area only before pickup, full after pickup, gone after delivery or return.',
  'سكّر': 'Close',
  'موافقة على مشاركة الموقع': 'Location sharing consent',
  'قبل ما تتفعّل وتوصلك المهام، لازم توافق بصراحة على مشاركة موقعك. هذي حدودها بالضبط:':
      'Before you can go available and receive tasks, you must explicitly agree to share your location. These are its exact limits:',
  'الموقع يتشغّل بس وانت متاح للشغل وعندك مهمة نشطة.':
      'Location runs only while you are available for work and have an active task.',
  'يوقف طول لما تسكّر التطبيق بالكامل، أو تطفي الإتاحة، أو تسحب موافقتك.':
      'It stops immediately when you fully close the app, turn availability off, or revoke your consent.',
  'الزبون يشوف موقعك أثناء رحلته بس، ولما يوقف التتبع يشوف «توقف التتبع» وآخر وقت تحديث.':
      'The customer sees your location during their trip only; when tracking stops they see “Tracking stopped” and the last update time.',
  'عنوان الزبون يبان لك منطقة بس قبل الاستلام، والعنوان الكامل بعد ما تستلم الطرد، ويختفي بعد التسليم.':
      "The customer's address shows as area only before pickup, in full after you collect the parcel, and disappears after delivery.",
  'أوافق وأفعّل موقعي': 'I agree — enable my location',
  'مش توا': 'Not now',
  'بلا موافقة ما نقدروش نفعّلوك ولا نبعثولك مهام — تقدر توافق في أي وقت من حسابي.':
      "Without consent we can't activate you or send you tasks — you can agree any time from My account.",
  'تمت الموافقة — موقعك يتشغّل بس وانت متاح وعندك مهمة نشطة.':
      "Consent saved — location runs only while you're available with an active task.",
  'حذف الحساب نهائياً': 'Delete account permanently',
  'ينحذف حسابك وبياناتك وما يرجعش — اضغط مطوّلاً 3 ثواني للتأكيد.':
      "Your account and data are deleted and can't come back — press and hold 3 seconds to confirm.",
  'علاش تبي تحذف حسابك؟': 'Why do you want to delete your account?',
  'ما عادش نستخدم التطبيق': "I don't use the app anymore",
  'عندي حساب ثاني': 'I have another account',
  'قلق على خصوصيتي': "I'm concerned about my privacy",
  'سبب ثاني': 'Another reason',
  'انحذف الحساب — رجعناك للبداية.': 'Account deleted — back to the start.',
  'تم تسجيل الخروج.': 'Signed out.',
};
