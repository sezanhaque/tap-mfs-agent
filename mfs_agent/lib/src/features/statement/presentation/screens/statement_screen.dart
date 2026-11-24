import 'package:agentapp/helper/colors_utils.dart';
import 'package:agentapp/receipt_kit/receipt/receipt.dart';
import 'package:agentapp/receipt_kit/ui/kit_error_state.dart';
import 'package:agentapp/receipt_kit/ui/kit_tokens.dart';
import 'package:agentapp/src/features/statement/domain/repositories/statement_repository.dart';
import 'package:agentapp/src/features/statement/presentation/bloc/statement_bloc.dart';
import 'package:agentapp/src/features/statement/presentation/bloc/statement_event.dart';
import 'package:agentapp/src/features/statement/presentation/bloc/statement_state.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/manual_receipt_form.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/mini_statement_tile.dart';
import 'package:agentapp/src/features/statement/presentation/widgets/statement_detail_sheet.dart';
import 'package:agentapp/src/shared/helpers/agent_generic_receipt_defaults.dart';
import 'package:agentapp/src/shared/helpers/agent_receipt_ports.dart';
import 'package:agentapp/view/commonComponents/custom_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get/get.dart';

/// The mini statement: a pull-to-refresh list whose rows open a detail sheet.
/// Owns the statement bloc and the share bloc the sheets use;
/// [createShareBloc] is replaced in tests.
class StatementScreen extends StatelessWidget {
  const StatementScreen({
    super.key,
    this.createShareBloc = agentGenericReceiptShareBloc,
  });

  final GenericReceiptShareBloc Function() createShareBloc;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (_) =>
              StatementBloc(Get.find<StatementRepository>())
                ..add(const StatementRequested()),
        ),
        BlocProvider(create: (_) => createShareBloc()),
      ],
      child: SafeArea(
        child: Scaffold(
          appBar: CustomAppBar(
            title: 'statement'.tr,
            showLeadingIcon: false,
            actionButtons: const [],
          ),
          body: Column(
            children: [
              if (kDebugMode) const ManualReceiptForm(),
              const Expanded(child: _StatementBody()),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatementBody extends StatelessWidget {
  const _StatementBody();

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<StatementBloc>();

    void request() => bloc.add(const StatementRequested());

    // Ends with the fetch, so the indicator spins as long as it runs.
    Future<void> refresh() async {
      request();
      await bloc.stream.firstWhere((s) => !s.loading, orElse: () => bloc.state);
    }

    return BlocConsumer<StatementBloc, StatementState>(
      // A failed refresh keeps the rows; say so above them.
      listenWhen: (before, after) =>
          after.loaded && before.error == null && after.error != null,
      listener: (context, state) => agentShowReceiptMessage(
        state.error!.isEmpty ? 'something_went_wrong'.tr : state.error!,
        kind: ReceiptMessageKind.failure,
      ),
      builder: (context, state) {
        if (!state.loaded) {
          if (state.loading) {
            return const Center(child: CircularProgressIndicator());
          }
          final error = state.error;
          // No error and not loaded: a 406/409 another flow reports.
          if (error == null) return const SizedBox();
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: KitSpacing.md),
            child: KitErrorState(
              message: error.isEmpty ? 'something_went_wrong'.tr : error,
              retryLabel: 'try_again'.tr,
              onRetry: request,
            ),
          );
        }
        if (state.items.isEmpty) {
          return RefreshIndicator.adaptive(
            onRefresh: refresh,
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: Center(
                    child: Text(
                      'no_statement_found'.tr,
                      style: const TextStyle(color: SubTextColor),
                    ),
                  ),
                ),
              ),
            ),
          );
        }
        return RefreshIndicator.adaptive(
          onRefresh: refresh,
          child: ListView.builder(
            physics: const AlwaysScrollableScrollPhysics(),
            itemCount: state.items.length,
            itemBuilder: (context, index) {
              final item = state.items[index];
              return MiniStatementTile(
                item: item,
                onTap: () => showStatementDetailSheet(context, item: item),
              );
            },
          ),
        );
      },
    );
  }
}
