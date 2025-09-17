// ignore_for_file: public_member_api_docs, sort_constructors_first
class HistoryModel {
  final String name;
  final int price;
  final DateTime dateTime;

  HistoryModel({
    required this.name,
    required this.price,
    required this.dateTime,
  });

 
}

 List<HistoryModel> histories = [
    HistoryModel(name: 'Cileungsi', price: 10000, dateTime: DateTime(2025, 4, 20, 4, 32)),
    HistoryModel(name: 'Wizzmie', price: 20000, dateTime: DateTime(2025, 4, 20, 4, 32)),
    HistoryModel(name: 'Metland', price: 10000, dateTime: DateTime(2025, 2, 20, 4, 32)),
    HistoryModel(name: 'gacoan', price: 50000, dateTime: DateTime(2025, 1, 20, 4, 32)),
  ];