class WalletModel {
  double balance;

  WalletModel({this.balance = 0});

  Map<String, dynamic> toJson() => {"balance": balance};

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(balance: json["balance"] ?? 0);
  }
}
