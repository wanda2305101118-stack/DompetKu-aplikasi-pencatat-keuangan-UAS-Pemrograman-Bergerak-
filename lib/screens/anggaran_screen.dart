import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../db/database_helper.dart';
import '../utils/format.dart';

class AnggaranScreen extends StatelessWidget {
  const AnggaranScreen({super.key});

  Future<void> _dialogBuat(BuildContext context) async {
    final kategori = await DatabaseHelper.instance.getKategori('pengeluaran');
    if (!context.mounted || kategori.isEmpty) return;

    int? kategoriId = kategori.first['id'] as int;
    final batasCtrl = TextEditingController();

    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setSt) => AlertDialog(
          title: const Text('Buat Anggaran'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<int>(
                value: kategoriId,
                decoration: const InputDecoration(
                    labelText: 'Kategori', border: OutlineInputBorder()),
                items: kategori
                    .map((k) => DropdownMenuItem<int>(
                        value: k['id'] as int,
                        child: Text(k['nama'] as String)))
                    .toList(),
                onChanged: (v) => setSt(() => kategoriId = v),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: batasCtrl,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Batas per bulan',
                    prefixText: 'Rp ',
                    border: OutlineInputBorder()),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c, false),
                child: const Text('Batal')),
            FilledButton(
                onPressed: () => Navigator.pop(c, true),
                child: const Text('Simpan')),
          ],
        ),
      ),
    );

    final batas = double.tryParse(batasCtrl.text);
    if (ok == true && kategoriId != null && batas != null && batas > 0) {
      await DatabaseHelper.instance
          .setAnggaran(kategoriId!, batas, DateTime.now());
    }
  }

  @override
  Widget build(BuildContext context) {
    final bulan = DateTime.now();
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: dataVersion,
        builder: (context, _, __) => FutureBuilder<List<Map<String, Object?>>>(
          future: DatabaseHelper.instance.getAnggaran(bulan),
          builder: (context, snap) {
            if (!snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            final data = snap.data!;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('Anggaran ${namaBulan(bulan)}',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                FilledButton.icon(
                  onPressed: () => _dialogBuat(context),
                  icon: const Icon(Icons.add),
                  label: const Text('Buat Anggaran'),
                ),
                const SizedBox(height: 12),
                if (data.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(child: Text('Belum ada anggaran bulan ini.')),
                  )
                else
                  ...data.map((a) => _KartuAnggaran(data: a)),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _KartuAnggaran extends StatelessWidget {
  final Map<String, Object?> data;
  const _KartuAnggaran({required this.data});

  @override
  Widget build(BuildContext context) {
    final batas = (data['batas'] as num).toDouble();
    final terpakai = (data['terpakai'] as num).toDouble();
    final rasio = batas <= 0 ? 0.0 : terpakai / batas;
    final warna = rasio > 1
        ? Colors.red.shade700
        : rasio >= 0.8
            ? Colors.orange.shade700
            : Colors.green.shade700;
    final status = terpakai > batas
        ? 'Melebihi ${rupiah(terpakai - batas)}'
        : 'Sisa ${rupiah(batas - terpakai)}';

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: warna.withOpacity(0.06),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(data['kategori_nama'] as String,
                      style: const TextStyle(
                          fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      DatabaseHelper.instance.hapusAnggaran(data['id'] as int),
                ),
              ],
            ),
            Text('${rupiah(terpakai)} dari ${rupiah(batas)}'),
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: rasio.clamp(0.0, 1.0),
                minHeight: 10,
                color: warna,
                backgroundColor: warna.withOpacity(0.15),
              ),
            ),
            const SizedBox(height: 8),
            Text(status,
                style: TextStyle(color: warna, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
