// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:flutter/widgets.dart';
import 'package:ticketingapp/core/core.dart';

import 'package:ticketingapp/presentation/home/bloc/checkout/model/order_item.dart';

class OrderCardDetail extends StatelessWidget {
  final OrderItem item;
  const OrderCardDetail({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.stroke),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            item.product.name ?? '',
            style: TextStyle(
              fontSize: 16,
            ),
          ),
          Text(
            item.product.category?.name ?? '',
            style: TextStyle(
              fontSize: 16,
            ),
          ),
          const SpaceHeight(8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${item.product.price!.currencyFormatRp} x ${item.quantity}',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              Text(
                (item.product.price! * item.quantity).currencyFormatRp,
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          )
        ],
      ),
    );
  }
}
