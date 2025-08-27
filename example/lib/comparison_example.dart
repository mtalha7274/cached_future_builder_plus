import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:cached_future_builder_plus/cached_future_builder_plus.dart';

class ComparisonExample extends StatefulWidget {
  const ComparisonExample({super.key});

  @override
  State<ComparisonExample> createState() => _ComparisonExampleState();
}

class _ComparisonExampleState extends State<ComparisonExample> {
  Future<Map<String, dynamic>?> _fetchUserData() async {
    // Simulate network delay
    await Future.delayed(const Duration(seconds: 2));

    try {
      final response = await Dio().get(
        'https://jsonplaceholder.typicode.com/users/1',
        options: Options(headers: {'Content-Type': 'application/json'}),
      );
      return response.data;
    } catch (e) {
      debugPrint('Error: $e');
      return null;
    }
  }

  void _refreshData() {
    setState(() {});
  }

  Widget _buildSkeletonLine({required double width, required double height}) {
    return SizedBox(width: width, height: height, child: const ShimmerEffect());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      appBar: AppBar(
        title: const Text('Comparison'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: [
          IconButton(
            onPressed: _refreshData,
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'FutureBuilder vs CachedFutureBuilderPlus',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: Colors.grey[800],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Tap refresh to see the difference',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 24),

            // FutureBuilder Section
            _buildSection(
              title: 'FutureBuilder',
              color: Colors.orange[400]!,
              child: FutureBuilder<Map<String, dynamic>?>(
                future: _fetchUserData(),
                builder: (context, snapshot) {
                  return _buildDataCard(snapshot, Colors.orange[400]!);
                },
              ),
            ),

            const SizedBox(height: 20),

            // CachedFutureBuilderPlus Section
            _buildSection(
              title: 'CachedFutureBuilderPlus',
              color: Colors.green[400]!,
              child: CachedFutureBuilderPlus<Map<String, dynamic>?>(
                cacheKey: 'user-data-comparison-key',
                cachePolicy: CachePolicy.cacheThenNetwork,
                future: _fetchUserData(),
                builder: (context, snapshot) {
                  return _buildDataCard(snapshot, Colors.green[400]!);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required Color color,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Container(
              width: 4,
              height: 16,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }

  Widget _buildDataCard(
    AsyncSnapshot<Map<String, dynamic>?> snapshot,
    Color color,
  ) {
    return Container(
      height: 107,
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: _buildContent(snapshot, color),
    );
  }

  Widget _buildContent(
    AsyncSnapshot<Map<String, dynamic>?> snapshot,
    Color color,
  ) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildSkeletonLine(width: 140, height: 20),
          const SizedBox(height: 12),
          _buildSkeletonLine(width: 200, height: 16),
          const SizedBox(height: 8),
          _buildSkeletonLine(width: 160, height: 16),
        ],
      );
    }

    if (snapshot.hasError) {
      return Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red[400], size: 20),
          const SizedBox(width: 8),
          Text(
            'Error loading data',
            style: TextStyle(color: Colors.red[400], fontSize: 14),
          ),
        ],
      );
    }

    final data = snapshot.data;
    if (data == null) {
      return Text(
        'No data available',
        style: TextStyle(color: Colors.grey[500], fontSize: 14),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          data['name'] ?? 'Unknown',
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
        ),
        const SizedBox(height: 8),
        Text(
          data['email'] ?? 'No email',
          style: TextStyle(color: Colors.grey[600], fontSize: 14),
        ),
        const SizedBox(height: 4),
        Text(
          data['company']?['name'] ?? 'No company',
          style: TextStyle(
            color: color,
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class ShimmerEffect extends StatefulWidget {
  const ShimmerEffect({super.key});

  @override
  State<ShimmerEffect> createState() => _ShimmerEffectState();
}

class _ShimmerEffectState extends State<ShimmerEffect>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _animation = Tween<double>(begin: -1.0, end: 2.0).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      builder: (context, child) {
        return Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [Colors.grey[300]!, Colors.grey[100]!, Colors.grey[300]!],
              stops: [
                _animation.value - 0.3,
                _animation.value,
                _animation.value + 0.3,
              ],
            ),
          ),
        );
      },
    );
  }
}
