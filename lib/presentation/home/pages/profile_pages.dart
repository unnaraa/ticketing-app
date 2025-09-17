import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:ticketingapp/core/components/components.dart';
import 'package:ticketingapp/core/constants/colors.dart';
import 'package:ticketingapp/core/constants/variable.dart';
import 'package:ticketingapp/data/datasource/auth_local_datasource.dart';
import 'package:ticketingapp/data/datasource/auth_remote_datasource.dart';
import 'package:ticketingapp/data/model/response/auth_response_model.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  User? user;
  bool isLoading = true;
  File? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    getAuthData();

    print('Url: ${Variable.baseUrl}');
  }

  Future<void> getAuthData() async {
    try {
      final authData = await AuthLocalDatasource().getAuthData();
      setState(() {
        user = authData.user;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error : ${e.toString()}')));
      }
    }
  }

  Future<void> _handleImageSelection(ImageSource source) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(source: source);
      if (pickedFile != null) {
        setState(() {
          isLoading = true;
        });
        final imageFile = File(pickedFile.path);
        final result = await AuthRemoteDatasource().updateProfileImage(
          imageFile,
        );

        result.fold(
          (error) {
            print('Gagal upload gambar : $error');
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(error)));
          },
          (authResponse) async {
            print('Gambar baru di path ${authResponse.user?.image}');
            await AuthLocalDatasource().saveAuthData(authResponse);
            await getAuthData();
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Foto Profile berhasil diperbarui')),
              );
            }
          },
        );
      }
    } catch (e) {
      print('Error $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Error: ${e.toString()}')));
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Profile Page',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        centerTitle: true,
      ),
      body:
          isLoading
              ? const Center(child: CircularProgressIndicator())
              : ListView(
                padding: EdgeInsets.all(16),
                children: [
                  GestureDetector(
                    onTap: () {
                      showModalBottomSheet(
                        context: context,
                        builder: (context) {
                          return Container(
                            padding: EdgeInsets.all(16),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                ListTile(
                                  leading: Icon(Icons.photo),
                                  title: Text('Lihat Foto Profile'),
                                  onTap: () {},
                                ),
                                ListTile(
                                  leading: Icon(Icons.file_copy_rounded),
                                  title: Text('Ganti Foto Profile dari Galeri'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _handleImageSelection(ImageSource.gallery);
                                  },
                                ),
                                ListTile(
                                  leading: Icon(Icons.camera_alt),
                                  title: Text('Ganti Foto Profile dari kamera'),
                                  onTap: () {
                                    Navigator.pop(context);
                                    _handleImageSelection(ImageSource.camera);
                                  },
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                    child: Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 120,
                            height: 120,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: AppColors.white,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.grey.withOpacity(0.3),
                                  spreadRadius: 1,
                                  blurRadius: 3,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(60),
                              child:
                                  user?.image != null
                                      ? Image.network(
                                        Variable.imageBaseUrl(user!.image),
                                        width: 120,
                                        height: 120,
                                        fit: BoxFit.contain,
                                        errorBuilder: (
                                          context,
                                          error,
                                          stackTrace,
                                        ) {
                                          print('Error loading image: $error');
                                          return const CircleAvatar(
                                            radius: 60,
                                            backgroundColor: Colors.grey,
                                            child: Icon(
                                              Icons.person,
                                              size: 50,
                                              color: Colors.white,
                                            ),
                                          );
                                        },
                                        loadingBuilder: (
                                          context,
                                          child,
                                          loadingProgress,
                                        ) {
                                          if (loadingProgress == null)
                                            return child;
                                          return const Center(
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                            ),
                                          );
                                        },
                                      )
                                      : const CircleAvatar(
                                        radius: 60,
                                        backgroundColor: Colors.grey,
                                        child: Icon(
                                          Icons.person,
                                          size: 50,
                                          color: Colors.white,
                                        ),
                                      ),
                            ),
                          ),
                          Positioned(
                            right: 0,
                            bottom: 0,
                            child: Container(
                              padding: EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: AppColors.white,
                              ),
                              child: Container(
                                padding: EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: AppColors.primary,
                                ),
                                child: Icon(Icons.camera_alt, color: AppColors.white, size: 20,),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  SpaceHeight(24.0),

                  // Ini untuk info
                  Container(
                    padding: EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16.0),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.black.withOpacity(0.1),
                          spreadRadius: 5,
                          blurRadius: 10,
                          offset: Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildInfoTile(
                          icon: Icons.person,
                          title: 'Nama',
                          value: user?.name ?? 'tidak ada nama',
                        ),
                        SpaceHeight(16),
                        _buildInfoTile(
                          icon: Icons.email,
                          title: 'Email',
                          value: user?.email ?? 'tidak ada email',
                        ),
                        SpaceHeight(16),
                        _buildInfoTile(
                          icon: Icons.phone,
                          title: 'phone',
                          value: user?.phone ?? 'tidak ada phone',
                        ),
                      ],
                    ),
                  ),
                ],
              ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, size: 20, color: AppColors.primary),
            SizedBox(width: 8),
            Text(title, style: TextStyle(fontSize: 14, color: Colors.grey)),
          ],
        ),
        SpaceHeight(4.0),
        Padding(
          padding: EdgeInsets.only(left: 28),
          child: Text(
            value,
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
          ),
        ),
      ],
    );
  }
}
