import 'package:intl/intl.dart';

final _rupiah =
    NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);

String rupiah(num value) => _rupiah.format(value);

String tanggalPendek(DateTime d) => DateFormat('d MMM yyyy', 'id_ID').format(d);

String tanggalIso(DateTime d) => DateFormat('yyyy-MM-dd').format(d);

String bulanKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}';

String namaBulan(DateTime d) => DateFormat('MMMM yyyy', 'id_ID').format(d);
