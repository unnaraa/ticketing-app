import 'package:flutter/material.dart';
import 'package:ticketingapp/core/components/components.dart';
import 'package:ticketingapp/core/constants/colors.dart';
import 'package:ticketingapp/core/extensions/build_context_ext.dart';
import 'package:ticketingapp/data/datasource/auth_local_datasource.dart';
import 'package:ticketingapp/presentation/auth/pages/splash_screen.dart';

class LogoutDialog extends StatelessWidget {
  const LogoutDialog({super.key});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Logout',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          SpaceHeight(12.0),
          Text(
            'Apakah kamu yakin mau keluar?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16.0,
              color: AppColors.black.withOpacity(0.5),
            ),
          ),
          SpaceHeight(20.0),
          Row(
            children: [
              Flexible(
                child: Button.filled(
                  onPressed: () => context.pop(),
                  label: 'batal',
                  borderRadius: 8.0,
                  color: AppColors.buttonCancel,
                  textColor: Colors.blueGrey,
                  height: 44.0,
                  fontSize: 15.0,
                ),
              ),
              SpaceWidth(12.0),
              Flexible(
                child: Button.filled(
                  onPressed: () async {
                    context.pop();
                    await AuthLocalDatasource().removeAuthData();
                    context.pushReplacement(SplashScreen());
                  },
                  label: 'logout',
                  borderRadius: 8.0,
                  color: AppColors.buttonCancel,
                  textColor: Colors.blueGrey,
                  height: 44.0,
                  fontSize: 15.0,
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
