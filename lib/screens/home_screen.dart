import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:animations/animations.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:shimmer/shimmer.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../providers/weather_provider.dart';
import '../widgets/search_bar.dart';
import '../widgets/weather_card.dart';
import '../widgets/forecast_card.dart';
import '../widgets/animated_background.dart';
import '../utils/constants.dart';
import 'settings_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.wb_sunny, color: Colors.white, size: 28)
                .animate()
                .rotate(duration: 3.seconds, curve: Curves.linear),
            const SizedBox(width: 8),
            Text(
              'ClimaCast',
              style: GoogleFonts.poppins(
                fontWeight: FontWeight.w600,
                color: Colors.white,
              ),
            ).animate().fadeIn(duration: 1.seconds),
          ],
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.favorite, color: Colors.white),
              onPressed: () => _showFavoritesDialog(context),
            ).animate().scale(
              duration: 300.ms,
              curve: Curves.easeInOut,
            ),
          ),
          Container(
            margin: const EdgeInsets.only(right: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: IconButton(
              icon: const Icon(Icons.settings, color: Colors.white),
              onPressed: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    pageBuilder: (context, animation, secondaryAnimation) => 
                        const SettingsScreen(),
                    transitionsBuilder: (context, animation, secondaryAnimation, child) {
                      return FadeThroughTransition(
                        animation: animation,
                        secondaryAnimation: secondaryAnimation,
                        child: child,
                      );
                    },
                  ),
                );
              },
            ).animate().scale(
              duration: 300.ms,
              curve: Curves.easeInOut,
            ),
          ),
        ],
      ),
      body: Consumer<WeatherProvider>(
        builder: (context, weatherProvider, child) {
          String weatherCondition = weatherProvider.currentWeather?.condition ?? 'clear';
          
          return AnimatedBackground(
            weatherCondition: weatherCondition,
            child: SafeArea(
              child: _buildBody(weatherProvider, context),
            ),
          );
        },
      ),
    );
  }

  Widget _buildBody(WeatherProvider weatherProvider, BuildContext context) {
    if (weatherProvider.isLocationLoading) {
      return _buildLocationLoadingWidget();
    }

    if (weatherProvider.isLoading) {
      return _buildLoadingShimmer();
    }

    if (weatherProvider.error != null) {
      return _buildErrorWidget(context, weatherProvider);
    }

    if (weatherProvider.currentWeather == null) {
      return _buildWelcomeWidget(context, weatherProvider);
    }

    return RefreshIndicator(
      onRefresh: () async {
        await weatherProvider.getWeatherForCity(
          weatherProvider.currentWeather!.cityName,
        );
      },
      color: AppColors.primaryBlue,
      backgroundColor: Colors.white,
      child: AnimationLimiter(
        child: ListView(
          physics: const BouncingScrollPhysics(),
          children: AnimationConfiguration.toStaggeredList(
            duration: const Duration(milliseconds: 375),
            childAnimationBuilder: (widget) => SlideAnimation(
              horizontalOffset: 50.0,
              child: FadeInAnimation(
                child: widget,
              ),
            ),
            children: [
              const SizedBox(height: 8),
              const CustomSearchBar(),
              WeatherCard(weather: weatherProvider.currentWeather!),
              if (weatherProvider.currentWeather!.forecast.isNotEmpty)
                ForecastCard(forecast: weatherProvider.currentWeather!.forecast),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLocationLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.my_location, color: Colors.white, size: 80)
              .animate()
              .shake(duration: 1.seconds, hz: 10),
          const SizedBox(height: 24),
          Text(
            'Getting your location...',
            style: GoogleFonts.poppins(
              fontSize: 18,
              fontWeight: FontWeight.w500,
              color: Colors.white,
            ),
          ).animate().fadeIn(duration: 500.ms),
          const SizedBox(height: 8),
          Text(
            'This may take a few seconds',
            style: GoogleFonts.poppins(
              fontSize: 14,
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 24),
          const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            strokeWidth: 3,
          ).animate().scale(duration: 500.ms),
        ],
      ),
    );
  }

  Widget _buildLoadingShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.white.withOpacity(0.3),
      highlightColor: Colors.white.withOpacity(0.6),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            height: 50,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(30),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 300,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(height: 20),
          Container(
            height: 200,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, WeatherProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 80)
                .animate()
                .shake(duration: 500.ms, hz: 5),
            const SizedBox(height: 24),
            Text(
              'Oops! Something went wrong',
              style: GoogleFonts.poppins(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              provider.error!,
              textAlign: TextAlign.center,
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => provider.getWeatherForCurrentLocation(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryBlue,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
              ),
            ).animate().scale(duration: 300.ms),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeWidget(BuildContext context, WeatherProvider provider) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wb_sunny, color: Colors.white, size: 100)
                .animate()
                .scale(duration: 1.seconds, curve: Curves.elasticOut)
                .rotate(duration: 2.seconds),
            const SizedBox(height: 32),
            Text(
              'Welcome to ClimaCast!',
              style: GoogleFonts.poppins(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(duration: 500.ms),
            const SizedBox(height: 12),
            Text(
              'Search for a city or use your current location to get weather updates',
              style: GoogleFonts.poppins(
                fontSize: 16,
                color: Colors.white70,
              ),
              textAlign: TextAlign.center,
            ).animate().fadeIn(delay: 200.ms),
            const SizedBox(height: 32),
            ElevatedButton.icon(
              onPressed: () => provider.getWeatherForCurrentLocation(),
              icon: const Icon(Icons.my_location),
              label: const Text('Use My Location'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: AppColors.primaryBlue,
                padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              ),
            ).animate().scale(duration: 300.ms),
          ],
        ),
      ),
    );
  }

  void _showFavoritesDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Consumer<WeatherProvider>(
            builder: (context, provider, child) {
              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.favorite, color: Colors.red),
                      const SizedBox(width: 8),
                      Text(
                        'Favorite Cities',
                        style: GoogleFonts.poppins(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (provider.favoriteCities.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        children: [
                          Icon(Icons.favorite_border, size: 48, color: Colors.grey[300]),
                          const SizedBox(height: 8),
                          Text(
                            'No favorite cities yet',
                            style: GoogleFonts.poppins(color: Colors.grey),
                          ),
                        ],
                      ),
                    )
                  else
                    Container(
                      constraints: const BoxConstraints(maxHeight: 300),
                      child: ListView.separated(
                        shrinkWrap: true,
                        itemCount: provider.favoriteCities.length,
                        separatorBuilder: (context, index) => const Divider(),
                        itemBuilder: (context, index) {
                          final city = provider.favoriteCities[index];
                          return ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.primaryBlue,
                              child: Text(
                                city[0].toUpperCase(),
                                style: GoogleFonts.poppins(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            title: Text(city, style: GoogleFonts.poppins()),
                            onTap: () {
                              Navigator.pop(context);
                              provider.getWeatherForCity(city);
                            },
                          );
                        },
                      ),
                    ),
                  const SizedBox(height: 16),
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Close',
                      style: GoogleFonts.poppins(
                        color: AppColors.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ).animate().scale(duration: 300.ms, curve: Curves.elasticOut),
      ),
    );
  }
}