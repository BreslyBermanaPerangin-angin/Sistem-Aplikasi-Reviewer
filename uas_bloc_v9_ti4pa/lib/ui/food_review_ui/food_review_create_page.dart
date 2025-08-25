import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/food_review/food_review_bloc.dart';
import '../../param/food_review_param.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FoodReviewCreatePage extends StatefulWidget {
  final String? selectedFoodId;
  const FoodReviewCreatePage({super.key, this.selectedFoodId});

  @override
  State<FoodReviewCreatePage> createState() => _FoodReviewCreatePageState();
}

class _FoodReviewCreatePageState extends State<FoodReviewCreatePage>
    with TickerProviderStateMixin {
  final tecComment = TextEditingController();
  final tecDistanceKm = TextEditingController();
  final globalKey = GlobalKey<FormState>();

  String? selectedFood;
  String? selectedReviewer;
  int rating = 1;

  List<Map<String, dynamic>> foodList = [];
  List<String> reviewerList = [];
  int? selectedFoodId;

  late AnimationController _animationController;
  late AnimationController _ratingAnimationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late List<Animation<double>> _starAnimations;

  @override
  void initState() {
    super.initState();
    fetchFoodItems();
    if (widget.selectedFoodId != null) {
      selectedFoodId = int.tryParse(widget.selectedFoodId!);
    }
    selectedReviewer = reviewerList.isNotEmpty ? reviewerList[0] : null;

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1200),
      vsync: this,
    );

    _ratingAnimationController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );

    _slideAnimation = Tween<double>(
      begin: 1.0,
      end: 0.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeOutCubic,
    ));

    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: const Interval(0.3, 1.0, curve: Curves.easeOut),
    ));

    _starAnimations = List.generate(5, (index) {
      return Tween<double>(
        begin: 0.0,
        end: 1.0,
      ).animate(CurvedAnimation(
        parent: _ratingAnimationController,
        curve: Interval(
          index * 0.1,
          0.5 + index * 0.1,
          curve: Curves.elasticOut,
        ),
      ));
    });

    _animationController.forward();
    _ratingAnimationController.forward();
  }

  @override
  void dispose() {
    tecComment.dispose();
    tecDistanceKm.dispose();
    _animationController.dispose();
    _ratingAnimationController.dispose();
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
        if (selectedFoodId == null && foodList.isNotEmpty) {
          selectedFoodId = foodList[0]['id'];
        }
      });
    }
  }

  Widget _buildAnimatedStarRating() {
    return AnimatedBuilder(
      animation: _ratingAnimationController,
      builder: (context, child) {
        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.deepPurple.withAlpha((0.1 * 255).round()),
                spreadRadius: 0,
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.amber.withAlpha((0.1 * 255).round()),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.star,
                      color: Colors.amber,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Text(
                    'Berikan Rating',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  return AnimatedBuilder(
                    animation: _starAnimations[i],
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _starAnimations[i].value,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => rating = i + 1);
                            _ratingAnimationController.reset();
                            _ratingAnimationController.forward();
                          },
                          child: Container(
                            padding: const EdgeInsets.all(8),
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            decoration: BoxDecoration(
                              color: i < rating
                                  ? Colors.amber.withAlpha((0.1 * 255).round())
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              i < rating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 32,
                            ),
                          ),
                        ),
                      );
                    },
                  );
                }),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  _getRatingText(rating),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[700],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  String _getRatingText(int rating) {
    switch (rating) {
      case 1: return 'Sangat Tidak Puas';
      case 2: return 'Tidak Puas';
      case 3: return 'Biasa Saja';
      case 4: return 'Puas';
      case 5: return 'Sangat Puas';
      default: return '';
    }
  }

  Widget _buildFoodPreview() {
    if (selectedFoodId == null || foodList.isEmpty) {
      return const SizedBox.shrink();
    }

    final food = foodList.firstWhere(
          (f) => f['id'] == selectedFoodId,
      orElse: () => {},
    );

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.deepPurple.withAlpha((0.1 * 255).round()),
            Colors.purple.withAlpha((0.05 * 255).round()),
          ],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.deepPurple.withAlpha((0.1 * 255).round()),
            spreadRadius: 0,
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.deepPurple.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.restaurant,
                  color: Colors.deepPurple,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Makanan yang Direview',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Hero(
            tag: 'food_${food['id']}',
            child: Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.deepPurple.withAlpha((0.2 * 255).round()),
                    spreadRadius: 0,
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: food['image'] != null
                    ? Image.network(
                  'http://10.0.2.2:8000/${food['image']}',
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          Colors.deepPurple.withAlpha((0.3 * 255).round()),
                          Colors.purple.withAlpha((0.1 * 255).round()),
                        ],
                      ),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.fastfood,
                        size: 60,
                        color: Colors.deepPurple,
                      ),
                    ),
                  ),
                )
                    : Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Colors.deepPurple.withAlpha((0.3 * 255).round()),
                        Colors.purple.withAlpha((0.1 * 255).round()),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.fastfood,
                      size: 60,
                      color: Colors.deepPurple,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            food['name'] ?? '-',
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 20,
              color: Colors.deepPurple,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFormField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    required String? Function(String?) validator,
    TextInputType? keyboardType,
    int maxLines = 1,
  }) {
    return Column(
      children: [
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            prefixIcon: Container(
              margin: const EdgeInsets.all(8),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.deepPurple.withAlpha((0.1 * 255).round()),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                color: Colors.deepPurple,
                size: 20,
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide.none,
            ),
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 16,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Colors.deepPurple,
                width: 2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: Colors.grey.withAlpha((0.2 * 255).round()),
                width: 1,
              ),
            ),
            errorBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: const BorderSide(
                color: Colors.red,
                width: 1,
              ),
            ),
          ),
          validator: validator,
        ),
        const SizedBox(height: 20),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 100.0,
            floating: false,
            pinned: true,
            elevation: 8,
            backgroundColor: Colors.deepPurple,
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Tambah Review',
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
          SliverToBoxAdapter(
            child: AnimatedBuilder(
              animation: _animationController,
              builder: (context, child) {
                return Transform.translate(
                  offset: Offset(0, 50 * _slideAnimation.value),
                  child: Opacity(
                    opacity: _fadeAnimation.value,
                    child: Form(
                      key: globalKey,
                      child: Padding(
                        padding: const EdgeInsets.all(20.0),
                        child: Column(
                          children: [
                            // Dropdown dihapus, hanya preview makanan yang dipilih otomatis
                            if (selectedFoodId != null) ...[
                              _buildFoodPreview(),
                              const SizedBox(height: 24),
                            ],
                            _buildAnimatedStarRating(),
                            const SizedBox(height: 24),
                            _buildFormField(
                              controller: tecComment,
                              label: 'Komentar',
                              hint: 'Bagikan pengalaman Anda tentang makanan ini...',
                              icon: Icons.comment,
                              maxLines: 4,
                              validator: (value) => value == null || value.isEmpty
                                  ? 'Komentar tidak boleh kosong'
                                  : null,
                            ),
                            _buildFormField(
                              controller: tecDistanceKm,
                              label: 'Jarak (km)',
                              hint: 'Seberapa jauh lokasi makanan dari Anda?',
                              icon: Icons.directions_walk,
                              keyboardType: TextInputType.number,
                              validator: (value) => value == null || value.isEmpty
                                  ? 'Jarak tidak boleh kosong'
                                  : null,
                            ),
                            const SizedBox(height: 10),
                            BlocListener<FoodReviewBloc, FoodReviewState>(
                              listener: (context, state) {
                                if (state is FoodReviewAdded) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withAlpha((0.2 * 255).round()),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.check,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          const Text(
                                            'Review berhasil ditambahkan!',
                                            style: TextStyle(
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: Colors.green,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                  Navigator.of(context).pop();
                                } else if (state is FoodReviewError) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Colors.white.withAlpha((0.2 * 255).round()),
                                              borderRadius: BorderRadius.circular(8),
                                            ),
                                            child: const Icon(
                                              Icons.error,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Text(
                                              state.message,
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: Colors.red,
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: BlocBuilder<FoodReviewBloc, FoodReviewState>(
                                builder: (context, state) {
                                  return Container(
                                    width: double.infinity,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Colors.deepPurple,
                                          Colors.deepPurple.shade300,
                                        ],
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.deepPurple.withAlpha((0.3 * 255).round()),
                                          spreadRadius: 0,
                                          blurRadius: 12,
                                          offset: const Offset(0, 6),
                                        ),
                                      ],
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: state is FoodReviewLoading ? null : () async {
                                          if (globalKey.currentState!.validate()) {
                                            if (selectedFoodId == null) {
                                              ScaffoldMessenger.of(context).showSnackBar(
                                                SnackBar(
                                                  content: const Text(
                                                    'Pilih makanan terlebih dahulu!',
                                                  ),
                                                  backgroundColor: Colors.orange,
                                                  behavior: SnackBarBehavior.floating,
                                                  shape: RoundedRectangleBorder(
                                                    borderRadius: BorderRadius.circular(12),
                                                  ),
                                                ),
                                              );
                                              return;
                                            }
                                            FoodReviewParam param = FoodReviewParam(
                                              food: selectedFoodId?.toString(),
                                              rating: rating,
                                              comment: tecComment.text,
                                              distanceKm: double.tryParse(tecDistanceKm.text),
                                            );
                                            context.read<FoodReviewBloc>().add(
                                              AddFoodReview(param.toJson()),
                                            );
                                          }
                                        },
                                        child: SizedBox(
                                          height: 56,
                                          child: Center(
                                            child: state is FoodReviewLoading
                                                ? Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                SizedBox(
                                                  width: 20,
                                                  height: 20,
                                                  child: const CircularProgressIndicator(
                                                    valueColor: AlwaysStoppedAnimation<Color>(
                                                      Colors.white,
                                                    ),
                                                    strokeWidth: 2,
                                                  ),
                                                ),
                                                const SizedBox(width: 12),
                                                const Text(
                                                  'Menyimpan...',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            )
                                                : const Row(
                                              mainAxisAlignment: MainAxisAlignment.center,
                                              children: [
                                                Icon(
                                                  Icons.save,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                                SizedBox(width: 8),
                                                Text(
                                                  'Simpan Review',
                                                  style: TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const SliverToBoxAdapter(
            child: SizedBox(height: 40),
          ),
        ],
      ),
    );
  }
}

