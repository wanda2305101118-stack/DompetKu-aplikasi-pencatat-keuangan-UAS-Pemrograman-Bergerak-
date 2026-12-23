import 'package:flutter/material.dart';

import '../db/database_helper.dart';
import '../models/transaksi.dart';
import '../utils/format.dart';

class _DashData {
  final double saldo, masukBulanIni, keluarBulanIni;
  final List<Transaksi> terbaru;
  _DashData(this.saldo, this.masukBulanIni, this.keluarBulanIni, this.terbaru);
}

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  Future<_DashData> _load() async {
    final db = DatabaseHelper.instance;
    final now = DateTime.now();
    final masukAll = await db.total('pemasukan');
    final keluarAll = await db.total('pengeluaran');
    final masukBln = await db.total('pemasukan', bulan: now);
    final keluarBln = await db.total('pengeluaran', bulan: now);
    final terbaru = await db.getTransaksi(limit: 5);
    return _DashData(masukAll - keluarAll, masukBln, keluarBln, terbaru);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: dataVersion,
      builder: (context, _, __) => FutureBuilder<_DashData>(
        future: _load(),
        builder: (context, snap) {
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final d = snap.data!;
          final cs = Theme.of(context).colorScheme;
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text('DompetKu',
                    style: Theme.of(context)
                        .textTheme
                        .headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: cs.primary,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Saldo',
                          style: TextStyle(color: cs.onPrimary)),
                      const SizedBox(height: 8),
                      Text(rupiah(d.saldo),
                          style: TextStyle(
                              color: cs.onPrimary,
                              fontSize: 28,
                              fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Row(children: [
                  Expanded(
                      child: _RingkasanCard(
                          label: 'Pemasukan bulan ini',
                          nilai: d.masukBulanIni,
                          warna: Colors.green.shade700,
                          ikon: Icons.arrow_downward)),
                  const SizedBox(width: 12),
                  Expanded(
                      child: _RingkasanCard(
                          label: 'Pengeluaran bulan ini',
                          nilai: d.keluarBulanIni,
                          warna: Colors.red.shade700,
                          ikon: Icons.arrow_upward)),
                ]),
                const SizedBox(height: 24),
                Text('Transaksi Terbaru',
                    style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 8),
                if (d.terbaru.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                        child: Text('Belum ada transaksi. Tekan + untuk mulai.')),
                  )
                else
                  ...d.terbaru.map((t) => TransaksiTile(transaksi: t)),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _RingkasanCard extends StatelessWidget {
  final String label;
  final double nilai;
  final Color warna;
  final IconData ikon;
  const _RingkasanCard(
      {required this.label,
      required this.nilai,
      required this.warna,
      required this.ikon});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: warna.withOpacity(0.08),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(ikon, color: warna, size: 20),
            const SizedBox(height: 6),
            Text(label, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 4),
            Text(rupiah(nilai),
                style: TextStyle(
                    color: warna, fontWeight: FontWeight.bold, fontSize: 16)),
          ],
        ),
      ),
    );
  }
}

class TransaksiTile extends StatelessWidget {
  final Transaksi transaksi;
  const TransaksiTile({super.key, required this.transaksi});

  @override
  Widget build(BuildContext context) {
    final t = transaksi;
    final warna = t.isPemasukan ? Colors.green.shade700 : Colors.red.shade700;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: CircleAvatar(
        backgroundColor: warna.withOpacity(0.12),
        child: Icon(t.isPemasukan ? Icons.arrow_downward : Icons.arrow_upward,
            color: warna),
      ),
      title: Text(t.kategoriNama ?? '-'),
      subtitle: Text(
          '${tanggalPendek(t.tanggal)}${(t.catatan ?? '').isNotEmpty ? ' • ${t.catatan}' : ''}'),
      trailing: Text(
        '${t.isPemasukan ? '+' : '-'} ${rupiah(t.nominal)}',
        style: TextStyle(color: warna, fontWeight: FontWeight.w600),
      ),
    );
  }
}
