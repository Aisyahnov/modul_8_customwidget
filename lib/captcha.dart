import 'dart:math';

import 'package:flutter/material.dart';

class Captcha extends StatefulWidget {
  final double lebar, tinggi;
  final VoidCallback onSucceed;

  const Captcha({
    super.key,
    required this.lebar,
    required this.tinggi,
    required this.onSucceed,
  });

  @override
  State<StatefulWidget> createState() => _CaptchaState();
}

class _CaptchaState extends State<Captcha> {
  var random = Random();
  var textController = TextEditingController();
  var stokWarna = {
    'merah': const Color(0x89ec1c1c),
    'hijau': const Color(0x8922b900),
    'hitam': const Color(0x89000000),
    'biru': const Color(0x890000ff),
  };
  int jumlahTitikMaks = 15;
  List<Map> daftarTitik = [];
  String warnaYangDitanyakan = 'merah';
  String bentukYangDitanyakan = 'titik'; // 'titik' atau 'persegi panjang'
  bool isSucceeded = false;

  @override
  void initState() {
    super.initState();
    buatTitik();
    buatPertanyaan();
  }

  @override
  void dispose() {
    textController.dispose();
    super.dispose();
  }

  void periksaJawaban() {
    int? jawabanUser = int.tryParse(textController.text);
    
    // Determine the shape code to check
    String targetBentuk = bentukYangDitanyakan == 'titik' ? 'titik' : 'bujursangkar';
    
    // Count matches in daftarTitik
    int jawabanBenar = daftarTitik.where((element) =>
      element['warna'] == warnaYangDitanyakan &&
      element['bentuk'] == targetBentuk
    ).length;

    if (jawabanUser == jawabanBenar) {
      setState(() {
        isSucceeded = true;
      });
      widget.onSucceed();
    } else {
      setState(() {
        daftarTitik.clear();
        buatTitik();
        buatPertanyaan();
        textController.clear();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double paintLebar = widget.lebar * 0.5;
    final double paintTinggi = widget.tinggi * 0.5;

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          SizedBox(
            width: paintLebar,
            height: paintTinggi,
            child: ClipRect(
              child: CustomPaint(
                painter: CaptchaPainter(daftarTitik, isSucceeded),
              ),
            ),
          ),
          Text(
            'Berapa jumlah $bentukYangDitanyakan warna $warnaYangDitanyakan?',
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 15, height: 1.5),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
            child: SizedBox(
              height: 45,
              child: TextField(
                controller: textController,
                keyboardType: TextInputType.number,
                enabled: !isSucceeded,
                decoration: const InputDecoration(
                  contentPadding: EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                  border: OutlineInputBorder(),
                  labelText: 'Jawaban Anda',
                ),
              ),
            ),
          ),
          ElevatedButton(
            onPressed: isSucceeded ? null : periksaJawaban,
            child: const Text('Periksa Jawaban'),
          ),
        ],
      ),
    );
  }

  void buatTitik() {
    final double paintLebar = widget.lebar * 0.5;
    final double paintTinggi = widget.tinggi * 0.5;

    stokWarna.forEach((key, value) {
      var jumlah = random.nextInt(jumlahTitikMaks + 1);
      if (jumlah == 0) jumlah = 1;

      for (var i = 0; i < jumlah; i++) {
        var catTitik = Paint()
          ..color = value
          ..style = PaintingStyle.fill;

        // Size randomized between 5 and 20
        double ukuran = 5 + random.nextInt(16).toDouble();
        // Shape randomized between 'titik' and 'bujursangkar'
        String bentuk = random.nextBool() ? 'titik' : 'bujursangkar';

        var x = random.nextDouble() * paintLebar;
        if (x + ukuran >= paintLebar - ukuran) x = x - ukuran;
        var y = random.nextDouble() * paintTinggi;
        if (y + ukuran > paintTinggi - ukuran) y = y - ukuran;

        daftarTitik.add({
          'x': x,
          'y': y,
          'ukuran': ukuran,
          'cat': catTitik,
          'bentuk': bentuk,
          'warna': key,
        });
      }
    });
  }

  void buatPertanyaan() {
    warnaYangDitanyakan = stokWarna.keys.elementAt(random.nextInt(stokWarna.length));
    bentukYangDitanyakan = random.nextBool() ? 'titik' : 'persegi panjang';
  }
}

class CaptchaPainter extends CustomPainter {
  final List<Map> daftarTitik;
  final bool isSucceeded;

  CaptchaPainter(this.daftarTitik, this.isSucceeded);

  @override
  void paint(Canvas canvas, Size size) {
    var catBingkai = Paint()
      ..color = const Color(0xFF000000)
      ..style = PaintingStyle.stroke;
    canvas.drawRect(Offset.zero & Size(size.width, size.height), catBingkai);

    for (var element in daftarTitik) {
      if (element['bentuk'] == 'bujursangkar') {
        canvas.drawRect(
          Rect.fromCenter(
            center: Offset(element['x'], element['y']),
            width: element['ukuran'] * 2,
            height: element['ukuran'] * 2,
          ),
          element['cat'],
        );
      } else {
        canvas.drawCircle(
          Offset(element['x'], element['y']),
          element['ukuran'],
          element['cat'],
        );
      }
    }

    if (isSucceeded) {
      final textPainter = TextPainter(
        text: const TextSpan(
          text: 'BENAR',
          style: TextStyle(
            color: Colors.green,
            fontSize: 40,
            fontWeight: FontWeight.bold,
          ),
        ),
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(
        minWidth: 0,
        maxWidth: size.width,
      );
      final offset = Offset(
        (size.width - textPainter.width) / 2,
        (size.height - textPainter.height) / 2,
      );
      textPainter.paint(canvas, offset);
    }
  }

  @override
  bool shouldRepaint(covariant CaptchaPainter oldDelegate) {
    return oldDelegate.isSucceeded != isSucceeded || oldDelegate.daftarTitik != daftarTitik;
  }
}