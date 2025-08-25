import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../bloc/food_review/food_review_bloc.dart';
import '../../models/food/food_review_model.dart';
import '../../param/food_review_param.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class FoodReviewUpdatePage extends StatefulWidget {
  final FoodReviewModel review;
  const FoodReviewUpdatePage({super.key, required this.review});

  @override
  State<FoodReviewUpdatePage> createState() => _FoodReviewUpdatePageState();
}

class _FoodReviewUpdatePageState extends State<FoodReviewUpdatePage>
    with TickerProviderStateMixin {
  final tecComment = TextEditingController();
  final tecDistanceKm = TextEditingController();
  final globalKey = GlobalKey<FormState>();

  int? selectedFoodId;
  int rating = 1;
  List<Map<String, dynamic>> foodList = [];
  List<Map<String, dynamic>> placeList = [];
  int? selectedPlaceId;

  late AnimationController _animationController;
  late AnimationController _ratingAnimationController;
  late Animation<double> _slideAnimation;
  late Animation<double> _fadeAnimation;
  late List<Animation<double>> _starAnimations;
  bool _hasChanges = false;

  @override
  void initState() {
    super.initState();
    tecComment.text = widget.review.comment ?? '';
    tecDistanceKm.text = widget.review.distanceKm?.toString() ?? '';
    rating = widget.review.rating ?? 1;
    fetchFoodItems();
    fetchFoodPlaces();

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

    tecComment.addListener(_onFieldChanged);
    tecDistanceKm.addListener(_onFieldChanged);

    _animationController.forward();
    _ratingAnimationController.forward();
  }

  void _onFieldChanged() {
    setState(() {
      _hasChanges = true;
    });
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
        selectedFoodId = int.tryParse(widget.review.food ?? '') ??
            (foodList.isNotEmpty ? foodList.first['id'] : null);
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
      List<dynamic> placesRaw = data is List ? data : (data['data'] ?? []);
      setState(() {
        placeList = List<Map<String, dynamic>>.from(placesRaw);
        int? id = int.tryParse(widget.review.place ?? '');
        if (id != null) {
          selectedPlaceId = id;
        } else if (widget.review.place != null) {
          final found = placeList.firstWhere(
            (p) => p['name'] == widget.review.place,
            orElse: () => {},
          );
          selectedPlaceId = found['id'] != null ? int.tryParse(found['id'].toString()) : null;
        } else {
          selectedPlaceId = placeList.isNotEmpty ? int.tryParse(placeList.first['id'].toString()) : null;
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
            border: _hasChanges
                ? Border.all(color: Colors.orange.withAlpha((0.3 * 255).round()), width: 2)
                : null,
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
                    'Update Rating',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.deepPurple,
                    ),
                  ),
                  if (_hasChanges) ...[
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.orange.withAlpha((0.1 * 255).round()),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        'Ada perubahan',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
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
                            setState(() {
                              rating = i + 1;
                              _hasChanges = true;
                            });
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
                  Icons.edit,
                  color: Colors.deepPurple,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Mengedit Review',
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
                color: _hasChanges ? Colors.orange : Colors.deepPurple,
                width: 2,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(16),
              borderSide: BorderSide(
                color: _hasChanges
                    ? Colors.orange.withAlpha((0.3 * 255).round())
                    : Colors.grey.withAlpha((0.2 * 255).round()),
                width: _hasChanges ? 1.5 : 1,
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
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () {
                if (_hasChanges) {
                  _showUnsavedChangesDialog();
                } else {
                  Navigator.of(context).pop();
                }
              },
            ),
            flexibleSpace: FlexibleSpaceBar(
              title: const Text(
                'Edit Review',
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
                            if (selectedFoodId != null) ...[
                              _buildFoodPreview(),
                              const SizedBox(height: 24),
                            ],
                            _buildAnimatedStarRating(),
                            const SizedBox(height: 24),
                            _buildFormField(
                              controller: tecComment,
                              label: 'Komentar',
                              hint: 'Update pengalaman Anda tentang makanan ini...',
                              icon: Icons.comment,
                              maxLines: 4,
                              validator: (value) => value == null || value.isEmpty
                                  ? 'Komentar tidak boleh kosong'
                                  : null,
                            ),
                            _buildFormField(
                              controller: tecDistanceKm,
                              label: 'Jarak (km)',
                              hint: 'Update jarak lokasi makanan dari Anda',
                              icon: Icons.directions_walk,
                              keyboardType: TextInputType.number,
                              validator: (value) => value == null || value.isEmpty
                                  ? 'Jarak tidak boleh kosong'
                                  : null,
                            ),
                            const SizedBox(height: 30),
                            Row(
                              children: [
                                Expanded(
                                  child: Container(
                                    height: 56,
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        color: Colors.red.withAlpha((0.3 * 255).round()),
                                        width: 2,
                                      ),
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () => _showDeleteConfirmDialog(),
                                        child: const Center(
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                                size: 20,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Hapus',
                                                style: TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  flex: 2,
                                  child: BlocListener<FoodReviewBloc, FoodReviewState>(
                                    listener: (context, state) {
                                      if (state is FoodReviewUpdated) {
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
                                                  'Review berhasil diupdate!',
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
                                          height: 56,
                                          decoration: BoxDecoration(
                                            gradient: LinearGradient(
                                              begin: Alignment.topLeft,
                                              end: Alignment.bottomRight,
                                              colors: _hasChanges
                                                  ? [Colors.orange, Colors.orange.shade300]
                                                  : [Colors.grey, Colors.grey.shade300],
                                            ),
                                            borderRadius: BorderRadius.circular(16),
                                            boxShadow: [
                                              BoxShadow(
                                                color: _hasChanges
                                                    ? Colors.orange.withAlpha((0.3 * 255).round())
                                                    : Colors.grey.withAlpha((0.2 * 255).round()),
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
                                              onTap: !_hasChanges || state is FoodReviewLoading ? null : () async {
                                                if (globalKey.currentState!.validate()) {
                                                  if (selectedFoodId == null) {
                                                    ScaffoldMessenger.of(context).showSnackBar(
                                                      SnackBar(
                                                        content: const Text(
                                                          'Pilih makanan terlebih dahulu',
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
                                                    id: widget.review.id?.toString(),
                                                    food: selectedFoodId?.toString(),
                                                    rating: rating,
                                                    comment: tecComment.text,
                                                    distanceKm: double.tryParse(tecDistanceKm.text),
                                                  );
                                                  context.read<FoodReviewBloc>().add(
                                                    UpdateFoodReview(
                                                      widget.review.id!,
                                                      param.toJson(),
                                                    ),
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
                                                        'Mengupdate...',
                                                        style: TextStyle(
                                                          fontSize: 16,
                                                          fontWeight: FontWeight.bold,
                                                          color: Colors.white,
                                                        ),
                                                      ),
                                                    ],
                                                  )
                                                      : Row(
                                                    mainAxisAlignment: MainAxisAlignment.center,
                                                    children: [
                                                      Icon(
                                                        _hasChanges ? Icons.save : Icons.save_outlined,
                                                        color: Colors.white,
                                                        size: 20,
                                                      ),
                                                      const SizedBox(width: 8),
                                                      Text(
                                                        _hasChanges ? 'Simpan Perubahan' : 'Tidak Ada Perubahan',
                                                        style: const TextStyle(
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
                                ),
                              ],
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

  void _showUnsavedChangesDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.orange.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.warning,
                  color: Colors.orange[700],
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Perubahan Belum Disimpan',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
          content: const Text(
            'Anda memiliki perubahan yang belum disimpan. Apakah Anda yakin ingin keluar tanpa menyimpan?',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Batal',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
              child: const Text(
                'Keluar Tanpa Menyimpan',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showDeleteConfirmDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.red.withAlpha((0.1 * 255).round()),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.delete,
                  color: Colors.red,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              const Text(
                'Hapus Review',
                style: TextStyle(fontSize: 18),
              ),
            ],
          ),
          content: const Text(
            'Apakah Anda yakin ingin menghapus review ini? Tindakan ini tidak dapat dibatalkan.',
            style: TextStyle(fontSize: 16),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: Text(
                'Batal',
                style: TextStyle(
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                context.read<FoodReviewBloc>().add(
                  DeleteFoodReview(widget.review.id!),
                );
                Navigator.of(context).pop();
              },
              child: const Text(
                'Hapus',
                style: TextStyle(
                  color: Colors.red,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

