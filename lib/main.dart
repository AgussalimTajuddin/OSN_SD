import 'dart:convert';

import 'package:file_picker/file_picker.dart' deferred as file_picker;
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:syncfusion_flutter_pdf/pdf.dart' deferred as pdf;
import 'package:url_launcher/url_launcher.dart';

void main() {
  runApp(const OsnLearningApp());
}

class OsnLearningApp extends StatelessWidget {
  const OsnLearningApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ayo Belajar OSN SD',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const _AppScrollBehavior(),
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF6757D9),
          brightness: Brightness.light,
        ),
        scaffoldBackgroundColor: const Color(0xFFF7FAFF),
        fontFamily: 'sans-serif',
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
        ),
      ),
      home: const YearSelectionScreen(),
    );
  }
}

class _AppScrollBehavior extends MaterialScrollBehavior {
  const _AppScrollBehavior();

  @override
  Set<PointerDeviceKind> get dragDevices => {
    PointerDeviceKind.touch,
    PointerDeviceKind.mouse,
    PointerDeviceKind.trackpad,
    PointerDeviceKind.stylus,
    PointerDeviceKind.unknown,
  };
}

class _QuestionVisual extends StatelessWidget {
  final String type;

  const _QuestionVisual({required this.type});

  @override
  Widget build(BuildContext context) {
    final title = switch (type) {
      'plus_squares' => 'Gambar Soal 4 — Lima persegi membentuk tanda +',
      'three_circles' =>
        'Gambar Soal 8 — Dua lingkaran besar dan satu lingkaran kecil',
      'rectangle_pqr' =>
        'Gambar Soal 9 — Persegi panjang ABCD dan segitiga PQR',
      'bumerang' => 'Gambar Soal 14 — Susunan tiga segitiga siku-siku',
      _ => 'Gambar soal',
    };
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE1E4EF)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF4B5068),
              fontSize: 12,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          AspectRatio(
            aspectRatio: 16 / 8,
            child: CustomPaint(
              painter: _QuestionDiagramPainter(type),
              child: const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

class _QuestionDiagramPainter extends CustomPainter {
  final String type;

  const _QuestionDiagramPainter(this.type);

  TextPainter _text(
    String text,
    double fontSize, {
    FontWeight weight = FontWeight.normal,
    Color color = const Color(0xFF263044),
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(color: color, fontSize: fontSize, fontWeight: weight),
      ),
      textDirection: TextDirection.ltr,
    );
    painter.layout();
    return painter;
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    double size, {
    FontWeight weight = FontWeight.normal,
    Color color = const Color(0xFF263044),
  }) {
    final painter = _text(text, size, weight: weight, color: color);
    painter.paint(
      canvas,
      center - Offset(painter.width / 2, painter.height / 2),
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (type == 'plus_squares') {
      _paintPlus(canvas, size);
    } else if (type == 'three_circles') {
      _paintCircles(canvas, size);
    } else if (type == 'rectangle_pqr') {
      _paintRectangle(canvas, size);
    } else if (type == 'bumerang') {
      _paintBumerang(canvas, size);
    }
  }

  void _paintPlus(Canvas canvas, Size size) {
    final square = size.shortestSide * 0.19;
    final cx = size.width / 2;
    final cy = size.height / 2;
    final positions = [
      Offset(cx - square / 2, cy - 1.5 * square),
      Offset(cx - 1.5 * square, cy - square / 2),
      Offset(cx - square / 2, cy - square / 2),
      Offset(cx + square / 2, cy - square / 2),
      Offset(cx - square / 2, cy + square / 2),
    ];
    final fill = Paint()..color = const Color(0xFFF7F8FF);
    final border = Paint()
      ..color = const Color(0xFF263044)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6;
    for (final position in positions) {
      final rect = Rect.fromLTWH(position.dx, position.dy, square, square);
      canvas.drawRect(rect, fill);
      canvas.drawRect(rect, border);
      _drawText(
        canvas,
        '36',
        rect.center,
        size.shortestSide * 0.065,
        weight: FontWeight.w900,
      );
    }
  }

  void _paintCircles(Canvas canvas, Size size) {
    final base = size.height * 0.82;
    final bigRadius = size.height * 0.30;
    final smallRadius = size.height * 0.075;
    final left = Offset(size.width * 0.32, base - bigRadius);
    final right = Offset(size.width * 0.68, base - bigRadius);
    final small = Offset(size.width * 0.50, base - smallRadius);

    final linePaint = Paint()
      ..color = const Color(0xFF263044)
      ..strokeWidth = 2;
    canvas.drawLine(
      Offset(size.width * 0.06, base),
      Offset(size.width * 0.94, base),
      linePaint,
    );

    final circlePaint = Paint()
      ..color = const Color(0xFFEDEEFF)
      ..style = PaintingStyle.fill;
    final circleBorder = Paint()
      ..color = const Color(0xFF263044)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawCircle(left, bigRadius, circlePaint);
    canvas.drawCircle(left, bigRadius, circleBorder);
    canvas.drawCircle(right, bigRadius, circlePaint);
    canvas.drawCircle(right, bigRadius, circleBorder);
    canvas.drawCircle(small, smallRadius, circlePaint);
    canvas.drawCircle(small, smallRadius, circleBorder);

    final dashPaint = Paint()
      ..color = const Color(0xFF687396)
      ..strokeWidth = 1.2;
    canvas.drawLine(Offset(left.dx, base), left, dashPaint);
    canvas.drawLine(Offset(right.dx, base), right, dashPaint);
    canvas.drawLine(left, small, dashPaint);
    canvas.drawLine(right, small, dashPaint);

    _drawText(
      canvas,
      '9',
      Offset(left.dx - bigRadius - 10, left.dy),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      '9',
      Offset(right.dx + bigRadius + 10, right.dy),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'r',
      small + Offset(0, 1),
      16,
      weight: FontWeight.w900,
      color: const Color(0xFF4F46E5),
    );
  }

  void _paintRectangle(Canvas canvas, Size size) {
    final rectLeft = size.width * 0.12;
    final rectTop = size.height * 0.16;
    final rectRight = size.width * 0.88;
    final rectBottom = size.height * 0.78;
    final rect = Rect.fromLTRB(rectLeft, rectTop, rectRight, rectBottom);
    final fill = Paint()..color = const Color(0xFFFFFFFF);
    final border = Paint()
      ..color = const Color(0xFF263044)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawRect(rect, fill);
    canvas.drawRect(rect, border);

    final p = Offset(rectLeft + rect.width * 0.30, rectBottom);
    final r = Offset(rectLeft + rect.width * 0.30, rectTop);
    final q = Offset(rectRight, rectTop + rect.height * 0.42);

    final trianglePaint = Paint()
      ..color = const Color(0xFF263044)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    canvas.drawLine(p, r, trianglePaint);
    canvas.drawLine(r, q, trianglePaint);
    canvas.drawLine(q, p, trianglePaint);

    _drawText(
      canvas,
      'A',
      Offset(rectLeft - 12, rectBottom + 12),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'B',
      Offset(rectRight + 10, rectBottom + 12),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'C',
      Offset(rectRight + 12, rectTop - 10),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'D',
      Offset(rectLeft - 12, rectTop - 10),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'P',
      p + const Offset(0, 15),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'R',
      r + const Offset(0, -12),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'Q',
      q + const Offset(12, 0),
      14,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'AP : PB = 1 : 2',
      Offset(rectLeft + rect.width * 0.30, rectBottom + 32),
      10,
    );
    _drawText(
      canvas,
      'DR : RC = 1 : 3',
      Offset(rectLeft + rect.width * 0.15, rectTop - 25),
      10,
    );
    _drawText(
      canvas,
      'BQ : QC = 1 : 1',
      Offset(rectRight - rect.width * 0.12, rectBottom + 32),
      10,
    );
  }

  void _paintBumerang(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height * 0.50;
    final outer = [
      Offset(cx - size.width * 0.28, cy - size.height * 0.22),
      Offset(cx + size.width * 0.05, cy - size.height * 0.38),
      Offset(cx + size.width * 0.28, cy - size.height * 0.12),
      Offset(cx + size.width * 0.15, cy + size.height * 0.32),
      Offset(cx - size.width * 0.10, cy + size.height * 0.38),
      Offset(cx - size.width * 0.32, cy + size.height * 0.10),
    ];
    final paint = Paint()
      ..color = const Color(0xFF263044)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final triangleFill = Paint()
      ..color = const Color(0xFFF7F8FF)
      ..style = PaintingStyle.fill;

    final triangles = [
      [outer[0], outer[1], Offset(cx - size.width * 0.08, cy)],
      [outer[1], outer[2], outer[3]],
      [outer[3], outer[4], outer[5]],
    ];
    for (final triangle in triangles) {
      final path = Path()
        ..moveTo(triangle[0].dx, triangle[0].dy)
        ..lineTo(triangle[1].dx, triangle[1].dy)
        ..lineTo(triangle[2].dx, triangle[2].dy)
        ..close();
      canvas.drawPath(path, triangleFill);
      canvas.drawPath(path, paint);
    }

    final hole = Path()
      ..moveTo(cx - size.width * 0.08, cy)
      ..lineTo(cx + size.width * 0.10, cy - size.height * 0.08)
      ..lineTo(cx + size.width * 0.10, cy + size.height * 0.10)
      ..close();
    final holePaint = Paint()
      ..color = const Color(0xFFF5F7FB)
      ..style = PaintingStyle.fill;
    canvas.drawPath(hole, holePaint);
    canvas.drawPath(hole, paint);

    _drawText(
      canvas,
      'A',
      outer[0] + const Offset(-8, -5),
      13,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'B',
      outer[1] + const Offset(0, -12),
      13,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'C',
      outer[2] + const Offset(10, -2),
      13,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'D',
      outer[3] + const Offset(10, 8),
      13,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'E',
      outer[4] + const Offset(0, 12),
      13,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'F',
      outer[5] + const Offset(-10, 5),
      13,
      weight: FontWeight.w800,
    );
    _drawText(
      canvas,
      'segitiga sama sisi di tengah',
      Offset(cx, cy + size.height * 0.16),
      10,
    );
  }

  @override
  bool shouldRepaint(covariant _QuestionDiagramPainter oldDelegate) =>
      oldDelegate.type != type;
}

Future<List<QuestionItem>> _loadYearQuestions(String year) async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString('osn_questions_$year');
  if (raw == null || raw.isEmpty) {
    return year == '2026' ? _questions : const [];
  }
  try {
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      return year == '2026' ? _questions : const [];
    }
    final questions = decoded
        .whereType<Map>()
        .map((map) => QuestionItem.fromMap(Map<String, dynamic>.from(map)))
        .toList();
    if (questions.isEmpty) {
      return year == '2026' ? _questions : const [];
    }
    return questions;
  } catch (_) {
    return year == '2026' ? _questions : const [];
  }
}

List<String> _generateSteps(String category, String question) {
  final lower = category.toLowerCase();
  if (lower.contains('pecahan')) {
    return [
      'Tuliskan kembali operasi pecahan pada soal.',
      'Samakan penyebut jika perlu atau ubah bentuk operasi.',
      'Hitung pembilang secara berurutan dan sederhanakan hasil.',
      'Periksa kembali jawaban dengan perkalian silang atau angka sederhana.',
    ];
  }
  if (lower.contains('geometri')) {
    return [
      'Tuliskan ukuran, bentuk, dan bagian yang diketahui.',
      'Gambarkan ulang hubungan antarbagian pada soal.',
      'Gunakan rumus yang sesuai dengan bentuk geometri.',
      'Hitung dengan teliti dan tuliskan satuan jawaban.',
    ];
  }
  if (lower.contains('perbandingan') || lower.contains('rata-rata')) {
    return [
      'Tuliskan semua informasi diketahui dalam bentuk tabel atau variabel.',
      'Ubahlah hubungan pada soal menjadi persamaan.',
      'Selesaikan persamaan untuk mencari nilai yang ditanyakan.',
      'Periksa kembali dengan memasukkan nilai ke soal.',
    ];
  }
  if (lower.contains('pencacahan') ||
      lower.contains('kombinatorika') ||
      lower.contains('peluang')) {
    return [
      'Tentukan pilihan yang tersedia pada setiap posisi.',
      'Kurangi pilihan untuk posisi berikutnya jika pengulangan tidak diperbolehkan.',
      'Kalikan atau jumlahkan pilihan sesuai aturan soal.',
      'Periksa apakah urutan pilihan perlu dibedakan.',
    ];
  }
  return [
    'Baca soal dan garis bawahi informasi penting.',
    'Tuliskan apa yang diketahui dan apa yang ditanyakan.',
    'Hubungkan informasi tersebut menjadi satu perhitungan sederhana.',
    'Selesaikan langkah demi langkah, lalu periksa kembali hasilnya.',
  ];
}

QuestionItem _questionFromParsedMap(Map<String, dynamic> map) {
  final options = (map['options'] is List)
      ? (map['options'] as List).map((value) => value.toString()).toList()
      : const <String>[];
  final steps = (map['steps'] is List)
      ? (map['steps'] as List).map((value) => value.toString()).toList()
      : null;
  final correctIndex = int.tryParse(map['correctIndex']?.toString() ?? '') ?? 0;
  final answer =
      map['answer']?.toString() ??
      (options.isNotEmpty && correctIndex < options.length
          ? options[correctIndex]
          : '');
  final category = map['category']?.toString() ?? 'Matematika';
  final question = map['question']?.toString() ?? '';
  final referenceSteps = (map['referenceSteps'] is List)
      ? (map['referenceSteps'] as List)
            .map((value) => value.toString())
            .toList()
      : null;
  return QuestionItem(
    number: int.tryParse(map['number']?.toString() ?? '') ?? 1,
    category: category,
    question: question,
    options: options,
    correctIndex: correctIndex,
    answer: answer,
    steps: steps ?? _generateSteps(category, question),
    reconstruction: map['reconstruction'] == true,
    visualType: map['visualType']?.toString(),
    youtubeUrl: map['youtubeUrl']?.toString(),
    youtubeTitle: map['youtubeTitle']?.toString(),
    referenceSteps: referenceSteps,
  );
}

List<QuestionItem> _parseUploadedText(String text) {
  try {
    final decoded = jsonDecode(text);
    if (decoded is List) {
      return decoded
          .whereType<Map>()
          .map((map) => _questionFromParsedMap(Map<String, dynamic>.from(map)))
          .toList();
    }
  } catch (_) {}

  final lines = text
      .replaceAll('\r\n', '\n')
      .split('\n')
      .map((line) => line.trim())
      .where((line) => line.isNotEmpty)
      .toList();
  final result = <QuestionItem>[];
  String? question;
  String category = 'Matematika';
  final options = <String>[];
  int correctIndex = 0;
  int number = 1;

  void saveCurrent() {
    final currentQuestion = question;
    if (currentQuestion == null) return;
    final finalOptions = options.length >= 2
        ? List<String>.from(options)
        : <String>['A', 'B', 'C', 'D'];
    result.add(
      QuestionItem(
        number: number,
        category: category,
        question: currentQuestion,
        options: finalOptions,
        correctIndex: correctIndex.clamp(0, finalOptions.length - 1),
        answer: finalOptions[correctIndex.clamp(0, finalOptions.length - 1)],
        steps: _generateSteps(category, currentQuestion),
      ),
    );
  }

  for (final line in lines) {
    final numberMatch = RegExp(r'^(\d+)[.)]\s*(.*)$').firstMatch(line);
    if (numberMatch != null) {
      if (question != null) saveCurrent();
      number = int.tryParse(numberMatch.group(1) ?? '') ?? number + 1;
      question = numberMatch.group(2)?.trim();
      options.clear();
      correctIndex = 0;
      continue;
    }
    final categoryMatch = RegExp(
      r'^kategori\s*[:=-]\s*(.*)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (categoryMatch != null) {
      category = categoryMatch.group(1)?.trim() ?? 'Matematika';
      continue;
    }
    final optionMatch = RegExp(
      r'^([A-D])[.)]\s*(.*)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (optionMatch != null) {
      options.add(optionMatch.group(2)?.trim() ?? '');
      continue;
    }
    final answerMatch = RegExp(
      r'^jawaban\s*[:=-]\s*([A-D]|\d+)$',
      caseSensitive: false,
    ).firstMatch(line);
    if (answerMatch != null) {
      final value = answerMatch.group(1)?.toUpperCase();
      if (value != null && RegExp(r'[A-D]').hasMatch(value)) {
        correctIndex = value.codeUnitAt(0) - 65;
      } else {
        final index = int.tryParse(value ?? '');
        if (index != null) correctIndex = index > 0 ? index - 1 : 0;
      }
      continue;
    }
  }
  if (question != null) saveCurrent();
  return result;
}

class AdminUploadScreen extends StatefulWidget {
  const AdminUploadScreen({super.key});

  @override
  State<AdminUploadScreen> createState() => _AdminUploadScreenState();
}

class _AdminUploadScreenState extends State<AdminUploadScreen> {
  String _year = '2023';
  bool _saving = false;
  String _message = '';
  final TextEditingController _textController = TextEditingController();

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  Future<void> _pickAndUpload() async {
    setState(() {
      _saving = true;
      _message = 'Memilih file dari perangkat...';
    });
    try {
      await file_picker.loadLibrary();
      final files = await file_picker.FilePicker.pickFiles(
        dialogTitle: 'Pilih file soal',
        type: file_picker.FileType.custom,
        allowedExtensions: const ['txt', 'json', 'pdf'],
      );
      if (!mounted) return;
      if (files.isEmpty) {
        setState(() {
          _saving = false;
          _message = 'Pemilihan file dibatalkan.';
        });
        return;
      }
      final file = files.single;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      String text;
      if ((file.extension ?? '').toLowerCase() == 'pdf') {
        setState(() => _message = 'Membaca teks dari PDF...');
        await pdf.loadLibrary();
        final document = pdf.PdfDocument(inputBytes: bytes);
        text = pdf.PdfTextExtractor(document).extractText();
        document.dispose();
      } else {
        setState(() => _message = 'Membaca file teks...');
        text = utf8.decode(bytes, allowMalformed: true);
      }
      _textController.text = text;
      await _processAndSave(text);
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _message =
            'File belum bisa dibuka: ${error.toString().replaceFirst('Exception: ', '')}';
      });
    }
  }

  Future<void> _processAndSave(String text) async {
    if (text.trim().isEmpty) {
      setState(() => _message = 'Tidak ada teks soal untuk diproses.');
      return;
    }
    setState(() => _saving = true);
    final questions = _parseUploadedText(text);
    if (questions.isEmpty) {
      setState(() {
        _saving = false;
        _message = 'Format tidak dikenali. Gunakan JSON atau format nomor soal dengan opsi A-D.';
      });
      return;
    }
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      'osn_questions_$_year',
      jsonEncode(questions.map((question) => question.toMap()).toList()),
    );
    if (!mounted) return;
    setState(() {
      _saving = false;
      _message =
          '${questions.length} soal berhasil diproses dan disimpan untuk OSN $_year.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 900;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF6757D9),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Row(
          children: [
            Icon(Icons.cloud_upload_rounded),
            SizedBox(width: 8),
            Text('Ruang Admin Ceria'),
          ],
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 980),
            child: isWide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: _buildForm()),
                      const SizedBox(width: 16),
                      Expanded(flex: 5, child: _buildGuide()),
                    ],
                  )
                : Column(
                    children: [
                      _buildForm(),
                      const SizedBox(height: 16),
                      _buildGuide(),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _buildForm() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: const [
          BoxShadow(
            color: Color(0x1A6757D9),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Simpan soal ke tahun',
            style: TextStyle(fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 8),
          DropdownButtonFormField<String>(
            initialValue: _year,
            items: const ['2023', '2024', '2025', '2026']
                .map(
                  (year) => DropdownMenuItem(
                    value: year,
                    child: Text('OSN SD $year'),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value != null) setState(() => _year = value);
            },
            decoration: const InputDecoration(border: OutlineInputBorder()),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: _saving ? null : _pickAndUpload,
            icon: const Icon(Icons.upload_file),
            label: Text(
              _saving ? 'Memproses...' : 'Pilih file .txt, .json, atau .pdf',
            ),
          ),
          const SizedBox(height: 14),
          const Text(
            'Atau tempel soal di sini',
            style: TextStyle(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _textController,
            minLines: 10,
            maxLines: 16,
            decoration: const InputDecoration(
              hintText:
                  '1. Pertanyaan...\nA. Pilihan 1\nB. Pilihan 2\nJawaban: B',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _saving
                ? null
                : () => _processAndSave(_textController.text),
            icon: const Icon(Icons.auto_awesome),
            label: const Text('Proses & buat langkah otomatis'),
          ),
          if (_message.isNotEmpty) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFEFEEFF),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(_message),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGuide() {
    const jsonExample = '''[
  {
    "number": 1,
    "category": "Geometri",
    "question": "Keliling persegi dengan sisi 5 cm adalah...",
    "options": ["10 cm", "15 cm", "20 cm", "25 cm"],
    "correctIndex": 2,
    "answer": "20 cm",
    "steps": [
      "Keliling persegi = 4 x sisi.",
      "Keliling = 4 x 5 = 20.",
      "Satuan jawaban adalah cm."
    ],
    "youtubeUrl": "https://www.youtube.com/watch?v=VIDEO_ID",
    "youtubeTitle": "Pembahasan keliling persegi",
    "referenceSteps": [
      "Gambar persegi dan tuliskan panjang sisi.",
      "Jumlahkan empat sisi atau kalikan sisi dengan 4.",
      "Tuliskan hasil beserta satuan cm."
    ]
  }
]''';
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1E1B4B),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Cara Upload Soal',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w900,
            ),
          ),
          SizedBox(height: 10),
          Text(
            '1. Pilih tahun penyimpanan.\n'
            '2. Upload file PDF teks, JSON, atau teks untuk mengambil soal.\n'
            '3. Sistem membuat langkah otomatis berdasarkan kategori.\n'
            '4. Tambahkan youtubeUrl, youtubeTitle, dan referenceSteps agar pembahasan sinkron.\n'
            '5. Kembali ke halaman awal dan pilih tahun untuk membuka soal.',
            style: TextStyle(color: Colors.white70, height: 1.55),
          ),
          SizedBox(height: 14),
          Text(
            'Contoh format JSON',
            style: TextStyle(color: Colors.amber, fontWeight: FontWeight.w900),
          ),
          SizedBox(height: 8),
          SelectableText(
            jsonExample,
            style: TextStyle(
              color: Colors.white,
              fontFamily: 'monospace',
              fontSize: 12,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class ReleasePage extends StatelessWidget {
  const ReleasePage({super.key});

  static const String version = '1.0.0';
  static const String apkUrl =
      'https://github.com/AgussalimTajuddin/OSN_SD/releases/latest/download/app-release.apk';

  Future<void> _openUrl(String url) async {
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      backgroundColor: const Color(0xFFF7FAFF),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2559),
        foregroundColor: Colors.white,
        title: const Text('Release'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 920),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF5B8DEF), Color(0xFF7C72E8)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white24,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: const Text(
                          'Versi $version',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Ayo Belajar OSN SD',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 28,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Bank latihan Matematika SD OSN dengan pembahasan bertahap.',
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 18),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          FilledButton.icon(
                            onPressed: () => _openUrl(apkUrl),
                            icon: const Icon(Icons.android),
                            label: const Text('Unduh APK'),
                            style: FilledButton.styleFrom(
                              backgroundColor: Colors.white,
                              foregroundColor: const Color(0xFF4F46E5),
                            ),
                          ),
                          OutlinedButton.icon(
                            onPressed: () => _openUrl(
                              'https://github.com/AgussalimTajuddin/OSN_SD/releases',
                            ),
                            icon: const Icon(Icons.open_in_new),
                            label: const Text('Lihat semua release'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: Colors.white,
                              side: const BorderSide(color: Colors.white54),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                GridView.count(
                  crossAxisCount: isWide ? 3 : 1,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: isWide ? 1.55 : 3.2,
                  children: const [
                    _ReleaseFeature(
                      icon: Icons.school,
                      title: 'Soal per tahun',
                      detail: 'Pilihan soal 2023 hingga 2026.',
                    ),
                    _ReleaseFeature(
                      icon: Icons.route,
                      title: 'Pembahasan bertahap',
                      detail: 'Belajar dari langkah-langkah penyelesaian.',
                    ),
                    _ReleaseFeature(
                      icon: Icons.upload_file,
                      title: 'Upload soal admin',
                      detail: 'Dukung JSON, teks, dan PDF.',
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Apa yang baru',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w900),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '- Rilis awal aplikasi pembelajaran OSN SD.\n'
                          '- Latihan pilihan ganda dan pembahasan interaktif.\n'
                          '- Unggah soal JSON, teks, atau PDF melalui halaman Admin.',
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ReleaseFeature extends StatelessWidget {
  final IconData icon;
  final String title;
  final String detail;

  const _ReleaseFeature({
    required this.icon,
    required this.title,
    required this.detail,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: const Color(0xFFEFEEFF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF4F46E5)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  Text(
                    detail,
                    style: const TextStyle(
                      color: Color(0xFF7A8099),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class YearSelectionScreen extends StatefulWidget {
  const YearSelectionScreen({super.key});

  @override
  State<YearSelectionScreen> createState() => _YearSelectionScreenState();
}

class _YearSelectionScreenState extends State<YearSelectionScreen> {
  final Map<String, int> _counts = {
    '2023': 0,
    '2024': 0,
    '2025': 0,
    '2026': _questions.length,
  };

  @override
  void initState() {
    super.initState();
    _loadCounts();
  }

  Future<void> _loadCounts() async {
    for (final year in const ['2023', '2024', '2025', '2026']) {
      final questions = await _loadYearQuestions(year);
      if (mounted) setState(() => _counts[year] = questions.length);
    }
  }

  Future<void> _openYear(String year) async {
    if (year == '2026') {
      if (!mounted) return;
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) =>
              LearningHome(year: year, questions: List.of(_questions)),
        ),
      );
      return;
    }
    final questions = await _loadYearQuestions(year);
    if (!mounted) return;
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => LearningHome(year: year, questions: questions),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWide = MediaQuery.sizeOf(context).width >= 760;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF5B8DEF), Color(0xFF7C72E8), Color(0xFFEF83A5)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 860),
                child: Column(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(22),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x33272556),
                            blurRadius: 16,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.emoji_events_rounded,
                        color: Color(0xFFFFB74D),
                        size: 44,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Ayo Belajar Matematika SD',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 27,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Pilih tahun soal Olimpiade Sains Nasional',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 28),
                    GridView.count(
                      crossAxisCount: isWide ? 2 : 1,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      childAspectRatio: isWide ? 2.5 : 3.2,
                      children: ['2023', '2024', '2025', '2026'].map((year) {
                        final count = _counts[year] ?? 0;
                        return Material(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          elevation: 5,
                          shadowColor: const Color(0x33272556),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () => _openYear(year),
                            child: Padding(
                              padding: const EdgeInsets.all(18),
                              child: Row(
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: year == '2026'
                                          ? const Color(0xFFFFF4CC)
                                          : const Color(0xFFEFEEFF),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Center(
                                      child: Text(
                                        year,
                                        style: const TextStyle(
                                          color: Color(0xFF4F46E5),
                                          fontSize: 17,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          'OSN SD $year',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                          ),
                                        ),
                                        Text(
                                          count == 0
                                              ? 'Belum ada soal'
                                              : '$count soal tersedia',
                                          style: const TextStyle(
                                            color: Color(0xFF7A8099),
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ReleasePage(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.new_releases_outlined),
                          label: const Text('Halaman Release'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const AdminUploadScreen(),
                              ),
                            );
                          },
                          icon: const Icon(Icons.admin_panel_settings),
                          label: const Text('Halaman Admin'),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.white,
                            side: const BorderSide(color: Colors.white54),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PracticeScreen extends StatefulWidget {
  final String year;
  final List<QuestionItem> questions;

  const PracticeScreen({
    super.key,
    required this.year,
    required this.questions,
  });

  @override
  State<PracticeScreen> createState() => _PracticeScreenState();
}

class _PracticeScreenState extends State<PracticeScreen> {
  final PageController _pageController = PageController();
  late final List<int?> _answers = List<int?>.filled(
    widget.questions.length,
    null,
  );
  int _current = 0;
  bool _submitted = false;

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int get _correctCount {
    var count = 0;
    for (var i = 0; i < widget.questions.length; i++) {
      if (_answers[i] == widget.questions[i].correctIndex) count++;
    }
    return count;
  }

  int get _score => widget.questions.isEmpty
      ? 0
      : ((_correctCount / widget.questions.length) * 100).round();

  int get _answered => _answers.where((answer) => answer != null).length;

  void _goTo(int index) {
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _submit() async {
    if (_answered < widget.questions.length) {
      final result = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Submit latihan?'),
          content: Text(
            'Masih ada ${widget.questions.length - _answered} soal yang belum dijawab.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Lanjut mengerjakan'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Tetap submit'),
            ),
          ],
        ),
      );
      if (result != true) return;
      if (!mounted) return;
    }

    setState(() => _submitted = true);
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Hasil Latihan'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircleAvatar(
              radius: 48,
              backgroundColor: const Color(0xFFEFEEFF),
              child: Text(
                '$_score',
                style: const TextStyle(
                  color: Color(0xFF4F46E5),
                  fontSize: 32,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              'Benar $_correctCount dari ${widget.questions.length} soal',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 6),
            Text(
              _score >= 80
                  ? 'Hebat! Penguasaanmu sudah sangat baik.'
                  : _score >= 60
                  ? 'Bagus. Perbanyak latihan pada soal yang salah.'
                  : 'Terus belajar. Baca kembali langkah pengerjaan.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Lihat pembahasan'),
          ),
        ],
      ),
    );
  }

  void _reset() {
    setState(() {
      for (var i = 0; i < _answers.length; i++) {
        _answers[i] = null;
      }
      _submitted = false;
      _current = 0;
    });
    _goTo(0);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2559),
        foregroundColor: Colors.white,
        title: Text('Latihan OSN SD ${widget.year}'),
        actions: [
          if (_submitted)
            IconButton(
              tooltip: 'Ulangi latihan',
              onPressed: _reset,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            color: Colors.white,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Soal ${_current + 1} dari ${widget.questions.length}',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: LinearProgressIndicator(
                          value: widget.questions.isEmpty
                              ? 0
                              : (_current + 1) / widget.questions.length,
                          minHeight: 7,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    'Terjawab $_answered',
                    style: const TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              itemCount: widget.questions.length,
              onPageChanged: (index) => setState(() => _current = index),
              itemBuilder: (context, index) {
                final question = widget.questions[index];
                final selected = _answers[index];
                return Scrollbar(
                  thumbVisibility: true,
                  child: SingleChildScrollView(
                    primary: true,
                    physics: const ClampingScrollPhysics(),
                    padding: EdgeInsets.all(
                      MediaQuery.sizeOf(context).width < 600 ? 16 : 28,
                    ),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 780),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            if (_submitted)
                              Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: selected == question.correctIndex
                                      ? const Color(0xFFEAF7EE)
                                      : const Color(0xFFFFEEEE),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Text(
                                  selected == question.correctIndex
                                      ? 'Jawabanmu benar'
                                      : 'Jawabanmu belum tepat',
                                  style: TextStyle(
                                    color: selected == question.correctIndex
                                        ? const Color(0xFF15803D)
                                        : const Color(0xFFC62828),
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            Container(
                              padding: const EdgeInsets.all(18),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Soal ${question.number} • ${question.category}',
                                    style: const TextStyle(
                                      color: Color(0xFF4F46E5),
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    question.question,
                                    style: const TextStyle(
                                      fontSize: 19,
                                      height: 1.45,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (question.visualType != null) ...[
                              const SizedBox(height: 16),
                              _QuestionVisual(type: question.visualType!),
                            ],
                            const SizedBox(height: 16),
                            ...List.generate(question.options.length, (option) {
                              final chosen = selected == option;
                              var color = chosen
                                  ? const Color(0xFF4F46E5)
                                  : const Color(0xFF4B5068);
                              if (_submitted &&
                                  option == question.correctIndex) {
                                color = const Color(0xFF15803D);
                              } else if (_submitted &&
                                  chosen &&
                                  option != question.correctIndex) {
                                color = const Color(0xFFC62828);
                              }
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: OutlinedButton(
                                  onPressed: _submitted
                                      ? null
                                      : () => setState(
                                          () => _answers[index] = option,
                                        ),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: color,
                                    backgroundColor: chosen
                                        ? color.withValues(alpha: 0.07)
                                        : Colors.white,
                                    side: BorderSide(
                                      color: color,
                                      width: chosen ? 2 : 1,
                                    ),
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                      horizontal: 14,
                                    ),
                                    alignment: Alignment.centerLeft,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Text(
                                        String.fromCharCode(65 + option),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(question.options[option]),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }),
                            if (_submitted) ...[
                              const SizedBox(height: 8),
                              Container(
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF1E1B4B),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Pembahasan singkat',
                                      style: TextStyle(
                                        color: Colors.amber,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      question.steps.join('\n\n'),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        height: 1.5,
                                      ),
                                    ),
                                    const SizedBox(height: 10),
                                    Text(
                                      'Jawaban: ${question.answer}',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w900,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _openYoutubeReference(question),
                                icon: const Icon(
                                  Icons.play_circle_fill,
                                  color: Color(0xFFE53935),
                                ),
                                label: Text(_youtubeReferenceTitle(question)),
                              ),
                            ],
                            const SizedBox(height: 18),
                            Row(
                              children: [
                                Expanded(
                                  child: OutlinedButton.icon(
                                    onPressed: index > 0
                                        ? () => _goTo(index - 1)
                                        : null,
                                    icon: const Icon(Icons.chevron_left),
                                    label: const Text('Sebelumnya'),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: index < widget.questions.length - 1
                                      ? FilledButton.icon(
                                          onPressed: () => _goTo(index + 1),
                                          icon: const Icon(Icons.chevron_right),
                                          iconAlignment: IconAlignment.end,
                                          label: const Text('Berikutnya'),
                                        )
                                      : FilledButton.icon(
                                          onPressed: _submit,
                                          icon: const Icon(Icons.send),
                                          label: Text(
                                            _submitted
                                                ? 'Submit lagi'
                                                : 'Submit latihan',
                                          ),
                                        ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

String _youtubeSearchUrl(QuestionItem question) {
  if (question.youtubeUrl != null && question.youtubeUrl!.trim().isNotEmpty) {
    return question.youtubeUrl!;
  }
  final keywords =
      'OSN SD 2026 soal ${question.number} ${question.category} ${question.question}'
          .replaceAll(RegExp(r'\.{3}$'), '')
          .trim();
  return 'https://www.youtube.com/results?search_query=${Uri.encodeComponent(keywords)}';
}

String _youtubeReferenceTitle(QuestionItem question) {
  if (question.youtubeTitle != null &&
      question.youtubeTitle!.trim().isNotEmpty) {
    return question.youtubeTitle!;
  }
  return 'Cari video pembahasan Soal ${question.number}';
}

Future<void> _openYoutubeReference(QuestionItem question) async {
  final uri = Uri.parse(_youtubeSearchUrl(question));
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

class QuestionItem {
  final int number;
  final String category;
  final String question;
  final List<String> options;
  final int correctIndex;
  final String answer;
  final List<String> steps;
  final bool reconstruction;
  final String? visualType;
  final String? youtubeUrl;
  final String? youtubeTitle;
  final List<String>? referenceSteps;

  const QuestionItem({
    required this.number,
    required this.category,
    required this.question,
    required this.options,
    required this.correctIndex,
    required this.answer,
    required this.steps,
    this.reconstruction = false,
    this.visualType,
    this.youtubeUrl,
    this.youtubeTitle,
    this.referenceSteps,
  });

  factory QuestionItem.fromMap(Map<String, dynamic> map) =>
      _questionFromParsedMap(map);

  Map<String, dynamic> toMap() => {
    'number': number,
    'category': category,
    'question': question,
    'options': options,
    'correctIndex': correctIndex,
    'answer': answer,
    'steps': steps,
    'reconstruction': reconstruction,
    'visualType': visualType,
    'youtubeUrl': youtubeUrl,
    'youtubeTitle': youtubeTitle,
    'referenceSteps': referenceSteps,
  };
}

const _questions = <QuestionItem>[
  QuestionItem(
    number: 1,
    category: 'Bilangan',
    question: 'Jumlah semua bilangan 3 angka yang tersusun dari angka 1, 2, dan 3 tanpa pengulangan adalah...',
    options: ['1322', '1332', '1233', '999'],
    correctIndex: 1,
    answer: '1332',
    steps: [
      'Ada 6 susunan: 123, 132, 213, 231, 312, 321.',
      'Setiap angka muncul 2 kali pada tempat ratusan, puluhan, dan satuan.',
      'Hitung: 100 x 2 x 6 + 10 x 2 x 6 + 2 x 6 = 1332.',
    ],
  ),
  QuestionItem(
    number: 2,
    category: 'Perbandingan',
    question: 'Perbandingan kelereng Andi dan Budi adalah 3 : 5. Setelah Budi memberi 12 kelereng kepada Andi, jumlah mereka sama. Total kelereng adalah...',
    options: ['72', '96', '120', '144'],
    correctIndex: 1,
    answer: '96',
    steps: [
      'Misalkan Andi = 3t dan Budi = 5t.',
      'Setelah ditukar: 5t - 12 = 3t + 12.',
      '2t = 24, jadi t = 12.',
      'Total = 8 x 12 = 96.',
    ],
  ),
  QuestionItem(
    number: 3,
    category: 'Pola Bilangan',
    question: 'Pada barisan 123456789101112..., digit ke-2026 adalah...',
    options: ['6', '7', '1', '2'],
    correctIndex: 1,
    answer: '7',
    steps: [
      'Bilangan 1 sampai 9 memakai 9 digit.',
      'Bilangan 10 sampai 99 memakai 180 digit.',
      'Sisa = 2026 - 189 = 1837 digit untuk angka 3 digit.',
      '1837 paling dekat menghasilkan angka 712; digit pertamanya adalah 7.',
    ],
  ),
  QuestionItem(
    number: 4,
    category: 'Geometri',
    visualType: 'plus_squares',
    question: 'Lima persegi identik berbentuk tanda +, luas tiap persegi 36. Keliling gabungan adalah...',
    options: ['60', '72', '84', '96'],
    correctIndex: 1,
    answer: '72',
    steps: [
      'Luas persegi = 36, sehingga sisi = 6.',
      'Bangun + memiliki 12 sisi luar persegi.',
      'Keliling = 12 x 6 = 72.',
    ],
  ),
  QuestionItem(
    number: 5,
    category: 'Logika',
    question: 'Minimal langkah menukar dua huruf bersebelahan untuk mengubah KELAPA menjadi KEPALA adalah...',
    options: ['2', '3', '4', '5'],
    correctIndex: 1,
    answer: '3 langkah',
    steps: [
      'KELAPA -> KEALPA: tukar L dan A.',
      'KEALPA -> KEAPLA: tukar L dan P.',
      'KEAPLA -> KEPALA: tukar P dan L.',
    ],
  ),
  QuestionItem(
    number: 6,
    category: 'Digit',
    question: 'Angka 2 dicetak berapa kali pada nomor 2026 sampai 2125?',
    options: ['100', '110', '120', '125'],
    correctIndex: 2,
    answer: '120 kali',
    steps: [
      'Sebagai angka ribuan: 100 kali.',
      'Sebagai puluhan: 10 kali.',
      'Sebagai satuan: 10 kali.',
      'Total = 100 + 10 + 10 = 120.',
    ],
  ),
  QuestionItem(
    number: 7,
    category: 'Kombinatorika',
    question: '10 donat dibagikan kepada Ali, Budi, dan Carissa. Setiap anak mendapat minimal 1. Banyak cara adalah...',
    options: ['36', '45', '55', '66'],
    correctIndex: 0,
    answer: '36 cara',
    steps: [
      'Berikan 1 donat dahulu kepada setiap anak.',
      'Sisa 7 donat dapat dibagi bertiga.',
      'Gunakan bintang dan pembatas: C(9, 2) = 36.',
    ],
  ),
  QuestionItem(
    number: 8,
    category: 'Geometri',
    visualType: 'three_circles',
    question: 'Dua lingkaran berjari-jari 9 menyinggung garis datar dan lingkaran kecil di antara keduanya. Jari-jari lingkaran kecil adalah...',
    options: ['9/4', '9/2', '9/3', '9'],
    correctIndex: 0,
    answer: '9/4',
    steps: [
      'Gunakan jarak pusat lingkaran besar ke garis = 9.',
      'Gunakan jarak pusat lingkaran kecil ke garis = r.',
      'Rumus untuk dua lingkaran besar sama: 1/sqrt(r) = 2/sqrt(9).',
      'Diperoleh r = 9/4.',
    ],
  ),
  QuestionItem(
    number: 9,
    category: 'Geometri',
    visualType: 'rectangle_pqr',
    question: 'Persegi panjang luas 240 cm2. Dengan pembagian AP:PB=1:2, DR:RC=1:3, dan BQ:QC=1:1, luas segitiga PQR adalah...',
    options: ['85 cm2', '155 cm2', '120 cm2', '75 cm2'],
    correctIndex: 0,
    answer: '85 cm2',
    steps: [
      'Bagi persegi panjang menjadi persegi-persegi kecil yang sesuai perbandingan.',
      'Luas tiga segitiga di luar PQR adalah 31 satuan.',
      'Luas satu satuan = 240/48 = 5 cm2.',
      'Luas PQR = 240 - 31 x 5 = 85 cm2.',
    ],
  ),
  QuestionItem(
    number: 10,
    category: 'KPK',
    question: 'A dan B adalah dua bilangan prima berbeda. C adalah KPK dari 4B, 5A, dan 18. Nilai C terkecil adalah...',
    options: ['180', '360', '540', '900'],
    correctIndex: 0,
    answer: '180',
    steps: [
      '4B harus menambah faktor 2 saja.',
      '5A harus menambah faktor 5 saja.',
      '18 = 2 x 3 x 3.',
      'KPK minimum = 4 x 5 x 9 = 180.',
    ],
  ),
  QuestionItem(
    number: 11,
    category: 'Aritmetika',
    question: 'Ibu membeli 4 kg apel Rp25.000/kg dan 3 kg jeruk Rp18.000/kg, lalu membayar Rp200.000. Kembalian adalah...',
    options: ['Rp46.000', 'Rp54.000', 'Rp56.000', 'Rp44.000'],
    correctIndex: 0,
    answer: 'Rp46.000',
    steps: [
      'Harga apel = 4 x 25.000 = 100.000.',
      'Harga jeruk = 3 x 18.000 = 54.000.',
      'Total belanja = 154.000.',
      'Kembalian = 200.000 - 154.000 = 46.000.',
    ],
  ),
  QuestionItem(
    number: 12,
    category: 'Perbandingan',
    question:
        'A = 1/2 B dan B = 1/4 C. Berapa tuangan gelas A untuk memenuhi C?',
    options: ['4', '6', '8', '10'],
    correctIndex: 2,
    answer: '8 tuangan',
    steps: [
      'B = 1/4 C berarti C = 4B.',
      'A = 1/2 B berarti B = 2A.',
      'C = 4 x 2A = 8A.',
    ],
  ),
  QuestionItem(
    number: 13,
    category: 'Kombinatorika',
    question:
        'Ada 4 baju, 3 celana, dan 2 sepatu. Banyak setelan berbeda adalah...',
    options: ['9', '12', '24', '48'],
    correctIndex: 2,
    answer: '24 setelan',
    steps: [
      'Pilih baju: 4 cara.',
      'Pilih celana: 3 cara.',
      'Pilih sepatu: 2 cara.',
      'Total = 4 x 3 x 2 = 24.',
    ],
  ),
  QuestionItem(
    number: 14,
    category: 'Geometri',
    visualType: 'bumerang',
    question: 'Tiga segitiga siku-siku identik membentuk lubang segitiga sama sisi. Keliling minimum bumerang jika semua sisi bilangan asli adalah...',
    options: ['24', '30', '36', '48'],
    correctIndex: 2,
    answer: '36',
    steps: [
      'Segitiga siku-siku dengan sisi asli terkecil adalah 3, 4, 5.',
      'Keliling satu segitiga = 3 + 4 + 5 = 12.',
      'Pada susunan tersebut keliling bumerang = 3 x 12 = 36.',
    ],
  ),
  QuestionItem(
    number: 15,
    category: 'Digit Terakhir',
    question: 'Angka satuan dari 7 x 77 x 777 x 7777 x ... x 7777777 adalah...',
    options: ['1', '3', '7', '9'],
    correctIndex: 1,
    answer: '3',
    steps: [
      'Ambil angka satuan tiap faktor: semua adalah 7.',
      'Ada 7 faktor.',
      '7 pangkat 7 angka satuannya sama dengan 7 pangkat 3, yaitu 3.',
    ],
  ),
  QuestionItem(
    number: 16,
    category: 'Pecahan',
    question: 'Hasil (4/6 + 3/6) x (4/6 - 3/6) x (16/36 + 9/36) adalah...',
    options: ['175/1296', '175/108', '81/1296', '256/1296'],
    correctIndex: 0,
    answer: '175/1296',
    steps: [
      'Gunakan (x+y)(x-y)=x2-y2.',
      'Hasil dua kurung pertama = 16/36 - 9/36.',
      'Kalikan dengan 16/36 + 9/36.',
      'Diperoleh (256 - 81)/1296 = 175/1296.',
    ],
  ),
  QuestionItem(
    number: 17,
    category: 'Rata-rata',
    question: 'Nilai rata-rata 25 siswa 80. Setelah 2 siswa remedial ditambah, rata-rata menjadi 78. Siswa pertama 6 poin lebih tinggi dari siswa kedua. Nilai siswa pertama adalah...',
    options: ['50', '56', '62', '68'],
    correctIndex: 1,
    answer: '56',
    steps: [
      'Misalkan nilai pertama = x, kedua = x - 6.',
      '(25 x 80 + x + x - 6)/27 = 78.',
      '2x + 1994 = 2106.',
      'x = 56.',
    ],
  ),
  QuestionItem(
    number: 18,
    category: 'Kubus',
    question: 'Balok 8 x 6 x 5 kubus dicat seluruh permukaan, lalu dibongkar. Selisih kubus tidak bercat dan kubus tepat bercat 2 sisi adalah...',
    options: ['20', '52', '72', '92'],
    correctIndex: 0,
    answer: '20',
    steps: [
      'Kubus tanpa cat = (8-2)(6-2)(5-2) = 72.',
      'Kubus bercat tepat 2 sisi = 4[(8-2)+(6-2)+(5-2)] = 52.',
      'Selisih = 72 - 52 = 20.',
    ],
  ),
  QuestionItem(
    number: 19,
    category: 'Pecahan',
    question: 'Uang dibagi tiga orang. Orang pertama mendapat 1/3, orang kedua mendapat 1/4 dari sisa, orang ketiga mendapat Rp240.000. Total uang mula-mula adalah...',
    options: ['Rp360.000', 'Rp480.000', 'Rp600.000', 'Rp720.000'],
    correctIndex: 1,
    answer: 'Rp480.000',
    steps: [
      'Misalkan total = 12t.',
      'Orang pertama mendapat 4t, sisa 8t.',
      'Orang kedua mendapat 2t, sisa 6t.',
      '6t = 240.000, sehingga 12t = 480.000.',
    ],
  ),
  QuestionItem(
    number: 20,
    category: 'Bilangan',
    question: 'Bilangan habis dibagi 3 dan dikurangi 2 habis dibagi 4. Bilangan terbesar di bawah 4000 adalah...',
    options: ['3990', '3996', '3988', '3978'],
    correctIndex: 0,
    answer: '3990',
    steps: [
      'Bilangan harus kelipatan 3 dan genap.',
      'Pastikan bilangan dikurangi 2 habis dibagi 4.',
      '3996 dikurangi 2 tidak habis dibagi 4.',
      '3990 dikurangi 2 = 3988, jadi memenuhi.',
    ],
  ),
  QuestionItem(
    number: 21,
    category: 'Peluang',
    question: 'Empat anak berebut medali emas, perak, dan perunggu. Adi harus lebih cepat daripada Budi. Banyak susunan adalah...',
    options: ['12', '18', '24', '30'],
    correctIndex: 0,
    answer: '12 susunan',
    steps: [
      'Ada 24 susunan awal untuk memilih 3 dari 4 anak.',
      'Setengahnya memenuhi Adi lebih cepat daripada Budi.',
      'Tetapi susunan Adi juara 1, 2, atau 3 dapat dihitung langsung.',
      'Total = 6 + 4 + 2 = 12.',
    ],
  ),
  QuestionItem(
    number: 22,
    category: 'Pencacahan',
    question: 'Banyak password 3 digit dari angka 0 sampai 9 tanpa pengulangan adalah...',
    options: ['720', '810', '900', '1000'],
    correctIndex: 0,
    answer: '720',
    steps: [
      'Digit pertama: 10 pilihan.',
      'Digit kedua: 9 pilihan.',
      'Digit ketiga: 8 pilihan.',
      'Total = 10 x 9 x 8 = 720.',
    ],
  ),
  QuestionItem(
    number: 23,
    category: 'Kecepatan',
    question: 'Bak 120 liter diisi selang 20 liter/menit dan 25 liter/menit bersamaan. Waktu paling sedikit adalah...',
    options: [
      '2 menit 20 detik',
      '2 menit 40 detik',
      '3 menit',
      '3 menit 20 detik',
    ],
    correctIndex: 1,
    answer: '2 menit 40 detik',
    steps: [
      'Gabungan debit = 20 + 25 = 45 liter/menit.',
      'Waktu = 120/45 = 8/3 menit.',
      '8/3 menit = 2 menit 40 detik.',
    ],
  ),
  QuestionItem(
    number: 24,
    category: 'Kecepatan Produksi',
    question: '241.560 buku dicetak dengan kecepatan 11 buku/jam. Waktu yang dibutuhkan adalah...',
    options: ['21.960 jam', '21.690 jam', '22.960 jam', '21.960 menit'],
    correctIndex: 0,
    answer: '21.960 jam',
    reconstruction: true,
    steps: [
      'Waktu = target produksi dibagi kecepatan.',
      '241.560 dibagi 11.',
      'Hasilnya adalah 21.960 jam.',
    ],
  ),
  QuestionItem(
    number: 25,
    category: 'Pecahan',
    question: 'Hasil penjumlahan 3/5 + 1/3 + 5/9 adalah...',
    options: ['67/45', '60/45', '57/45', '27/45'],
    correctIndex: 0,
    answer: '67/45',
    reconstruction: true,
    steps: [
      'Samakan penyebut menjadi 45.',
      '3/5 = 27/45; 1/3 = 15/45; 5/9 = 25/45.',
      'Jumlahkan pembilang: 27 + 15 + 25 = 67.',
      'Hasil = 67/45.',
    ],
  ),
  QuestionItem(
    number: 26,
    category: 'Modulus',
    question: 'Banyak bilangan asli n di bawah 2500 yang dua digit terakhir n pangkat tiga adalah 44 adalah...',
    options: ['25', '50', '100', '4'],
    correctIndex: 1,
    answer: '50',
    reconstruction: true,
    steps: [
      'n pangkat 3 harus bersisa 44 jika dibagi 100.',
      'Bilangan n dapat berakhir 14 atau 64.',
      'Untuk akhir 14 ada 25 bilangan sampai di bawah 2500.',
      'Untuk akhir 64 juga ada 25, jadi total 50.',
    ],
  ),
  QuestionItem(
    number: 27,
    category: 'Pembagian',
    question:
        'Bilangan tiga angka yang dikalikan 9 menghasilkan 3186 adalah...',
    options: ['354', '454', '544', '356'],
    correctIndex: 0,
    answer: '354',
    reconstruction: true,
    steps: [
      'Gunakan pembagian untuk membatalkan perkalian 9.',
      '3186 dibagi 9 = 354.',
      'Cek kembali: 354 x 9 = 3186.',
      'Jadi kotak kosong diisi angka 354.',
    ],
  ),
  QuestionItem(
    number: 28,
    category: 'Waktu Tempuh',
    question: 'Perjalanan pulang-pergi A-B dengan jalan mendatar 24 km, naik 18 km, turun 18 km. Kecepatan mendatar 40 km/jam, naik 36, turun 46. Total waktu adalah...',
    options: [
      'Sekitar 179 menit',
      'Sekitar 180 menit',
      'Sekitar 343 menit',
      'Sekitar 115 menit',
    ],
    correctIndex: 0,
    answer: 'Sekitar 179 menit',
    reconstruction: true,
    steps: [
      'Hitung waktu pergi: 24/40 + 18/36 + 18/46.',
      'Hitung waktu pulang dengan arah jalan yang terbalik.',
      'Jumlahkan semua bagian jarak dengan kecepatannya.',
      'Hasil adalah 343/115 jam, sekitar 179 menit.',
    ],
  ),
  QuestionItem(
    number: 29,
    category: 'Gaji',
    question: 'Pekerjaan pertama 10 hari, 10 jam/hari, istirahat 6 jam/hari, gaji Rp2.000.000. Proyek kedua 15 hari dengan istirahat 4 jam/hari. Gaji adalah...',
    options: ['Rp3.000.000', 'Rp4.500.000', 'Rp5.000.000', 'Rp6.000.000'],
    correctIndex: 1,
    answer: 'Rp4.500.000',
    reconstruction: true,
    steps: [
      'Asumsi gaji dihitung dari jam kerja efektif.',
      'Jam efektif pertama = 10 - 6 = 4 per hari.',
      'Gaji per jam efektif = 2.000.000 / 40 = 50.000.',
      'Gaji kedua = 50.000 x 15 x (10 - 4) = 4.500.000.',
    ],
  ),
  QuestionItem(
    number: 30,
    category: 'Pencacahan',
    question: 'Dari huruf A, B, C, D dibuat kata 3 huruf tanpa pengulangan. Banyak kata adalah...',
    options: ['12', '24', '64', '256'],
    correctIndex: 1,
    answer: '24 kata',
    steps: [
      'Huruf pertama: 4 pilihan.',
      'Huruf kedua: 3 pilihan.',
      'Huruf ketiga: 2 pilihan.',
      'Total = 4 x 3 x 2 = 24.',
    ],
  ),
];

class LearningHome extends StatefulWidget {
  final String year;
  final List<QuestionItem> questions;

  const LearningHome({super.key, required this.year, required this.questions});

  @override
  State<LearningHome> createState() => _LearningHomeState();
}

class _LearningHomeState extends State<LearningHome> {
  int _selected = 0;
  int _selectedAnswer = -1;
  int _visibleStep = 0;
  bool _showAnswer = false;
  String _search = '';
  String _category = 'Semua';

  List<QuestionItem> get _filtered {
    return widget.questions.where((q) {
      final matchesCategory = _category == 'Semua' || q.category == _category;
      final matchesSearch =
          _search.isEmpty ||
          q.question.toLowerCase().contains(_search.toLowerCase()) ||
          q.number.toString().contains(_search);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  void _openQuestion(int index) {
    setState(() {
      _selected = index;
      _selectedAnswer = -1;
      _visibleStep = 0;
      _showAnswer = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (widget.questions.isEmpty) {
      return Scaffold(
        appBar: AppBar(
          backgroundColor: const Color(0xFF2B2559),
          foregroundColor: Colors.white,
          title: Text('OSN SD ${widget.year}'),
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.upload_file,
                  size: 52,
                  color: Color(0xFF4F46E5),
                ),
                const SizedBox(height: 14),
                Text(
                  'Belum ada soal OSN ${widget.year}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Masuk ke halaman Admin untuk mengunggah soal JSON atau teks.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 18),
                FilledButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const AdminUploadScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.admin_panel_settings),
                  label: const Text('Buka halaman Admin'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final question = widget.questions[_selected];
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFF2B2559),
        foregroundColor: Colors.white,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ayo Belajar OSN SD',
              style: TextStyle(fontWeight: FontWeight.w800),
            ),
            Text(
              'Matematika • OSK ${widget.year}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Mulai latihan',
            onPressed: () {
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => PracticeScreen(
                    year: widget.year,
                    questions: widget.questions,
                  ),
                ),
              );
            },
            icon: const Icon(Icons.quiz_outlined),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text('Soal ${_selected + 1}/${widget.questions.length}'),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;
          if (!isWide) {
            return _QuestionView(
              question: question,
              selectedAnswer: _selectedAnswer,
              visibleStep: _visibleStep,
              showAnswer: _showAnswer,
              onAnswer: (value) => setState(() => _selectedAnswer = value),
              onNextStep: () => setState(() {
                if (_visibleStep < question.steps.length) _visibleStep++;
                if (_visibleStep == question.steps.length) _showAnswer = true;
              }),
              onReset: () => setState(() {
                _selectedAnswer = -1;
                _visibleStep = 0;
                _showAnswer = false;
              }),
              onOpenList: () => _showMobileList(context),
              onPrevious: _selected > 0
                  ? () => _openQuestion(_selected - 1)
                  : null,
              onNext: _selected < widget.questions.length - 1
                  ? () => _openQuestion(_selected + 1)
                  : null,
            );
          }
          return Row(
            children: [
              SizedBox(
                width: 330,
                child: _QuestionList(
                  questions: _filtered,
                  selected: _selected,
                  search: _search,
                  category: _category,
                  onSearch: (value) => setState(() => _search = value),
                  onCategory: (value) => setState(() => _category = value),
                  onSelect: (question) => _openQuestion(question.number - 1),
                ),
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: _QuestionView(
                  question: question,
                  selectedAnswer: _selectedAnswer,
                  visibleStep: _visibleStep,
                  showAnswer: _showAnswer,
                  onAnswer: (value) => setState(() => _selectedAnswer = value),
                  onNextStep: () => setState(() {
                    if (_visibleStep < question.steps.length) _visibleStep++;
                    if (_visibleStep == question.steps.length) {
                      _showAnswer = true;
                    }
                  }),
                  onReset: () => setState(() {
                    _selectedAnswer = -1;
                    _visibleStep = 0;
                    _showAnswer = false;
                  }),
                  onPrevious: _selected > 0
                      ? () => _openQuestion(_selected - 1)
                      : null,
                  onNext: _selected < widget.questions.length - 1
                      ? () => _openQuestion(_selected + 1)
                      : null,
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showMobileList(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => SafeArea(
        child: FractionallySizedBox(
          heightFactor: 0.82,
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: _QuestionList(
              questions: _filtered,
              selected: _selected,
              search: _search,
              category: _category,
              onSearch: (value) => setState(() => _search = value),
              onCategory: (value) => setState(() => _category = value),
              onSelect: (question) {
                Navigator.pop(context);
                _openQuestion(question.number - 1);
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _QuestionList extends StatelessWidget {
  final List<QuestionItem> questions;
  final int selected;
  final String search;
  final String category;
  final ValueChanged<String> onSearch;
  final ValueChanged<String> onCategory;
  final ValueChanged<QuestionItem> onSelect;

  const _QuestionList({
    required this.questions,
    required this.selected,
    required this.search,
    required this.category,
    required this.onSearch,
    required this.onCategory,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final categories = [
      'Semua',
      'Bilangan',
      'Geometri',
      'Pecahan',
      'Pencacahan',
      'Perbandingan',
    ];
    return Container(
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              onChanged: onSearch,
              decoration: InputDecoration(
                hintText: 'Cari soal atau nomor',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: const Color(0xFFF5F7FB),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 44,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              children: categories.map((item) {
                final active = item == category;
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: ChoiceChip(
                    label: Text(item),
                    selected: active,
                    onSelected: (_) => onCategory(item),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            child: questions.isEmpty
                ? const Center(child: Text('Soal tidak ditemukan'))
                : ListView.separated(
                    padding: const EdgeInsets.all(12),
                    itemCount: questions.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (_, index) {
                      final q = questions[index];
                      final active = q.number - 1 == selected;
                      return Material(
                        color: active
                            ? const Color(0xFFEFEEFF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => onSelect(q),
                          child: Padding(
                            padding: const EdgeInsets.all(12),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 18,
                                  backgroundColor: active
                                      ? const Color(0xFF4F46E5)
                                      : const Color(0xFFE7E9F3),
                                  foregroundColor: active
                                      ? Colors.white
                                      : const Color(0xFF4B5068),
                                  child: Text('${q.number}'),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        q.category,
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: Color(0xFF6B7280),
                                        ),
                                      ),
                                      Text(
                                        q.question,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}

String _reasoningGuide(QuestionItem question) {
  final category = question.category.toLowerCase();
  if (category.contains('pecahan')) {
    return 'Baca soal dari operasi paling sederhana. Samakan penyebut hanya jika menambah atau mengurangi pecahan. Jika ada perkalian atau pembagian, ubah bentuknya, lalu sederhanakan pada langkah akhir. Periksa kembali jawaban dengan perkalian silang atau angka desimal sederhana.';
  }
  if (category.contains('geometri')) {
    return 'Tuliskan dulu bagian yang diketahui: ukuran sisi, luas, keliling, atau jari-jari. Gambarkan ulang soal agar hubungan antarbagian terlihat. Gunakan rumus yang sesuai, lalu tuliskan satuan jawaban. Bandingkan hasil dengan ukuran bangun agar tidak terbalik terlalu besar atau kecil.';
  }
  if (category.contains('bilangan') ||
      category.contains('digit') ||
      category.contains('modulus')) {
    return 'Pisahkan bilangan menurut nilai tempat atau pola yang diminta. Tuliskan informasi satu per satu, kemudian gunakan pola berulang untuk menghemat perhitungan. Periksa kembali digit satuan atau dua digit terakhir karena kesalahan kecil pada posisi sering mengubah jawaban.';
  }
  if (category.contains('perbandingan')) {
    return 'Ubah perbandingan menjadi bentuk yang sama, misalnya 3t dan 5t. Tentukan variabel untuk bagian yang belum diketahui, tuliskan perubahan pada soal, lalu buat persamaan. Setelah t atau satu bagian ditemukan, jangan lupa menjawab yang ditanyakan, bukan hanya variabelnya.';
  }
  if (category.contains('kombinatorika') || category.contains('pencacahan')) {
    return 'Tentukan pilihan untuk setiap posisi secara berurutan. Setiap posisi yang dipilih mengurangi pilihan berikutnya jika tidak boleh berulang. Kalikan banyak pilihan untuk setiap posisi, tetapi bagi atau kurangi susunan jika soal tidak membedakan urutan.';
  }
  if (category.contains('rata-rata')) {
    return 'Gunakan rumus jumlah data = rata-rata dikali banyak data. Masukkan semua siswa atau data lama dan baru ke dalam satu persamaan. Jika ada hubungan nilai pertama dan kedua, misalnya selisih 6, nyatakan nilai kedua menggunakan variabel yang sama.';
  }
  if (category.contains('kubus')) {
    return 'Bedakan tiga jenis kubus: tidak terkena cat, terkena satu sisi, terkena dua sisi, dan terkena tiga sisi. Untuk bagian dalam, kurangi 1 satuan pada setiap sisi. Untuk rusuk, kurangi 2 pada ujung-ujung dan hitung semua rusuk yang tidak berpotongan.';
  }
  if (category.contains('waktu') || category.contains('kecepatan')) {
    return 'Gunakan satuan yang sama pada semua bagian. Waktu dihitung dari jarak dibagi kecepatan, bukan kecepatan dibagi jarak. Jika ada jalan naik atau turun, perhatikan perubahan kecepatan dan jumlahkan waktu setiap bagian.';
  }
  return 'Tulis apa yang diketahui, apa yang ditanyakan, dan hubungan kedua bagian itu. Ubahlah soal cerita menjadi persamaan atau gambar sederhana. Selesaikan perhitungan langkah demi langkah, lalu lakukan pengecekan terakhir agar jawaban masuk akal.';
}

class _QuestionView extends StatelessWidget {
  final QuestionItem question;
  final int selectedAnswer;
  final int visibleStep;
  final bool showAnswer;
  final ValueChanged<int> onAnswer;
  final VoidCallback onNextStep;
  final VoidCallback onReset;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;
  final VoidCallback? onOpenList;

  const _QuestionView({
    required this.question,
    required this.selectedAnswer,
    required this.visibleStep,
    required this.showAnswer,
    required this.onAnswer,
    required this.onNextStep,
    required this.onReset,
    this.onPrevious,
    this.onNext,
    this.onOpenList,
  });

  @override
  Widget build(BuildContext context) {
    final correct = selectedAnswer == question.correctIndex;
    final guide = _reasoningGuide(question);
    return Scrollbar(
      thumbVisibility: true,
      child: SingleChildScrollView(
        primary: true,
        physics: const ClampingScrollPhysics(),
        padding: EdgeInsets.all(
          MediaQuery.sizeOf(context).width < 600 ? 16 : 28,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (onOpenList != null)
                  Align(
                    alignment: Alignment.centerLeft,
                    child: OutlinedButton.icon(
                      onPressed: onOpenList,
                      icon: const Icon(Icons.list),
                      label: const Text('Daftar soal'),
                    ),
                  ),
                if (onOpenList != null) const SizedBox(height: 12),
                if (question.reconstruction)
                  Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF4CC),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text(
                      'Soal bagian rekonstruksi; redaksi atau angka perlu diperiksa kembali.',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x16000000),
                        blurRadius: 16,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFEEFF),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          'Soal ${question.number} • ${question.category}',
                          style: const TextStyle(
                            color: Color(0xFF4F46E5),
                            fontWeight: FontWeight.w800,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        question.question,
                        style: const TextStyle(
                          fontSize: 20,
                          height: 1.45,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
                if (question.visualType != null)
                  _QuestionVisual(type: question.visualType!),
                const SizedBox(height: 18),
                const Text(
                  'Pilih jawaban',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                ...List.generate(question.options.length, (index) {
                  final chosen = selectedAnswer == index;
                  final revealCorrect =
                      showAnswer && index == question.correctIndex;
                  final revealWrong =
                      chosen && showAnswer && index != question.correctIndex;
                  final color = revealCorrect
                      ? const Color(0xFF15803D)
                      : revealWrong
                      ? const Color(0xFFC62828)
                      : chosen
                      ? const Color(0xFF4F46E5)
                      : const Color(0xFF4B5068);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: OutlinedButton(
                      onPressed: () => onAnswer(index),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: color,
                        side: BorderSide(
                          color: color,
                          width: chosen || revealCorrect ? 2 : 1,
                        ),
                        backgroundColor: chosen
                            ? color.withValues(alpha: 0.07)
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 14,
                        ),
                        alignment: Alignment.centerLeft,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Row(
                        children: [
                          Text(
                            String.fromCharCode(65 + index),
                            style: const TextStyle(fontWeight: FontWeight.w900),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              question.options[index],
                              style: const TextStyle(fontSize: 15),
                            ),
                          ),
                          if (revealCorrect)
                            const Icon(Icons.check_circle, size: 20),
                          if (revealWrong) const Icon(Icons.cancel, size: 20),
                        ],
                      ),
                    ),
                  );
                }),
                if (selectedAnswer >= 0)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: correct
                          ? const Color(0xFFEAF7EE)
                          : const Color(0xFFFFEEEE),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      correct
                          ? 'Benar! Kamu hebat.'
                          : 'Belum tepat. Ikuti langkah sederhana di bawah.',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        color: correct
                            ? const Color(0xFF15803D)
                            : const Color(0xFFC62828),
                      ),
                    ),
                  ),
                const SizedBox(height: 18),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E1B4B),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Row(
                        children: [
                          Icon(
                            Icons.auto_awesome,
                            color: Colors.amber,
                            size: 20,
                          ),
                          SizedBox(width: 8),
                          Text(
                            'Langkah Pengerjaan',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (visibleStep == 0)
                        const Text(
                          'Tekan tombol mulai untuk membuka langkah satu per satu.',
                          style: TextStyle(color: Colors.white70),
                        ),
                      ...List.generate(visibleStep, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              CircleAvatar(
                                radius: 13,
                                backgroundColor: Colors.amber,
                                child: Text(
                                  '${index + 1}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  question.steps[index],
                                  style: const TextStyle(
                                    color: Colors.white,
                                    height: 1.45,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                      if (visibleStep == question.steps.length)
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.emoji_events,
                                color: Color(0xFFF59E0B),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Jawaban: ${question.answer}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      if (visibleStep > 0)
                        Container(
                          margin: const EdgeInsets.only(top: 12),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFF312E81),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.12),
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Cara berpikir siswa',
                                style: TextStyle(
                                  color: Colors.amber,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                guide,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  height: 1.55,
                                ),
                              ),
                            ],
                          ),
                        ),
                      Container(
                        margin: const EdgeInsets.only(top: 12),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const Icon(
                                  Icons.play_circle_fill,
                                  color: Color(0xFFE53935),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Referensi Video: ${_youtubeReferenceTitle(question)}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Langkah di bawah disusun mengikuti urutan penyelesaian yang terlihat pada soal.',
                              style: TextStyle(
                                color: Color(0xFF6B7280),
                                fontSize: 12,
                              ),
                            ),
                            if (question.referenceSteps != null &&
                                question.referenceSteps!.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              ...List.generate(
                                question.referenceSteps!.length,
                                (index) => Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${index + 1}. ${question.referenceSteps![index]}',
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                ),
                              ),
                            ],
                            const SizedBox(height: 8),
                            OutlinedButton.icon(
                              onPressed: () => _openYoutubeReference(question),
                              icon: const Icon(Icons.open_in_new, size: 18),
                              label: const Text('Buka pembahasan YouTube'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.icon(
                              onPressed: visibleStep < question.steps.length
                                  ? onNextStep
                                  : onReset,
                              icon: Icon(
                                visibleStep < question.steps.length
                                    ? Icons.arrow_downward
                                    : Icons.refresh,
                              ),
                              label: Text(
                                visibleStep < question.steps.length
                                    ? 'Langkah Berikutnya'
                                    : 'Ulangi',
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: onPrevious,
                        icon: const Icon(Icons.chevron_left),
                        label: const Text('Sebelumnya'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: onNext,
                        iconAlignment: IconAlignment.end,
                        icon: const Icon(Icons.chevron_right),
                        label: const Text('Berikutnya'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
