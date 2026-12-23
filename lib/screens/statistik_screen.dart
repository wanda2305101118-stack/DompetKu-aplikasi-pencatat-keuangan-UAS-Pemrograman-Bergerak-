import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../utils/format.dart';

class StatistikScreen extends StatefulWidget {
  const StatistikScreen({super.key});

  @override
  State<StatistikScreen> createState() => _StatistikScreenState();
}

class _StatistikScreenState extends State<StatistikScreen> {
  DateTime _bulan = DateTime(DateTime.now().year, DateTime.now().month);

  static const _warna = [
    Color(0xFF1A3C6E),
    Color(0xFFE53935),
    Color(0xFF43A047),
    Color(0xFFFB8C00),
    Color(0xFF8E24AA),
    Color(0xFF00ACC1),
    Color(0xFF6D4C41),
    Color(0xFF757575),
  ];

  bool get _bisaMaju {
    final now = DateTime.now();
    return _bulan.year < now.year ||
        (_bulan.year == now.year && _bulan.month < now.month);
  }

  void _geser(int arah) {
    setState(() => _bulan = DateTime(_bulan.year, _bulan.month + arah));
  }

  Future<Map<String, dynamic>> _load() async {
    final db = DatabaseHelper.instance;
    return {
      'masuk': await db.total('pemasukan', bulan: _bulan),
      'keluar': await db.total('pengeluaran', bulan: _bulan),
      'kategori': await db.totalPerKategori('pengeluaran', _bulan),
    };
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: dataVersion,
        builder: (context, _, __) => FutureBuilder<Map<String, dynamic>>(
          future: _load(),
          builder: (context, snap) {
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                        onPressed: () => _geser(-1),
                        icon: const Icon(Icons.chevron_left)),
                    Text(namaBulan(_bulan),
                        style: Theme.of(context).textTheme.titleMedium),
                    IconButton(
                        onPressed: _bisaMaju ? () => _geser(1) : null,
                        icon: const Icon(Icons.chevron_right)),
                  ],
                ),
                if (!snap.hasData)
                  const Padding(
                    padding: EdgeInsets.only(top: 48),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else
                  ..._isi(snap.data!),
              ],
            );
          },
        ),
      ),
    );
  }

  List<Widget> _isi(Map<String, dynamic> d) {
    final masuk = d['masuk'] as double;
    final keluar = d['keluar'] as double;
    final kategori = d['kategori'] as List<Map<String, Object?>>;
    final maks = math.max(masuk, keluar);

    return [
      const SizedBox(height: 8),
      Text('Pemasukan vs Pengeluaran',
          style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 12),
      _Batang(
          label: 'Pemasukan',
          nilai: masuk,
          maks: maks,
          warna: Colors.green.shade700),
      const SizedBox(height: 12),
      _Batang(
          label: 'Pengeluaran',
          nilai: keluar,
          maks: maks,
          warna: Colors.red.shade700),
      const SizedBox(height: 28),
      Text('Pengeluaran per Kategori',
          style: Theme.of(context).textTheme.titleSmall),
      const SizedBox(height: 12),
      if (kategori.isEmpty)
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 32),
          child: Center(child: Text('Belum ada pengeluaran di bulan ini.')),
        )
      else ...[
        SizedBox(
          height: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size.square(200),
                painter: _DonutPainter(
                  kategori.map((k) => (k['total'] as num).toDouble()).toList(),
                  _warna,
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Total', style: TextStyle(fontSize: 12)),
                  Text(rupiah(keluar),
                      style: const TextStyle(fontWeight: FontWeight.bold)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        for (var i = 0; i < kategori.length; i++)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              children: [
                Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: _warna[i % _warna.length],
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(child: Text(kategori[i]['nama'] as String)),
                Text(
                    '${((kategori[i]['total'] as num) / keluar * 100).toStringAsFixed(0)}%',
                    style: const TextStyle(color: Colors.grey)),
                const SizedBox(width: 12),
                Text(rupiah(kategori[i]['total'] as num),
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
      ],
    ];
  }
}

class _Batang extends StatelessWidget {
  final String label;
  final double nilai, maks;
  final Color warna;
  const _Batang(
      {required this.label,
      required this.nilai,
      required this.maks,
      required this.warna});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label),
            Text(rupiah(nilai),
                style: TextStyle(color: warna, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: maks <= 0 ? 0 : nilai / maks,
            minHeight: 12,
            color: warna,
            backgroundColor: warna.withOpacity(0.12),
          ),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final List<double> values;
  final List<Color> colors;
  _DonutPainter(this.values, this.colors);

  @override
  void paint(Canvas canvas, Size size) {
    final total = values.fold<double>(0, (a, b) => a + b);
    if (total <= 0) return;
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: size.shortestSide / 2 - 14,
    );
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 28;
    var start = -math.pi / 2;
    for (var i = 0; i < values.length; i++) {
      final sweep = values[i] / total * 2 * math.pi;
      paint.color = colors[i % colors.length];
      canvas.drawArc(rect, start, sweep, false, paint);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _DonutPainter old) => true;
}
