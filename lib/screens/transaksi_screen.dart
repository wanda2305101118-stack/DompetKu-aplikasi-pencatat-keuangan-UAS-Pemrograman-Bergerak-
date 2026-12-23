import 'dart:io';

import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/transaksi.dart';
import '../utils/format.dart';
import 'dashboard_screen.dart' show TransaksiTile;

class TransaksiScreen extends StatefulWidget {
  const TransaksiScreen({super.key});

  @override
  State<TransaksiScreen> createState() => _TransaksiScreenState();
}

class _TransaksiScreenState extends State<TransaksiScreen> {
  String _filter = 'semua';
  String _cari = '';

  Future<void> _hapus(Transaksi t) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Hapus transaksi?'),
        content: Text('${t.kategoriNama} • ${rupiah(t.nominal)}'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true && t.id != null) {
      await DatabaseHelper.instance.hapusTransaksi(t.id!);
    }
  }

  void _detail(Transaksi t) {
    final warna = t.isPemasukan ? Colors.green.shade700 : Colors.red.shade700;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(t.kategoriNama ?? '-',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 4),
                Text('${t.isPemasukan ? '+' : '-'} ${rupiah(t.nominal)}',
                    style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: warna)),
                const SizedBox(height: 8),
                Text(tanggalPendek(t.tanggal)),
                if ((t.catatan ?? '').isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Text('Catatan: ${t.catatan}'),
                ],
                if (t.latitude != null && t.longitude != null) ...[
                  const SizedBox(height: 12),
                  Row(children: [
                    const Icon(Icons.place, size: 18),
                    const SizedBox(width: 6),
                    Text(
                        '${t.latitude!.toStringAsFixed(5)}, ${t.longitude!.toStringAsFixed(5)}'),
                  ]),
                ],
                if (t.fotoPath != null && File(t.fotoPath!).existsSync()) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.file(File(t.fotoPath!),
                        height: 240, width: double.infinity, fit: BoxFit.cover),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _susun(List<Transaksi> data) {
    final q = _cari.toLowerCase();
    final hasil = data.where((t) {
      if (_filter != 'semua' && t.jenis != _filter) return false;
      if (q.isEmpty) return true;
      return (t.kategoriNama ?? '').toLowerCase().contains(q) ||
          (t.catatan ?? '').toLowerCase().contains(q);
    }).toList();

    if (hasil.isEmpty) {
      return const [
        Padding(
          padding: EdgeInsets.symmetric(vertical: 48),
          child: Center(child: Text('Tidak ada transaksi.')),
        )
      ];
    }

    final widgets = <Widget>[];
    String? terakhir;
    for (final t in hasil) {
      final tgl = tanggalPendek(t.tanggal);
      if (tgl != terakhir) {
        widgets.add(Padding(
          padding: const EdgeInsets.only(top: 16, bottom: 4),
          child: Text(tgl, style: const TextStyle(fontWeight: FontWeight.bold)),
        ));
        terakhir = tgl;
      }
      widgets.add(GestureDetector(
        onTap: () => _detail(t),
        onLongPress: () => _hapus(t),
        child: TransaksiTile(transaksi: t),
      ));
    }
    return widgets;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              decoration: const InputDecoration(
                hintText: 'Cari kategori atau catatan',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => setState(() => _cari = v),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: Row(
              children: [
                for (final f in const ['semua', 'pemasukan', 'pengeluaran'])
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(f[0].toUpperCase() + f.substring(1)),
                      selected: _filter == f,
                      onSelected: (_) => setState(() => _filter = f),
                    ),
                  ),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text('Ketuk untuk detail, tekan lama untuk menghapus',
                  style: TextStyle(fontSize: 12, color: Colors.grey)),
            ),
          ),
          Expanded(
            child: ValueListenableBuilder<int>(
              valueListenable: dataVersion,
              builder: (context, _, __) => FutureBuilder<List<Transaksi>>(
                future: DatabaseHelper.instance.getTransaksi(),
                builder: (context, snap) {
                  if (!snap.hasData) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  return ListView(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      ..._susun(snap.data!),
                      const SizedBox(height: 80),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }
}
