import 'dart:async';

import 'package:intl/intl.dart';
import 'package:kasirku/colors.dart';
import 'package:kasirku/components/components.dart';
import 'package:kasirku/extentions/currency_extension.dart';
import 'package:kasirku/extentions/string_extention.dart';
import 'package:kasirku/models/transaction_model.dart';
import 'package:kasirku/providers/transaction_provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class HistoryPage extends StatefulWidget {
  const new({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final searchController = TextEditingController();
  final scrollController = ScrollController();
  Timer? _searchDebounce;

  @override
  void initState() {
    super.initState();
    scrollController.addListener(_onScroll);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<TransactionProvider>().loadTransactions(refresh: true);
    });
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    scrollController
      ..removeListener(_onScroll)
      ..dispose();
    searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!scrollController.hasClients) return;
    final position = scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 200) {
      context.read<TransactionProvider>().loadMore();
    }
  }

  void _onSearchChanged(String value) {
    setState(() {});
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      if (!mounted) return;
      context.read<TransactionProvider>().search(value);
    });
  }

  void _clearSearch() {
    _searchDebounce?.cancel();
    searchController.clear();
    setState(() {});
    context.read<TransactionProvider>().clearSearch();
  }

  Color _statusColor(String status) {
    switch (status) {
      case TransactionStatus.menunggu:
        return AppColors.warning;
      case TransactionStatus.diproses:
        return AppColors.primary;
      case TransactionStatus.dibatalkan:
        return AppColors.danger;
      case TransactionStatus.selesai:
      default:
        return AppColors.success;
    }
  }

  void _showTransactionDetail(TransactionModel trx) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return TransactionDetailSheet(
          transaction: trx,
          statusColor: _statusColor(trx.status),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<TransactionProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat')),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 12, 24, 4),
            child: RegularFormInput(
              controller: searchController,
              hintText: 'Cari nomor transaksi (TRX-...)',
              icon: const Icon(LucideIcons.search, size: 22),
              suffixIcon: searchController.text.isNotEmpty
                  ? IconButton(
                      onPressed: _clearSearch,
                      icon: const Icon(LucideIcons.x, size: 18),
                    )
                  : null,
              onChanged: _onSearchChanged,
            ),
          ),
          SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 24),
            scrollDirection: Axis.horizontal,
            child: Row(
              spacing: 12,
              children: TransactionStatus.allTabs.map((item) {
                final isActive = provider.selectedStatus == item;
                return GestureDetector(
                  onTap: () {
                    context.read<TransactionProvider>().setStatus(item);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: isActive
                            ? AppColors.primary
                            : AppColors.secondary,
                      ),
                      borderRadius: BorderRadius.circular(8),
                      color: isActive ? AppColors.primary : null,
                    ),
                    child: RegularText.semiBold(
                      item.capitalize,
                      size: 12,
                      color: isActive ? AppColors.white : null,
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(child: _buildBody(provider)),
        ],
      ),
    );
  }

  Widget _buildBody(TransactionProvider provider) {
    final transactions = provider.transactions;

    if (provider.isLoading && transactions.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.errorMessage != null && transactions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: 12,
            children: [
              RegularText(
                text: provider.errorMessage!,
                textAlign: TextAlign.center,
              ),
              OutlinedButton(
                onPressed: () => provider.loadTransactions(refresh: true),
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    if (transactions.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => provider.loadTransactions(refresh: true),
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 160),
            Center(
              child: RegularText(
                text: 'Belum ada transaksi.',
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      );
    }

    final dateFormat = DateFormat('dd-MM-yy HH.mm');

    return RefreshIndicator(
      onRefresh: () => provider.loadTransactions(refresh: true),
      child: ListView.separated(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(24, 12, 24, 32),
        itemCount: transactions.length + 1,
        separatorBuilder: (context, index) {
          if (index >= transactions.length - 1) {
            return const SizedBox(height: 12);
          }
          return const Divider();
        },
        itemBuilder: (context, index) {
          if (index == transactions.length) {
            if (provider.isLoadingMore) {
              return const Padding(
                padding: EdgeInsets.symmetric(vertical: 16),
                child: Center(
                  child: SizedBox(
                    height: 24,
                    width: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              );
            }
            if (provider.hasMore) {
              return Center(
                child: TextButton(
                  onPressed: provider.loadMore,
                  child: const Text('Muat lebih banyak'),
                ),
              );
            }
            return SubtitleText(
              text:
                  'Menampilkan ${transactions.length} dari ${provider.totalItems} transaksi',
              textAlign: TextAlign.center,
            );
          }

          final trx = transactions[index];
          final statusColor = _statusColor(trx.status);

          return InkWell(
            onTap: () => _showTransactionDetail(trx),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 2,
                      children: [
                        SubtitleText(text: '#${trx.trxId}'),
                        RegularText(
                          text:
                              '${trx.paymentMethod} · ${dateFormat.format(trx.createdAt)}',
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    spacing: 4,
                    children: [
                      _buildStatus(
                        label: trx.status.capitalize,
                        color: statusColor,
                      ),
                      SubtitleText(text: trx.totalAmount.currency),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildStatus({required String label, required Color color}) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: RegularText.semiBold(label, size: 12, color: color),
    );
  }
}
