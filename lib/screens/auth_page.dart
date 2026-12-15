import 'package:flutter/material.dart';

import '../services/auth_service.dart';
import '../state/app_state.dart';
import '../theme.dart';
import '../widgets/common.dart';

/// H02 - Masuk dan Daftar (US02). Memakai Firebase Authentication,
/// atau simulasi lokal bila Firebase belum dikonfigurasi.
class AuthPage extends StatefulWidget {
  const AuthPage({super.key});

  @override
  State<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends State<AuthPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _register = false;
  bool _hide = true;
  bool _busy = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final s = (v ?? '').trim();
    if (s.isEmpty) return 'Email wajib diisi';
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(s)) {
      return 'Format email tidak valid';
    }
    return null;
  }

  String? _validatePassword(String? v) {
    if ((v ?? '').isEmpty) return 'Kata sandi wajib diisi';
    if (_register && v!.length < 6) return 'Minimal 6 karakter';
    return null;
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    final app = AppScope.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    try {
      if (_register) {
        await app.register(_name.text, _email.text, _password.text);
      } else {
        await app.signIn(_email.text, _password.text);
      }
    } on AuthException catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(e.message)));
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Terjadi kesalahan. Coba lagi.')),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final app = AppScope.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    width: 56,
                    height: 56,
                    alignment: Alignment.center,
                    decoration: const BoxDecoration(
                      color: C.pink,
                      shape: BoxShape.circle,
                    ),
                    child: const Text(
                      'R',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Rencove Journey',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: C.plum,
                  ),
                ),
                const Text(
                  'Tenang dan terencana',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.muted),
                ),
                const SizedBox(height: 20),
                if (app.auth.isLocal)
                  const Banner2(
                    text:
                        'Mode lokal: Firebase belum dikonfigurasi, jadi login hanya simulasi di perangkat ini.',
                  ),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Masuk')),
                    ButtonSegment(value: true, label: Text('Daftar')),
                  ],
                  selected: {_register},
                  showSelectedIcon: false,
                  onSelectionChanged: (s) =>
                      setState(() => _register = s.first),
                ),
                const SizedBox(height: 16),
                if (_register) ...[
                  TextFormField(
                    controller: _name,
                    textCapitalization: TextCapitalization.words,
                    decoration: const InputDecoration(labelText: 'Nama'),
                    validator: (v) =>
                        (v ?? '').trim().isEmpty ? 'Nama wajib diisi' : null,
                  ),
                  const SizedBox(height: 12),
                ],
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: _validateEmail,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _password,
                  obscureText: _hide,
                  decoration: InputDecoration(
                    labelText: 'Kata sandi',
                    suffixIcon: TextButton(
                      onPressed: () => setState(() => _hide = !_hide),
                      child: Text(
                        _hide ? 'Lihat' : 'Sembunyi',
                        style: const TextStyle(
                          color: C.pink,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  validator: _validatePassword,
                ),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => showSoon(context, 'Reset kata sandi'),
                    child: const Text(
                      'Lupa kata sandi?',
                      style: TextStyle(color: C.pink),
                    ),
                  ),
                ),
                PrimaryButton(
                  label: _register ? 'Daftar' : 'Masuk',
                  onPressed: _submit,
                  loading: _busy,
                ),
                const SizedBox(height: 14),
                const Row(
                  children: [
                    Expanded(child: Divider(color: C.line)),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      child: Text('atau', style: TextStyle(color: C.muted)),
                    ),
                    Expanded(child: Divider(color: C.line)),
                  ],
                ),
                const SizedBox(height: 14),
                SecondaryButton(
                  label: 'Lanjutkan dengan Google',
                  onPressed: () => showSoon(context, 'Masuk dengan Google'),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Dengan masuk, kamu menyetujui Kebijakan Privasi dan Ketentuan Layanan. Data keuanganmu tidak dibagikan.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: C.muted, fontSize: 11.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
