import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/routes.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../../core/widgets/stale_banner.dart';
import 'catalogue_model.dart';
import 'widgets/country_results.dart';
import 'widgets/region_filter_row.dart';
import 'widgets/search_field.dart';

class CatalogueScreen extends StatelessWidget {
  const CatalogueScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final m = context.watch<CatalogueModel>();

    final Widget content;
    if (m.loading && m.items.isEmpty) {
      content = const LoadingView();
    } else if (m.error case final error?) {
      content = ErrorView(error: error, onRetry: m.load);
    } else if (m.items.isEmpty) {
      content = EmptyView(
        icon: Icons.travel_explore,
        message: m.query.isEmpty
            ? 'No countries in this region.'
            : 'No country matches "${m.query}".',
        actionLabel: 'Show all countries',
        onAction: () => m.search(''),
      );
    } else {
      content = RefreshIndicator(
        onRefresh: m.load,
        child: CountryResults(countries: m.items),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Countries'),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.of(context).pushNamed(Routes.settings),
          ),
        ],
      ),
      body: Column(
        children: [
          SearchField(query: m.query, onSearch: m.search),
          RegionFilterRow(selected: m.region, onSelected: m.setRegion),
          if (m.fromCache) StaleBanner(onRetry: m.load),
          if (m.loading && m.items.isNotEmpty) const LinearProgressIndicator(),
          Expanded(child: content),
        ],
      ),
    );
  }
}
