// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:intl/intl.dart';

import 'package:ticketingapp/data/datasource/order_remote_datasource.dart';
import 'package:ticketingapp/data/datasource/product_local_datasouce.dart';
import 'package:ticketingapp/data/model/request/order_request_model.dart';

part 'sync_order_bloc.freezed.dart';
part 'sync_order_event.dart';
part 'sync_order_state.dart';

class SyncOrderBloc extends Bloc<SyncOrderEvent, SyncOrderState> {
  final OrderRemoteDatasource orderRemoteDatasource;
  SyncOrderBloc(
    this.orderRemoteDatasource,
  ) : super(_Initial()) {

    on<_SyncOrder>((event, emit) async {
      emit(_Loading());
      final orderSyncFalse = await 
      ProductLocalDatasource.instance.getOrderisSyncFalse();
      for(final order in orderSyncFalse) {
        final orderItems = await ProductLocalDatasource.instance
        .getOrderItemsByIdOrder(order.id!);
        final transactionTimeFormatted = DateFormat(
          'yyyy-MM-dd HH:mm:ss'
        ).format(DateTime.parse(order.transactionTime));

        final orderRequest = OrderRequestModel(
          cashierName: order.cashierName,
          paymentAmount: order.nominalPayment,
          transactionTime: transactionTimeFormatted,
          cashierId: order.cashierId,
          totalPrice: order.totalPrice,
          totalItem: order.totalQuantity,
          paymentMethod: order.paymentMethod,
          orderItems: orderItems,
        );

        final response = await orderRemoteDatasource.sendOrder(orderRequest);

        if(response) {
          await ProductLocalDatasource.instance.updateOrderIsSync(order.id!);
        }
      }
      emit(_Success());
    });
  }
}
