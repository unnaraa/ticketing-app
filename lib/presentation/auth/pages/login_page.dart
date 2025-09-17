import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:ticketingapp/core/assets/assets.dart';
import 'package:ticketingapp/core/components/components.dart';
import 'package:ticketingapp/core/constants/colors.dart';
import 'package:ticketingapp/core/extensions/build_context_ext.dart';
import 'package:ticketingapp/data/datasource/auth_local_datasource.dart';
import 'package:ticketingapp/presentation/home/pages/main_page.dart';
import 'package:ticketingapp/presentation/auth/bloc/login/login_bloc.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          SizedBox(
            height: 260.0,
            child: Center(
              child: Assets.images.logoBlue.image(height: 200),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SingleChildScrollView(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(20.0)),
                child: ColoredBox(
                  color: AppColors.white,
                  child: Padding(
                    padding:
                        EdgeInsets.symmetric(horizontal: 28.0, vertical: 44.0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        CustomTextField(
                          controller: emailController,
                          label: 'Email Address',
                          isOutlineBorder: true,
                        ),
                        const SpaceHeight(30.0),
                        CustomTextField(
                          controller: passwordController,
                          obscureText: true,
                          label: 'password',
                          isOutlineBorder: true,
                        ),
                        const SpaceHeight(60.0),
                        // bloc listener => dengerin perubahan state tapi tidak membangun ulang UI
                        // biasanya dipakai untuk aksi yg sekali jalan, kea nampilin snackbar, pindah page, dialog
                        BlocListener<LoginBloc, LoginState>(
                          listener: (context, state) {
                            state.maybeWhen(
                              orElse: () {},
                              success: (data) async {
                                await AuthLocalDatasource()
                                 .saveAuthData(data);
                                context.pushReplacement(const MainPage());
                              },
                              error: (error) {
                                ScaffoldMessenger.of(context)
                                    .showSnackBar(SnackBar(
                                  content: Text(error),
                                  backgroundColor: Colors.red,
                                ));
                              },
                            );
                          },
                          // mendengarkan perubahan state dan membangun UI saat state berubah
                          // dipakai kalau UI perlu diubah berdasarkan state 
                          child: BlocBuilder<LoginBloc, LoginState>(
                            builder: (context, state) {
                              return state.maybeWhen(orElse: (){
                                return Button.filled(
                                  onPressed: () {
                                    context.read<LoginBloc>().add(LoginEvent.login(email: emailController.text, password: passwordController.text));
                                    // context.pushReplacement(const MainPage());
                                  },
                                  label: 'Login');
                              }, loading: () {
                                return Center(
                                  child: CircularProgressIndicator(),
                                );
                              },);
                            },
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
            ),
          )
        ],
      ),
    );
  }
}
