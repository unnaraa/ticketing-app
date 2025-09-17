// ignore_for_file: public_member_api_docs, sort_constructors_first
class PrinterModel {
  final String name;
  final int address;

  PrinterModel({
    required this.name,
    required this.address,
  });
}

final printers =[
  PrinterModel(
    name: 'Samsung',
    address: 12345,
  ),
  PrinterModel(
    name: 'Vivo',
    address: 66545,
  ),
  PrinterModel(
    name: 'Oppo',
    address: 66321,
  ),
];