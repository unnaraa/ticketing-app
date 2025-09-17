import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:ticketingapp/core/assets/assets.dart';
import 'package:ticketingapp/core/components/spaces.dart';
import 'package:ticketingapp/core/constants/colors.dart';
import 'package:ticketingapp/core/extensions/num_ext.dart';
import 'package:ticketingapp/presentation/home/bloc/checkout/model/order_model.dart';

class HistoryCard extends StatelessWidget {
  final OrderModel item;
  const HistoryCard({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.only(bottom: 12.0),
      padding: EdgeInsets.all(16.0),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: AppColors.stroke),
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
                color: AppColors.black.withOpacity(0.1),
                blurRadius: 6.0,
                spreadRadius: 2.0,
                offset: Offset(0, 4.0))
          ]),
      child: Row(
        children: [
          Assets.icons.plus.svg(),
          const SpaceWidth(10.0),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tiket ${item.id.toString()}',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
              SpaceHeight(6.0),
              Text(
                // ubah date format jadi objek DateTime
                DateFormat('dd MMMM yyyy').format(DateTime(
                  // 0-4 buat ambil tahun
                  // 5-7 buat ambil bulan
                  // 8-10 buat ambil tanggal
                  int.parse(item.transactionTime.substring(0, 4)),
                  int.parse(item.transactionTime.substring(5, 7)),
                  int.parse(item.transactionTime.substring(8, 10)),
                )),
                style: TextStyle(
                    fontWeight: FontWeight.w500, color: AppColors.grey),
              )
            ],
          ),
          Spacer(),
          // ngasih jarak tanpa ditentukan isinya, mirip sama flex
          // cuma bisa dipake di row dan column
          Text(
            item.totalPrice.currencyFormatRp,
            style: TextStyle(
                fontWeight: FontWeight.w600, color: AppColors.primary),
          ),
        ],
      ),
    );
  }
}
