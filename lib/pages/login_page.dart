import 'package:flutter/material.dart';
import '../models/report_model.dart';
import '../theme/app_theme.dart';

class LoginPage extends StatefulWidget {
  final ValueChanged<UserAccount> onLogin;
  final VoidCallback onToggleTheme;
  final bool isDarkMode;

  const LoginPage({
    super.key,
    required this.onLogin,
    required this.onToggleTheme,
    required this.isDarkMode,
  });

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _nimCtrl = TextEditingController();
  final _waCtrl = TextEditingController();

  @override
  void dispose() {
    _nameCtrl.dispose();
    _nimCtrl.dispose();
    _waCtrl.dispose();
    super.dispose();
  }

  void _fillQuickAccount(UserAccount account) {
    _nameCtrl.text = account.name;
    _nimCtrl.text = account.nim;
    _waCtrl.text = account.whatsapp;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Data akun ${account.name} terisi otomatis. Ketuk "Masuk ke Aplikasi".',
        ),
      ),
    );
  }

  void _submit() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    widget.onLogin(
      UserAccount(
        name: _nameCtrl.text.trim(),
        nim: _nimCtrl.text.trim(),
        whatsapp: _waCtrl.text.trim(),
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
                    const SizedBox(height: 24),
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                'Masuk sebagai Mahasiswa',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 16),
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
                              Text('Nomor Kontak WhatsApp',
                                  style: theme.textTheme.labelMedium),
                              const SizedBox(height: 4),
                              TextFormField(
                                controller: _waCtrl,
                                keyboardType: TextInputType.phone,
                                textInputAction: TextInputAction.done,
                                decoration: const InputDecoration(
                                  hintText: 'Contoh: 081234567890',
                                  prefixIcon: Icon(Icons.call_outlined, size: 20),
                                ),
                                validator: (v) => (v == null || v.trim().isEmpty)
                                    ? 'Nomor WhatsApp wajib diisi'
                                    : null,
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _submit,
                                child: const Text('Masuk ke Aplikasi'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Atau pilih akun cepat',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: UserAccount.quickAccounts.map((acc) {
                        final isFirst = acc == UserAccount.quickAccounts.first;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: isFirst ? 4 : 0,
                              left: isFirst ? 0 : 4,
                            ),
                            child: InkWell(
                              onTap: () => _fillQuickAccount(acc),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: scheme.surface,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: scheme.outlineVariant),
                                ),
                                child: Row(
                                  children: [
                                    CircleAvatar(
                                      radius: 18,
                                      backgroundColor: isFirst
                                          ? scheme.primaryContainer
                                          : scheme.secondaryContainer,
                                      foregroundColor: isFirst
                                          ? scheme.onPrimaryContainer
                                          : scheme.onSecondaryContainer,
                                      child: Text(
                                        acc.initial,
                                        style: theme.textTheme.titleSmall,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            acc.name,
                                            style: theme.textTheme.titleSmall,
                                          ),
                                          Text(
                                            acc.nim,
                                            style: AppTheme.monoStyle.copyWith(
                                              color: scheme.onSurfaceVariant,
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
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