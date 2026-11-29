import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import 'empty_state.dart';

/// Shows a spinner while [value] loads, an error message if it fails and
/// [data] once it has a value.
class AsyncValueView<T> extends StatelessWidget {
  const AsyncValueView({super.key, required this.value, required this.data});

  final AsyncValue<T> value;
  final Widget Function(T data) data;

  /// Sliver version for pages built on a [CustomScrollView].
  static List<Widget> slivers<T>({
    required AsyncValue<T> value,
    required List<Widget> Function(T data) data,
  }) {
    return value.when(
      data: data,
      loading: () => const [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Center(child: CircularProgressIndicator()),
        ),
      ],
      error: (error, stackTrace) => [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Builder(
            builder: (context) => EmptyState(
              icon: Icons.error_outline,
              message: AppLocalizations.of(context).loadError,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return value.when(
      data: data,
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stackTrace) => EmptyState(
        icon: Icons.error_outline,
        message: AppLocalizations.of(context).loadError,
      ),
    );
  }
}
