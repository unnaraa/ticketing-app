// ignore_for_file: public_member_api_docs, sort_constructors_first
class ProductModel {
  final String productName;
  final String type;
  final int price;
  int quantity;

  ProductModel({
    required this.productName,
    required this.type,
    required this.price,
    this.quantity = 1,
  });
}

final products = [
  ProductModel(productName: 'Jonggolan', type: 'Waterboom', price: 1000),
  ProductModel(productName: 'Bambozie', type: 'sushi', price: 2000),
  ProductModel(productName: 'shasimi', type: 'taro', price: 3000),
];
