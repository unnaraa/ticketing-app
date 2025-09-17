import 'package:bloc/bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ticketingapp/data/model/response/product_response_model.dart';
import 'package:ticketingapp/presentation/home/bloc/checkout/model/order_item.dart';

part 'checkout_event.dart';
part 'checkout_state.dart';
part 'checkout_bloc.freezed.dart';

class CheckoutBloc extends Bloc<CheckoutEvent, CheckoutState> {
  CheckoutBloc() : super(_Initial()) {
    on<_AddCheckout>((event, emit) {
      // ngecek state skarang sukses atau bukan
      // berarti kan kalau succes ada produk di keranjang
      if (state is _Success) {
        // kalau ada produk dalam keranjang
        final currentState = state as _Success;
        // buat salinan daftar produk biar ga ubah state secara langsung
        //  kenapa harus di salin?
        // karena state di bloc itu gabisa diubah langsung
        // kalau kita langsung ubah currentState.product maka akan langsung mengubah state lama tanpa membuat state baru dan akan berujung error

        // Contoh kode salah
        // List<OrderItem> products = currentState.products;
        // product kan tertuju ke list state lama, kalau kita ubah product atau quantity, maka state lama bakal ikut berubah, sedangkan state di bloc itu ga boleh berubah secara langsung
        List<OrderItem> products = [...currentState.products];
        // ngecek ada gak product nya di keranjang berdasarkan id
        final index = products
            .indexWhere((element) => element.product.id == event.product.id);
        // nambah quantity produk yg ada di keranjang
        if (index >= 0) {
          products[index].quantity += 1;
          // kalau produk gada di keranjang, maka nambahin produk baru dengan quanityty 1
        } else {
          products.add(OrderItem(product: event.product, quantity: 1));
        }
        emit(_Loading());
        emit(_Success(products));
      } else {
        emit(_Success([OrderItem(product: event.product, quantity: 1)]));
      }
    });

    on<_RemoveCheckout>((event, emit) {
      // ngecek state itu sukses apa bukan
      if (state is _Success) {
        final currentState = state as _Success;
        List<OrderItem> products = [...currentState.products];

        final index = products
            .indexWhere((element) => element.product.id == event.product.id);

        if (index >= 0) {
          if(products[index].quantity > 1){
            products[index].quantity -= 1;
          } else {
            products.removeAt(index);
          }
          emit(_Loading());
          emit(_Success(products));
        }
      }
    });

    // biasanya _Started ini dipake pas ngilangin barang kalo udh co
    on<_Started>((event, emit){
      emit(_Loading());
      emit(_Success([]));
    });
  }
}
