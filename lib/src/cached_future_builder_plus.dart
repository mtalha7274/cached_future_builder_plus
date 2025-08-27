import 'dart:async';

import 'package:api_repo/data/managers/cache_policy.dart';
import 'package:api_repo/data/repos/api_repo.dart';
import 'package:flutter/widgets.dart';

/// CachedFutureBuilderPlus is a thin wrapper around Flutter's own [FutureBuilder]
///
/// - Shows [initialData] immediately.
/// - When data arrives (cache or network per [cachePolicy]), the widget
///   rebuilds with the latest value.
class CachedFutureBuilderPlus<T> extends StatefulWidget {
  const CachedFutureBuilderPlus({
    super.key,
    required this.cacheKey,
    this.cachePolicy = CachePolicy.cacheThenNetwork,
    required this.future,
    this.initialData,
    required this.builder,
  });

  /// Key used to store and look up the cached value.
  ///
  /// Recommendation: use the API URL (including query) as the cacheKey.
  final String cacheKey;

  /// Cache behavior strategy (handled by the package). Defaults to
  /// [CachePolicy.cacheThenNetwork].
  ///
  /// - cacheOnly: Only return cached data. Do not hit network.
  /// - networkOnly: Only hit network. Ignore cache. Do not fallback.
  /// - cacheFirst: Return cache if present and valid; otherwise fetch from network.
  /// - networkFirst: Try network first; if it fails, return cache if available.
  /// - cacheThenNetwork: Immediately provide cached data via onCached, then fetch network and update cache.
  final CachePolicy cachePolicy;

  /// The asynchronous work that loads data.
  ///
  /// Provide the same future you would pass to [FutureBuilder]. Its result is
  /// displayed by this widget and also written to/read from cache using
  /// [cacheKey] according to [cachePolicy].
  final Future<T> future;

  /// Initial data displayed before any cached/network result arrives on the
  /// very first build.
  final T? initialData;

  /// Builder callback from [FutureBuilder]; receives an [AsyncSnapshot<T>]
  /// with the latest data (cache or network).
  final AsyncWidgetBuilder<T> builder;

  @override
  State<CachedFutureBuilderPlus<T>> createState() =>
      _CachedFutureBuilderPlusState<T>();
}

class _CachedFutureBuilderPlusState<T> extends State<CachedFutureBuilderPlus<T>>
    with ApiRepo {
  T? _latestData;

  @override
  void initState() {
    super.initState();
    _start();
  }

  @override
  void didUpdateWidget(covariant CachedFutureBuilderPlus<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.cacheKey != widget.cacheKey ||
        oldWidget.future != widget.future ||
        oldWidget.cachePolicy != widget.cachePolicy ||
        oldWidget.initialData != widget.initialData) {
      _start();
    }
  }

  void _start() {
    _latestData = null;
    setState(() {});

    onRequest<T>(
      key: widget.cacheKey,
      request: () => widget.future,
      cachePolicy: widget.cachePolicy,
      onData: (data, _) {
        if (!mounted) return;
        setState(() {
          _latestData = data;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: widget.future,
      initialData: widget.initialData,
      builder: (context, snapshot) {
        if (_latestData == null) return widget.builder(context, snapshot);
        final AsyncSnapshot<T> adapted = AsyncSnapshot<T>.withData(
          ConnectionState.active,
          _latestData as T,
        );
        return widget.builder(context, adapted);
      },
    );
  }
}
