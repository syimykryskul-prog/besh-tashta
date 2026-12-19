import 'dart:async';

import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/backend/config.dart';
import '../data/repo.dart';
import '../l10n/app_localizations.dart';
import '../theme.dart';
import 'common.dart';

/// Оплата через ELQR (с сервером).
///
/// Сервер создаёт QR (elqr-create), окно ждёт, пока банк подтвердит
/// оплату вебхуком, и проверяет статус платежа каждые 3 секунды.
/// Возвращает id платежа, если оплата прошла, иначе null.
Future<String?> showPaymentSheet(
  BuildContext context, {
  required String purpose,
  int? amount,
  String? fundraiserId,
  String? lotId,
  bool anonymous = false,
}) => showModalBottomSheet<String>(
  context: context,
  isScrollControlled: true,
  showDragHandle: true,
  isDismissible: false,
  builder: (_) => _PaymentSheet(
    purpose: purpose,
    amount: amount,
    fundraiserId: fundraiserId,
    lotId: lotId,
    anonymous: anonymous,
  ),
);

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({
    required this.purpose,
    this.amount,
    this.fundraiserId,
    this.lotId,
    this.anonymous = false,
  });
  final String purpose;
  final int? amount;
  final String? fundraiserId;
  final String? lotId;
  final bool anonymous;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  PaymentTicket? _ticket;
  AppError? _error;
  String _status = 'created';
  bool _busy = false;
  Timer? _poll;
  Timer? _clock;

  @override
  void initState() {
    super.initState();
    _create();
  }

  @override
  void dispose() {
    _poll?.cancel();
    _clock?.cancel();
    super.dispose();
  }

  Future<void> _create() async {
    setState(() {
      _error = null;
      _ticket = null;
      _status = 'created';
    });
    try {
      final t = await Repo.startPayment(
        purpose: widget.purpose,
        amount: widget.amount,
        fundraiserId: widget.fundraiserId,
        lotId: widget.lotId,
        anonymous: widget.anonymous,
      );
      if (!mounted) return;
      setState(() => _ticket = t);
      _poll = Timer.periodic(const Duration(seconds: 3), (_) => _check());
      _clock = Timer.periodic(const Duration(seconds: 20), (_) {
        if (mounted) setState(() {});
      });
    } catch (e) {
      if (mounted) setState(() => _error = AppError.from(e));
    }
  }

  Future<void> _check({bool manual = false}) async {
    final t = _ticket;
    if (t == null || _status != 'created') return;
    try {
      final s = await Repo.paymentStatus(t.id);
      if (!mounted) return;
      if (s == 'created' && DateTime.now().isAfter(t.expiresAt)) {
        _stop('expired');
      } else if (s != 'created') {
        _stop(s);
      } else if (manual) {
        final l = AppLocalizations.of(context)!;
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l.payNotYet)));
      }
    } catch (_) {
      // Связь пропала — проверим в следующий раз.
    }
  }

  Future<void> _stop(String status) async {
    _poll?.cancel();
    _clock?.cancel();
    setState(() => _status = status);
    if (status == 'paid') {
      await Repo.afterPayment();
      if (mounted) Navigator.pop(context, _ticket!.id);
    }
  }

  Future<void> _openBank() async {
    final url = _ticket?.payUrl;
    if (url == null) return;
    // На iOS оплата — только во внешнем браузере / приложении банка
    // (правила App Store для пожертвований).
    await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
  }

  Future<void> _testPay() async {
    setState(() => _busy = true);
    try {
      await Repo.mockPay(_ticket!.id);
      await _check();
    } catch (e) {
      Repo.showError(e);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final lang = Localizations.localeOf(context).languageCode;
    final t = _ticket;
    final children = <Widget>[];

    if (_error != null) {
      children.addAll([
        Icon(Icons.error_outline, size: 48, color: AppColors.urgent),
        const SizedBox(height: 10),
        Text(_error!.text(lang), textAlign: TextAlign.center),
        const SizedBox(height: 16),
        FilledButton(onPressed: _create, child: Text(l.retry)),
      ]);
    } else if (t == null) {
      children.addAll([
        const SizedBox(height: 24),
        const Center(child: CircularProgressIndicator()),
        const SizedBox(height: 12),
        Text(l.payCreating, textAlign: TextAlign.center),
        const SizedBox(height: 24),
      ]);
    } else if (_status == 'expired' ||
        _status == 'failed' ||
        _status == 'cancelled') {
      children.addAll([
        Icon(Icons.timer_off_outlined, size: 48, color: AppColors.urgent),
        const SizedBox(height: 10),
        Text(
          _status == 'expired' ? l.payExpired : l.payFailed,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: _create, child: Text(l.retry)),
      ]);
    } else {
      final left = t.expiresAt
          .difference(DateTime.now())
          .inMinutes
          .clamp(0, 999);
      children.addAll([
        Text(
          l.pay(l.som(fmt(t.amount))),
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        const SizedBox(height: 12),
        if (t.qr != null && t.qr!.isNotEmpty)
          Center(
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.line, width: 2),
              ),
              child: QrImageView(
                key: const Key('elqrCode'),
                data: t.qr!,
                size: 200,
                backgroundColor: Colors.white,
              ),
            ),
          ),
        const SizedBox(height: 10),
        Text(
          l.payWaiting,
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 13),
        ),
        const SizedBox(height: 4),
        Text(
          l.payTimeLeft(left),
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 12),
        ),
        const SizedBox(height: 12),
        const LinearProgressIndicator(),
        const SizedBox(height: 16),
        if (t.payUrl != null)
          FilledButton.icon(
            onPressed: _openBank,
            icon: const Icon(Icons.open_in_new),
            label: Text(l.payOpenBank),
          ),
        if (BackendConfig.elqrMock) ...[
          const SizedBox(height: 8),
          OutlinedButton.icon(
            key: const Key('mockPay'),
            onPressed: _busy ? null : _testPay,
            icon: const Icon(Icons.science_outlined),
            label: Text(l.payTest),
          ),
        ],
        TextButton(
          onPressed: () => _check(manual: true),
          child: Text(l.payCheck),
        ),
      ]);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ...children,
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.close),
          ),
        ],
      ),
    );
  }
}
