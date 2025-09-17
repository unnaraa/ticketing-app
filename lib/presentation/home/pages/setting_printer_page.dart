import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:print_bluetooth_thermal/print_bluetooth_thermal.dart';
import 'package:ticketingapp/core/assets/assets.dart';
import 'package:ticketingapp/core/constants/colors.dart';
import 'package:ticketingapp/core/core.dart';
import 'package:ticketingapp/core/extensions/build_context_ext.dart';
import 'package:ticketingapp/presentation/home/widget/menu_printer_button.dart';
import 'package:ticketingapp/presentation/home/widget/menu_printer_content.dart';

class SettingPrinterPage extends StatefulWidget {
  const SettingPrinterPage({super.key});

  @override
  State<SettingPrinterPage> createState() => _SettingPrinterPageState();
}

class _SettingPrinterPageState extends State<SettingPrinterPage> {
  int selectedIndex = 0;

  String _info = "";
  String macName = '';
  String _msj = '';
  bool connected = false;
  List<BluetoothInfo> items = [];

  final List<String> _options = [
    "Permission bluetooth granted",
    "Permission bluetooth",
    "Bluetooth enabled",
    "connection status",
    "update info"
  ];

  final String _selectedIndex = "2";
  final _txtText = TextEditingController(text: "hallo !");
  bool _progress = false;
  String _msjprogress = "";

  String optionPrinttype = "58 mm";
  List<String> options = ["58 mm", "80 mm"];

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }

  Future<void> initPlatformState() async {
    String platformVersion;
    int porcentbatery = 0;

    try {
      platformVersion = await PrintBluetoothThermal.platformVersion;
      print("plastform version : $platformVersion");
      porcentbatery = await PrintBluetoothThermal.batteryLevel;
    } on PlatformException {
      platformVersion = 'Failed to get platform version';
    }

    if(!mounted) return;

    final bool result = await PrintBluetoothThermal.bluetoothEnabled;
    print("Bluetooth enabled : $result");
    if(result) {
      _msj = "Bluetooth is enable, please search anf connect";
    } else {
      _msj = "Bluetooth not enabled, please connect";
    }

    setState(() {
      _info = "$platformVersion ($porcentbatery% battery)";
    });
  }

  Future<void> getBluetooth() async {
    setState(() {
      _progress = true;
      _msjprogress = "Searching for printers...";
      items = [];
    });
    final List<BluetoothInfo> listResult = 
    await PrintBluetoothThermal.pairedBluetooths;

    setState(() {
      _progress = false;
    });

    if(listResult.isEmpty) {
      _msj = "No printers";
    } else {
      _msj = "Touch an item in the list to connect";
    }

    setState(() {
      items = listResult;
    });
  }

  Future<void> connect(String mac) async {
    setState(() {
      _progress = true;
      _msjprogress = "Connecting...";
      connected = false;
    });
    final bool result = 
    await PrintBluetoothThermal.connect(
      macPrinterAddress: mac);
      print("State connected : $result");
      if(result) connected = true;
      setState(() {
        _progress = false;
      });
  }

  Future<void> disconnect() async {
    final bool status = await
    PrintBluetoothThermal.disconnect;
    setState(() {
      connected = false;
    });
    print("Status disconnected $status");
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: Text(
          'Kelola Printer',
          style: TextStyle(
            fontSize: 16,
            color: AppColors.primary,
            fontWeight: FontWeight.w800,
          ),
        ),
        leading: GestureDetector(
          onTap: () => context.pop(),
          child: Padding(
            padding: EdgeInsets.all(8.0),
            child: Assets.images.back.image(),
          ),
        ),
      ),
      body: ListView(
        padding: EdgeInsets.all(24.0),
        children: [
          Container(
            width: context.deviceWidth / 2,
            padding: EdgeInsets.all(8.0),
            decoration: BoxDecoration(
              color: AppColors.stroke,
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                MenuPrinterButton(
                  label: 'Search',
                  onPressed: () {
                    getBluetooth();
                    selectedIndex = 0;
                    setState(() {});
                  },
                  isActive: selectedIndex == 0,
                ),
                MenuPrinterButton(
                  label: 'Disconnect',
                  onPressed: () {
                    selectedIndex = 1;
                    setState(() {});
                  },
                  isActive: selectedIndex == 1,
                ),
                MenuPrinterButton(
                  label: 'Test',
                  onPressed: () {
                    selectedIndex = 2;
                    setState(() {});
                  },
                  isActive: selectedIndex == 2,
                ),
              ],
            ),
          ),
          SpaceHeight(28.0),
          _Body(
            macName: macName,
            data: items,
            clickHandler: (mac) async {
              macName = mac;
              await connect(mac);
              setState(() { });
            },)
        ],
      ),
    );
  }
}

class _Body extends StatelessWidget {
  // final int selectedIndex;
  final String macName;
  final List<BluetoothInfo> data;

  final Function(String) clickHandler;
  const _Body({
    required this.data, required this.macName, required this.clickHandler,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) {
      return Text(('Tidak ada data printer'));
    } else {
      return Container(
        padding: EdgeInsets.all(24.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.0),
          boxShadow: [
            BoxShadow(
              offset: Offset(0, 5),
              color: AppColors.black.withOpacity(0.5),
              blurRadius: 30.0,
              spreadRadius: 0,
              blurStyle: BlurStyle.outer,
            )
          ]
        ),
        child: ListView.separated(
          itemBuilder: (context, index) => InkWell(
            onTap: () {
              clickHandler(data[index].macAdress);
            },
            child: MenuPrinterContent(
              isSelected: macName == data[index].macAdress,
              data: data[index]),
          ),
          separatorBuilder: (context, index) => const SpaceHeight(16.0),
          itemCount: data.length,
          shrinkWrap: true,
          physics: BouncingScrollPhysics(),
        ),
      );
    }
    // } else if( selectedIndex == 1 ) {
    //   return Container(
    //     padding: EdgeInsets.all(24.0),
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(16.0),
    //       boxShadow: [
    //         BoxShadow(
    //           offset: Offset(0, 5),
    //           color: AppColors.black.withOpacity(0.5),
    //           blurRadius: 30.0,
    //           spreadRadius: 0,
    //           blurStyle: BlurStyle.outer,
    //         )
    //       ]
    //     ),
    //     child: ListView.separated(
    //       shrinkWrap: true,
    //       physics: BouncingScrollPhysics(),
    //       itemBuilder: (context, index) => MenuPrinterContent(data: data[index],), 
    //       separatorBuilder: (context, index) => SpaceHeight(16.0), 
    //       itemCount: data.length,
    //     ),
    //   );
    // } else if (selectedIndex == 2) {
    //   return Container(
    //     padding: EdgeInsets.all(24.0),
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(16.0),
    //       boxShadow: [
    //         BoxShadow(
    //           offset: Offset(0, 5),
    //           color: AppColors.black.withOpacity(0.5),
    //           blurRadius: 30.0,
    //           spreadRadius: 0,
    //           blurStyle: BlurStyle.outer,
    //         )
    //       ]
    //     ),
    //     child: ListView.separated(
    //       shrinkWrap: true,
    //       physics: BouncingScrollPhysics(),
    //       itemBuilder: (context, index) => MenuPrinterContent(data: data[index],), 
    //       separatorBuilder: (context, index) => SpaceHeight(16.0), 
    //       itemCount: data.length,
    //     ),
    //   );
    // }
    // return Placeholder();
  }
}