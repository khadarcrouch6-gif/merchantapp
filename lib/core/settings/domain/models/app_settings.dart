class AppSettings {
  final String shopName;
  final String address;
  final String phone;
  final String? logoPath;
  final String receiptHeader;
  final String receiptFooter;
  final bool showLogoOnReceipt;

  const AppSettings({
    this.shopName = 'My Merchant Shop',
    this.address = 'Mogadishu, Somalia',
    this.phone = '+252 61XXXXXXX',
    this.logoPath,
    this.receiptHeader = 'Kusoo Dhawaada Ganacsigeena',
    this.receiptFooter = 'Mahadsanid, mar kale soo dhawoow!',
    this.showLogoOnReceipt = true,
  });

  AppSettings copyWith({
    String? shopName,
    String? address,
    String? phone,
    String? logoPath,
    String? receiptHeader,
    String? receiptFooter,
    bool? showLogoOnReceipt,
  }) {
    return AppSettings(
      shopName: shopName ?? this.shopName,
      address: address ?? this.address,
      phone: phone ?? this.phone,
      logoPath: logoPath ?? this.logoPath,
      receiptHeader: receiptHeader ?? this.receiptHeader,
      receiptFooter: receiptFooter ?? this.receiptFooter,
      showLogoOnReceipt: showLogoOnReceipt ?? this.showLogoOnReceipt,
    );
  }

  Map<String, dynamic> toJson() => {
    'shopName': shopName,
    'address': address,
    'phone': phone,
    'logoPath': logoPath,
    'receiptHeader': receiptHeader,
    'receiptFooter': receiptFooter,
    'showLogoOnReceipt': showLogoOnReceipt,
  };

  factory AppSettings.fromJson(Map<String, dynamic> json) => AppSettings(
    shopName: json['shopName'] ?? 'My Merchant Shop',
    address: json['address'] ?? 'Mogadishu, Somalia',
    phone: json['phone'] ?? '+252 61XXXXXXX',
    logoPath: json['logoPath'],
    receiptHeader: json['receiptHeader'] ?? 'Kusoo Dhawaada Ganacsigeena',
    receiptFooter: json['receiptFooter'] ?? 'Mahadsanid, mar kale soo dhawoow!',
    showLogoOnReceipt: json['showLogoOnReceipt'] ?? true,
  );
}
