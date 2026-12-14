import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';

class RegisterPage extends StatefulWidget {
  final ValueChanged<UserAccount> onRegisterSuccess;

  const RegisterPage({super.key, required this.onRegisterSuccess});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _waCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nimCtrl.dispose();
    _waCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    final name = _nameCtrl.text.trim();
    final nim = _nimCtrl.text.trim();
    final wa = _waCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (Firebase.apps.isNotEmpty) {
      try {
        final cred =
            await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: '$nim@lostandfound.ac.id',
          password: password,
        );
        final user = cred.user;
        if (user != null) {
          await user.updateDisplayName(name);
          try {
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .set({
              'name': name,
              'nim': nim,
              'whatsapp': wa,
              'createdAt': FieldValue.serverTimestamp(),
            });
          } catch (_) {}
        }
        if (!mounted) return;
        Navigator.of(context).pop();
        widget.onRegisterSuccess(
            UserAccount(name: name, nim: nim, whatsapp: wa));
        return;
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        if (e.code == 'configuration-not-found' ||
            e.code == 'no-app' ||
            e.code == 'operation-not-allowed') {
          _fallbackLocalRegister(
            name: name,
            nim: nim,
            wa: wa,
            reason:
                'Firebase error (${e.code}). Akun dibuat dalam Mode Database Lokal.',
          );
          return;
        }
        final msg = switch (e.code) {
          'email-already-in-use' => 'NIM sudah terdaftar. Silakan login.',
          'weak-password' => 'Password minimal 6 karakter.',
          _ => e.message ?? 'Registrasi gagal.',
        };
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      } catch (e) {
        if (!mounted) return;
        _fallbackLocalRegister(
          name: name,
          nim: nim,
          wa: wa,
          reason:
              'Firebase tidak merespons ($e). Akun dibuat dalam Mode Database Lokal.',
        );
        return;
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      _fallbackLocalRegister(
        name: name,
        nim: nim,
        wa: wa,
        reason:
            'Firebase belum terkonfigurasi. Akun dibuat dalam Mode Database Lokal.',
      );
    }
  }

  void _fallbackLocalRegister({
    required String name,
    required String nim,
    required String wa,
    required String reason,
  }) {
    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Row(
            children: [
              const Icon(Icons.info_outline, color: Colors.white, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  reason,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
          backgroundColor: Colors.orange.shade800,
        ),
      );
      Navigator.of(context).pop();
    }
    widget.onRegisterSuccess(UserAccount(name: name, nim: nim, whatsapp: wa));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Akun Mahasiswa')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Nama Lengkap', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _nameCtrl,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Andi',
                        prefixIcon: Icon(Icons.person_outline, size: 20),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nama lengkap wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text('NIM / ID Mahasiswa', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _nimCtrl,
                      keyboardType: TextInputType.number,
                      textInputAction: TextInputAction.next,
                      style: AppTheme.monoStyle.copyWith(fontSize: 14),
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 5053251004',
                        prefixIcon: Icon(Icons.badge_outlined, size: 20),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'NIM wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text('Nomor WhatsApp', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _waCtrl,
                      keyboardType: TextInputType.phone,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: 081234567890',
                        prefixIcon: Icon(Icons.call_outlined, size: 20),
                      ),
                      validator: (v) => (v == null || v.trim().isEmpty)
                          ? 'Nomor WhatsApp wajib diisi'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Text('Password', style: theme.textTheme.labelMedium),
                    const SizedBox(height: 4),
                    TextFormField(
                      controller: _passwordCtrl,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        hintText: 'Minimal 6 karakter',
                        prefixIcon: const Icon(Icons.lock_outline, size: 20),
                        suffixIcon: IconButton(
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                            size: 20,
                          ),
                        ),
                      ),
                      validator: (v) => (v == null || v.length < 6)
                          ? 'Password minimal 6 karakter'
                          : null,
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: _isLoading ? null : _submit,
                      child: _isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Daftar'),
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
