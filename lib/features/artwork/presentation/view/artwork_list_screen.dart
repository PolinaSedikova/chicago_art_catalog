import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:chicago_art_catalog/common/l10n/locale_cubit.dart';
import 'package:chicago_art_catalog/common/network/load_exception.dart';
import 'package:chicago_art_catalog/common/theme/theme_cubit.dart';
import 'package:chicago_art_catalog/common/widgets/load_error_view.dart';

import '../bloc/list/artwork_list_cubit.dart';
import '../bloc/list/artwork_list_state.dart';
import '../utils/artwork_formatters.dart';
import 'widgets/artwork_card.dart';

class ArtworkListScreen extends StatefulWidget {
  const ArtworkListScreen({super.key});

  @override
  State<ArtworkListScreen> createState() => _ArtworkListScreenState();
}

class _ArtworkListScreenState extends State<ArtworkListScreen> {
  late final SearchController _searchController;

  @override
  void initState() {
    super.initState();
    final state = context.read<ArtworkListCubit>().state;
    _searchController = SearchController();
    if (state.query.isNotEmpty) {
      _searchController.text = state.query;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final cubit = context.read<ArtworkListCubit>();

    return Scaffold(
      appBar: AppBar(
        title: Text(context.l10n.catalogTitle),
        actions: [
          IconButton(
            tooltip: context.l10n.switchLocaleTooltip,
            icon: const Icon(Icons.language),
            onPressed: () => context.read<LocaleCubit>().toggleLocale(),
          ),
          IconButton(
            tooltip: context.l10n.switchThemeTooltip,
            icon: Icon(
              Theme.of(context).brightness == Brightness.dark
                  ? Icons.light_mode
                  : Icons.dark_mode,
            ),
            onPressed: () => context.read<ThemeCubit>().toggleTheme(),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SearchBar(
              controller: _searchController,
              hintText: context.l10n.searchHint,
              elevation: const WidgetStatePropertyAll(0),
              backgroundColor: WidgetStatePropertyAll(
                colorScheme.surfaceContainerHighest,
              ),
              leading: const Icon(Icons.search),
              trailing: [
                ListenableBuilder(
                  listenable: _searchController,
                  builder: (context, _) {
                    if (_searchController.text.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    return IconButton(
                      tooltip: context.l10n.searchClear,
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        _searchController.clear();
                        cubit.clearSearch();
                      },
                    );
                  },
                ),
              ],
              onChanged: cubit.search,
            ),
          ),
          Expanded(
            child: BlocBuilder<ArtworkListCubit, ArtworkListState>(
              builder: (context, state) => switch (state) {
                ArtworkListLoading() => const Center(
                  child: CircularProgressIndicator(),
                ),
                ArtworkListFailure(:final error) => LoadErrorView(
                  error: error,
                  onRetry: cubit.retry,
                ),
                ArtworkListLoaded(:final items) when items.isEmpty => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      state.query.isEmpty
                          ? context.l10n.emptyCatalog
                          : context.l10n.emptySearchResult(state.query),
                      style: Theme.of(context).textTheme.bodyLarge
                          ?.copyWith(color: colorScheme.onSurfaceVariant),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                ArtworkListLoaded() => _ArtworkList(state: state),
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ArtworkList extends StatefulWidget {
  const _ArtworkList({required this.state});

  final ArtworkListLoaded state;

  @override
  State<_ArtworkList> createState() => _ArtworkListState();
}

class _ArtworkListState extends State<_ArtworkList> {
  late final ScrollController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ScrollController()..addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_controller.position.extentAfter < 240) {
      context.read<ArtworkListCubit>().loadMore();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = widget.state;
    final showFooter = state.isLoadingMore || state.loadMoreError != null;

    return ListView.separated(
      key: const PageStorageKey<String>('artwork_list_view'),
      controller: _controller,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      itemCount: state.items.length + (showFooter ? 1 : 0),
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) => index < state.items.length
          ? ArtworkCard(artwork: state.items[index])
          : _Footer(state: state),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer({required this.state});

  final ArtworkListLoaded state;

  @override
  Widget build(BuildContext context) {
    final LoadException? error = state.loadMoreError;
    if (error == null) {
      return const Padding(
        padding: EdgeInsets.all(16),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    return LoadErrorView(
      error: error,
      onRetry: context.read<ArtworkListCubit>().loadMore,
    );
  }
}
