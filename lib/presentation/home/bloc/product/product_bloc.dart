// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:bloc/bloc.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:ticketingapp/data/datasource/product_local_datasouce.dart';

import 'package:ticketingapp/data/datasource/product_remote_datasource.dart';
import 'package:ticketingapp/data/model/request/create_ticket_request_model.dart';
import 'package:ticketingapp/data/model/response/product_response_model.dart';
import 'package:ticketingapp/models/product_model.dart';

part 'product_bloc.freezed.dart';
part 'product_event.dart';
part 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRemoteDatasource productRemoteDatasource;
  final ProductLocalDatasource productLocalDatasource;
  ProductBloc(
    this.productRemoteDatasource,
    this.productLocalDatasource,
  ) : super(_Initial()) {
    List<Product> products = [];

    on<_GetProducts>((event, emit) async {
      emit(_Loading());
      final response = await productRemoteDatasource.getProducts();

      response.fold((error) => emit(_Error(error)),
          (data) => emit(_Success(data.data ?? [])));
    });

    on<_SyncProduct>((event, emit) async {
      // Ini untuk ngecek status internet
      final List<ConnectivityResult> connectivityResult =
          await (Connectivity().checkConnectivity());
      // Kalau ga ada koneksi, maka keliat Eror
      if (connectivityResult.contains(ConnectivityResult.none)) {
        emit(_Error('No internet connection'));
      } else {
        emit(_Loading());
        // Ambil data produk dari API
        final response = await productRemoteDatasource.getProducts();
        // hapus dulu data yang ada di lokal karena kita pengen update data jadi yang baru
        productLocalDatasource.removeAllProducts();
        // Simpan data yang baru ke dalam database local
        productLocalDatasource.insertAllProduct(
            // Jadi kalau data ga ada atau error atau gagal ambil data
            // Maka product diisi dengan daftar kosong
            response.getOrElse(() => ProductResponseModel(data: [])).data ??
                []);
        products =
            response.getOrElse(() => ProductResponseModel(data: [])).data ?? [];
        emit(_Success(products));
      }
    });

    on<_GetProductsLocal>((event, emit) async {
      emit(_Loading());
      final localProducts = await productLocalDatasource.getAllProducts();
      products = localProducts;
      emit(_Success(products));
    });

    // Create Ticket
    on<_CreateTicket>((event, emit) async {
      emit(_Loading());

      final requestData = CreateTicketRequestModel(
        name: event.model.name,
        price: event.model.price,
        stock: event.model.stock,
        categoryId: event.model.categoryId,
        criteria: event.model.criteria!.toLowerCase(),
      );

      final response = await productRemoteDatasource.createTicket(requestData);

      response.fold(
        (error) => emit(_Error(error)),
        (data) {
          emit(_Success(products));
        },
      );
    });

    on<_UpdateTicket>((event, emit) async {
      emit(_Loading());

      // pake kode ini supaya data yg dikirim ke api sesuai dengan format yg diminta
      // jadi data yg mau dikirim ke api tuh dikemas di wadah yg namanya requestData
      final requestData = CreateTicketRequestModel(
          name: event.model.name,
          price: event.model.price,
          stock: event.model.stock);

      final response = await productRemoteDatasource.updateTicket(
          requestData, event.model.id!);

      response.fold((error) => emit(_Error(error)), (r) {
        // map buat foreach ngecek id mana yg diubah
        // kenapa pake map 
        // karna map membuat list baru berdasarkan list lama tapi dengan nilai yg sudah di update
        // lebih aman krna tdk mengubah list asli
        // membantu mencari nilai atau data berdasarkan id
        final updateProduct = products.map((product) {
          // ngecek apakah id produk yg mau di update sesuai dengan id produk yg ada di server
          if(product.id == event.model.id) {
            // jika iya, maka update data produk
            return r.data;
          }
          // jika ga , maka tetep kasih data produk yg lama
          // fungsinya untuk mempertahankan data produk yg tidak perlu di update
          return product;
          // ubah hasil map() ke list lagi
        }).toList();

        // simpan data list produk yg baru
        products = updateProduct;
        // kirim state sukses ke UI dengan bawa data list produk yg baru
        emit(_Success(updateProduct));
      });
    });

    on<_DeleteTicket>((event, emit) async {
      emit(_Loading());

      final response = await productRemoteDatasource.deleteTicket(event.id);

      response.fold((error) => emit(_Error(error)), (r) {
        products.removeWhere((product) => product.id == event.id);
        emit(_Success(products));
      });
    });
  }
}
