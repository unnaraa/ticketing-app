import 'package:flutter/material.dart';
import 'package:ticketingapp/core/assets/assets.dart';
import 'package:ticketingapp/core/constants/colors.dart';
import 'package:ticketingapp/core/core.dart';
import 'package:ticketingapp/core/extensions/build_context_ext.dart';
import 'package:ticketingapp/data/datasource/auth_local_datasource.dart';
import 'package:ticketingapp/presentation/auth/pages/login_page.dart';
import 'package:ticketingapp/presentation/home/pages/main_page.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // nunggu proses pengecekan login
      body: FutureBuilder(
        future: Future.delayed(
            Duration(seconds: 2), () => AuthLocalDatasource().isLogin()),
            // snapshot => objek hasil dari future builder atau streamBuilder
            // isinya ada data dr proses async (ambil data dari api/shared preferences)
        builder: (context, snapshot) {
          // dicek ada datany ngga
          // snapshot.connectionState artinya ngecek future udh slesai apa belum
          if (snapshot.connectionState == ConnectionState.done) {
            // kalau datanya ada trs udh login
            // kalau snapshot.data true (snapshot data didapat dr futur builder)
            if (snapshot.data == true) {
              return MainPage();
            // kalau belum login
            } else {
              return LoginPage();
            }
          }
          return Stack(
            children: [
              Column(
                children: [
                  Spacer(),
                  Padding(
                    padding: EdgeInsets.all(80),
                    child: Center(
                      child: Assets.images.logoBlue.image(),
                    ),
                  ),
                  Spacer(),
                  Text(
                    'Ticketing App',
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                  ),
                  Center(
                    child:CircularProgressIndicator(color: AppColors.primary,),
                  ),
                  SpaceHeight(40),
                ],
              )
            ],
          );
        },
      ),
    );
  }
}
