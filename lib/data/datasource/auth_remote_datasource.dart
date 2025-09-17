// kita bikin handle atau ngurus api untuk login ataupun logout
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

import 'package:dartz/dartz.dart';
import 'package:ticketingapp/core/constants/variable.dart';
import 'package:ticketingapp/data/datasource/auth_local_datasource.dart';
import 'package:ticketingapp/data/model/request/login_request_model.dart';
import 'package:ticketingapp/data/model/response/auth_response_model.dart';

class AuthRemoteDatasource {
  // Either => dari dartz buat handling ( ada left dan right, klo left error dia bakal ngluarin sesuatu bentukny string)
  Future<Either<String, AuthResponseModel>> login(
    LoginRequestModel data
  ) async {
    // ngirim permintaan post ke server untuk login
    final response = await http.post(
      Uri.parse('${Variable.baseUrl}/api/login'),
      // header buat atur format data yg dikirim agar server ngenalin kalau ini permintaan dr json
      headers: <String, String>{
        'Content-Type': 'application/json; charset=utf-8',
        'Accept': 'application/json'
      },
      // ubah loginRequestModel jd format json sblum dikirim
      body: data.toJson(),
    );

    if (response.statusCode == 200) {
      return Right(AuthResponseModel.fromJson(response.body));
    } else {
      return Left(response.body);
    }

  }

  // Logout
  Future<Either<String, String>> logout() async {
    final authData = await AuthLocalDatasource().getAuthData();
    final response = await http.post(
        Uri.parse('${Variable.baseUrl}/api/logout'),
        headers: <String, String>{
          'Authorization': 'Bearer ${authData!.token}',
          'Content-Type': 'application/json; charset=utf-8',
          'Accept': 'application/json'
        },
    );

    if(response.statusCode == 200) {
      return Right('Logout berhasil');
    } else{
      return Left(response.body);
    }
  }

  Future<Either<String, AuthResponseModel>> updateProfileImage(File imageFile) async {
    try {
      final authData = await AuthLocalDatasource().getAuthData();
      final url = Uri.parse('${Variable.baseUrl}/api/update-profile-image');
      // membuat request multipart untuk mengirim file gbr
      var request = http.MultipartRequest('POST', url);

      request.headers.addAll(
        {
            'Authorization': 'Bearer ${authData.token}',
          'Content-Type': 'application/json; charset=utf-8',
          'Accept': 'application/json'
        }
      );

      var multipartFile = await http.MultipartFile.fromPath('image', imageFile.path);
      request.files.add(multipartFile);

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      if(response.statusCode == 200) {
        final jsonResponse = json.decode(response.body);
        final authResponse = AuthResponseModel.fromMap({
          'user' : jsonResponse['data'],
          'token' : authData.token
        });
        return Right(authResponse);
      } else {
        print('gagal mengunggah gambar : ${response.statusCode}');
        print('response body : ${response.body}');
        return Left(response.body);
      }
    } catch (e) {
      print('error : $e');
      return Left(e.toString());
    }
  }
}