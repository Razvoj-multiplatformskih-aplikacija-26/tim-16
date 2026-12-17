import 'package:blocs/blocs.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../text/labels.dart';
import '../theme/colors.dart';

/// Stalno vidljivo stanje veze sa serverom i vreme poslednjeg osvežavanja.
///
/// Kada osvežavanje ne uspe, podaci na ekranu ostaju (iz lokalne baze), a
/// traka kaže zašto i od kada su, uz ponovni pokušaj.
class ConnectionBar extends StatelessWidget {
  const ConnectionBar({super.key, this.now = DateTime.now});

  final DateTime Function() now;

  @override
  Widget build(BuildContext context) => BlocBuilder<ShopBloc, ShopState>(
    buildWhen: (previous, current) =>
        previous.runtimeType != current.runtimeType ||
        previous.refreshedAt != current.refreshedAt ||
        previous.refreshFailure != current.refreshFailure,
    builder: (context, state) => _Bar(state: state, now: now()),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.state, required this.now});

  final ShopState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final refreshedAt = state.refreshedAt?.toLocal();
    final failure = state.refreshFailure;
    final since = refreshedAt == null ? null : _when(refreshedAt);
    final (lamp, title) = switch (failure) {
      null when state is ShopLoading => (AppColors.disabled, 'Povezivanje…'),
      null => (AppColors.success, ['Na mreži', if (since != null) 'osveženo $since'].join(' · ')),
      RepositoryUnavailable(serverFault: false) => (AppColors.error, 'Van mreže'),
      RepositoryUnavailable(serverFault: true) => (AppColors.warning, 'Server ne radi'),
      _ => (AppColors.warning, 'Podaci nisu osveženi'),
    };
    final detail = failure == null
        ? null
        : [
            refreshFailureMessage(failure),
            if (since != null) 'Prikazani su podaci od $since.' else 'Još nema sačuvanih podataka.',
          ].join(' ');

    return Semantics(
      container: true,
      liveRegion: true,
      label: [title, ?detail].join('. '),
      child: ExcludeSemantics(
        child: Material(
          color: failure == null ? AppColors.surfaceGreen : theme.colorScheme.surfaceContainerHighest,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 8, 6),
            child: Row(
              children: [
                Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(color: lamp, shape: BoxShape.circle),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(title, style: theme.textTheme.labelLarge),
                      if (detail != null)
                        Text(detail, style: theme.textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                ),
                if (failure != null)
                  TextButton(
                    onPressed: () => context.read<ShopBloc>().add(const LoadShopDataEvent()),
                    child: const Text('Pokušaj ponovo'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _when(DateTime at) {
    final today = DateUtils.isSameDay(at, now);
    if (!today) return formatDateTime(at);
    String two(int n) => n.toString().padLeft(2, '0');
    return 'danas u ${two(at.hour)}:${two(at.minute)}';
  }
}
