import 'package:flutter/material.dart';
import 'models/report_model.dart';
import 'pages/add_edit_report_page.dart';
import 'pages/dashboard_page.dart';
import 'pages/login_page.dart';
import 'pages/profile_page.dart';
import 'pages/report_detail_page.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  bool _isDarkMode = false;
  UserAccount? _activeUser;
  final List<ItemReport> _reports = [];

  void _toggleTheme() {
    setState(() {
      _isDarkMode = !_isDarkMode;
    });
  }

  void _handleLogin(UserAccount account) {
    setState(() {
      _activeUser = account;
    });
  }

  void _handleLogout() {
    setState(() {
      _activeUser = null;
    });
  }

  void _saveReport(ItemReport report) {
    setState(() {
      final index = _reports.indexWhere((r) => r.id == report.id);
      if (index >= 0) {
        _reports[index] = report;
      } else {
        _reports.insert(0, report);
      }
    });
  }

  void _deleteReport(String reportId) {
    setState(() {
      _reports.removeWhere((r) => r.id == reportId);
    });
  }

  void _markResolved(ItemReport report) {
    setState(() {
      final index = _reports.indexWhere((r) => r.id == report.id);
      if (index >= 0) {
        _reports[index] = report.copyWith(status: ReportStatus.selesai);
      }
    });
  }

  void _openCreateReport(BuildContext context) {
    final user = _activeUser;
    if (user == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => AddEditReportPage(
          activeUser: user,
          isDarkMode: _isDarkMode,
          onToggleTheme: _toggleTheme,
          onSave: (report) {
            _saveReport(report);
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }

  void _openEditReport(BuildContext context, ItemReport report) {
    final user = _activeUser;
    if (user == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => AddEditReportPage(
          activeUser: user,
          initialReport: report,
          isDarkMode: _isDarkMode,
          onToggleTheme: _toggleTheme,
          onSave: (updated) {
            _saveReport(updated);
            Navigator.of(ctx).pop();
          },
        ),
      ),
    );
  }

  void _openReportDetail(BuildContext context, ItemReport report) {
    final user = _activeUser;
    if (user == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) {
          final currentReport = _reports.firstWhere(
            (r) => r.id == report.id,
            orElse: () => report,
          );
          return ReportDetailPage(
            report: currentReport,
            activeUser: user,
            isDarkMode: _isDarkMode,
            onToggleTheme: _toggleTheme,
            onMarkResolved: () => _markResolved(currentReport),
            onEdit: () => _openEditReport(ctx, currentReport),
            onDelete: () {
              _deleteReport(currentReport.id);
              Navigator.of(ctx).pop();
            },
            onContactReporter: () {
              ScaffoldMessenger.of(ctx).showSnackBar(
                SnackBar(
                  content: Text(
                    'Hubungi ${currentReport.reporterName} via WhatsApp: ${currentReport.reporterWhatsapp}',
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _openProfile(BuildContext context) {
    final user = _activeUser;
    if (user == null) return;
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (ctx) => ProfilePage(
          activeUser: user,
          allReports: _reports,
          isDarkMode: _isDarkMode,
          onToggleTheme: _toggleTheme,
          onLogout: () {
            Navigator.of(ctx).pop();
            _handleLogout();
          },
          onSelectReport: (report) => _openReportDetail(ctx, report),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Lost & Found Kampus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: _isDarkMode ? ThemeMode.dark : ThemeMode.light,
      home: Builder(
        builder: (context) {
          final user = _activeUser;
          if (user == null) {
            return LoginPage(
              onLogin: _handleLogin,
              onToggleTheme: _toggleTheme,
              isDarkMode: _isDarkMode,
            );
          }
          return DashboardPage(
            activeUser: user,
            reports: _reports,
            isDarkMode: _isDarkMode,
            onToggleTheme: _toggleTheme,
            onOpenProfile: () => _openProfile(context),
            onCreateReport: () => _openCreateReport(context),
            onSelectReport: (report) => _openReportDetail(context, report),
          );
        },
      ),
    );
  }
}
