import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'constants.dart';
import 'home_screen.dart';

// ==============================================================================
// STEP 3: USER SETUP FLOW (Diet -> Goals -> Kitchen -> AI)
// ==============================================================================
class UserSetupFlow extends StatefulWidget {
  final String userName;
  const UserSetupFlow({super.key, required this.userName});

  @override
  State<UserSetupFlow> createState() => _UserSetupFlowState();
}

class _UserSetupFlowState extends State<UserSetupFlow> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Selection States
  final Set<String> _selectedDiets = {};
  final Set<String> _selectedAllergies = {};
  final Set<String> _selectedFoodMoods = {};
  final Set<String> _selectedAppliances = {};

  // AI Loading State
  bool _isGenerating = false;
  String _loadingText = "Analyzing Preferences...";

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage < 4) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 600),
        curve: Curves.easeInOutCubic,
      );
    }
  }

  void _startMagicSequence() {
    if (_isGenerating) return;
    setState(() => _isGenerating = true);

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _loadingText = "Matching Cuisines...");
    });

    Future.delayed(const Duration(seconds: 4), () {
      if (mounted) setState(() => _loadingText = "Ready!");
    });

    Future.delayed(const Duration(seconds: 5), () {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => HomeScreen(userName: widget.userName),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_currentPage == 4 && !_isGenerating) {
      _startMagicSequence();
    }

    return Scaffold(
      backgroundColor: kBackgroundColor,
      body: Stack(
        children: [
          PageView(
            controller: _pageController,
            physics: const BouncingScrollPhysics(),
            onPageChanged: (index) => setState(() => _currentPage = index),
            children: [
              _buildStepScreen(
                title: "Dietary Identity",
                subtitle: "Choose your eating style.",
                imagePath: "assets/images/dietary.png",
                items: [
                  "Vegetarian",
                  "Non-vegetarian",
                  "Vegan",
                  "Pescatarian",
                  "Eggetarian",
                  "Halal",
                  "Kosher",
                  "Jain",
                  "High protein",
                  "Keto",
                  "Diabetic-friendly",
                  "Gluten-free",
                ],
                selectedSet: _selectedDiets,
              ),
              _buildStepScreen(
                title: "Allergies & Dislikes",
                subtitle: "What should we avoid?",
                imagePath: "assets/images/allergies.png",
                items: [
                  "Dairy",
                  "Egg",
                  "Peanut",
                  "Tree Nut",
                  "Soy",
                  "Shellfish",
                  "Fish",
                  "Sesame",
                  "Beef",
                  "Pork",
                  "Mushroom",
                  "Garlic",
                  "Onion",
                  "Cilantro",
                  "Tomato",
                  "Chocolate",
                ],
                selectedSet: _selectedAllergies,
              ),
              _buildStepScreen(
                title: "Food Mood",
                subtitle: "What are you craving?",
                imagePath: "assets/images/mood.png",
                items: [
                  "Sweet Tooth",
                  "Garden Fresh",
                  "Crowd Pleasers",
                  "Sea-to-Table",
                  "Comfort Cravings",
                  "Budget Meals",
                  "Date Night",
                  "Street Style",
                ],
                selectedSet: _selectedFoodMoods,
              ),
              _buildKitchenSetupScreen(),
              _buildAIMagicScreen(),
            ],
          ),

          // Top Progress Indicator
          if (_currentPage < 4)
            Positioned(
              top: 60,
              left: 24,
              right: 24,
              child: SmoothPageIndicator(
                controller: _pageController,
                count: 5,
                effect: const ExpandingDotsEffect(
                  activeDotColor: kPrimaryColor,
                  dotColor: Colors.black12,
                  dotHeight: 6,
                  dotWidth: 6,
                  expansionFactor: 4,
                  spacing: 8,
                ),
              ),
            ),

          // Bottom Controls (Skip & Next)
          if (_currentPage < 4)
            Positioned(
              bottom: 40,
              left: 24,
              right: 24,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  TextButton(
                    onPressed: _nextPage, // Skip effectively pushes next
                    child: Text(
                      "Skip for now",
                      style: GoogleFonts.poppins(
                        color: Colors.grey,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: kPrimaryColor,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 32,
                        vertical: 16,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 8,
                    ),
                    child: Row(
                      children: [
                        Text(
                          "Next",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(
                          Icons.arrow_forward,
                          color: Colors.white,
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Generic Step Builder for Tags
  // Generic Step Builder for Tags
  Widget _buildStepScreen({
    required String title,
    required String subtitle,
    required List<String> items,
    required Set<String> selectedSet,
    required String imagePath,
  }) {
    return Column(
      children: [
        // Header Image
        FadeInDown(
          duration: const Duration(milliseconds: 800),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.4,
            width: double.infinity,
            child: Image.asset(imagePath, fit: BoxFit.cover),
          ),
        ),
        // Content Content
        Expanded(
          child: Container(
            transform: Matrix4.translationValues(0, -30, 0),
            decoration: const BoxDecoration(
              color: kBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInDown(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      title,
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: kTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInDown(
                    delay: const Duration(milliseconds: 300),
                    child: Text(
                      subtitle,
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: SingleChildScrollView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 100),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: items.map((item) {
                          final isSelected = selectedSet.contains(item);
                          return FadeInUp(
                            duration: const Duration(milliseconds: 400),
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  if (isSelected) {
                                    selectedSet.remove(item);
                                  } else {
                                    selectedSet.add(item);
                                  }
                                });
                              },
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 200),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 20,
                                  vertical: 12,
                                ),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? kPrimaryColor
                                      : Colors.white,
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: isSelected
                                        ? kPrimaryColor
                                        : Colors.grey.shade300,
                                    width: 1.5,
                                  ),
                                  boxShadow: isSelected
                                      ? [
                                          BoxShadow(
                                            color: kPrimaryColor.withOpacity(
                                              0.2,
                                            ),
                                            blurRadius: 8,
                                            offset: const Offset(0, 4),
                                          ),
                                        ]
                                      : [],
                                ),
                                child: Text(
                                  item,
                                  style: GoogleFonts.poppins(
                                    color: isSelected
                                        ? Colors.white
                                        : kTextColor,
                                    fontWeight: isSelected
                                        ? FontWeight.w600
                                        : FontWeight.normal,
                                    fontSize: 14,
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  // --- SCREEN 4: KITCHEN SETUP ---
  Widget _buildKitchenSetupScreen() {
    final appliances = [
      {"name": "Oven", "icon": Icons.kitchen},
      {"name": "Air Fryer", "icon": Icons.local_fire_department},
      {"name": "Microwave", "icon": Icons.microwave},
      {"name": "Induction", "icon": Icons.power},
      {"name": "Slow Cooker", "icon": Icons.soup_kitchen},
      {"name": "Blender", "icon": Icons.blender},
    ];

    return Column(
      children: [
        // Header Image
        FadeInDown(
          duration: const Duration(milliseconds: 800),
          child: SizedBox(
            height: MediaQuery.of(context).size.height * 0.5,
            width: double.infinity,
            child: Image.asset("assets/images/kitchen.png", fit: BoxFit.cover),
          ),
        ),
        // Content
        Expanded(
          child: Container(
            transform: Matrix4.translationValues(0, -30, 0),
            decoration: const BoxDecoration(
              color: kBackgroundColor,
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FadeInDown(
                    delay: const Duration(milliseconds: 200),
                    child: Text(
                      "Kitchen Setup",
                      style: GoogleFonts.poppins(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: kTextColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  FadeInDown(
                    delay: const Duration(milliseconds: 300),
                    child: Text(
                      "What equipment do you have?",
                      style: GoogleFonts.poppins(
                        fontSize: 16,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Expanded(
                    child: GridView.builder(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.only(bottom: 100),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 1.3,
                          ),
                      itemCount: appliances.length,
                      itemBuilder: (context, index) {
                        final app = appliances[index];
                        final isSelected = _selectedAppliances.contains(
                          app['name'],
                        );

                        return FadeInUp(
                          delay: Duration(milliseconds: 100 * index),
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                if (isSelected) {
                                  _selectedAppliances.remove(app['name']);
                                } else {
                                  _selectedAppliances.add(
                                    app['name'] as String,
                                  );
                                }
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              decoration: BoxDecoration(
                                color: isSelected
                                    ? kPrimaryColor
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(24),
                                boxShadow: [
                                  BoxShadow(
                                    color: isSelected
                                        ? kPrimaryColor.withOpacity(0.4)
                                        : Colors.grey.withOpacity(0.1),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    app['icon'] as IconData,
                                    color: isSelected
                                        ? Colors.white
                                        : Colors.grey.shade400,
                                    size: 32,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    app['name'] as String,
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.poppins(
                                      color: isSelected
                                          ? Colors.white
                                          : kTextColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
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
      ],
    );
  }

  // --- LAST STEP: AI MAGIC ---
  Widget _buildAIMagicScreen() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SizedBox(
              width: 120,
              height: 120,
              child: Stack(
                children: [
                  const Positioned.fill(
                    child: CircularProgressIndicator(
                      color: kPrimaryColor,
                      strokeWidth: 8,
                    ),
                  ),
                  Center(
                    child: Icon(
                      Icons.psychology,
                      size: 48,
                      color: kPrimaryColor.withOpacity(0.8),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 600),
              child: Text(
                _loadingText,
                key: ValueKey(_loadingText),
                textAlign: TextAlign.center,
                style: GoogleFonts.poppins(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: kTextColor,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "AI is crafting your menu...",
              style: GoogleFonts.poppins(fontSize: 14, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
