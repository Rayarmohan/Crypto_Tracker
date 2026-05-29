class CryptoModel {
  final String id;
  final String name;
  final String symbol;
  final double currentPrice;
  final String imageUrl;
  final double priceChangePercentage24h; // Added this field

  CryptoModel({
    required this.id,
    required this.name,
    required this.symbol,
    required this.currentPrice,
    required this.imageUrl,
    required this.priceChangePercentage24h,
  });

  factory CryptoModel.fromJson(Map<String, dynamic> json) {
    return CryptoModel(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      symbol: json['symbol'] ?? '',
      // Ensure we safely handle nulls and convert to double
      currentPrice: (json['current_price'] as num?)?.toDouble() ?? 0.0,
      imageUrl: json['image'] ?? '',
      // Extracting the percentage change from JSON
      priceChangePercentage24h: (json['price_change_percentage_24h'] as num?)?.toDouble() ?? 0.0,
    );
  }
}