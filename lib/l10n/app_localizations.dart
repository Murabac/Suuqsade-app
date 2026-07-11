import 'package:flutter/material.dart';

/// Lightweight i18n for MVP — English, Somali, Arabic.
class AppLocalizations {
  const AppLocalizations(this._table);

  final Map<String, String> _table;

  static const supportedLanguageCodes = ['en', 'so', 'ar'];

  static Locale localeFromCode(String? code) {
    final normalized = supportedLanguageCodes.contains(code) ? code! : 'en';
    return Locale(normalized);
  }

  static bool isRtl(Locale locale) => locale.languageCode == 'ar';

  /// Flutter's Material/Cupertino delegates do not support Somali (`so`).
  /// Use English Material labels for `en`/`so`; Arabic for RTL layout.
  static Locale materialLocaleFor(Locale appLocale) {
    return appLocale.languageCode == 'ar' ? const Locale('ar') : const Locale('en');
  }

  static const materialSupportedLocales = [Locale('en'), Locale('ar')];

  static AppLocalizations of(Locale locale) {
    final code = locale.languageCode;
    return AppLocalizations(_tables[code] ?? _tables['en']!);
  }

  String _t(String key) => _table[key] ?? _tables['en']![key] ?? key;

  String get navHome => _t('navHome');
  String get navOrders => _t('navOrders');
  String get navTrending => _t('navTrending');
  String get navAlerts => _t('navAlerts');
  String get navProfile => _t('navProfile');
  String get welcomeTitle => _t('welcomeTitle');
  String get welcomeSubtitle => _t('welcomeSubtitle');
  String get phoneNumber => _t('phoneNumber');
  String get continueLabel => _t('continueLabel');
  String get otpDevHint => _t('otpDevHint');
  String get invalidPhone => _t('invalidPhone');
  String get enterVerificationCode => _t('enterVerificationCode');
  String sentTo(String phone) => _t('sentTo').replaceAll('{phone}', phone);
  String get yourNameOptional => _t('yourNameOptional');
  String get verifySignIn => _t('verifySignIn');
  String get enterCode => _t('enterCode');
  String get genericError => _t('genericError');
  String get homeBrand => _t('homeBrand');
  String get homeHeadline1 => _t('homeHeadline1');
  String get homeHeadline2 => _t('homeHeadline2');
  String get homeSubtitle => _t('homeSubtitle');
  String get pasteLinkHint => _t('pasteLinkHint');
  String get submitOrder => _t('submitOrder');
  String get weDeliverFrom => _t('weDeliverFrom');
  String get pasteFirstLink => _t('pasteFirstLink');
  String quoteWithinHours(String hours) =>
      _t('quoteWithinHours').replaceAll('{hours}', hours);
  String get onlySheinAmazon => _t('onlySheinAmazon');
  String get batchOnlyOrder => _t('batchOnlyOrder');
  String get batchMultipleHint => _t('batchMultipleHint');
  String get yesJustOne => _t('yesJustOne');
  String get noMoreLinks => _t('noMoreLinks');
  String get batchTitle => _t('batchTitle');
  String batchItemsAdded(int count) =>
      _t('batchItemsAdded').replaceAll('{count}', '$count');
  String get batchOrderLabel => _t('batchOrderLabel');
  String get addAnotherLink => _t('addAnotherLink');
  String get submitBatch => _t('submitBatch');
  String get myOrders => _t('myOrders');
  String get filterAll => _t('filterAll');
  String get filterActive => _t('filterActive');
  String get filterDelivered => _t('filterDelivered');
  String get noOrdersHere => _t('noOrdersHere');
  String get noOrdersDeliveredHint => _t('noOrdersDeliveredHint');
  String get noOrdersDefaultHint => _t('noOrdersDefaultHint');
  String get couldNotLoadOrders => _t('couldNotLoadOrders');
  String get orderDetails => _t('orderDetails');
  String get couldNotLoadOrder => _t('couldNotLoadOrder');
  String get productDetails => _t('productDetails');
  String get yourProductNote => _t('yourProductNote');
  String get viewOnShein => _t('viewOnShein');
  String get viewOnAmazon => _t('viewOnAmazon');
  String get viewProductLink => _t('viewProductLink');
  String get couldNotOpenLink => _t('couldNotOpenLink');
  String get variantDetails => _t('variantDetails');
  String get variantDetailsHint => _t('variantDetailsHint');
  String get sizeLabel => _t('sizeLabel');
  String get colorLabel => _t('colorLabel');
  String get quantityLabel => _t('quantityLabel');
  String get sizeHint => _t('sizeHint');
  String get colorHint => _t('colorHint');
  String get saveVariants => _t('saveVariants');
  String get skipVariants => _t('skipVariants');
  String get addVariants => _t('addVariants');
  String get variantsNotSet => _t('variantsNotSet');
  String get editVariants => _t('editVariants');
  String get orderReceived => _t('orderReceived');
  String get orderReceivedSubtitle => _t('orderReceivedSubtitle');
  String get viewOrder => _t('viewOrder');
  String get backToHome => _t('backToHome');
  String get payNow => _t('payNow');
  String get completePayment => _t('completePayment');
  String get amountToSend => _t('amountToSend');
  String get choosePaymentMethod => _t('choosePaymentMethod');
  String get zaad => _t('zaad');
  String get edahab => _t('edahab');
  String get merchantNumber => _t('merchantNumber');
  String get ussdCode => _t('ussdCode');
  String get chooseSim => _t('chooseSim');
  String simSlotLabel(int slot) =>
      _t('simSlotLabel').replaceAll('{slot}', '$slot');
  String get dial => _t('dial');
  String get copy => _t('copy');
  String get copied => _t('copied');
  String get paymentSent => _t('paymentSent');
  String get couldNotLoadPayment => _t('couldNotLoadPayment');
  String get couldNotDialUssd => _t('couldNotDialUssd');
  String paymentInstructions(String minutes) =>
      _t('paymentInstructions').replaceAll('{minutes}', minutes);
  String get priceBreakdown => _t('priceBreakdown');
  String get itemCost => _t('itemCost');
  String serviceFeeLabel(String pct) =>
      _t('serviceFeeLabel').replaceAll('{pct}', pct);
  String get shippingCustoms => _t('shippingCustoms');
  String get shippingOnDelivery => _t('shippingOnDelivery');
  String get totalDueNow => _t('totalDueNow');
  String get amountPaid => _t('amountPaid');
  String get finalTotal => _t('finalTotal');
  String get paymentPendingHint => _t('paymentPendingHint');
  String get trackingNoteLabel => _t('trackingNoteLabel');
  String get addLinkHint => _t('addLinkHint');
  String get addButton => _t('addButton');
  String submitAllOrders(int count) =>
      _t('submitAllOrders').replaceAll('{count}', '$count');
  String get batchSubmittedTogether => _t('batchSubmittedTogether');
  String batchItemCount(int count) =>
      _t('batchItemCount').replaceAll('{count}', '$count');
  String get notifications => _t('notifications');
  String get noNotifications => _t('noNotifications');
  String get notificationsHint => _t('notificationsHint');
  String get couldNotLoadNotifications => _t('couldNotLoadNotifications');
  String get markAllAsRead => _t('markAllAsRead');
  String get trending => _t('trending');
  String get trendingComingSoon => _t('trendingComingSoon');
  String get trendingV2Title => _t('trendingV2Title');
  String get trendingV2Subtitle => _t('trendingV2Subtitle');
  String get name => _t('name');
  String get deliveryAddress => _t('deliveryAddress');
  String get language => _t('language');
  String get english => _t('english');
  String get somali => _t('somali');
  String get arabic => _t('arabic');
  String get saveChanges => _t('saveChanges');
  String get profileUpdated => _t('profileUpdated');
  String get logOut => _t('logOut');
  String get nameRequired => _t('nameRequired');
  String get retry => _t('retry');
  String get loading => _t('loading');
  String get cancel => _t('cancel');

  static final Map<String, Map<String, String>> _tables = {
    'en': {
      'navHome': 'Home',
      'navOrders': 'Orders',
      'navTrending': 'Trending',
      'navAlerts': 'Alerts',
      'navProfile': 'Profile',
      'welcomeTitle': 'Welcome to Suuqsade',
      'welcomeSubtitle': 'Shop Shein & Amazon from Somalia',
      'phoneNumber': 'Phone number',
      'continueLabel': 'Continue',
      'otpDevHint': 'MVP uses fixed OTP: 123456',
      'invalidPhone': 'Enter a valid phone number.',
      'enterVerificationCode': 'Enter verification code',
      'sentTo': 'Sent to +{phone}',
      'yourNameOptional': 'Your name (optional)',
      'verifySignIn': 'Verify & sign in',
      'enterCode': 'Enter the verification code.',
      'genericError': 'Something went wrong. Please try again.',
      'homeBrand': 'Suuqsade',
      'homeHeadline1': 'Shop the world,\n',
      'homeHeadline2': 'delivered to you.',
      'homeSubtitle': 'Paste any Shein or Amazon link to get a quote.',
      'pasteLinkHint': 'Paste your Shein or Amazon link here',
      'submitOrder': 'Submit Order',
      'weDeliverFrom': 'WE DELIVER FROM',
      'pasteFirstLink': 'Paste your first link to get started',
      'quoteWithinHours': "You'll get a quote within {hours} hours.",
      'onlySheinAmazon': 'Only Shein and Amazon links are supported for now.',
      'batchOnlyOrder': 'Is this your only order?',
      'batchMultipleHint':
          "You can submit multiple links together and we'll track them as a batch.",
      'yesJustOne': 'Yes, just this one',
      'noMoreLinks': 'No, I have more links',
      'batchTitle': 'Your order batch',
      'batchItemsAdded': '{count} items added',
      'batchOrderLabel': 'Batch order',
      'addAnotherLink': 'Add another link',
      'submitBatch': 'Submit batch',
      'myOrders': 'My Orders',
      'filterAll': 'All',
      'filterActive': 'Active',
      'filterDelivered': 'Delivered',
      'noOrdersHere': 'No orders here',
      'noOrdersDeliveredHint': 'Delivered orders will appear here',
      'noOrdersDefaultHint': 'Your orders will appear here',
      'couldNotLoadOrders': 'Could not load orders',
      'orderDetails': 'Order details',
      'couldNotLoadOrder': 'Could not load order',
      'productDetails': 'Product details',
      'yourProductNote': 'Your note',
      'viewOnShein': 'View on Shein',
      'viewOnAmazon': 'View on Amazon',
      'viewProductLink': 'View product link',
      'couldNotOpenLink': 'Could not open product link',
      'variantDetails': 'Size, color & quantity',
      'variantDetailsHint':
          'Optional — add size, color, and quantity now or later from the order details page.',
      'sizeLabel': 'Size',
      'colorLabel': 'Color',
      'quantityLabel': 'Quantity',
      'sizeHint': 'e.g. M, 38, EU 42',
      'colorHint': 'e.g. Black',
      'saveVariants': 'Save details',
      'skipVariants': 'Skip for now',
      'addVariants': 'Add details',
      'variantsNotSet': 'Size, color & quantity not added yet',
      'editVariants': 'Edit',
      'orderReceived': 'Order received',
      'orderReceivedSubtitle':
          "We're calculating your total. You'll get a notification soon.",
      'viewOrder': 'View order',
      'backToHome': 'Back to home',
      'payNow': 'Pay now',
      'completePayment': 'Complete payment',
      'amountToSend': 'AMOUNT TO SEND',
      'choosePaymentMethod': 'Choose payment method',
      'zaad': 'ZAAD',
      'edahab': 'eDahab',
      'merchantNumber': 'Merchant number',
      'ussdCode': 'USSD code',
      'chooseSim': 'Choose SIM card',
      'simSlotLabel': 'SIM {slot}',
      'dial': 'Dial',
      'copy': 'Copy',
      'copied': 'Copied!',
      'paymentSent': "I've sent the payment",
      'couldNotLoadPayment': 'Could not load payment details',
      'couldNotDialUssd': 'Could not dial the USSD code',
      'paymentInstructions':
          'Tap Dial to call the USSD code on your phone. Send the exact amount shown. We\'ll confirm within {minutes} minutes and notify you.',
      'priceBreakdown': 'Price breakdown',
      'itemCost': 'Item cost',
      'serviceFeeLabel': 'Service fee ({pct}%)',
      'shippingCustoms': 'Shipping & customs',
      'shippingOnDelivery': 'Calculated on delivery',
      'totalDueNow': 'Total due now',
      'amountPaid': 'Amount paid',
      'finalTotal': 'Final total',
      'paymentPendingHint':
          'Waiting for payment confirmation. Use the USSD code from the payment screen if needed.',
      'trackingNoteLabel': 'Tracking note',
      'addLinkHint': 'Paste a product link',
      'addButton': 'Add',
      'submitAllOrders': 'Submit all {count} orders',
      'batchSubmittedTogether': 'Submitted together',
      'batchItemCount': '{count} items',
      'notifications': 'Notifications',
      'noNotifications': 'No notifications yet',
      'notificationsHint': 'Updates about your orders will appear here',
      'couldNotLoadNotifications': 'Could not load notifications',
      'markAllAsRead': 'Mark all as read',
      'trending': 'Trending',
      'trendingComingSoon': 'Coming soon',
      'trendingV2Title': 'Trending items coming in v2',
      'trendingV2Subtitle':
          'For now, paste a Shein or Amazon link on the Home tab to place an order.',
      'name': 'Name',
      'deliveryAddress': 'Delivery address',
      'language': 'Language',
      'english': 'English',
      'somali': 'Somali',
      'arabic': 'Arabic',
      'saveChanges': 'Save changes',
      'profileUpdated': 'Profile updated',
      'logOut': 'Log out',
      'nameRequired': 'Please enter your name.',
      'retry': 'Try again',
      'loading': 'Loading…',
      'cancel': 'Cancel',
    },
    'so': {
      'navHome': 'Guriga',
      'navOrders': 'Dalabaadka',
      'navTrending': 'Caanka ah',
      'navAlerts': 'Ogeysiisyada',
      'navProfile': 'Profile',
      'welcomeTitle': 'Ku soo dhawoow Suuqsade',
      'welcomeSubtitle': 'Ka iibso Shein & Amazon Soomaaliya',
      'phoneNumber': 'Lambarka taleefanka',
      'continueLabel': 'Sii wad',
      'otpDevHint': 'MVP waxay isticmaashaa OTP: 123456',
      'invalidPhone': 'Geli lambar taleefan sax ah.',
      'enterVerificationCode': 'Geli koodhka xaqiijinta',
      'sentTo': 'Loo diray +{phone}',
      'yourNameOptional': 'Magacaaga (ikhtiyaari)',
      'verifySignIn': 'Xaqiiji & gal',
      'enterCode': 'Geli koodhka xaqiijinta.',
      'genericError': 'Wax baa khaldamay. Fadlan isku day mar kale.',
      'homeBrand': 'Suuqsade',
      'homeHeadline1': 'Ka iibso adduunka,\n',
      'homeHeadline2': 'laguu keeno.',
      'homeSubtitle': 'Ku dheji link Shein ama Amazon si aad u hesho qiime.',
      'pasteLinkHint': 'Ku dheji link Shein ama Amazon halkan',
      'submitOrder': 'Dir dalabka',
      'weDeliverFrom': 'WAXAAN KA KEENNAA',
      'pasteFirstLink': 'Ku dheji link-kaaga ugu horreeya',
      'quoteWithinHours': 'Waxaad heli qiime {hours} saac gudahood.',
      'onlySheinAmazon': 'Kaliya link-yada Shein iyo Amazon ayaa la taageeray.',
      'batchOnlyOrder': 'Kani ma dalabkaaga kaliya?',
      'batchMultipleHint':
          'Waxaad wada gudbin kartaa link-yo badan waxaana loo raaci doonaa koox ahaan.',
      'yesJustOne': 'Haa, kan kaliya',
      'noMoreLinks': 'Maya, waxaan haystaa link-yo kale',
      'batchTitle': 'Kooxda dalabaadkaaga',
      'batchItemsAdded': '{count} alaab ayaa lagu daray',
      'batchOrderLabel': 'Dalab kooxeed',
      'addAnotherLink': 'Ku dar link kale',
      'submitBatch': 'Dir kooxda',
      'myOrders': 'Dalabaadyadayda',
      'filterAll': 'Dhammaan',
      'filterActive': 'Firfircoon',
      'filterDelivered': 'La keenay',
      'noOrdersHere': 'Dalab ma jiro halkan',
      'noOrdersDeliveredHint': 'Dalabaadka la keenay halkan ayay ka muuqan doonaan',
      'noOrdersDefaultHint': 'Dalabaadkaagu halkan ayay ka muuqan doonaan',
      'couldNotLoadOrders': 'Lama soo rarin dalabaadka',
      'orderDetails': 'Faahfaahinta dalabka',
      'couldNotLoadOrder': 'Lama soo rarin dalabka',
      'productDetails': 'Faahfaahinta alaabta',
      'yourProductNote': 'Qoraalkaaga',
      'viewOnShein': 'Ka eeg Shein',
      'viewOnAmazon': 'Ka eeg Amazon',
      'viewProductLink': 'Fur xiriirka alaabta',
      'couldNotOpenLink': 'Lama furi karo xiriirka alaabta',
      'variantDetails': 'Cabbirka, midabka & tirada',
      'variantDetailsHint':
          'Ikhtiyaari — hadda ku dar ama ka dib ka beddel bogga faahfaahinta dalabka.',
      'sizeLabel': 'Cabbir',
      'colorLabel': 'Midab',
      'quantityLabel': 'Tirada',
      'sizeHint': 'tusaale M, 38, EU 42',
      'colorHint': 'tusaale Madow',
      'saveVariants': 'Kaydi faahfaahinta',
      'skipVariants': 'Hadda ka bood',
      'addVariants': 'Ku dar faahfaahinta',
      'variantsNotSet': 'Cabbir, midab & tirada lama darin weli',
      'editVariants': 'Wax ka beddel',
      'orderReceived': 'Dalabka waa la helay',
      'orderReceivedSubtitle':
          'Waxaan xisaabinaynaa wadarta. Dhawaan waa lagu ogeysiin doonaa.',
      'viewOrder': 'Eeg dalabka',
      'backToHome': 'Ku noqo guriga',
      'payNow': 'Hadda bixi',
      'completePayment': 'Dhammaystir bixinta',
      'amountToSend': 'LACAGTA LA DIRAYO',
      'choosePaymentMethod': 'Dooro habka lacag bixinta',
      'zaad': 'ZAAD',
      'edahab': 'eDahab',
      'merchantNumber': 'Lambarka ganacsiga',
      'ussdCode': 'Koodhka USSD',
      'chooseSim': 'Dooro SIM-ka',
      'simSlotLabel': 'SIM {slot}',
      'dial': 'Wac',
      'copy': 'Koobi',
      'copied': 'Waa la koobiyay!',
      'paymentSent': 'Waxaan diray lacagta',
      'couldNotLoadPayment': 'Lama soo rarin faahfaahinta bixinta',
      'couldNotDialUssd': 'Lama wici karo koodhka USSD',
      'paymentInstructions':
          'Taabo Wac si taleefankaagu u furmo koodhka USSD. Dir lacagta saxda ah. Waxaan xaqiijin doonnaa {minutes} daqiiqo gudahood.',
      'priceBreakdown': 'Kala-soocida qiimaha',
      'itemCost': 'Qiimaha alaabta',
      'serviceFeeLabel': 'Khidmadda adeegga ({pct}%)',
      'shippingCustoms': 'Raridda & canshuuraha',
      'shippingOnDelivery': 'Waxaa lagu xisaabiyaa marka la gaarsiiyo',
      'totalDueNow': 'Wadarta hadda la bixinayo',
      'amountPaid': 'Lacagta la bixiyay',
      'finalTotal': 'Wadarta guud',
      'paymentPendingHint':
          'Waxaa la sugayaa xaqiijinta lacag bixinta. Isticmaal koodhka USSD ee shaashadda lacag bixinta haddii loo baahdo.',
      'trackingNoteLabel': 'Qoraalka raadraaca',
      'addLinkHint': 'Ku dheji link alaab',
      'addButton': 'Ku dar',
      'submitAllOrders': 'Dir dhammaan {count} dalabaad',
      'batchSubmittedTogether': 'Wada la gudbiyay',
      'batchItemCount': '{count} alaab',
      'notifications': 'Ogeysiisyada',
      'noNotifications': 'Weli ogeysiis ma jiro',
      'notificationsHint': 'Wararka dalabaadkaaga halkan ayay ka muuqan doonaan',
      'couldNotLoadNotifications': 'Lama soo rarin ogeysiisyada',
      'markAllAsRead': 'U calaamadee dhammaan in la akhriyay',
      'trending': 'Caanka ah',
      'trendingComingSoon': 'Dhawaan',
      'trendingV2Title': 'Alaabta caanka ah waxay imanaysaa v2',
      'trendingV2Subtitle':
          'Hadda, ku dheji link Shein ama Amazon tab-ka Guriga si aad dalab u sameyso.',
      'name': 'Magac',
      'deliveryAddress': 'Cinwaanka keenista',
      'language': 'Luuqad',
      'english': 'Ingiriisi',
      'somali': 'Soomaali',
      'arabic': 'Carabi',
      'saveChanges': 'Kaydi isbeddelada',
      'profileUpdated': 'Profile-ka waa la cusbooneysiiyay',
      'logOut': 'Ka bax',
      'nameRequired': 'Fadlan geli magacaaga.',
      'retry': 'Isku day mar kale',
      'loading': 'Waa la rarayaa…',
      'cancel': 'Jooji',
    },
    'ar': {
      'navHome': 'الرئيسية',
      'navOrders': 'الطلبات',
      'navTrending': 'الرائج',
      'navAlerts': 'التنبيهات',
      'navProfile': 'الملف',
      'welcomeTitle': 'مرحباً بك في Suuqsade',
      'welcomeSubtitle': 'تسوق من Shein وAmazon إلى الصومال',
      'phoneNumber': 'رقم الهاتف',
      'continueLabel': 'متابعة',
      'otpDevHint': 'النسخة التجريبية تستخدم رمزاً ثابتاً: 123456',
      'invalidPhone': 'أدخل رقم هاتف صالحاً.',
      'enterVerificationCode': 'أدخل رمز التحقق',
      'sentTo': 'تم الإرسال إلى +{phone}',
      'yourNameOptional': 'اسمك (اختياري)',
      'verifySignIn': 'تحقق وسجّل الدخول',
      'enterCode': 'أدخل رمز التحقق.',
      'genericError': 'حدث خطأ. يرجى المحاولة مرة أخرى.',
      'homeBrand': 'Suuqsade',
      'homeHeadline1': 'تسوق من العالم،\n',
      'homeHeadline2': 'يصل إليك.',
      'homeSubtitle': 'الصق رابط Shein أو Amazon للحصول على عرض سعر.',
      'pasteLinkHint': 'الصق رابط Shein أو Amazon هنا',
      'submitOrder': 'إرسال الطلب',
      'weDeliverFrom': 'نوصّل من',
      'pasteFirstLink': 'الصق أول رابط للبدء',
      'quoteWithinHours': 'ستحصل على عرض سعر خلال {hours} ساعة.',
      'onlySheinAmazon': 'روابط Shein وAmazon فقط مدعومة حالياً.',
      'batchOnlyOrder': 'هل هذا طلبك الوحيد؟',
      'batchMultipleHint': 'يمكنك إرسال عدة روابط معاً وسنتتبعها كدفعة واحدة.',
      'yesJustOne': 'نعم، هذا فقط',
      'noMoreLinks': 'لا، لدي روابط أخرى',
      'batchTitle': 'دفعة الطلبات',
      'batchItemsAdded': 'تمت إضافة {count} عناصر',
      'batchOrderLabel': 'طلب مجمّع',
      'addAnotherLink': 'أضف رابطاً آخر',
      'submitBatch': 'إرسال الدفعة',
      'myOrders': 'طلباتي',
      'filterAll': 'الكل',
      'filterActive': 'النشطة',
      'filterDelivered': 'المُسلّمة',
      'noOrdersHere': 'لا توجد طلبات هنا',
      'noOrdersDeliveredHint': 'الطلبات المُسلّمة ستظهر هنا',
      'noOrdersDefaultHint': 'ستظهر طلباتك هنا',
      'couldNotLoadOrders': 'تعذّر تحميل الطلبات',
      'orderDetails': 'تفاصيل الطلب',
      'couldNotLoadOrder': 'تعذّر تحميل الطلب',
      'productDetails': 'تفاصيل المنتج',
      'yourProductNote': 'ملاحظتك',
      'viewOnShein': 'عرض على شي إن',
      'viewOnAmazon': 'عرض على أمازون',
      'viewProductLink': 'عرض رابط المنتج',
      'couldNotOpenLink': 'تعذّر فتح رابط المنتج',
      'variantDetails': 'المقاس واللون والكمية',
      'variantDetailsHint':
          'اختياري — أضف المقاس واللون والكمية الآن أو لاحقاً من صفحة تفاصيل الطلب.',
      'sizeLabel': 'المقاس',
      'colorLabel': 'اللون',
      'quantityLabel': 'الكمية',
      'sizeHint': 'مثال M، 38، EU 42',
      'colorHint': 'مثال أسود',
      'saveVariants': 'حفظ التفاصيل',
      'skipVariants': 'تخطي الآن',
      'addVariants': 'إضافة التفاصيل',
      'variantsNotSet': 'لم تُضف المقاس واللون والكمية بعد',
      'editVariants': 'تعديل',
      'orderReceived': 'تم استلام الطلب',
      'orderReceivedSubtitle': 'نحسب الإجمالي. ستصلك إشعار قريباً.',
      'viewOrder': 'عرض الطلب',
      'backToHome': 'العودة للرئيسية',
      'payNow': 'ادفع الآن',
      'completePayment': 'إتمام الدفع',
      'amountToSend': 'المبلغ المطلوب إرساله',
      'choosePaymentMethod': 'اختر طريقة الدفع',
      'zaad': 'ZAAD',
      'edahab': 'eDahab',
      'merchantNumber': 'رقم التاجر',
      'ussdCode': 'رمز USSD',
      'chooseSim': 'اختر شريحة SIM',
      'simSlotLabel': 'SIM {slot}',
      'dial': 'اتصال',
      'copy': 'نسخ',
      'copied': 'تم النسخ!',
      'paymentSent': 'لقد أرسلت الدفع',
      'couldNotLoadPayment': 'تعذّر تحميل تفاصيل الدفع',
      'couldNotDialUssd': 'تعذّر الاتصال برمز USSD',
      'paymentInstructions':
          'اضغط اتصال لفتح الهاتف مع رمز USSD. أرسل المبلغ بالضبط. سنؤكد خلال {minutes} دقيقة ونُعلمك.',
      'priceBreakdown': 'تفاصيل السعر',
      'itemCost': 'سعر المنتج',
      'serviceFeeLabel': 'رسوم الخدمة ({pct}%)',
      'shippingCustoms': 'الشحن والجمارك',
      'shippingOnDelivery': 'تُحسب عند التسليم',
      'totalDueNow': 'المبلغ المستحق الآن',
      'amountPaid': 'المبلغ المدفوع',
      'finalTotal': 'الإجمالي النهائي',
      'paymentPendingHint':
          'في انتظار تأكيد الدفع. استخدم رمز USSD من شاشة الدفع إذا لزم الأمر.',
      'trackingNoteLabel': 'ملاحظة التتبع',
      'addLinkHint': 'الصق رابط المنتج',
      'addButton': 'إضافة',
      'submitAllOrders': 'إرسال كل الطلبات ({count})',
      'batchSubmittedTogether': 'أُرسلت معاً',
      'batchItemCount': '{count} عناصر',
      'notifications': 'الإشعارات',
      'noNotifications': 'لا إشعارات بعد',
      'notificationsHint': 'ستظهر تحديثات طلباتك هنا',
      'couldNotLoadNotifications': 'تعذّر تحميل الإشعارات',
      'markAllAsRead': 'تعليم الكل كمقروء',
      'trending': 'الرائج',
      'trendingComingSoon': 'قريباً',
      'trendingV2Title': 'المنتجات الرائجة قادمة في الإصدار 2',
      'trendingV2Subtitle':
          'حالياً، الصق رابط Shein أو Amazon في الرئيسية لإنشاء طلب.',
      'name': 'الاسم',
      'deliveryAddress': 'عنوان التوصيل',
      'language': 'اللغة',
      'english': 'الإنجليزية',
      'somali': 'الصومالية',
      'arabic': 'العربية',
      'saveChanges': 'حفظ التغييرات',
      'profileUpdated': 'تم تحديث الملف',
      'logOut': 'تسجيل الخروج',
      'nameRequired': 'يرجى إدخال اسمك.',
      'retry': 'حاول مرة أخرى',
      'loading': 'جارٍ التحميل…',
      'cancel': 'إلغاء',
    },
  };
}
