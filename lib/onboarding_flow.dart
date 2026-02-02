import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:animate_do/animate_do.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'constants.dart';
import 'user_details.dart';
import 'auth_screen.dart';

void main() {
  runApp(
    const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: OnboardingFlow(),
    ),
  );
}

class OnboardingFlow extends StatefulWidget {
  const OnboardingFlow({super.key});

  @override
  State<OnboardingFlow> createState() => _OnboardingFlowState();
}

enum OnboardingStep { welcome, walkthrough, auth, setup }

// Feature list defined globally to allow precaching
const List<Map<String, String>> kOnboardingFeatures = [
  {
    "title": "AI-Powered\nMeal Plans",
    "desc":
        "Stop guessing what to cook. Our AI curates recipes based on your unique metabolism and tastes.",
    "image":
        "https://images.unsplash.com/photo-1512621776951-a57141f2eefd?q=80&w=1080&auto=format&fit=crop",
  },
  {
    "title": "Fresh Kits,\nZero Waste",
    "desc":
        "We deliver pre-portioned, farm-fresh ingredients. Save time shopping and eliminate food waste.",
    "image": "assets/images/delivery_kits.png",
  },
  {
    "title": "Cook Like\na Master Chef",
    "desc":
        "Follow interactive, step-by-step video guides. Turn every meal into a culinary masterpiece.",
    "image":
        "https://images.unsplash.com/photo-1556911220-e15b29be8c8f?q=80&w=1080&auto=format&fit=crop",
  },
];

class _OnboardingFlowState extends State<OnboardingFlow> {
  OnboardingStep _currentStep = OnboardingStep.welcome;
  String _userName = "User";

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Precache images to eliminate loading delay
    for (var feature in kOnboardingFeatures) {
      if (feature['image']!.startsWith('http')) {
        precacheImage(NetworkImage(feature['image']!), context);
      } else {
        precacheImage(AssetImage(feature['image']!), context);
      }
    }
  }

  void _goToWalkthrough() {
    setState(() => _currentStep = OnboardingStep.walkthrough);
  }

  void _goToAuth() {
    setState(() => _currentStep = OnboardingStep.auth);
  }

  void _goToSetup(String name) {
    setState(() {
      _userName = name.isNotEmpty ? name : "User";
      _currentStep = OnboardingStep.setup;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackgroundColor,
      // Using AnimatedSwitcher for smooth transition between major phases
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 500),
        child: _buildCurrentStep(),
      ),
    );
  }

  Widget _buildCurrentStep() {
    switch (_currentStep) {
      case OnboardingStep.welcome:
        return WelcomeScreen(onGetStarted: _goToWalkthrough);
      case OnboardingStep.walkthrough:
        return AppWalkthrough(onComplete: _goToAuth);
      case OnboardingStep.auth:
        return AuthScreen(onLoginSuccess: _goToSetup, onBack: _goToWalkthrough);
      case OnboardingStep.setup:
        return UserSetupFlow(userName: _userName);
    }
  }
}

// ==============================================================================
// STEP 1: WELCOME SCREEN (The Hook)
// ==============================================================================
class WelcomeScreen extends StatefulWidget {
  final VoidCallback onGetStarted;

  const WelcomeScreen({super.key, required this.onGetStarted});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        widget.onGetStarted();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // 1. Clean Background with subtle pattern or gradient
        Container(
          decoration: const BoxDecoration(
            color: kBackgroundColor,
            // subtle gradient to give depth
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFAFAFA), Color(0xFFF5F5F5)],
            ),
          ),
        ),

        // 2. Main Content
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // --- CUSTOM BRAND LOGO ---
                Center(
                  child: ZoomIn(
                    duration: const Duration(seconds: 1),
                    child: Container(
                      width: 180,
                      height: 180,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(40),
                        boxShadow: [
                          BoxShadow(
                            color: kPrimaryColor.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(40),
                        child: Image.asset(
                          'assets/images/logo.png',
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 48),

                // --- BRAND TEXT ---
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Text(
                    "AnyFeast",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 42,
                      fontWeight: FontWeight.bold,
                      color: kTextColor,
                      letterSpacing: -1.0,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                FadeInUp(
                  delay: const Duration(milliseconds: 400),
                  child: Text(
                    "Your AI Chef is Ready. Let's Cook",
                    textAlign: TextAlign.center,
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.w500,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

// ==============================================================================
// STEP 2: APP WALKTHROUGH (Features)
// ==============================================================================
class AppWalkthrough extends StatefulWidget {
  final VoidCallback onComplete;
  const AppWalkthrough({super.key, required this.onComplete});

  @override
  State<AppWalkthrough> createState() => _AppWalkthroughState();
}

class _AppWalkthroughState extends State<AppWalkthrough> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        PageView.builder(
          controller: _pageController,
          onPageChanged: (index) => setState(() => _currentPage = index),
          itemCount: kOnboardingFeatures.length,
          itemBuilder: (context, index) {
            final feature = kOnboardingFeatures[index];
            return _buildFeaturePage(
              index: index,
              title: feature['title']!,
              desc: feature['desc']!,
              imageUrl: feature['image']!,
            );
          },
        ),

        // Use SafeArea for Positioned buttons to avoid notches
        Positioned(
          bottom: 40,
          left: 24,
          right: 24,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              SmoothPageIndicator(
                controller: _pageController,
                count: kOnboardingFeatures.length,
                effect: const ExpandingDotsEffect(
                  activeDotColor: kPrimaryColor,
                  dotColor: Colors.black12,
                  dotHeight: 8,
                  dotWidth: 8,
                  expansionFactor: 3,
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (_currentPage == kOnboardingFeatures.length - 1) {
                    widget.onComplete();
                  } else {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 500),
                      curve: Curves.easeOut,
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: kPrimaryColor,
                  shape: const CircleBorder(),
                  padding: const EdgeInsets.all(20),
                  elevation: 5,
                ),
                child: const Icon(Icons.arrow_forward, color: Colors.white),
              ),
            ],
          ),
        ),

        // Skip Button - Top Right Safe Area
        Positioned(
          top: 0,
          right: 0,
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _currentPage == kOnboardingFeatures.length - 1
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: widget.onComplete,
                        style: TextButton.styleFrom(
                          backgroundColor: Colors.white.withOpacity(0.9),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          elevation: 2,
                        ),
                        child: Text(
                          "Skip",
                          style: GoogleFonts.poppins(
                            fontWeight: FontWeight.w600,
                            color: kPrimaryColor,
                            fontSize: 14,
                          ),
                        ),
                      ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFeaturePage({
    required int index,
    required String title,
    required String desc,
    required String imageUrl,
  }) {
    return Column(
      children: [
        Expanded(
          flex: 6,
          child: ClipPath(
            clipper: _BottomCurveClipper(),
            child: Stack(
              fit: StackFit.expand,
              children: [
                ZoomIn(
                  duration: const Duration(milliseconds: 800),
                  child: _buildImage(imageUrl),
                ),
                // Just the overlay, no icons animations as requested
                Container(color: Colors.black.withOpacity(0.15)),
              ],
            ),
          ),
        ),
        Expanded(
          flex: 4,
          child: Container(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 0),
            width: double.infinity,
            color: kBackgroundColor,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FadeInDown(
                  duration: const Duration(milliseconds: 600),
                  child: Text(
                    title,
                    style: GoogleFonts.poppins(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: kTextColor,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeInUp(
                  duration: const Duration(milliseconds: 600),
                  delay: const Duration(milliseconds: 200),
                  child: Text(
                    desc,
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      color: Colors.grey[600],
                      height: 1.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildImage(String url) {
    if (url.startsWith('http')) {
      return Image.network(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: CircularProgressIndicator(color: kPrimaryColor),
          );
        },
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade300,
            child: const Center(
              child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
            ),
          );
        },
      );
    } else {
      return Image.asset(
        url,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return Container(
            color: Colors.grey.shade300,
            child: const Center(
              child: Icon(Icons.broken_image, size: 50, color: Colors.grey),
            ),
          );
        },
      );
    }
  }
}

class _BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height - 50);
    var firstControlPoint = Offset(size.width / 2, size.height);
    var firstEndPoint = Offset(size.width, size.height - 50);
    path.quadraticBezierTo(
      firstControlPoint.dx,
      firstControlPoint.dy,
      firstEndPoint.dx,
      firstEndPoint.dy,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
