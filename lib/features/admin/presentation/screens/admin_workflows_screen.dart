import 'dart:convert';
import 'dart:ui' as ui;

import 'package:dio/dio.dart';
import 'package:egypto/core/widgets/egypto_loading.dart';
import 'package:egypto/features/admin/data/models/admin_api_requests.dart';
import 'package:egypto/features/admin/presentation/cubit/admin_cubit.dart';
import 'package:egypto/generated/l10n.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AdminCubit>().loadDashboardStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.adminDashboardTitle),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: () => context.read<AdminCubit>().loadDashboardStats(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AdminCubit, AdminState>(
          builder: (context, state) {
            if (state.dashboardLoading && state.dashboardStats == null) {
              return const Center(child: EgyptoLoadingScreen());
            }
            if (state.dashboardError != null && state.dashboardStats == null) {
              return _AdminWorkflowError(
                message: strings.adminLoadError,
                onRetry: () => context.read<AdminCubit>().loadDashboardStats(),
              );
            }
            if (_isEmpty(state.dashboardStats)) {
              return _AdminWorkflowEmpty(message: strings.dashboardStatsEmpty);
            }
            return RefreshIndicator(
              onRefresh: () => context.read<AdminCubit>().loadDashboardStats(),
              child: ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: EdgeInsets.all(16.r),
                children: [
                  if (state.dashboardError != null)
                    _InlineNotice(
                      message: strings.adminLoadError,
                      isError: true,
                    ),
                  if (state.dashboardLoading) const LinearProgressIndicator(),
                  _DynamicDataView(value: state.dashboardStats),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class AdminFinancialScreen extends StatefulWidget {
  const AdminFinancialScreen({super.key});

  @override
  State<AdminFinancialScreen> createState() => _AdminFinancialScreenState();
}

class _AdminFinancialScreenState extends State<AdminFinancialScreen> {
  final _typeController = TextEditingController();
  final _statusController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) context.read<AdminCubit>().loadFinancialQueue();
    });
  }

  @override
  void dispose() {
    _typeController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  void _applyFilters() => context.read<AdminCubit>().loadFinancialQueue(
    type: _typeController.text,
    status: _statusController.text,
  );

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.adminFinancialQueueTitle),
        actions: [
          IconButton(
            tooltip: strings.refresh,
            onPressed: () => context.read<AdminCubit>().loadFinancialQueue(),
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      body: SafeArea(
        child: BlocBuilder<AdminCubit, AdminState>(
          builder: (context, state) {
            final loading = state.financialQueueLoading;
            final queue = state.financialQueue;
            if (loading && queue == null) {
              return const Center(child: EgyptoLoadingScreen());
            }
            if (state.financialQueueError != null && queue == null) {
              return _AdminWorkflowError(
                message: strings.adminLoadError,
                onRetry: _applyFilters,
              );
            }
            return Column(
              children: [
                Padding(
                  padding: EdgeInsets.fromLTRB(16.w, 10.h, 16.w, 4.h),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _typeController,
                              textInputAction: TextInputAction.next,
                              decoration: InputDecoration(
                                labelText: strings.adminFinancialTypeFilter,
                              ),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          Expanded(
                            child: TextField(
                              controller: _statusController,
                              textInputAction: TextInputAction.search,
                              onSubmitted: (_) => _applyFilters(),
                              decoration: InputDecoration(
                                labelText: strings.adminFinancialStatusFilter,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          Expanded(
                            child: FilledButton.tonal(
                              onPressed: loading ? null : _applyFilters,
                              child: Text(strings.applyFinancialFilters),
                            ),
                          ),
                          SizedBox(width: 8.w),
                          IconButton(
                            tooltip: strings.clearStatusFilter,
                            onPressed: loading
                                ? null
                                : () {
                                    _typeController.clear();
                                    _statusController.clear();
                                    context
                                        .read<AdminCubit>()
                                        .loadFinancialQueue(
                                          type: '',
                                          status: '',
                                        );
                                  },
                            icon: const Icon(Icons.clear_all_rounded),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                if (loading) const LinearProgressIndicator(),
                if (state.financialQueueError != null)
                  _InlineNotice(message: strings.adminLoadError, isError: true),
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Text(
                    strings.financialQueueSchemaNote,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
                Padding(
                  padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 4.h),
                  child: Wrap(
                    spacing: 8.w,
                    runSpacing: 4.h,
                    alignment: WrapAlignment.center,
                    children: [
                      OutlinedButton.icon(
                        onPressed: () =>
                            _openAction(context, _FinancialActionKind.payout),
                        icon: const Icon(Icons.call_made_rounded),
                        label: Text(strings.executePayout),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _openAction(context, _FinancialActionKind.refund),
                        icon: const Icon(Icons.assignment_return_outlined),
                        label: Text(strings.executeRefund),
                      ),
                      OutlinedButton.icon(
                        onPressed: () =>
                            _openAction(context, _FinancialActionKind.dispute),
                        icon: const Icon(Icons.gavel_outlined),
                        label: Text(strings.resolveDispute),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _isEmpty(queue)
                      ? _AdminWorkflowEmpty(
                          message: strings.adminFinancialQueueEmpty,
                        )
                      : RefreshIndicator(
                          onRefresh: () =>
                              context.read<AdminCubit>().loadFinancialQueue(),
                          child: ListView(
                            physics: const AlwaysScrollableScrollPhysics(),
                            padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 24.h),
                            children: [_DynamicDataView(value: queue)],
                          ),
                        ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Future<void> _openAction(
    BuildContext context,
    _FinancialActionKind kind,
  ) async {
    final cubit = context.read<AdminCubit>();
    await Navigator.of(context).push<void>(
      MaterialPageRoute<void>(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: _FinancialActionScreen(kind: kind),
        ),
      ),
    );
  }
}

enum _FinancialActionKind { payout, refund, dispute }

class _FinancialActionScreen extends StatefulWidget {
  const _FinancialActionScreen({required this.kind});

  final _FinancialActionKind kind;

  @override
  State<_FinancialActionScreen> createState() => _FinancialActionScreenState();
}

class _FinancialActionScreenState extends State<_FinancialActionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _resourceId = TextEditingController();
  final _amount = TextEditingController();
  final _currency = TextEditingController();
  final _externalReference = TextEditingController();
  final _recipientIdentifier = TextEditingController();
  final _resolution = TextEditingController();
  final _notes = TextEditingController();
  DateTime? _transactionTime;
  PlatformFile? _evidence;
  bool _isWorking = false;

  bool get _isDispute => widget.kind == _FinancialActionKind.dispute;

  @override
  void dispose() {
    _resourceId.dispose();
    _amount.dispose();
    _currency.dispose();
    _externalReference.dispose();
    _recipientIdentifier.dispose();
    _resolution.dispose();
    _notes.dispose();
    super.dispose();
  }

  String _title(S strings) => switch (widget.kind) {
    _FinancialActionKind.payout => strings.executePayout,
    _FinancialActionKind.refund => strings.executeRefund,
    _FinancialActionKind.dispute => strings.resolveDispute,
  };

  Future<void> _chooseEvidence() async {
    try {
      final file = await FilePicker.pickFile(type: FileType.any);
      if (!mounted || file == null) return;
      setState(() => _evidence = file);
    } on Object {
      if (mounted) {
        _showMessage(
          context,
          S.of(context).evidenceSelectionError,
          error: true,
        );
      }
    }
  }

  Future<void> _chooseTransactionTime() async {
    final now = _transactionTime ?? DateTime.now();
    final date = await showDatePicker(
      context: context,
      initialDate: DateTime(now.year, now.month, now.day),
      firstDate: DateTime(1),
      lastDate: DateTime(9999, 12, 31),
    );
    if (!mounted || date == null) return;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(now),
    );
    if (!mounted || time == null) return;
    setState(
      () => _transactionTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ),
    );
  }

  Future<void> _submit() async {
    final strings = S.of(context);
    if (_formKey.currentState?.validate() != true) return;
    if (!_isDispute && _transactionTime == null) {
      _showMessage(context, strings.transactionTimestampRequired, error: true);
      return;
    }
    if (!_isDispute && _evidence == null) {
      _showMessage(context, strings.evidenceFileRequired, error: true);
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(strings.confirmFinancialActionTitle),
        content: Text(strings.confirmFinancialActionMessage(_title(strings))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;

    setState(() => _isWorking = true);
    final cubit = context.read<AdminCubit>();
    final id = _resourceId.text.trim();
    final bool succeeded;
    try {
      if (_isDispute) {
        succeeded = await cubit.resolveFinancialDispute(
          id,
          ResolveDisputeRequest(
            resolution: _resolution.text.trim(),
            notes: _notes.text.trim(),
          ),
        );
      } else {
        final amountText = _amount.text.trim();
        final request = FinancialExecutionRequest(
          amount: amountText.isEmpty ? null : double.parse(amountText),
          currency: _currency.text.trim(),
          transactionTimestamp: _transactionTime!.toUtc().toIso8601String(),
          externalReference: _externalReference.text.trim(),
          recipientIdentifier: _recipientIdentifier.text.trim(),
        );
        request.validate();
        final evidence = await _toMultipartFile(_evidence!);
        succeeded = widget.kind == _FinancialActionKind.payout
            ? await cubit.executeFinancialPayout(id, request, evidence)
            : await cubit.executeFinancialRefund(id, request, evidence);
      }
    } on Object {
      if (mounted) {
        setState(() => _isWorking = false);
        _showMessage(context, strings.adminActionError, error: true);
      }
      return;
    }
    if (!mounted) return;
    setState(() => _isWorking = false);
    if (succeeded) {
      _showMessage(context, strings.financialActionSucceeded);
      Navigator.of(context).pop();
    } else {
      _showMessage(context, strings.adminActionError, error: true);
    }
  }

  Future<MultipartFile> _toMultipartFile(PlatformFile file) async {
    return MultipartFile.fromBytes(
      await file.readAsBytes(),
      filename: file.name,
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = S.of(context);
    final locale = Localizations.localeOf(context).toLanguageTag();
    return Scaffold(
      appBar: AppBar(title: Text(_title(strings))),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 32.h),
            children: [
              TextFormField(
                controller: _resourceId,
                textDirection: ui.TextDirection.ltr,
                decoration: InputDecoration(
                  labelText: _isDispute
                      ? strings.disputeIdLabel
                      : strings.financialResourceId,
                ),
                validator: (value) {
                  final id = value?.trim() ?? '';
                  if (id.isEmpty) return strings.requiredField;
                  return _isUuid(id) ? null : strings.invalidUuid;
                },
              ),
              if (_isDispute) ...[
                SizedBox(height: 12.h),
                TextFormField(
                  controller: _resolution,
                  decoration: InputDecoration(
                    labelText: strings.disputeResolutionLabel,
                  ),
                  validator: (value) => value?.trim().isNotEmpty == true
                      ? null
                      : strings.requiredField,
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: _notes,
                  minLines: 3,
                  maxLines: 5,
                  decoration: InputDecoration(
                    labelText: strings.disputeNotesLabel,
                  ),
                  validator: (value) => value?.trim().isNotEmpty == true
                      ? null
                      : strings.requiredField,
                ),
              ] else ...[
                SizedBox(height: 12.h),
                TextFormField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: strings.financialAmountOptionalLabel,
                  ),
                  validator: (value) {
                    if (value?.trim().isEmpty == true) return null;
                    final amount = double.tryParse(value!.trim());
                    return amount == null ||
                            !amount.isFinite ||
                            amount < 0.01 ||
                            amount > 7.922816251426434e28
                        ? strings.financialAmountInvalid
                        : null;
                  },
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: _currency,
                  decoration: InputDecoration(
                    labelText: strings.transactionCurrency,
                  ),
                  validator: (value) => value?.trim().isNotEmpty == true
                      ? null
                      : strings.requiredField,
                ),
                SizedBox(height: 12.h),
                OutlinedButton.icon(
                  onPressed: _isWorking ? null : _chooseTransactionTime,
                  icon: const Icon(Icons.schedule_rounded),
                  label: Text(
                    _transactionTime == null
                        ? strings.chooseTransactionTimestamp
                        : DateFormat.yMd(locale)
                              .add_jm()
                              .format(_transactionTime!),
                  ),
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: _externalReference,
                  decoration: InputDecoration(
                    labelText: strings.externalTransactionReference,
                  ),
                  validator: (value) => value?.trim().isNotEmpty == true
                      ? null
                      : strings.requiredField,
                ),
                SizedBox(height: 12.h),
                TextFormField(
                  controller: _recipientIdentifier,
                  decoration: InputDecoration(
                    labelText: strings.financialRecipientIdentifierLabel,
                  ),
                  validator: (value) => value?.trim().isNotEmpty == true
                      ? null
                      : strings.requiredField,
                ),
                SizedBox(height: 12.h),
                OutlinedButton.icon(
                  onPressed: _isWorking ? null : _chooseEvidence,
                  icon: const Icon(Icons.attach_file_rounded),
                  label: Text(
                    _evidence?.name ?? strings.selectEvidenceFile,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
              SizedBox(height: 20.h),
              FilledButton(
                onPressed: _isWorking ? null : _submit,
                child: _isWorking
                    ? SizedBox.square(
                        dimension: 18.r,
                        child: const CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(_title(strings)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

bool _isUuid(String value) =>
    RegExp(r'^[0-9a-fA-F]{8}-(?:[0-9a-fA-F]{4}-){3}[0-9a-fA-F]{12}$')
        .hasMatch(value);

class _DynamicDataView extends StatelessWidget {
  const _DynamicDataView({required this.value});

  final Object? value;

  @override
  Widget build(BuildContext context) {
    if (value is Map) {
      final map = value as Map;
      if (map.isEmpty) return const SizedBox.shrink();
      return Column(
        children: map.entries
            .map(
              (entry) => Card(
                child: _DynamicDataItem(
                  label: entry.key.toString(),
                  value: entry.value,
                ),
              ),
            )
            .toList(growable: false),
      );
    }
    if (value is List) {
      final list = value as List;
      if (list.isEmpty) return const SizedBox.shrink();
      return Column(
        children: [
          for (var index = 0; index < list.length; index++)
            Card(
              child: _DynamicDataItem(
                label: '${index + 1}',
                value: list[index],
              ),
            ),
        ],
      );
    }
    return Card(
      child: Padding(
        padding: EdgeInsets.all(14.r),
        child: SelectableText(_displayScalar(value)),
      ),
    );
  }
}

class _DynamicDataItem extends StatelessWidget {
  const _DynamicDataItem({required this.label, required this.value});

  final String label;
  final Object? value;

  @override
  Widget build(BuildContext context) {
    if (value is Map || value is List) {
      return ExpansionTile(
        title: Text(label),
        childrenPadding: EdgeInsetsDirectional.fromSTEB(12.w, 0, 12.w, 12.h),
        children: [_DynamicDataView(value: value)],
      );
    }
    return ListTile(
      title: Text(label),
      subtitle: SelectableText(_displayScalar(value)),
    );
  }
}

class _AdminWorkflowError extends StatelessWidget {
  const _AdminWorkflowError({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(24.r),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message, textAlign: TextAlign.center),
          SizedBox(height: 12.h),
          FilledButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(S.of(context).retry),
          ),
        ],
      ),
    ),
  );
}

class _AdminWorkflowEmpty extends StatelessWidget {
  const _AdminWorkflowEmpty({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Center(
    child: Padding(
      padding: EdgeInsets.all(24.r),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      ),
    ),
  );
}

class _InlineNotice extends StatelessWidget {
  const _InlineNotice({required this.message, required this.isError});

  final String message;
  final bool isError;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 4.h),
    child: Text(
      message,
      style: TextStyle(
        color: isError ? Theme.of(context).colorScheme.error : null,
      ),
    ),
  );
}

bool _isEmpty(Object? value) =>
    value == null ||
    (value is Map && value.isEmpty) ||
    (value is List && value.isEmpty);

String _displayScalar(Object? value) => value == null
    ? ''
    : value is String || value is num || value is bool
    ? value.toString()
    : const JsonEncoder.withIndent('  ').convert(value);

void _showMessage(BuildContext context, String message, {bool error = false}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: error ? Theme.of(context).colorScheme.error : null,
        content: Text(message),
      ),
    );
}
