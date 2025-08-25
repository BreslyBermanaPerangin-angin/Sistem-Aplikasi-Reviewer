import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/food_review/food_review_bloc.dart';
import '../../models/food/food_review_model.dart';
import 'food_review_create_page.dart';
import 'food_review_update_page.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FoodReviewPage extends StatefulWidget {
  final String? foodId;
  const FoodReviewPage({super.key, this.foodId});

  @override
  State<FoodReviewPage> createState() => _FoodReviewPageState();
}

class _FoodReviewPageState extends State<FoodReviewPage>
    with TickerProviderStateMixin {
  Map<int, String> foodIdToName = {};
  List<Map<String, dynamic>> foodList = [];
  Map<int, String> placeIdToName = {};
  List<Map<String, dynamic>> placeList = [];

  late AnimationController _fabAnimationController;
  late Animation<double> _fabAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _showBackToTop = false;

  @override
  void initState() {
    super.initState();
    fetchFoodItems();
    fetchFoodPlaces();

    _fabAnimationController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );

    _fabAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fabAnimationController,
      curve: Curves.elasticOut,
    ));

    _scrollController.addListener(() {
      if (_scrollController.offset > 200 && !_showBackToTop) {
        setState(() => _showBackToTop = true);
      } else if (_scrollController.offset <= 200 && _showBackToTop) {
        setState(() => _showBackToTop = false);
      }
    });

    Future.delayed(const Duration(milliseconds: 300), () {
      _fabAnimationController.forward();
    });
  }

  @override
  void dispose() {
    _fabAnimationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> fetchFoodItems() async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/foods/'),
      headers: {
        'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        foodList = List<Map<String, dynamic>>.from(data['data']);
        foodIdToName = {
          for (var food in foodList) food['id'] as int: food['name'] as String,
        };
      });
    }
  }

  Future<void> fetchFoodPlaces() async {
    final response = await http.get(
      Uri.parse('http://10.0.2.2:8000/api/places/'),
      headers: {
        'Authorization': 'Token 3788767347d55e82be8408bd1234a06293c39dbb',
      },
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      // API returns a list, not a map with 'data' key
      List<dynamic> placesRaw = data is List ? data : (data['data'] ?? []);
      setState(() {
        placeList = List<Map<String, dynamic>>.from(placesRaw);
        placeIdToName = {
          for (var place in placeList)
            int.tryParse(place['id'].toString()) ?? 0: place['name'].toString(),
        };
      });
    }
  }

  Widget _buildStarRating(int rating) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(
        5,
            (i) => Icon(
          i < rating ? Icons.star : Icons.star_border,
          color: Colors.amber,
          size: 18,
        ),
      ),
    );
  }

  Widget _buildInfoRow(IconData icon, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.deepPurple,
        ),
        const SizedBox(width: 8),
        Text(
          '$label: ',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            color: Colors.grey[700],
            fontSize: 14,
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewCard(FoodReviewModel review, int index) {
    if (widget.foodId != null && review.food != widget.foodId) {
      return const SizedBox.shrink();
    }

    final foodName = foodIdToName[int.tryParse(review.food ?? '') ?? 0] ?? '-';
    final placeName = review.place ?? '-';

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 400 + index * 100),
      builder: (context, value, child) => Transform.translate(
        offset: Offset(50 * (1 - value), 0),
        child: Opacity(
          opacity: value,
          child: child,
        ),
      ),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.deepPurple.withAlpha((0.08 * 255).round()),
              spreadRadius: 0,
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () async {
              final bloc = context.read<FoodReviewBloc>();
              await Navigator.push(
                context,
                PageRouteBuilder(
                  pageBuilder: (context, animation, secondaryAnimation) =>
                      BlocProvider.value(
                        value: bloc,
                        child: FoodReviewUpdatePage(review: review),
                      ),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    return SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(1.0, 0.0),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    );
                  },
                ),
              );
              setState(() {});
            },
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Hero(
                        tag: 'avatar_${review.id}',
                        child: Container(
                          width: 50,
                          height: 50,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                Colors.deepPurple,
                                Colors.purple.shade300,
                              ],
                            ),
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.deepPurple.withAlpha((0.3 * 255).round()),
                                spreadRadius: 0,
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.person,
                            color: Colors.white,
                            size: 28,
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.deepPurple.withAlpha((0.1 * 255).round()),
                                    Colors.purple.withAlpha((0.05 * 255).round()),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Text(
                                foodName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 18,
                                  color: Colors.deepPurple,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildStarRating(review.rating ?? 0),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.deepPurple.withAlpha((0.1 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.edit,
                          color: Colors.deepPurple,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey[50],
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: Colors.grey.withAlpha((0.1 * 255).round()),
                        width: 1,
                      ),
                    ),
                    child: Column(
                      children: [
                        _buildInfoRow(Icons.location_on, 'Tempat', placeName),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.person, 'Reviewer', review.reviewer ?? '-'),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.comment, 'Komentar', review.comment ?? '-'),
                        const SizedBox(height: 8),
                        _buildInfoRow(Icons.directions_walk, 'Jarak',
                            '${review.distanceKm?.toStringAsFixed(1) ?? '-'} km'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        controller: _scrollController,
        slivers: [
          SliverAppBar(
            expandedHeight: 120.0,
            floating: false,
            pinned: true,
            elevation: 8,
            backgroundColor: Colors.deepPurple,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Review Makanan',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 24,
                  color: Colors.white,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Colors.deepPurple,
                      Colors.deepPurple.shade300,
                      Colors.purple.shade200,
                    ],
                  ),
                ),
              ),
            ),
          ),
          BlocBuilder<FoodReviewBloc, FoodReviewState>(
            builder: (context, state) {
              if (state is FoodReviewInitial || state is FoodReviewLoading) {
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: 400,
                    child: const Center(
                      child: CircularProgressIndicator(),
                    ),
                  ),
                );
              } else if (state is FoodReviewLoaded) {
                final reviews = state.listFoodReview;
                if (reviews.isEmpty) {
                  return SliverToBoxAdapter(
                    child: SizedBox(
                      height: 400,
                      child: const Center(
                        child: Text('Belum ada review makanan.'),
                      ),
                    ),
                  );
                }
                return SliverList(
                  delegate: SliverChildBuilderDelegate(
                        (context, index) =>
                        _buildReviewCard(reviews[index], index),
                    childCount: reviews.length,
                  ),
                );
              } else if (state is FoodReviewError) {
                return SliverToBoxAdapter(
                  child: SizedBox(
                    height: 400,
                    child: Center(
                      child: Text(
                        state.message,
                        style: const TextStyle(color: Colors.red),
                      ),
                    ),
                  ),
                );
              }
              return const SliverToBoxAdapter(child: SizedBox.shrink());
            },
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 100),
          ),
        ],
      ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          if (_showBackToTop)
            Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: FloatingActionButton(
                backgroundColor: Colors.white,
                foregroundColor: Colors.deepPurple,
                onPressed: () {
                  _scrollController.animateTo(
                    0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                  );
                },
                child: const Icon(Icons.keyboard_arrow_up),
              ),
            ),
          AnimatedBuilder(
            animation: _fabAnimation,
            builder: (context, child) {
              return Transform.scale(
                scale: _fabAnimation.value,
                child: FloatingActionButton.extended(
                  onPressed: () async {
                    final bloc = context.read<FoodReviewBloc>();
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BlocProvider.value(
                          value: bloc,
                          child: FoodReviewCreatePage(selectedFoodId: widget.foodId),
                        ),
                      ),
                    );
                    setState(() {});
                  },
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: const Text(
                    'Tambah Review',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

