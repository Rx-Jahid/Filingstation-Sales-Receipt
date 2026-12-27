class BluetoothPrinterDevice {
  final String name;
  final String macAddress;

  const BluetoothPrinterDevice({
    required this.name,
    required this.macAddress,
  });

  static const List<String> _printerKeywords = [
    'printer',
    'print',
    'pos',
    'thermal',
    'xp-',
    'xprinter',
    'rongta',
    'rpp',
    'rp-',
    'mpt',
    'mtp',
    'gp-',
    'gprinter',
    'bixolon',
    'epson',
    'tm-',
    'star',
    'sunmi',
    'goojprt',
    'hoin',
    'milestone',
    'zjiang',
    'zj-',
    'pt-',
    'spp',
    'esc',
    '58mm',
    '80mm',
    'munbyn',
    'netum',
    'niimbot',
    'phomemo',
    'peripage',
    'sewoo',
    'citizen',
    'qsprinter',
    'p58',
    'p80',
    'kpos',
  ];

  bool get isPrinter {
    final lower = name.toLowerCase();
    return _printerKeywords.any(lower.contains);
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is BluetoothPrinterDevice && other.macAddress == macAddress;
  }

  @override
  int get hashCode => macAddress.hashCode;
}
