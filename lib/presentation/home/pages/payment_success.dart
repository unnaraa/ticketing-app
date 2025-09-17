// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:qr_flutter/qr_flutter.dart';

import 'package:ticketingapp/core/assets/assets.dart';
import 'package:ticketingapp/core/components/components.dart';
import 'package:ticketingapp/core/constants/constants.dart';
import 'package:ticketingapp/core/core.dart';
import 'package:ticketingapp/core/extensions/build_context_ext.dart';
import 'package:ticketingapp/data/outputs/transactions_print.dart';
import 'package:ticketingapp/presentation/home/bloc/checkout/checkout_bloc.dart';
import 'package:ticketingapp/presentation/home/bloc/checkout/model/order_model.dart';
import 'package:ticketingapp/presentation/home/pages/main_page.dart';

class PaymentSuccessPage extends StatefulWidget {
  final OrderModel order;
  const PaymentSuccessPage({
    Key? key,
    required this.order,
  }) : super(key: key);

  @override
  State<PaymentSuccessPage> createState() => _PaymentSuccessPageState();
}

class _PaymentSuccessPageState extends State<PaymentSuccessPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        title: Text(
          'Payment Receipt',
          style: TextStyle(color: AppColors.white),
        ),
        leading: GestureDetector(
          onTap: () => context.pushReplacement(MainPage()),
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: Assets.images.back.image(color: AppColors.white),
          ),
        ),
      ),
      body: Stack(
        children: [
          Container(
            height: context.deviceHeight / 2,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.vertical(
                bottom: Radius.circular(12.0),
              ),
              color: AppColors.primary,
            ),
          ),
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: Assets.images.receiptCard.provider(),
                alignment: Alignment.topCenter,
              ),
            ),
            child: Padding(
              padding: EdgeInsets.all(60),
              child: Column(
                children: [
                  Text(
                    'PAYMENT RECEIPT',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 2.5,
                    ),
                  ),
                  SpaceHeight(16.0),
                  QrImageView(
                    data: widget.order.cashierId.toString() +
                      '#' +
                      widget.order.transactionTime,
                    version: QrVersions.auto,
                  ),
                  SpaceHeight(16.0),
                  Text('Scan this QR code to verify tickets'),
                  SpaceHeight(20.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Tagihan'),
                      Text(widget.order.totalPrice.currencyFormatRp),
                    ],
                  ),
                  SpaceHeight(25.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('metode Bayar'),
                      Text(widget.order.paymentMethod),
                    ],
                  ),
                  SpaceHeight(10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Waktu'),
                      Text(DateTime.now().toFormattedDate()),
                    ],
                  ),
                  SpaceHeight(10.0),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Status'),
                      Text('Lunas'),
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      floatingActionButton: Padding(
        padding: EdgeInsets.fromLTRB(36, 0, 36, 20),
        child: Button.filled(
          onPressed: () async {
            try {
              final printData = await TransactionsPrint.instance.printTransaction( //isinya itu data yang mau diprint
                widget.order,
              );
              // mengirimkan data ke printer bluetooth
              // printData itu udah di format sesuai dengan yang dibutuhkan printer
              // writeBytes itu fungsi untuk menerima data dalam bentuk byte array lalu mengirimkannya ke printer
              await PrintBluetoothThermal.writeBytes(printData);

              if(mounted) {
                // mounted = posisi layar nyala atau hidup
                // mengecek apakah widget ini masih ada dilayar(mounted). ini penting sypa ga error kalalu widget nya udah ditutup sebelum proses selesai.
                // kalau masih di layar, tampilkan snackbar(pop up kecil dibawah layar berisi teks "Struk berhasil dicetak")
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Berhasil mencetak transaksi'),
                  ),
                );
              }
              context.read<CheckoutBloc>().add(CheckoutEvent.started());
              context.pushReplacement(MainPage());
            } catch (error) {
              if(mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Gagal mencetak transaksi: ${error.toString()}'),
                  ),
                );
              }
            }
          },
          label: 'Cetak Transaksi',
          borderRadius: 10,
        ),
      ),
    );
  }
}