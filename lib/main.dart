import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart' show AssetManifest, rootBundle;
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:qr_flutter/qr_flutter.dart';

void main() => runApp(const PerpustakaanApp());

// ---------------------------------------------------------------------------
// MODEL
// ---------------------------------------------------------------------------

class Buku {
  final String kode;
  final String judul;
  final int jumlah;
  const Buku(this.kode, this.judul, this.jumlah);
}

class Akun {
  String nama;
  final String email;
  String kelas;
  String password;
  Akun(this.nama, this.email, this.kelas, this.password);
}

class Transaksi {
  final Buku buku;
  final Akun akun;
  final DateTime waktuPinjam;
  DateTime? waktuKembali;

  Transaksi(this.buku, this.akun) : waktuPinjam = DateTime.now();

  bool get aktif => waktuKembali == null;
}

// Penyimpanan sementara di memori aplikasi (hilang saat aplikasi ditutup).
final List<Akun> semuaAkun = [];
final List<Transaksi> semuaRiwayat = [];

// ---------------------------------------------------------------------------
// DATA (dari Laporan Data Stok Buku)
// ---------------------------------------------------------------------------

const String penerbit = 'Erlangga (Buku Digital)';

// Jumlah peminjaman sebelumnya, dihitung dari 3 laporan transaksi.
const Map<String, int> popularitas = {
  '0028080790': 4,
  '0038080480': 3,
  '0028080460': 2,
  '0028080190': 2,
  '0028080210': 2,
  '0025700160': 2,
  '0028080020': 2,
  '0021500010': 2,
  '0036100020': 1,
  '0038080140': 1,
  '0038080560': 1,
  '0028080620': 1,
  '0028080070': 1,
  '0026000010': 1,
  '0028080120': 1,
  '0031500010': 1,
  '0028080660': 1,
  '0028080380': 1,
  '0036100070': 1,
  '0025700190': 1,
};

const List<Buku> daftarBuku = [
  Buku('0021500010', 'AKU PANDAI MENGELOLA EMOSI (Audio Book)', 2),
  Buku('0025700160', 'MENJELAJAHI PANCA INDERA (Audio Book)', 2),
  Buku('0025700190', 'MENGENAL BAKTERI VIRUS (Audio Book)', 2),
  Buku('0026000010', 'KEKUATAN KECERDASAN BUATAN (AI) Audio Book', 2),
  Buku('0028080020', 'SERUNYA BERMAIN ENGKLEK (Audio Book)', 1),
  Buku('0028080050', 'GASING PEMBERIAN AYAH (AudioBook)', 2),
  Buku('0028080070', 'CANTIKNYA KEBAYA TANIA (Audio Book)', 2),
  Buku('0028080090', 'Gamelan, Irama Nusantara yang Syahdu (Audio Book)', 2),
  Buku('0028080120', 'TIFA BERHARGA MILIK ESTER (Audio Book)', 1),
  Buku('0028080190', 'PEMANDANGAN dari PUNCAK MONAS (Audio Book)', 2),
  Buku('0028080200', 'MENYELAMI INDAHNYA LAUT BUNAKEN (Audio Book)', 2),
  Buku('0028080210', 'TERSESAT DI CANDI BOROBUDUR (Audio Book)', 1),
  Buku('0028080220', 'ALI JALAN-JALAN KE PULAU BALI (Audio Book)', 2),
  Buku('0028080380', 'TOPI untuk TUJUH ANAK DOMBA (Audio Book)', 1),
  Buku('0028080420', 'SECARIK SURAT UNTUK OLLIE (Audio Book)', 1),
  Buku('0028080460', 'BELALANG INGKAR JANJI (AudioBook)', 2),
  Buku('0028080500', 'FESTIVAL PANEN HUTAN ZULU (Audio Book)', 2),
  Buku('0028080560', 'Detektif Cilik: PENEMUAN SUPER DI KEBUN BIBI EMMA (Audio Book)', 2),
  Buku('0028080570', 'PETUALANGAN DI NEGERI ABU-ABU (Audio Book)', 2),
  Buku('0028080620', 'LUKISAN BUNGA MAWAR BIRU (Audio Book)', 2),
  Buku('0028080660', 'PERTAMA KALI PERGI KE PASAR (Audio Book)', 2),
  Buku('0028080680', 'AKU MAU MENGERJAKAN PR (Audio Book)', 2),
  Buku('0028080760', 'ASYIKNYA MENYIRAM TANAMAN (Audio Book)', 2),
  Buku('0028080780', 'AKU BERANI MENGATAKAN TIDAK (Audio Book)', 2),
  Buku('0028080790', 'TERIMAKASIH AYAH! (Audio Book)', 1),
  Buku('0031500010', 'MENGATASI STRES (Audio Book)', 2),
  Buku('0035500020', 'HUTAN RIMBA (Audio Book)', 2),
  Buku('0035800010', 'BELAJAR BERCOCOK TANAM (AudioBook)', 2),
  Buku('0035800040', 'MANFAAT BUNGA TELANG bagi KESEHATAN (Audio Book)', 2),
  Buku('0035800050', 'MANFAAT BUAH DELIMA bagi KESEHATAN (Audio Book)', 2),
  Buku('0036000090', 'BIJAK BERKOMENTAR (Audio Book)', 2),
  Buku('0036100020', 'MANFAAT DONOR DARAH BAGI KESEHATAN (Audio Book)', 2),
  Buku('0036100030', 'SAYANGI GINJALMU', 1),
  Buku('0036100050', 'PENYAKIT AKIBAT VIRUS DAN BAKTERI (Audio Book)', 2),
  Buku('0036100070', 'JAJANAN SEHAT, HIDUP PASTI SEHAT', 2),
  Buku('0036100170', 'MELINDUNGI DIRI DARI ANCAMAN DIABETES (Audio Book)', 2),
  Buku('0038080140', 'MENJELAJAHI BAWAH LAUT (Audio Book)', 2),
  Buku('0038080470', 'BERDAMAI dengan KEADAAN (Audio Book)', 2),
  Buku('0038080480', 'KONFLIK TENGAH MALAM (Audio Book)', 2),
  Buku('0038080560', 'BERPETUALANG DI GUA PINDUL, YOGYAKARTA (Audio Book)', 2),
  Buku('0039000030', 'BATIK DARI INDONESIA HINGGA KE SELURUH DUNIA (Audio Book)', 2),
  Buku('0039000050', 'MASAKAN KHAS NUSANTARA (Audio Book)', 2),
];


// ---------------------------------------------------------------------------
// BANTUAN
// ---------------------------------------------------------------------------

// Bandingkan kode tanpa memperhatikan angka nol di depan,
// jadi 0028080780 dan 28080780 dianggap sama.
String _norm(String s) => s.trim().replaceFirst(RegExp(r'^0+'), '');

String _judulCantik(String j) {
  final bersih = j
      .replaceAll(RegExp(r'\s*\(Audio\s?Book\)', caseSensitive: false), '')
      .trim();
  return bersih.split(' ').map((k) {
    if (k.length > 1 && k == k.toUpperCase() && !k.startsWith('(')) {
      return k[0] + k.substring(1).toLowerCase();
    }
    return k;
  }).join(' ');
}

String _fmt(DateTime d) {
  String dua(int n) => n.toString().padLeft(2, '0');
  return '${dua(d.day)}/${dua(d.month)}/${d.year} ${dua(d.hour)}:${dua(d.minute)}';
}

// ---------------------------------------------------------------------------
// APLIKASI
// ---------------------------------------------------------------------------

// ---------------------------------------------------------------------------
// TEMA: GELAP PREMIUM
// ---------------------------------------------------------------------------

const Color _latar = Color(0xFF0F172A);
const Color _kartu = Color(0xFF1E293B);
const Color _garis = Color(0xFF334155);
const Color _teks = Color(0xFFF1F5F9);
const Color _teksRedup = Color(0xFF94A3B8);
const Color _ungu = Color(0xFF534AB7);
const Color _unguMuda = Color(0xFFAFA9EC);
const Color _unguGelap = Color(0xFF26215C);

ThemeData _temaGelap() {
  final skema = ColorScheme.fromSeed(
    seedColor: _ungu,
    brightness: Brightness.dark,
  ).copyWith(
    primary: _unguMuda,
    onPrimary: _unguGelap,
    surface: _latar,
    onSurface: _teks,
    onSurfaceVariant: _teksRedup,
    surfaceContainerLow: _kartu,
    surfaceContainer: _kartu,
    surfaceContainerHigh: _kartu,
    secondaryContainer: _unguGelap,
    onSecondaryContainer: _unguMuda,
    outline: _garis,
    outlineVariant: _garis,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: _latar,
    dividerTheme: const DividerThemeData(color: _garis, thickness: 1),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: _ungu,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: _unguMuda),
    ),
    floatingActionButtonTheme: const FloatingActionButtonThemeData(
      backgroundColor: _ungu,
      foregroundColor: Colors.white,
    ),
    snackBarTheme: const SnackBarThemeData(
      backgroundColor: _kartu,
      contentTextStyle: TextStyle(color: _teks),
      behavior: SnackBarBehavior.floating,
    ),
  );
}

InputDecoration _dekorasi({
  String? labelText,
  String? hintText,
  Widget? prefixIcon,
  Widget? suffixIcon,
}) {
  OutlineInputBorder garis(Color warna, [double tebal = 1]) {
    return OutlineInputBorder(
      borderRadius: BorderRadius.circular(12),
      borderSide: BorderSide(color: warna, width: tebal),
    );
  }

  return InputDecoration(
    labelText: labelText,
    hintText: hintText,
    prefixIcon: prefixIcon,
    suffixIcon: suffixIcon,
    filled: true,
    fillColor: _kartu,
    labelStyle: const TextStyle(color: _teksRedup),
    hintStyle: const TextStyle(color: _teksRedup),
    prefixIconColor: _teksRedup,
    suffixIconColor: _teksRedup,
    border: garis(_garis),
    enabledBorder: garis(_garis),
    focusedBorder: garis(_unguMuda, 1.5),
  );
}

Widget _bulat(double d, int argb) {
  return Container(
    width: d,
    height: d,
    decoration: BoxDecoration(shape: BoxShape.circle, color: Color(argb)),
  );
}

Widget _glow(double d, int argb) {
  return IgnorePointer(
    child: Container(
      width: d,
      height: d,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [Color(argb), Color(argb & 0x00FFFFFF)],
        ),
      ),
    ),
  );
}

// Ubah menjadi true kalau ingin kartu bergradasi dengan lingkaran hias.
const bool kartuBergradasi = false;

String? _latarPath;
bool _latarSudahDicari = false;

class LatarFoto extends StatefulWidget {
  final double gelap;
  const LatarFoto({super.key, this.gelap = 0.65});

  @override
  State<LatarFoto> createState() => _LatarFotoState();
}

class _LatarFotoState extends State<LatarFoto> {
  @override
  void initState() {
    super.initState();
    if (!_latarSudahDicari) _temukan();
  }

  Future<void> _temukan() async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final foto = manifest
          .listAssets()
          .where(
            (p) =>
                RegExp(r'\.(jpe?g|png|webp)$', caseSensitive: false)
                    .hasMatch(p) &&
                !RegExp(r'assets/sampul/\d+\.', caseSensitive: false)
                    .hasMatch(p),
          )
          .toList()
        ..sort();
      final cocok = foto.where(
        (p) => RegExp(
          r'latar|bg|back|perpus|library|pustaka',
          caseSensitive: false,
        ).hasMatch(p),
      );
      _latarPath = cocok.isNotEmpty
          ? cocok.first
          : (foto.isEmpty ? null : foto.first);
    } catch (_) {
      _latarPath = null;
    }
    _latarSudahDicari = true;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_latarSudahDicari) return const SizedBox.shrink();
    final path = _latarPath;
    if (path == null) {
      return Stack(
        children: [
          Positioned(top: -140, left: -90, child: _glow(340, 0x40534AB7)),
          Positioned(top: 260, right: -150, child: _glow(320, 0x260F6E56)),
        ],
      );
    }
    return Stack(
      fit: StackFit.expand,
      children: [
        Image.asset(
          path,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stack) => const SizedBox.shrink(),
        ),
        ColoredBox(color: Color.fromRGBO(15, 23, 42, widget.gelap)),
      ],
    );
  }
}

class SampulBuku extends StatelessWidget {
  final Buku buku;
  final Widget cadangan;
  const SampulBuku({super.key, required this.buku, required this.cadangan});

  @override
  Widget build(BuildContext context) {
    Widget gambar(String ekstensi, Widget Function() gagal) {
      return Image.asset(
        'assets/sampul/${buku.kode}.$ekstensi',
        width: double.infinity,
        height: double.infinity,
        fit: BoxFit.cover,
        alignment: Alignment.topCenter,
        errorBuilder: (context, error, stack) => gagal(),
      );
    }

    return gambar('jpg', () => gambar('png', () => cadangan));
  }
}

class KartuHias extends StatelessWidget {
  final Widget child;
  final List<Color> warna;
  final IconData? ikon;
  final EdgeInsets padding;
  const KartuHias({
    super.key,
    required this.child,
    required this.warna,
    this.ikon,
    this.padding = const EdgeInsets.all(18),
  });

  @override
  Widget build(BuildContext context) {
    if (!kartuBergradasi) {
      return Container(
        padding: padding,
        decoration: BoxDecoration(
          color: warna.last,
          borderRadius: BorderRadius.circular(20),
        ),
        child: child,
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: warna,
          ),
        ),
        child: Stack(
          children: [
            Positioned(right: -40, top: -40, child: _bulat(150, 0x1AFFFFFF)),
            Positioned(right: 40, bottom: -60, child: _bulat(120, 0x12FFFFFF)),
            Positioned(left: -36, bottom: -36, child: _bulat(100, 0x0FFFFFFF)),
            if (ikon != null)
              Positioned(
                right: 16,
                top: 14,
                child: Icon(ikon, size: 64, color: const Color(0x2EFFFFFF)),
              ),
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

class PerpustakaanApp extends StatelessWidget {
  const PerpustakaanApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Perpustakaan QR',
      debugShowCheckedModeBanner: false,
      theme: _temaGelap(),
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {PointerDeviceKind.touch, PointerDeviceKind.mouse},
      ),
      home: const LoginPage(),
    );
  }
}

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});

  @override
  State<ScanPage> createState() => _ScanPageState();
}

class _ScanPageState extends State<ScanPage> {
  bool _selesai = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Scan QR buku')),
      body: MobileScanner(
        onDetect: (capture) {
          if (_selesai) return;
          if (capture.barcodes.isEmpty) return;
          final kode = capture.barcodes.first.rawValue;
          if (kode == null) return;
          _selesai = true;
          Navigator.pop(context, kode);
        },
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// LOGIN, REGISTRASI, LUPA & GANTI PASSWORD
// (Mode demo: akun hanya disimpan di memori aplikasi, hilang saat ditutup.)
// ---------------------------------------------------------------------------

void _pesan(BuildContext context, String teks) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(teks)));
}

Akun? _cariAkun(String email) {
  for (final a in semuaAkun) {
    if (a.email.toLowerCase() == email.trim().toLowerCase()) return a;
  }
  return null;
}

class AuthLatar extends StatelessWidget {
  final Widget child;
  final bool kembali;
  const AuthLatar({super.key, required this.child, this.kembali = false});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _latar,
      body: Stack(
        children: [
          const Positioned.fill(child: LatarFoto(gelap: 0.5)),
          SafeArea(
        child: Column(
          children: [
            if (kembali)
              Align(
                alignment: Alignment.centerLeft,
                child: IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new, color: _teks),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            Expanded(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 16,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 64,
                            height: 64,
                            decoration: BoxDecoration(
                              color: _ungu,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: const Icon(
                              Icons.local_library_rounded,
                              size: 34,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Perpustakaan QR',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: _teks,
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Scan, pinjam, baca.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: _teksRedup),
                        ),
                        const SizedBox(height: 24),
                        child,
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
        ],
      ),
    );
  }
}

class IsianTeks extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final bool rahasia;
  final TextInputType? jenis;
  const IsianTeks({
    super.key,
    required this.controller,
    required this.label,
    this.rahasia = false,
    this.jenis,
  });

  @override
  State<IsianTeks> createState() => _IsianTeksState();
}

class _IsianTeksState extends State<IsianTeks> {
  bool _sembunyi = true;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: widget.controller,
        keyboardType: widget.jenis,
        obscureText: widget.rahasia && _sembunyi,
        decoration: _dekorasi(
          labelText: widget.label,
          suffixIcon: widget.rahasia
              ? IconButton(
                  icon: Icon(
                    _sembunyi ? Icons.visibility_off : Icons.visibility,
                  ),
                  onPressed: () => setState(() => _sembunyi = !_sembunyi),
                )
              : null,
        ),
      ),
    );
  }
}

class TombolUtama extends StatelessWidget {
  final String teks;
  final VoidCallback onPressed;
  final Color warna;
  const TombolUtama({
    super.key,
    required this.teks,
    required this.onPressed,
    this.warna = _ungu,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: FilledButton(
        style: FilledButton.styleFrom(
          backgroundColor: warna,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
        ),
        onPressed: onPressed,
        child: Text(teks, style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _email = TextEditingController();
  final _sandi = TextEditingController();

  void _masuk() {
    final akun = _cariAkun(_email.text);
    if (akun == null || akun.password != _sandi.text) {
      _pesan(context, 'Email atau password salah');
      return;
    }
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => Beranda(akun: akun)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLatar(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Masuk Akun',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Silakan masuk ke akunmu untuk meminjam buku.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _teksRedup),
          ),
          const SizedBox(height: 18),
          IsianTeks(
            controller: _email,
            label: 'Email',
            jenis: TextInputType.emailAddress,
          ),
          IsianTeks(controller: _sandi, label: 'Password', rahasia: true),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const LupaPasswordPage()),
              ),
              child: const Text('Lupa Password ?'),
            ),
          ),
          TombolUtama(teks: 'MASUK', onPressed: _masuk),
          const SizedBox(height: 12),
          const Text('Belum punya akun?'),
          TextButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const RegistrasiPage()),
            ),
            child: const Text('Yuk, Registrasi Sekarang'),
          ),
        ],
      ),
    );
  }
}

class RegistrasiPage extends StatefulWidget {
  const RegistrasiPage({super.key});

  @override
  State<RegistrasiPage> createState() => _RegistrasiPageState();
}

class _RegistrasiPageState extends State<RegistrasiPage> {
  final _nama = TextEditingController();
  final _email = TextEditingController();
  final _kelas = TextEditingController();
  final _sandi = TextEditingController();
  final _ulang = TextEditingController();

  void _daftar() {
    final nama = _nama.text.trim();
    final email = _email.text.trim();
    final kelas = _kelas.text.trim();
    if (nama.isEmpty || email.isEmpty || kelas.isEmpty || _sandi.text.isEmpty) {
      _pesan(context, 'Semua kolom wajib diisi');
      return;
    }
    if (!email.contains('@')) {
      _pesan(context, 'Format email tidak valid');
      return;
    }
    if (_sandi.text.length < 6) {
      _pesan(context, 'Password minimal 6 karakter');
      return;
    }
    if (_sandi.text != _ulang.text) {
      _pesan(context, 'Password tidak sama');
      return;
    }
    if (_cariAkun(email) != null) {
      _pesan(context, 'Email sudah terdaftar');
      return;
    }
    final akun = Akun(nama, email, kelas, _sandi.text);
    semuaAkun.add(akun);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => Beranda(akun: akun)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AuthLatar(
      kembali: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Registrasi',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 18),
          IsianTeks(controller: _nama, label: 'Nama lengkap'),
          IsianTeks(
            controller: _email,
            label: 'Email',
            jenis: TextInputType.emailAddress,
          ),
          IsianTeks(controller: _kelas, label: 'Kelas (atau Guru / Umum)'),
          IsianTeks(controller: _sandi, label: 'Password', rahasia: true),
          IsianTeks(controller: _ulang, label: 'Ulangi Password', rahasia: true),
          TombolUtama(teks: 'DAFTAR', onPressed: _daftar),
        ],
      ),
    );
  }
}

class LupaPasswordPage extends StatefulWidget {
  const LupaPasswordPage({super.key});

  @override
  State<LupaPasswordPage> createState() => _LupaPasswordPageState();
}

class _LupaPasswordPageState extends State<LupaPasswordPage> {
  final _email = TextEditingController();

  Future<void> _kirim() async {
    final akun = _cariAkun(_email.text);
    if (akun == null) {
      _pesan(context, 'Email belum terdaftar');
      return;
    }
    final baru = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Atur password baru'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Mode demo: email tidak benar-benar dikirim, jadi password '
              'baru diatur langsung di sini.',
            ),
            const SizedBox(height: 12),
            IsianTeks(controller: baru, label: 'Password baru', rahasia: true),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
    if (!mounted || ok != true) return;
    if (baru.text.length < 6) {
      _pesan(context, 'Password minimal 6 karakter');
      return;
    }
    akun.password = baru.text;
    _pesan(context, 'Password diperbarui, silakan masuk');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return AuthLatar(
      kembali: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Lupa Password',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          const Text(
            'Silakan masukkan email untuk melakukan reset password.',
            textAlign: TextAlign.center,
            style: TextStyle(color: _teksRedup),
          ),
          const SizedBox(height: 18),
          IsianTeks(
            controller: _email,
            label: 'Email',
            jenis: TextInputType.emailAddress,
          ),
          TombolUtama(teks: 'KIRIM', onPressed: _kirim),
        ],
      ),
    );
  }
}

class GantiPasswordPage extends StatefulWidget {
  final Akun akun;
  const GantiPasswordPage({super.key, required this.akun});

  @override
  State<GantiPasswordPage> createState() => _GantiPasswordPageState();
}

class _GantiPasswordPageState extends State<GantiPasswordPage> {
  final _lama = TextEditingController();
  final _baru = TextEditingController();
  final _ulang = TextEditingController();

  void _ganti() {
    if (_lama.text != widget.akun.password) {
      _pesan(context, 'Password lama salah');
      return;
    }
    if (_baru.text.length < 6) {
      _pesan(context, 'Password baru minimal 6 karakter');
      return;
    }
    if (_baru.text != _ulang.text) {
      _pesan(context, 'Password baru tidak sama');
      return;
    }
    widget.akun.password = _baru.text;
    _pesan(context, 'Password berhasil diganti');
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ganti Password')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const Text(
            'Masukkan Password Lama',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          IsianTeks(controller: _lama, label: 'Password Lama', rahasia: true),
          const SizedBox(height: 8),
          const Text(
            'Masukkan Password Baru',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          IsianTeks(controller: _baru, label: 'Password Baru', rahasia: true),
          IsianTeks(
            controller: _ulang,
            label: 'Ulangi Password Baru',
            rahasia: true,
          ),
          TombolUtama(teks: 'Ganti Password', onPressed: _ganti),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// BERANDA (setelah login)
// ---------------------------------------------------------------------------

class Beranda extends StatefulWidget {
  final Akun akun;
  const Beranda({super.key, required this.akun});

  @override
  State<Beranda> createState() => _BerandaState();
}

class _BerandaState extends State<Beranda> {
  int _tab = 0;
  String _cari = '';

  int _tersedia(Buku b) =>
      b.jumlah - semuaRiwayat.where((t) => t.buku == b && t.aktif).length;

  List<Transaksi> _milikku(Buku b) => semuaRiwayat
      .where((t) => t.buku == b && t.akun == widget.akun && t.aktif)
      .toList();

  void _info(String teks) => _pesan(context, teks);

  Future<void> _aksiBuku(Buku b) async {
    final milikku = _milikku(b);
    final tersedia = _tersedia(b);
    final sedangPinjam = milikku.isNotEmpty;

    final pilih = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(b.judul),
        content: Text(
          '${b.kode}\nTersedia $tersedia dari ${b.jumlah}'
          '${sedangPinjam ? '\nKamu sedang meminjam buku ini.' : ''}'
          '${!sedangPinjam && tersedia == 0 ? '\nStok habis.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
          if (sedangPinjam)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'kembali'),
              child: const Text('Kembalikan'),
            )
          else if (tersedia > 0)
            FilledButton(
              onPressed: () => Navigator.pop(ctx, 'pinjam'),
              child: const Text('Pinjam'),
            ),
        ],
      ),
    );

    if (!mounted || pilih == null) return;
    if (pilih == 'pinjam') {
      setState(() => semuaRiwayat.add(Transaksi(b, widget.akun)));
      _info('Berhasil dipinjam: ${b.judul}');
    } else {
      setState(() => milikku.first.waktuKembali = DateTime.now());
      _info('Berhasil dikembalikan: ${b.judul}');
    }
  }

  Future<void> _scan() async {
    final kode = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const ScanPage()),
    );
    if (!mounted || kode == null) return;

    final cocok = daftarBuku.where((b) => _norm(b.kode) == _norm(kode));
    if (cocok.isEmpty) {
      _info('Kode "$kode" tidak dikenal');
      return;
    }
    await _aksiBuku(cocok.first);
  }

  void _tampilQr(Buku b) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(b.judul),
        content: SizedBox(
          width: 220,
          height: 250,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QrImageView(
                data: b.kode,
                size: 200,
                backgroundColor: Colors.white,
              ),
              const SizedBox(height: 8),
              Text(b.kode),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  Future<void> _keluar() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar'),
        content: const Text('Yakin ingin keluar dari akun ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Keluar'),
          ),
        ],
      ),
    );
    if (!mounted || ya != true) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  Widget _tabBuku() {
    final q = _cari.toLowerCase();
    final hasil = daftarBuku
        .where((b) => b.judul.toLowerCase().contains(q) || b.kode.contains(q))
        .toList()
      ..sort((a, b) => a.judul.toLowerCase().compareTo(b.judul.toLowerCase()));

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: TextField(
            decoration: _dekorasi(
              prefixIcon: const Icon(Icons.search),
              hintText: 'Cari judul atau kode',
            ),
            onChanged: (v) => setState(() => _cari = v),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.only(bottom: 90),
            itemCount: hasil.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (ctx, i) {
              final b = hasil[i];
              final t = _tersedia(b);
              return ListTile(
                isThreeLine: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                leading: CircleAvatar(
                  radius: 28,
                  backgroundColor:
                      t > 0 ? const Color(0xFF04342C) : const Color(0xFF501313),
                  child: Text(
                    '$t',
                    style: TextStyle(
                      fontSize: 20,
                      color: t > 0
                          ? const Color(0xFF5DCAA5)
                          : const Color(0xFFF09595),
                    ),
                  ),
                ),
                title: Text(b.judul),
                subtitle: Text('${b.kode} • $penerbit'),
                trailing: IconButton(
                  tooltip: 'Tampilkan QR',
                  icon: const Icon(Icons.qr_code_2, size: 32),
                  onPressed: () => _tampilQr(b),
                ),
                onTap: () => _aksiBuku(b),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _tabRiwayat() {
    final saya =
        semuaRiwayat.where((t) => t.akun == widget.akun).toList().reversed.toList();
    if (saya.isEmpty) {
      return const Center(child: Text('Kamu belum pernah meminjam buku'));
    }
    return ListView.separated(
      itemCount: saya.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (ctx, i) {
        final t = saya[i];
        final kembali = t.waktuKembali;
        return ListTile(
          isThreeLine: kembali != null,
          leading: CircleAvatar(
            backgroundColor:
                t.aktif ? const Color(0xFF412402) : const Color(0xFF04342C),
            child: Icon(
              t.aktif ? Icons.bookmark : Icons.check,
              color: t.aktif
                  ? const Color(0xFFEF9F27)
                  : const Color(0xFF5DCAA5),
            ),
          ),
          title: Text(t.buku.judul),
          subtitle: Text(
            'Dipinjam: ${_fmt(t.waktuPinjam)}'
            '${kembali != null ? '\nDikembalikan: ${_fmt(kembali)}' : ''}',
          ),
          trailing: t.aktif
              ? TextButton(
                  onPressed: () {
                    setState(() => t.waktuKembali = DateTime.now());
                    _info('Berhasil dikembalikan: ${t.buku.judul}');
                  },
                  child: const Text('Kembalikan'),
                )
              : null,
        );
      },
    );
  }

  String get _namaDepan {
    final n = widget.akun.nama.trim().split(' ').first;
    if (n.isEmpty) return 'teman';
    return n[0].toUpperCase() + n.substring(1);
  }

  static const List<List<Color>> _paletSampul = [
    [Color(0xFF26215C), Color(0xFF534AB7), Color(0xFFAFA9EC)],
    [Color(0xFF04342C), Color(0xFF0F6E56), Color(0xFF5DCAA5)],
    [Color(0xFF4A1B0C), Color(0xFF993C1D), Color(0xFFF0997B)],
    [Color(0xFF4B1528), Color(0xFF993556), Color(0xFFED93B1)],
    [Color(0xFF042C53), Color(0xFF185FA5), Color(0xFF85B7EB)],
    [Color(0xFF412402), Color(0xFF854F0B), Color(0xFFEF9F27)],
  ];

  List<Color> _warnaSampul(Buku b) {
    final i =
        b.kode.codeUnits.fold<int>(0, (a, c) => a + c) % _paletSampul.length;
    return _paletSampul[i];
  }

  Widget _kartuBuku(
    Buku b, {
    String? keterangan,
    bool grid = false,
    double tinggiSampul = 200,
  }) {
    final warna = _warnaSampul(b);
    final t = _tersedia(b);
    return GestureDetector(
      onTap: () => _aksiBuku(b),
      child: Container(
        width: grid ? null : 150,
        margin: grid ? EdgeInsets.zero : const EdgeInsets.only(right: 12),
        decoration: BoxDecoration(
          color: _kartu,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: _garis),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: double.infinity,
              height: tinggiSampul,
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(15)),
                child: SampulBuku(
                  buku: b,
                  cadangan:
            Container(
              width: double.infinity,
              height: tinggiSampul,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [warna[0], warna[1]],
                ),
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(15)),
              ),
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(15)),
                child: Stack(
                  children: [
                    Positioned(
                      right: -24,
                      top: -24,
                      child: _bulat(90, 0x1FFFFFFF),
                    ),
                    Positioned(
                      left: 14,
                      bottom: -34,
                      child: _bulat(70, 0x14FFFFFF),
                    ),
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      child: Container(width: 8, color: const Color(0x33000000)),
                    ),
                    Center(
                      child: Container(
                        width: 46,
                        height: 46,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          color: Color(0x26FFFFFF),
                        ),
                        child: Icon(
                          Icons.headphones_rounded,
                          size: 26,
                          color: warna[2],
                        ),
                      ),
                    ),
                    const Positioned(
                      left: 16,
                      bottom: 8,
                      child: Text(
                        'AUDIO',
                        style: TextStyle(
                          fontSize: 10,
                          letterSpacing: 1.6,
                          color: Color(0xCCFFFFFF),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _judulCantik(b.judul),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      height: 1.25,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    keterangan ?? (t > 0 ? 'Tersedia $t' : 'Habis'),
                    style: TextStyle(
                      fontSize: 12,
                      color: keterangan != null
                          ? _unguMuda
                          : (t > 0
                              ? const Color(0xFF5DCAA5)
                              : const Color(0xFFF09595)),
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

  Widget _barisBuku(List<Buku> daftar, {bool populer = false}) {
    return SizedBox(
      height: 292,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: [
          for (final b in daftar)
            _kartuBuku(
              b,
              keterangan: populer ? '${popularitas[b.kode] ?? 0}x dipinjam' : null,
            ),
        ],
      ),
    );
  }

  Widget _gridBuku(List<Buku> daftar) {
    return LayoutBuilder(
      builder: (context, box) {
        final kolom = (box.maxWidth / 170).floor().clamp(2, 8).toInt();
        final lebarSel = (box.maxWidth - (kolom - 1) * 12) / kolom;
        final tinggiSampul = lebarSel * 1.35;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: daftar.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: kolom,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            mainAxisExtent: tinggiSampul + 88,
          ),
          itemBuilder: (context, i) => _kartuBuku(
            daftar[i],
            grid: true,
            tinggiSampul: tinggiSampul,
          ),
        );
      },
    );
  }

  Widget _judulBagian(String teks, {VoidCallback? aksi}) {
    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 10),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 18,
            decoration: BoxDecoration(
              color: _unguMuda,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              teks,
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
          ),
          if (aksi != null)
            TextButton(onPressed: aksi, child: const Text('Lihat semua')),
        ],
      ),
    );
  }

  Widget _statKecil(String angka, String label, {Color warna = const Color(0x33000000)}) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: warna,
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              angka,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: _teksRedup),
            ),
          ],
        ),
      ),
    );
  }

  Widget _menuIkon(
    IconData ikon,
    String teks,
    List<Color> palet,
    VoidCallback aksi,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: aksi,
        child: Column(
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: palet[0],
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(ikon, color: palet[2]),
            ),
            const SizedBox(height: 6),
            Text(teks, style: const TextStyle(fontSize: 12)),
          ],
        ),
      ),
    );
  }

  Widget _tabBeranda() {
    final saya = semuaRiwayat.where((t) => t.akun == widget.akun).toList();
    final aktif = saya.where((t) => t.aktif).toList();
    final totalEks = daftarBuku.fold<int>(0, (a, b) => a + b.jumlah);
    final tersediaSemua =
        daftarBuku.fold<int>(0, (a, b) => a + _tersedia(b));

    final populer = ([...daftarBuku]
          ..sort((a, b) =>
              (popularitas[b.kode] ?? 0).compareTo(popularitas[a.kode] ?? 0)))
        .where((b) => (popularitas[b.kode] ?? 0) > 0)
        .take(8)
        .toList();
    final koleksi = [...daftarBuku]
      ..sort((a, b) => a.judul.toLowerCase().compareTo(b.judul.toLowerCase()));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Row(
            children: [
              const CircleAvatar(
                radius: 22,
                backgroundColor: _unguGelap,
                foregroundColor: _unguMuda,
                child: Icon(Icons.person),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Halo, $_namaDepan!',
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Text(
                      'Yuk, baca buku',
                      style: TextStyle(color: _teksRedup),
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Scan QR',
                icon: const Icon(Icons.qr_code_scanner),
                onPressed: _scan,
              ),
            ],
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: () => setState(() => _tab = 1),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: _kartu,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: _garis),
              ),
              child: const Row(
                children: [
                  Icon(Icons.search, color: _teksRedup),
                  SizedBox(width: 10),
                  Text('Cari buku', style: TextStyle(color: _teksRedup)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          KartuHias(
            warna: const [Color(0xFF4F46C8), Color(0xFF26215C)],
            ikon: Icons.auto_stories_rounded,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Perpustakaan Digital',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  '${daftarBuku.length} judul • $tersediaSemua dari $totalEks eksemplar tersedia',
                  style: const TextStyle(color: _unguMuda),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _statKecil('${aktif.length}', 'Sedang dipinjam'),
                    const SizedBox(width: 10),
                    _statKecil('${saya.length}', 'Total pinjaman'),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                        ),
                        onPressed: _scan,
                        icon: const Icon(Icons.qr_code_scanner),
                        label: const Text('Scan QR'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          minimumSize: const Size.fromHeight(44),
                          foregroundColor: _unguMuda,
                          side: const BorderSide(color: _unguMuda),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () => setState(() => _tab = 2),
                        child: const Text('Riwayat saya'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _menuIkon(Icons.menu_book, 'Koleksi', _paletSampul[0],
                  () => setState(() => _tab = 1)),
              _menuIkon(Icons.history, 'Riwayat', _paletSampul[1],
                  () => setState(() => _tab = 2)),
              _menuIkon(Icons.qr_code_scanner, 'Scan QR', _paletSampul[5], _scan),
              _menuIkon(Icons.person, 'Profil', _paletSampul[4],
                  () => setState(() => _tab = 3)),
            ],
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: _kartu,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: _garis),
            ),
            child: const Row(
              children: [
                Icon(Icons.qr_code_2, size: 40, color: _unguMuda),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cara meminjam',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Scan QR di buku, tekan Pinjam, selesai.',
                        style: TextStyle(color: _teksRedup, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (aktif.isNotEmpty) ...[
            _judulBagian('Sedang kamu pinjam'),
            Card(
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  for (final t in aktif)
                    ListTile(
                      leading: const Icon(
                        Icons.bookmark,
                        color: Color(0xFFEF9F27),
                      ),
                      title: Text(
                        _judulCantik(t.buku.judul),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      subtitle: Text('Sejak ${_fmt(t.waktuPinjam)}'),
                      trailing: TextButton(
                        onPressed: () {
                          setState(() => t.waktuKembali = DateTime.now());
                          _info('Berhasil dikembalikan: ${t.buku.judul}');
                        },
                        child: const Text('Kembalikan'),
                      ),
                    ),
                ],
              ),
            ),
          ],
          if (populer.isNotEmpty) ...[
            _judulBagian('Paling sering dipinjam'),
            _barisBuku(populer, populer: true),
          ],
          _judulBagian('Koleksi perpustakaan (${koleksi.length} buku)'),
          _gridBuku(koleksi),
        ],
      ),
    );
  }

  Widget _menuProfil(
    IconData ikon,
    String teks,
    VoidCallback aksi, {
    Color? warna,
  }) {
    return ListTile(
      leading: Icon(ikon, color: warna ?? _unguMuda),
      title: Text(teks, style: TextStyle(color: warna)),
      trailing: const Icon(Icons.chevron_right, color: _teksRedup),
      onTap: aksi,
    );
  }

  Future<void> _hapusAkun() async {
    final ya = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus akun'),
        content: const Text(
          'Akun dan seluruh riwayat pinjamanmu akan dihapus. '
          'Buku yang sedang dipinjam otomatis dikembalikan.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Batal'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFA32D2D),
            ),
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );
    if (!mounted || ya != true) return;
    semuaRiwayat.removeWhere((t) => t.akun == widget.akun);
    semuaAkun.remove(widget.akun);
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
      (route) => false,
    );
  }

  void _bantuan() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Bantuan'),
        content: const Text(
          '1. Scan QR yang ada di buku, atau ketuk bukunya di daftar.\n'
          '2. Tekan Pinjam. Stok berkurang otomatis.\n'
          '3. Kalau sudah selesai, buka tab Riwayat dan tekan Kembalikan.\n'
          '4. Lupa password? Pakai tautan Lupa Password di layar masuk.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _tentang() {
    showAboutDialog(
      context: context,
      applicationName: 'Perpustakaan QR',
      applicationVersion: '1.0',
      applicationIcon: const Icon(
        Icons.local_library_rounded,
        size: 40,
        color: _unguMuda,
      ),
      children: const [
        Text('Aplikasi peminjaman buku digital dengan scan QR.'),
      ],
    );
  }

  Widget _tabProfil() {
    final a = widget.akun;
    final saya = semuaRiwayat.where((t) => t.akun == a).toList();
    final aktif = saya.where((t) => t.aktif).length;
    final nama = a.nama.trim();
    final inisial = nama.isEmpty ? '?' : nama[0].toUpperCase();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        KartuHias(
          warna: const [Color(0xFF4F46C8), Color(0xFF26215C)],
          padding: const EdgeInsets.all(20),
          child: Row(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: Colors.white,
                foregroundColor: _unguGelap,
                child: Text(
                  inisial,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      a.nama,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(a.email, style: const TextStyle(color: Color(0xFFDAD7FB))),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0x33000000),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'Kelas ${a.kelas}',
                        style: const TextStyle(fontSize: 12),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _statKecil('$aktif', 'Sedang dipinjam', warna: _kartu),
            const SizedBox(width: 10),
            _statKecil('${saya.length}', 'Total pinjaman', warna: _kartu),
          ],
        ),
        const SizedBox(height: 16),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _menuProfil(
                Icons.lock_outline,
                'Ganti Password',
                () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => GantiPasswordPage(akun: a),
                  ),
                ),
              ),
              const Divider(height: 1),
              _menuProfil(
                Icons.person_remove_outlined,
                'Hapus Akun',
                _hapusAkun,
                warna: const Color(0xFFF09595),
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              _menuProfil(Icons.info_outline, 'Tentang', _tentang),
              const Divider(height: 1),
              _menuProfil(Icons.help_outline, 'Bantuan', _bantuan),
              const Divider(height: 1),
              _menuProfil(
                Icons.logout,
                'Keluar',
                _keluar,
                warna: const Color(0xFFF09595),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final judul = ['', 'Koleksi Buku', 'Riwayat Saya', 'Profil'][_tab];
    return Scaffold(
      appBar: _tab == 0 ? null : AppBar(title: Text(judul)),
      body: Stack(
        children: [
          Positioned.fill(child: LatarFoto(gelap: _tab == 0 ? 0.6 : 0.75)),
          Positioned.fill(
            child: [_tabBeranda(), _tabBuku(), _tabRiwayat(), _tabProfil()][_tab],
          ),
        ],
      ),
      floatingActionButton: _tab == 1
          ? FloatingActionButton.extended(
              onPressed: _scan,
              icon: const Icon(Icons.qr_code_scanner),
              label: const Text('Scan QR'),
            )
          : null,
      bottomNavigationBar: NavigationBar(
        backgroundColor: _kartu,
        indicatorColor: _unguGelap,
        selectedIndex: _tab,
        onDestinationSelected: (i) => setState(() => _tab = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_rounded), label: 'Beranda'),
          NavigationDestination(icon: Icon(Icons.menu_book), label: 'Buku'),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Profil'),
        ],
      ),
    );
  }
}
