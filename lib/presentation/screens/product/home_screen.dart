import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../application/auth/auth_provider.dart';
import '../../../application/core/locale_provider.dart';
import '../../../application/core/network_status_provider.dart';
import '../../../application/product/product_pagination_provider.dart';
import '../../../application/core/theme_provider.dart';
import '../../../core/localization/app_localizations.dart';
import '../../../shared/widgets/product_card.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      ref.read(productPaginationProvider.notifier).loadNextPage();
    });
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    // Show button when scrolled down 400 pixels
    if (_scrollController.offset >= 400 && !_showScrollToTop) {
      setState(() => _showScrollToTop = true);
    } else if (_scrollController.offset < 400 && _showScrollToTop) {
      setState(() => _showScrollToTop = false);
    }
  }

  void _scrollToTop() {
    _scrollController.animateTo(
      0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final pagination = ref.watch(productPaginationProvider);
    final status = ref.watch(networkStatusProvider);
    final locale = ref.watch(localeProvider);

    ref.listen(productPaginationProvider, (prev, next) {
      if (next.hasError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.errorLoading)),
        );
      }
    });

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.homeTitle),
        actions: [
          IconButton(
            onPressed: () => ref.read(authProvider.notifier).logout(),
            icon: const Icon(Icons.logout),
            tooltip: l10n.logoutButton,
          ),
          PopupMenuButton<ThemeMode>(
            icon: const Icon(Icons.brightness_6),
            onSelected: (mode) =>
                ref.read(themeProvider.notifier).updateTheme(mode),
            itemBuilder: (_) => [
              PopupMenuItem(
                value: ThemeMode.light,
                child: Text(l10n.themeLight),
              ),
              PopupMenuItem(
                value: ThemeMode.dark,
                child: Text(l10n.themeDark),
              ),
              PopupMenuItem(
                value: ThemeMode.system,
                child: Text(l10n.themeSystem),
              ),
            ],
          ),
          PopupMenuButton<Locale>(
            initialValue: locale,
            icon: const Icon(Icons.language),
            onSelected: (value) =>
                ref.read(localeProvider.notifier).updateLocale(value),
            itemBuilder: (_) => const [
              PopupMenuItem(value: Locale('en'), child: Text('English')),
              PopupMenuItem(value: Locale('hi'), child: Text('हिंदी')),
              PopupMenuItem(value: Locale('fr'), child: Text('Français')),
              PopupMenuItem(value: Locale('es'), child: Text('Español')),
              PopupMenuItem(value: Locale('de'), child: Text('Deutsch')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (status == NetworkStatus.offline)
            Container(
              width: double.infinity,
              color: Colors.amber.shade100,
              padding: const EdgeInsets.all(12),
              child: Text(
                l10n.offline,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ),
          Expanded(
            child: pagination.when(
              data: (data) {
                final items = data.products;
                if (items.isEmpty && data.isLoading) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (items.isEmpty) {
                  return Center(child: Text(l10n.empty));
                }
                return RefreshIndicator(
                  onRefresh: () =>
                      ref.read(productPaginationProvider.notifier).refresh(),
                  child: NotificationListener<ScrollNotification>(
                    onNotification: (notification) {
                      if (notification.metrics.pixels >=
                              notification.metrics.maxScrollExtent - 200 &&
                          data.hasMore &&
                          !data.isLoading) {
                        ref
                            .read(productPaginationProvider.notifier)
                            .loadNextPage();
                      }
                      return false;
                    },
                    child: ListView.builder(
                      controller: _scrollController,
                      itemCount: items.length + (data.hasMore && data.isLoading ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index >= items.length) {
                          return const Padding(
                            padding: EdgeInsets.all(16),
                            child: Center(child: CircularProgressIndicator()),
                          );
                        }
                        final product = items[index];
                        return ProductCard(product: product);
                      },
                    ),
                  ),
                );
              },
              loading: () =>
                  const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l10n.errorLoading),
                    const SizedBox(height: 8),
                    ElevatedButton(
                      onPressed: () => ref
                          .read(productPaginationProvider.notifier)
                          .loadNextPage(),
                      child: Text(l10n.retry),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_showScrollToTop) ...[
            FloatingActionButton.small(
              heroTag: 'scrollToTop',
              onPressed: _scrollToTop,
              child: const Icon(Icons.arrow_upward),
            ),
            const SizedBox(height: 16),
          ],
          FloatingActionButton.extended(
            heroTag: 'loadMore',
            onPressed: () =>
                ref.read(productPaginationProvider.notifier).loadNextPage(),
            label: Text(l10n.productsTitle),
            icon: const Icon(Icons.shopping_bag_outlined),
          ),
        ],
      ),
    );
  }
}


