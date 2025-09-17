// // ignore_for_file: public_member_api_docs, sort_constructors_first
// import 'package:flutter/widgets.dart';

// import 'package:ticketingapp/core/constants/colors.dart';
// import 'package:ticketingapp/models/printer_model.dart';

// class MenuPrinterContent extends StatelessWidget {
//   final PrinterModel data;
//   final bool isSelected;
//   const MenuPrinterContent({
//     Key? key,
//     required this.data,
//     required this.isSelected,
//   }) : super(key: key);

//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
//       decoration: BoxDecoration(
//           border: Border.all(
//             color: AppColors.stroke,
//           ),
//           borderRadius: BorderRadius.circular(12)),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,  
//         children: [
//           Text(
//             'Nama printer : ${data.name}',
//             style: TextStyle(
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//           Text(
//             'Address printer : ${data.address}',
//             style: TextStyle(
//               fontWeight: FontWeight.w400,
//               fontSize: 12,
//               color: AppColors.grey,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

import 'package:flutter/material.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:ticketingapp/core/constants/constants.dart';

class MenuPrinterContent extends StatelessWidget{
  final BluetoothInfo data;
  final bool isSelected;
  const MenuPrinterContent({
    super.key,
    required this.data,
    required this.isSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 10.0),
      decoration: BoxDecoration(
        border: Border.all(
            width: isSelected ? 4.0 : 1.0,
            color: isSelected ? AppColors.primary : AppColors.grey),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Name : ${data.name}',
            style: const TextStyle(
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            'macAddress: ${data.macAdress}',
            style: const TextStyle(
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }
}
