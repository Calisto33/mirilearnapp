import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../api/api_exception.dart';
import '../../providers/api_providers.dart';

enum _Channel { paynow, ecocash }

class PaymentChannelScreen extends ConsumerStatefulWidget {
  const PaymentChannelScreen({
    super.key,
    required this.studentId,
    required this.studentFeeId,
    required this.balance,
  });

  final int studentId;
  final int studentFeeId;
  final double balance;

  @override
  ConsumerState<PaymentChannelScreen> createState() => _PaymentChannelScreenState();
}

class _PaymentChannelScreenState extends ConsumerState<PaymentChannelScreen> {
  _Channel _channel = _Channel.paynow;
  late final TextEditingController _amountController;
  final _contactController = TextEditingController();
  bool _submitting = false;
  String? _amountError;
  String? _contactError;
  String? _generalError;

  static final _currency = NumberFormat.currency(symbol: 'US\$ ');
  static final _ecocashPattern = RegExp(r'^07\d{8}$');

  @override
  void initState() {
    super.initState();
    _amountController = TextEditingController(text: widget.balance.toStringAsFixed(2));
  }

  @override
  void dispose() {
    _amountController.dispose();
    _contactController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _amountError = null;
      _contactError = null;
      _generalError = null;
    });

    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _amountError = 'Enter a valid amount.');
      return;
    }
    if (amount > widget.balance) {
      setState(() => _amountError = 'Cannot exceed the outstanding balance.');
      return;
    }

    final contact = _contactController.text.trim();
    if (_channel == _Channel.ecocash && !_ecocashPattern.hasMatch(contact)) {
      setState(() => _contactError = 'Enter a valid EcoCash number, e.g. 0771234567.');
      return;
    }
    if (_channel == _Channel.paynow &&
        !RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(contact)) {
      setState(() => _contactError = 'Enter a valid email address.');
      return;
    }

    setState(() => _submitting = true);

    try {
      final result = await ref.read(parentApiProvider).initiatePayment(
            studentFeeId: widget.studentFeeId,
            channel: _channel == _Channel.paynow ? 'paynow' : 'ecocash',
            amount: amount,
            emailOrPhone: contact,
          );

      if (!mounted) return;

      if (result.redirectUrl != null) {
        await launchUrl(Uri.parse(result.redirectUrl!), mode: LaunchMode.inAppBrowserView);
      }

      if (!mounted) return;
      context.push(
        '/payments/${result.transactionId}/wait',
        extra: {'studentId': widget.studentId},
      );
    } on ApiException catch (e) {
      setState(() {
        _amountError = e.errors?['amount']?.first;
        _contactError = e.errors?['email_or_phone']?.first;
        if (_amountError == null && _contactError == null) _generalError = e.message;
      });
    } catch (e) {
      setState(() => _generalError = 'Something went wrong. Please try again.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pay fees')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Outstanding balance: ${_currency.format(widget.balance)}',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 16),
          SegmentedButton<_Channel>(
            segments: const [
              ButtonSegment(value: _Channel.paynow, label: Text('Paynow')),
              ButtonSegment(value: _Channel.ecocash, label: Text('EcoCash')),
            ],
            selected: {_channel},
            onSelectionChanged: (s) => setState(() {
              _channel = s.first;
              _contactController.clear();
              _contactError = null;
            }),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _amountController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(labelText: 'Amount', errorText: _amountError),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _contactController,
            keyboardType: _channel == _Channel.ecocash
                ? TextInputType.phone
                : TextInputType.emailAddress,
            decoration: InputDecoration(
              labelText: _channel == _Channel.ecocash ? 'EcoCash number' : 'Email for receipt',
              errorText: _contactError,
              hintText: _channel == _Channel.ecocash ? '0771234567' : null,
            ),
          ),
          if (_generalError != null) ...[
            const SizedBox(height: 12),
            Text(_generalError!, style: TextStyle(color: Theme.of(context).colorScheme.error)),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                : const Text('Pay now'),
          ),
        ],
      ),
    );
  }
}
