import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ticketingapp/core/core.dart';
import 'package:ticketingapp/data/datasource/product_local_datasouce.dart';
import 'package:ticketingapp/presentation/home/bloc/checkout/model/order_model.dart';
import 'package:ticketingapp/presentation/home/bloc/order/order_bloc.dart';
import 'package:ticketingapp/presentation/home/pages/payment_success.dart';

class PaymentCashDialog extends StatefulWidget {
  final int totalPrice;
  const PaymentCashDialog({super.key, required this.totalPrice});

  @override
  State<PaymentCashDialog> createState() => _PaymentCashDialogState();
}

class _PaymentCashDialogState extends State<PaymentCashDialog> {
  final nominalController = TextEditingController();
  int paidIndex = -1;

  @override
  void initState() {
    nominalController.text = widget.totalPrice.currencyFormatRp;
    super.initState();
  }

  @override
  void dispose() {
    nominalController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SpaceHeight(24),
          CustomTextField(
            controller: nominalController,
            label: 'Masukkan Nominal',
          ),
          const SpaceHeight(24),
          Row(
            children: [
              Flexible(
                child: Button.outlined(
                  onPressed: () {
                    paidIndex = 0;
                    nominalController.text = widget.totalPrice.currencyFormatRp;
                  },
                  label: 'Uang Pas',
                  borderRadius: 10.0,
                  fontSize: 14.0,
                  textColor: paidIndex == 0 ? AppColors.white : AppColors.black,
                  color: paidIndex == 0 ? AppColors.primary : AppColors.white,
                ),
              ),
              SpaceWidth(20),
              Flexible(
                child: Button.outlined(
                  onPressed: () {
                    paidIndex = 1;
                    nominalController.text = 200000.currencyFormatRp;
                  },
                  label: 200000.currencyFormatRp,
                  borderRadius: 10.0,
                  fontSize: 14.0,
                  textColor: paidIndex == 1 ? AppColors.white : AppColors.black,
                  color: paidIndex == 1 ? AppColors.primary : AppColors.white,
                ),
              ),
            ],
          ),
          SpaceHeight(20),
          // Row(
          //   children: [
          //     Flexible(
          //       child: Button.outlined(
          //         onPressed: () => setState(() => paidIndex = 2),
          //         label: 300000.currencyFormatRp,
          //         borderRadius: 10.0,
          //         fontSize: 14.0,
          //         textColor: paidIndex == 2 ? AppColors.white : AppColors.black,
          //         color: paidIndex == 2 ? AppColors.primary : AppColors.white,
          //       ),
          //     ),
          //     SpaceWidth(20),
          //     Flexible(
          //       child: Button.outlined(
          //         onPressed: () => setState(() => paidIndex = 3),
          //         label: 400000.currencyFormatRp,
          //         borderRadius: 10.0,
          //         fontSize: 14.0,
          //         textColor: paidIndex == 3 ? AppColors.white : AppColors.black,
          //         color: paidIndex == 3 ? AppColors.primary : AppColors.white,
          //       ),
          //     ),
          //   ],
          // ),
          SpaceHeight(20),
          BlocListener<OrderBloc, OrderState>(
            listener: (context, state) {
              state.maybeWhen(
                orElse: () {},
                error: (message) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(message),
                      backgroundColor: Colors.red,
                    ),
                  );
                },
                success: (orders, totalQuantity, totalPrice, paymentNominal,
                    paymentMethod, cashierId, cashierName) {
                  final orderModel = OrderModel(
                    paymentMethod: paymentMethod,
                    nominalPayment: paymentNominal,
                    orders: orders,
                    totalQuantity: totalQuantity,
                    totalPrice: totalPrice,
                    cashierId: cashierId,
                    cashierName: cashierName,
                    isSync: false,
                    transactionTime: DateTime.now().toIso8601String(),
                  );
                  ProductLocalDatasource.instance.insertOrder(orderModel);
                  context.pushReplacement(PaymentSuccessPage(order: orderModel,));
                },
              );
            },
            child: Button.filled(
                onPressed: () {
                  int nominal = int.parse(nominalController.text
                      .replaceAll('Rp.', '')
                      .replaceAll('.', ''));
                  context
                      .read<OrderBloc>()
                      .add(OrderEvent.addNominalPayment(nominal));
                },
                label: 'Bayar',
                fontSize: 16.0,
                borderRadius: 10.0),
          ),
        ],
      ),
    );
  }
}

// import 'package:flutter/material.dart';
// import 'package:ticketingapp/core/core.dart';

// class PaymentCashDialog extends StatefulWidget {
//   final int totalPrice;
//   const PaymentCashDialog({super.key, required this.totalPrice});

//   @override
//   State<PaymentCashDialog> createState() => _PaymentCashDialogState();
// }

// class _PaymentCashDialogState extends State<PaymentCashDialog> {
//   final nomilalController = TextEditingController();
//   int paidIndex = -1;

//   @override
//   void initState() {
//     super.initState();
//     nomilalController.text = widget.totalPrice.currencyFormatRp;
//   }

//   @override
//   void dispose() {
//     nomilalController.dispose();
//     super.dispose();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AlertDialog(
//       content: Column(
//         mainAxisSize: MainAxisSize.min,
//         children: [
//           const SpaceHeight(12),
//           CustomTextField(
//             controller: nomilalController,
//             label: 'Masukkan nominal',
//           ),
//           const SpaceHeight(20),
//           Row(
//             children: [
//               Flexible(
//                 child: Button.outlined(
//                   onPressed: () => setState(() {
//                     paidIndex = 0;
//                       nomilalController.text =
//                           widget.totalPrice.currencyFormatRp;}),
//                   label: 'pas',
//                   borderRadius: 10.0,
//                   fontSize: 14.0,
//                   textColor: paidIndex == 0 ? AppColors.white : AppColors.black,
//                   color: paidIndex == 0 ? AppColors.primary : AppColors.grey,
//                 ),
//               ),
//               SpaceWidth(20),
//               Flexible(
//                 child: Button.outlined(
//                   onPressed: () => setState(() => paidIndex = 1),
//                   label: 200000.currencyFormatRp,
//                   borderRadius: 10.0,
//                   fontSize: 14.0,
//                   textColor: paidIndex == 1 ? AppColors.white : AppColors.black,
//                   color: paidIndex == 1 ? AppColors.primary : AppColors.grey,
//                 ),
//               ),
//             ],
//           ),
//           SpaceHeight(20),
//           Row(
//             children: [
//               Flexible(
//                 child: Button.outlined(
//                   onPressed: () => setState(() => paidIndex = 2),
//                   label: 150.currencyFormatRp,
//                   borderRadius: 10.0,
//                   fontSize: 14.0,
//                   textColor: paidIndex == 2 ? AppColors.white : AppColors.black,
//                   color: paidIndex == 2 ? AppColors.primary : AppColors.grey,
//                 ),
//               ),
//               SpaceWidth(20),
//               Flexible(
//                 child: Button.outlined(
//                   onPressed: () => setState(() => paidIndex = 3),
//                   label: 300.currencyFormatRp,
//                   borderRadius: 10.0,
//                   fontSize: 14.0,
//                   textColor: paidIndex == 3 ? AppColors.white : AppColors.black,
//                   color: paidIndex == 3 ? AppColors.primary : AppColors.grey,
//                 ),
//               ),
//             ],
//           ),
//           SpaceHeight(20),
//           Button.filled(
//             disabled: paidIndex == -1,
//             onPressed: () {},
//             label: 'Bayar',
//             fontSize: 16.0,
//             borderRadius: 10.0,
//           ),
//         ],
//       ),
//     );
//   }
// }
