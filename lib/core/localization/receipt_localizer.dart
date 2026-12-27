class ReceiptLocalizer {
  ReceiptLocalizer._();

  static const Map<String, Map<String, String>> _strings = {
    'bn': {
      'station_name': 'প্রধান সিএনজি ও ফিলিং স্টেশন',
      'station_address': 'ডি এন রোড পঞ্চবটি, ফতুল্লা, নারায়ণগঞ্জ',
      'mobile': 'মোবাইল',
      'r_no': 'রিসিট নং',
      'date': 'তারিখ',
      'car_no': 'গাড়ি নং',
      'product': 'প্রোডাক্ট',
      'qty': 'পরিমাণ',
      'rate': 'দর',
      'total': 'মোট',
      'extra_item': 'অতিরিক্ত আইটেম',
      'price': 'মূল্য',
      'grand_total': 'সর্বমোট',
      'tk': 'টাকা',
      'thank_you': 'ধন্যবাদ! নিরাপদে গাড়ি চালান।',
      'octane': 'অকটেন',
      'petrol': 'পেট্রোল',
      'diesel': 'ডিজেল',
      'loose_mobil': 'লুজ মবিল',
      'others': 'অন্যান্য',
    },
    'en': {
      'station_name': 'PRODHAN CNG & FILLING STATION',
      'station_address': 'D N Road Ponchoboti, Fatullah, Narayanganj',
      'mobile': 'Mobile',
      'r_no': 'R.No',
      'date': 'Date',
      'car_no': 'Car No',
      'product': 'Product',
      'qty': 'Qty',
      'rate': 'Rate',
      'total': 'Total',
      'extra_item': 'Extra Item',
      'price': 'Price',
      'grand_total': 'GRAND TOTAL',
      'tk': 'TK',
      'thank_you': 'Thank you! Drive safely.',
      'octane': 'OCTANE',
      'petrol': 'PETROL',
      'diesel': 'DIESEL',
      'loose_mobil': 'LOOSE MOBIL',
      'others': 'OTHERS',
    },
  };

  static String tr(String key, String langCode) {
    final map = _strings[langCode] ?? _strings['bn']!;
    return map[key] ?? _strings['en']![key] ?? key;
  }

  static String productLabel(String productKey, String langCode) {
    return tr(productKey, langCode);
  }
}
