// ignore_for_file: public_member_api_docs, sort_constructors_first
import 'package:bloc/bloc.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'package:ticketingapp/data/datasource/auth_remote_datasource.dart';
import 'package:ticketingapp/data/model/request/login_request_model.dart';
import 'package:ticketingapp/data/model/response/auth_response_model.dart';

part 'login_bloc.freezed.dart';
part 'login_event.dart';
part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  // bikin fungsi yg dipakai untuk menghubungkan api login backend
  // berarti dengan kode itu, kita panggil api login ke server
  final AuthRemoteDatasource authRemoteDatasource;
  LoginBloc(
    this.authRemoteDatasource,
    // _initial itu artinya belum ada proses login yang jalan
  ) : super(_Initial()) {
    // nanti kode ini akan menjalankan logika saat event _login dipanggil
    // event _login jalan berarti kan user klik tombol login dan bawa data email dan password
    on<_login>((event, emit) async {
      // _loading => saat login di proses, state tuh diubah jadi _loading agar UI bisa nampilin animasi loading
      emit(_Loading());
      final dataRequest =
      // data dari event (email dan pw) dimasukan ke loginrequestmodel
      // nanti model nya bakal dipake buat dikirim ke api sebagai request login
          LoginRequestModel(email: event.email, password: event.password);

      // nanti hasilnya bakal disimpan di respon
      final response = await authRemoteDatasource.login(dataRequest);
      // digunakan buat menangani dua kemungkinan hasil API
      response.fold(
        // kalau gagal muncul state error
          (error) => emit(_Error(error)), 
        // kalau berhasil muncul state success
          (data) => emit(_Success(data)));
    });
  }
}
