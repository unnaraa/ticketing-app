import 'package:esc_pos_utils_plus/esc_pos_utils_plus.dart';
import 'package:intl/intl.dart';
import 'package:ticketingapp/core/core.dart';
import 'package:ticketingapp/data/datasource/auth_local_datasource.dart';
import 'package:ticketingapp/presentation/home/bloc/checkout/model/order_model.dart';

class TransactionsPrint {
  TransactionsPrint._init();

// kita bikin class untuk kelola printer transaksi
// Soalnya lebih terstruktur dan gampang di maintain
// Kita bikin singleton supaya kita bisa akses class ini dari mana aja tanpa harus bkin init
// 
  static final TransactionsPrint instance = TransactionsPrint._init();

  // Future<List<int>> printQRCode(String qrCodeString) async {
  //   List<int> bytes = [];

  //   final profile = await CapabilityProfile.load();
  //   final generator = Generator(PaperSize.mm58, profile);

  //   bytes += generator.reset();

  //   bytes += generator.text('Tiket Wisata',
  //   styles: const PosStyles(
  //     align: PosAlign.center,
  //     height: PosTextSize.size2,
  //     width: PosTextSize.size2,
  //     bold: true,
  //   ));

  //   bytes += generator.feed(1);

  //   bytes += generator.text(
  //     'tanggal : ${DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now())}',
  //     styles: const PosStyles(
  //       align: PosAlign.center,
  //       height: PosTextSize.size2,
  //       width: PosTextSize.size2,
  //       bold: true
  //     )
  //   );

  //   bytes += generator.feed(1);

  //   bytes += generator.text('~~~ Tengkiyu honey bunbun',
  //   styles: const PosStyles(
  //     bold: true,
  //     align: PosAlign.center,
  //   )
  //   );

  //   bytes += generator.feed(3);

  //   return bytes;
  // }

// Kita bikin order model
// Karena kita mau print transaksi , kita butuh data transaksi yang  udah ada
// kita ambil data trasnaksi dari order model yang udah kita buat sebelumnya
  Future<List<int>> printTransaction(OrderModel order) async {

    // kita bikin list of int untuk nyimpan data yang mau kita print
    // KIta pake list of int karena printer thermal butuh data dalam bentuk bytes
    List<int> bytes = [];

    try {
      // Kita ambil data auth dari local datasource
      // kita ambil nama kasir dari auth data yang udah kita simpan sebelumnya
      final authData = await AuthLocalDatasource().getAuthData();
      final namaKasir = authData.user?.name ?? 'Sistah';

      // kita bikin profile untuk printer bloetooth thermal
      // ambil pengaturan printer
      final profile = await CapabilityProfile.load();
      // generator sebagai alat bantu untuk membentuk teks yang bisa dibaca oleh printer
      final generator = Generator(PaperSize.mm58, profile);

      // kita mulai printer dengan reset printer
      // ini buat ngatur printer ke pengaturan awal
      bytes += generator.reset();

      // kenapa pakai += ?
      // += : menambahkan data baru hasil dari sebelumnya kedalam list bytes

      // list<int> bytes = [1,2,3];
      // bytes += [4, 5] sekarang bytes nya [1,2,3,4,5]


      // list<int> bytes = [1,2,3];
      // bytes = [4, 5] sekarang bytes nya [4,5]
      // Analoginya; kalau pakai sama dengan aja, dia cuma pake data baru dan data sebelumnya ilang

      // header
      bytes += generator.text(
        '==================',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
      bytes += generator.text(
        'Tiket Wisata',
        styles: const PosStyles(
          align: PosAlign.center,
          height: PosTextSize.size1,
          width: PosTextSize.size1,
          bold: true,
        ),
      );
      bytes += generator.text(
        '==================',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
      bytes += generator.feed(1); //enter

      // Detail
      bytes += generator.row([
        PosColumn(text: 'no. transaksi', width: 6),
        PosColumn(text: order.id != null ? 'TRX-${order.id}' : 'TRX-NEW', 
        width: 6,
        styles: const PosStyles(
          align: PosAlign.right
        )
        ),
      ]);

      bytes += generator.row([
        PosColumn(text: 'Tanggal', width: 6),
        PosColumn(
          text: DateFormat('dd-MM-yyyy HH:mm:ss').format(DateTime.now()),
          width: 6,
        ),
      ]);

      bytes += generator.row([
        PosColumn(text: 'kasir', width: 6),
        PosColumn(text: namaKasir, width: 6),
      ]);
      bytes += generator.feed(1);

      // Detail Item
      for (var item in order.orders) {
        bytes += generator.row([
          PosColumn(
            text: item.product.name ?? '',
            width: 8,
            styles: const PosStyles(align: PosAlign.left),
          ),
          PosColumn(
            text: 'x${item.quantity}',
            width: 4,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]);

        // Detail Harga
        bytes += generator.row([
          PosColumn(text: '', width: 6),
          PosColumn(
            text: item.product.price!.currencyFormatRp,
            width: 6,
            styles: const PosStyles(align: PosAlign.right),
          ),
        ]);
      }

      bytes += generator.text(
        '--------------------',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );

      // Total Harga
      bytes += generator.row([
        PosColumn(text: 'total', width: 6, styles: PosStyles(bold: true)),
        PosColumn(
          text: order.totalPrice.currencyFormatRp,
          width: 6,
          styles: const PosStyles(align: PosAlign.right, bold: true),
        ),
      ]);

      // Payment Method
      bytes += generator.feed(1);
      bytes += generator.row([
        PosColumn(text: 'metode bayar: ', width: 6),
        PosColumn(
          text: order.paymentMethod,
          width: 6,
          styles: const PosStyles(align: PosAlign.center),
        ),
      ]);

      // Penutup
      bytes += generator.feed(1);
      bytes += generator.text(
        '=========tengkiyuw===========',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );
      bytes += generator.text(
        'selamat menikamti wisata anda!',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );

      bytes += generator.text(
        '-----------------------------',
        styles: const PosStyles(align: PosAlign.center, bold: true),
      );

      bytes += generator.feed(1);
      bytes += generator.cut();
      return bytes;
    } catch (e) {
      print('error printing transaksi');
      rethrow;
    }
  }
}
