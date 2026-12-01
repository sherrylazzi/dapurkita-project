import 'package:flutter/material.dart';
import 'components/app_styles.dart';
import 'components/top_navbar.dart';
import 'components/bottom_navbar.dart';
import 'data/recipe_data.dart';
import 'models/recipe_models.dart';
import 'dashboard.dart';
import 'favorite.dart';
import 'add_recipe_screen.dart';
import 'profile.dart';

class ResepSayaScreen extends StatefulWidget {
  const ResepSayaScreen({super.key});

  @override
  State<ResepSayaScreen> createState() => _ResepSayaScreenState();
}

class _ResepSayaScreenState extends State<ResepSayaScreen> {
  int _selectedIndex = 2;
  int _selectedTab = 0;

  String _searchQuery = '';
  String _sortBy = 'Terbaru';

  final TextEditingController _searchController = TextEditingController();

  List<Recipe> get _publishedRecipes => RecipeData.getMyPublishedRecipes();

  List<Recipe> get _draftRecipes => RecipeData.getMyDraftRecipes();

  List<Recipe> get _currentRecipes {
    final source = _selectedTab == 0 ? _publishedRecipes : _draftRecipes;

    final filtered = source.where((recipe) {
      return recipe.title.toLowerCase().contains(
            _searchQuery.trim().toLowerCase(),
          );
    }).toList();

    if (_sortBy == 'A-Z') {
      filtered.sort((a, b) => a.title.compareTo(b.title));
    } else if (_sortBy == 'Paling Disukai') {
      filtered.sort((a, b) => b.likesCount.compareTo(a.likesCount));
    }

    return filtered;
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.redPrimary,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final recipes = _currentRecipes;

    return Scaffold(
      backgroundColor: AppColors.hintWhite,

      // TOP NAVBAR
      appBar: const TopNavBar(),

      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // =========================
            // PROFILE CARD
            // =========================
            Container(
              padding: const EdgeInsets.all(14),
              decoration: _cardDecoration(),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const CircleAvatar(
                        radius: 28,
                        backgroundImage: NetworkImage(
                          'https://images.unsplash.com/photo-1534528741775-53994a69daeb?w=200',
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Anita Kusum',
                              style: AppTextStyles.liberationBold.copyWith(
                                fontSize: 18,
                                color: AppColors.darkCharcoal,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '@dapuranita',
                              style: AppTextStyles.jakartaRegular.copyWith(
                                fontSize: 12,
                                color: AppColors.brownMuted,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              children: [
                                _ProfileStat(
                                  '${_publishedRecipes.length + _draftRecipes.length} Resep',
                                ),
                                const _ProfileStat('142 Disukai'),
                                _ProfileStat('${_draftRecipes.length} Draf'),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.greenMint,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.verified,
                              size: 13,
                              color: AppColors.greenDark,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              'Koki\nRumahan',
                              textAlign: TextAlign.center,
                              style: AppTextStyles.jakartaSemiBold.copyWith(
                                fontSize: 10,
                                height: 1.2,
                                color: AppColors.greenDark,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: SizedBox(
                          height: 40,
                          child: ElevatedButton.icon(
                            onPressed: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const AddRecipeScreen(),
                                ),
                              );
                              if (result == true && mounted) {
                                setState(() {});
                              }
                            },
                            icon: const Icon(
                              Icons.add_circle_outline,
                              size: 16,
                            ),
                            label: Text(
                              'Tulis Resep Baru',
                              style: AppTextStyles.jakartaSemiBold.copyWith(
                                fontSize: 13,
                                color: AppColors.pureWhite,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.redPrimary,
                              foregroundColor: AppColors.pureWhite,
                              elevation: 2,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(25),
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        height: 40,
                        width: 40,
                        decoration: BoxDecoration(
                          color: AppColors.peachLight.withOpacity(0.45),
                          shape: BoxShape.circle,
                        ),
                        child: IconButton(
                          onPressed: () {
                            _showMessage('Pengaturan resep');
                          },
                          icon: const Icon(
                            Icons.tune,
                            size: 18,
                            color: AppColors.redPrimary,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // =========================
            // TAB PUBLIKASI DAN DRAF
            // =========================
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.peachLight.withOpacity(0.5),
                borderRadius: BorderRadius.circular(25),
              ),
              child: Row(
                children: [
                  _buildTab(
                    'Dipublikasikan',
                    '${_publishedRecipes.length}',
                    0,
                  ),
                  _buildTab(
                    'Draf & Pribadi',
                    '${_draftRecipes.length}',
                    1,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 14),

            // =========================
            // SEARCH DAN SORT
            // =========================
            Row(
              children: [
                Expanded(
                  child: Container(
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.pureWhite,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: AppColors.peachLight,
                      ),
                    ),
                    child: TextField(
                      controller: _searchController,
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      style: AppTextStyles.jakartaRegular.copyWith(
                        fontSize: 13,
                        color: AppColors.darkCharcoal,
                      ),
                      decoration: InputDecoration(
                        prefixIcon: const Icon(
                          Icons.search,
                          size: 18,
                          color: AppColors.brownMuted,
                        ),
                        hintText: 'Cari resep saya...',
                        hintStyle: AppTextStyles.jakartaRegular.copyWith(
                          fontSize: 13,
                          color: Colors.grey,
                        ),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 11,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                PopupMenuButton<String>(
                  onSelected: (value) {
                    setState(() {
                      _sortBy = value;
                    });
                  },
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'Terbaru',
                      child: Text(
                        'Terbaru',
                        style: AppTextStyles.jakartaRegular.copyWith(
                          fontSize: 13,
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'A-Z',
                      child: Text(
                        'A-Z',
                        style: AppTextStyles.jakartaRegular.copyWith(
                          fontSize: 13,
                        ),
                      ),
                    ),
                    PopupMenuItem(
                      value: 'Paling Disukai',
                      child: Text(
                        'Paling Disukai',
                        style: AppTextStyles.jakartaRegular.copyWith(
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                  child: Container(
                    height: 42,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.peachLight.withOpacity(0.45),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.swap_vert,
                          size: 16,
                          color: AppColors.brownMuted,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          _sortBy,
                          style: AppTextStyles.jakartaSemiBold.copyWith(
                            fontSize: 12,
                            color: AppColors.darkCharcoal,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // =========================
            // DAFTAR RESEP
            // =========================
            if (recipes.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 40),
                child: Center(
                  child: Text(
                    'Resep tidak ditemukan.',
                    style: AppTextStyles.jakartaRegular.copyWith(
                      fontSize: 13,
                      color: AppColors.brownMuted,
                    ),
                  ),
                ),
              )
            else
              ...recipes.map(
                (recipe) => _buildRecipeCard(recipe),
              ),
          ],
        ),
      ),

      // FLOATING BUTTON
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.redPrimary,
        shape: const CircleBorder(),
        child: const Icon(
          Icons.add,
          color: AppColors.pureWhite,
          size: 28,
        ),
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddRecipeScreen()),
          );
          if (result == true && mounted) {
            setState(() {});
          }
        },
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,

      // BOTTOM NAVBAR
      bottomNavigationBar: BottomNavBar(
        currentIndex: _selectedIndex,
        onTap: (index) {
          if (index == _selectedIndex) return;

          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DashboardScreen()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const FavoriteScreen()),
            );
          } else if (index == 2) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const ResepSayaScreen()),
            );
          } else if (index == 3) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(
                builder: (context) => ProfilePage(
                  onLogout: () async {
                    Navigator.popUntil(context, (route) => route.isFirst);
                  },
                ),
              ),
            );
          }
        },
      ),
    );
  }

  // =========================
  // TAB WIDGET
  // =========================
  Widget _buildTab(String title, String count, int index) {
    final selected = _selectedTab == index;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedTab = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: selected ? AppColors.pureWhite : Colors.transparent,
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: AppTextStyles.jakartaSemiBold.copyWith(
                  fontSize: 12,
                  color: selected
                      ? AppColors.redPrimary
                      : AppColors.darkCharcoal,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 7,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.redSoft
                      : AppColors.peachLight.withOpacity(0.6),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  count,
                  style: AppTextStyles.jakartaSemiBold.copyWith(
                    fontSize: 11,
                    color: AppColors.redPrimary,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =========================
  // RECIPE CARD
  // =========================
  Widget _buildRecipeCard(Recipe recipe) {
    final isPublished = recipe.isPublished;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // GAMBAR
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  recipe.imageUrl.isNotEmpty
                      ? recipe.imageUrl
                      : RecipeData.defaultRecipeImage,
                  width: 68,
                  height: 68,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stack) {
                    return Container(
                      width: 68,
                      height: 68,
                      color: AppColors.peachLight.withOpacity(0.5),
                      child: const Icon(
                        Icons.restaurant,
                        color: AppColors.redPrimary,
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 10),

              // INFORMASI RESEP
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: isPublished
                            ? AppColors.greenMint
                            : AppColors.peachLight,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        isPublished ? '● Publik' : '● Draf',
                        style: AppTextStyles.jakartaSemiBold.copyWith(
                          fontSize: 10,
                          color: isPublished
                              ? AppColors.greenDark
                              : AppColors.redPrimary,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      recipe.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.liberationBold.copyWith(
                        fontSize: 15,
                        color: AppColors.darkCharcoal,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      recipe.description,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.jakartaRegular.copyWith(
                        fontSize: 12,
                        color: AppColors.brownMuted,
                        height: 1.35,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          Icons.bookmark,
                          size: 13,
                          color: AppColors.redPrimary,
                        ),
                        Text(
                          ' ${recipe.savesCount} Disimpan',
                          style: AppTextStyles.jakartaRegular.copyWith(
                            fontSize: 11,
                            color: AppColors.redPrimary,
                          ),
                        ),
                        const SizedBox(width: 10),
                        const Icon(
                          Icons.favorite,
                          size: 13,
                          color: AppColors.goldBrown,
                        ),
                        Text(
                          ' ${recipe.likesCount} Suka',
                          style: AppTextStyles.jakartaRegular.copyWith(
                            fontSize: 11,
                            color: AppColors.goldBrown,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // MENU TITIK TIGA
              PopupMenuButton<String>(
                padding: EdgeInsets.zero,
                iconSize: 18,
                icon: const Icon(
                  Icons.more_vert,
                  color: AppColors.brownMuted,
                ),
                onSelected: (value) {
                  _showMessage('$value: ${recipe.title}');
                },
                itemBuilder: (context) => [
                  PopupMenuItem(
                    value: 'Edit resep',
                    child: Text(
                      'Edit resep',
                      style: AppTextStyles.jakartaRegular.copyWith(fontSize: 13),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Hapus resep',
                    child: Text(
                      'Hapus resep',
                      style: AppTextStyles.jakartaRegular.copyWith(fontSize: 13),
                    ),
                  ),
                  PopupMenuItem(
                    value: 'Bagikan',
                    child: Text(
                      'Bagikan',
                      style: AppTextStyles.jakartaRegular.copyWith(fontSize: 13),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // GARIS PEMISAH
          Container(
            height: 1,
            color: AppColors.peachLight.withOpacity(0.5),
          ),
          const SizedBox(height: 8),

          // TOMBOL BAWAH
          Row(
            children: [
              Expanded(
                child: Row(
                  children: [
                    SizedBox(
                      height: 32,
                      child: OutlinedButton.icon(
                        onPressed: () {
                          _showMessage('Edit ${recipe.title}');
                        },
                        icon: const Icon(
                          Icons.edit,
                          size: 13,
                        ),
                        label: Text(
                          'Edit Resep',
                          style: AppTextStyles.jakartaSemiBold.copyWith(
                            fontSize: 11,
                            color: AppColors.redPrimary,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.redPrimary,
                          backgroundColor: AppColors.redSoft.withOpacity(0.45),
                          side: BorderSide.none,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      height: 32,
                      width: 32,
                      decoration: BoxDecoration(
                        color: AppColors.peachLight.withOpacity(0.45),
                        shape: BoxShape.circle,
                      ),
                      child: IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: () {
                          _showMessage('Bagikan ${recipe.title}');
                        },
                        icon: const Icon(
                          Icons.share,
                          size: 14,
                          color: AppColors.brownMuted,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Text(
                'Publikasi',
                style: AppTextStyles.jakartaRegular.copyWith(
                  fontSize: 11,
                  color: AppColors.brownMuted,
                ),
              ),
              const SizedBox(width: 4),
              SizedBox(
                height: 28,
                width: 42,
                child: FittedBox(
                  fit: BoxFit.contain,
                  child: Switch(
                    value: recipe.isPublished,
                    thumbColor: MaterialStateProperty.resolveWith<Color>((states) {
                      return AppColors.pureWhite;
                    }),
                    activeTrackColor: AppColors.greenSage,
                    inactiveTrackColor: Colors.grey.shade300,
                    onChanged: (value) {
                      setState(() {
                        recipe.isPublished = value;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =========================
  // CARD DECORATION
  // =========================
  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: AppColors.pureWhite,
      borderRadius: BorderRadius.circular(14),
      boxShadow: [
        BoxShadow(
          color: AppColors.brownMuted.withOpacity(0.06),
          blurRadius: 9,
          offset: const Offset(0, 3),
        ),
      ],
    );
  }
}

// =========================
// PROFILE STAT
// =========================
class _ProfileStat extends StatelessWidget {
  final String label;

  const _ProfileStat(this.label);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.circle,
          size: 5,
          color: AppColors.greenDark,
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: AppTextStyles.jakartaRegular.copyWith(
            fontSize: 11,
            color: AppColors.brownMuted,
          ),
        ),
      ],
    );
  }
}