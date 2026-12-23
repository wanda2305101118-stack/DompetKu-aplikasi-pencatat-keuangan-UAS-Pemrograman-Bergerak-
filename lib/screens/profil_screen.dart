import 'package:flutter/material.dart';

import 'package:shared_preferences/shared_preferences.dart';

import '../services/auth_service.dart';
import '../services/notifikasi_service.dart';

class ProfilScreen extends StatelessWidget {
  const ProfilScreen({super.key});

  Future<void> _ubahNama(BuildContext context, int id, String lama) async {
    final ctrl = TextEditingController(text: lama);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Ubah Nama'),
        content: TextField(
          controller: ctrl,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(border: OutlineInputBorder()),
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
    );
    if (ok == true && ctrl.text.trim().isNotEmpty) {
      await AuthService.instance.ubahNama(id, ctrl.text);
    }
  }

  Future<void> _keluar(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Batal')),
          FilledButton(
              onPressed: () => Navigator.pop(c, true),
              child: const Text('Keluar')),
        ],
      ),
    );
    if (ok == true) await AuthService.instance.logout();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return SafeArea(
      child: ValueListenableBuilder<int>(
        valueListenable: authVersion,
        builder: (context, _, __) => FutureBuilder<Map<String, Object?>?>(
          future: AuthService.instance.currentUser(),
          builder: (context, snap) {
            final u = snap.data;
            if (u == null) {
              return const Center(child: CircularProgressIndicator());
            }
            final nama = u['nama'] as String;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 16),
                Center(
                  child: CircleAvatar(
                    radius: 44,
                    backgroundColor: cs.primary,
                    child: Text(
                      nama.isEmpty ? '?' : nama[0].toUpperCase(),
                      style: TextStyle(fontSize: 36, color: cs.onPrimary),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Center(
                  child: Text(nama,
                      style: Theme.of(context)
                          .textTheme
                          .titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold)),
                ),
                Center(child: Text(u['email'] as String)),
                const SizedBox(height: 24),
                Card(
                  elevation: 0,
                  color: cs.surfaceContainerHighest.withOpacity(0.5),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.edit_outlined),
                        title: const Text('Ubah nama'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => _ubahNama(context, u['id'] as int, nama),
                      ),
                      const _PengingatTile(),
                      ListTile(
                        leading: const Icon(Icons.info_outline),
                        title: const Text('Tentang aplikasi'),
                        trailing: const Icon(Icons.chevron_right),
                        onTap: () => showAboutDialog(
                          context: context,
                          applicationName: 'DompetKu',
                          applicationVersion: '1.0.0',
                          applicationIcon:
                              const Icon(Icons.account_balance_wallet),
                          children: const [
                            Text('Aplikasi pencatat dan pengelola keuangan pribadi.'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton.icon(
                  onPressed: () => _keluar(context),
                  icon: const Icon(Icons.logout),
                  label: const Text('Keluar'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: cs.error,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _PengingatTile extends StatefulWidget {
  const _PengingatTile();

  @override
  State<_PengingatTile> createState() => _PengingatTileState();
}

class _PengingatTileState extends State<_PengingatTile> {
  static const _kunci = 'pengingat';
  bool _aktif = false;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    final p = await SharedPreferences.getInstance();
    if (mounted) setState(() => _aktif = p.getBool(_kunci) ?? false);
  }

  Future<void> _ubah(bool nyala) async {
    final messenger = ScaffoldMessenger.of(context);
    final p = await SharedPreferences.getInstance();
    if (nyala) {
      final ok = await NotifikasiService.instance.aktifkanPengingat();
      if (!ok) {
        messenger.showSnackBar(
            const SnackBar(content: Text('Izin notifikasi ditolak.')));
        return;
      }
    } else {
      await NotifikasiService.instance.matikanPengingat();
    }
    await p.setBool(_kunci, nyala);
    if (mounted) setState(() => _aktif = nyala);
  }

  @override
  Widget build(BuildContext context) {
    return SwitchListTile(
      secondary: const Icon(Icons.notifications_outlined),
      title: const Text('Pengingat catat harian'),
      subtitle: const Text('Notifikasi setiap 24 jam'),
      value: _aktif,
      onChanged: _ubah,
    );
  }
}
