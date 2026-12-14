import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';
import 'register_page.dart';

class LoginPage extends StatefulWidget {
  final ValueChanged<UserAccount> onLogin;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;
  final String? firebaseError;

  const LoginPage({
    super.key,
    required this.onLogin,
    required this.onToggleTheme,
    required this.isDarkMode,
    this.firebaseError,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nimCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  bool _obscurePassword = true;
  bool _isLoading = false;

  bool get _isFirebaseReady =>
      widget.firebaseError == null && Firebase.apps.isNotEmpty;

  @override
  void dispose() {
    _nimCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _isLoading = true);
    final nim = _nimCtrl.text.trim();
    final password = _passwordCtrl.text;

    if (_isFirebaseReady) {
      try {
        final cred = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: '$nim@lostandfound.ac.id',
          password: password,
        );
        final user = cred.user;
        String name = user?.displayName ?? 'Mahasiswa ($nim)';
        String wa = '-';

        if (user != null) {
          try {
            final doc = await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get();
            final data = doc.data();
            if (data != null) {
              name = (data['name'] as String?) ?? name;
              wa = (data['whatsapp'] as String?) ?? wa;
            }
          } catch (_) {}
        }

        if (!mounted) return;
        widget.onLogin(UserAccount(name: name, nim: nim, whatsapp: wa));
        return;
      } on FirebaseAuthException catch (e) {
        if (!mounted) return;
        if (e.code == 'configuration-not-found' ||
            e.code == 'no-app' ||
            e.code == 'operation-not-allowed') {
          _fallbackLocalLogin(
            nim: nim,
            reason:
                'Firebase error (${e.code}). Mengakses aplikasi dengan Mode Database Lokal.',
          );
          return;
        }
        final msg = switch (e.code) {
          'user-not-found' || 'invalid-credential' => 'NIM atau password salah.',
          'wrong-password' => 'Password salah.',
          _ => e.message ?? 'Gagal masuk.',
        };
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
      } catch (e) {
        if (!mounted) return;
        _fallbackLocalLogin(
          nim: nim,
          reason: 'Firebase tidak merespons ($e). Menggunakan Database Lokal.',
        );
        return;
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    } else {
      _fallbackLocalLogin(
        nim: nim,
        reason:
            'Firebase tidak terhubung / Configuration Not Found. Menggunakan Database Lokal.',
      );
    }
  }

  void _fallbackLocalLogin({required String nim, required String reason}) {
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
    }
    widget.onLogin(
      UserAccount(
        name: 'Mahasiswa ($nim)',
        nim: nim,
        whatsapp: '081234567890',
      ),
    );
  }

  void _openRegister() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => RegisterPage(onRegisterSuccess: widget.onLogin),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight - 32),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Align(
                      alignment: Alignment.centerRight,
                      child: IconButton.outlined(
                        onPressed: widget.onToggleTheme,
                        tooltip: 'Ubah tema terang atau gelap',
                        icon: Icon(
                          widget.isDarkMode
                              ? Icons.light_mode_outlined
                              : Icons.dark_mode_outlined,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: scheme.primary,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(
                          Icons.travel_explore,
                          color: scheme.onPrimary,
                          size: 28,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Lost&Found',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.displaySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Campus Multi-User Reporting',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _FirebaseStatusBanner(
                      isReady: _isFirebaseReady,
                      error: widget.firebaseError,
                    ),
                    const SizedBox(height: 16),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Masuk dengan NIM',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 16),
                              Text('NIM / ID Mahasiswa',
                                  style: theme.textTheme.labelMedium),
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
                              Text('Password', style: theme.textTheme.labelMedium),
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: _passwordCtrl,
                                obscureText: _obscurePassword,
                                textInputAction: TextInputAction.done,
                                decoration: InputDecoration(
                                  hintText: 'Masukkan password',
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
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Password wajib diisi'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _isLoading ? null : _submit,
                                child: _isLoading
                                    ? const SizedBox(
                                        height: 20,
                                        width: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Text('Masuk ke Aplikasi'),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _openRegister,
                                child: const Text('Belum punya akun? Daftar'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(height: 24),
                    Text(
                      'Sistem Pelaporan Barang Kampus Multi-User',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.outline,
                      ),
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

class _FirebaseStatusBanner extends StatelessWidget {
  final bool isReady;
  final String? error;

  const _FirebaseStatusBanner({required this.isReady, this.error});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = isReady ? scheme.primaryContainer : scheme.tertiaryContainer;
    final fg = isReady ? scheme.onPrimaryContainer : scheme.onTertiaryContainer;
    final text = isReady
        ? 'Firebase Terhubung (Online)'
        : 'Firebase Tidak Terhubung — Mode Database Lokal Aktif';

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isReady ? Icons.cloud_done_outlined : Icons.storage_outlined,
            size: 18,
            color: fg,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg),
            ),
          ),
        ],
      ),
    );
  }
}
