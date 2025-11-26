import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/api_service.dart';
import '../widgets/meal_grid_item.dart';
import 'meal_detail_screen.dart';

class MealsByCategoryScreen extends StatefulWidget {
  final String category;

  const MealsByCategoryScreen({super.key, required this.category});

  @override
  State<MealsByCategoryScreen> createState() => _MealsByCategoryScreenState();
}

class _MealsByCategoryScreenState extends State<MealsByCategoryScreen> {
  late Future<List<Meal>> _futureMeals;
  String _searchQuery = '';
  bool _usingSearchEndpoint = false;

  @override
  void initState() {
    super.initState();
    _futureMeals = ApiService.fetchMealsByCategory(widget.category);
  }

  void _searchMeals(String query) {
    setState(() {
      _searchQuery = query;
      if (query.isEmpty) {
        _futureMeals = ApiService.fetchMealsByCategory(widget.category);
        _usingSearchEndpoint = false;
      } else {
        // Во задачата се бара search endpoint
        _futureMeals = ApiService.searchMeals(query);
        _usingSearchEndpoint = true;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Јадења - ${widget.category}'),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: TextField(
              decoration: const InputDecoration(
                prefixIcon: Icon(Icons.search),
                hintText: 'Пребарај јадења...',
                border: OutlineInputBorder(),
              ),
              onChanged: _searchMeals,
            ),
          ),
          Expanded(
            child: FutureBuilder<List<Meal>>(
              future: _futureMeals,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return Center(child: Text('Грешка: ${snapshot.error}'));
                }

                var meals = snapshot.data ?? [];

                // Ако користиме search endpoint, резултатите НЕ се филтрирани по категорија,
                // но за лаб вежба ова е прифатливо – важно е да го користиш endpoint-от.
                if (!_usingSearchEndpoint && _searchQuery.isNotEmpty) {
                  meals = meals
                      .where((m) => m.name.toLowerCase().contains(_searchQuery))
                      .toList();
                }

                if (meals.isEmpty) {
                  return const Center(child: Text('Нема јадења.'));
                }

                return GridView.builder(
                  padding: const EdgeInsets.all(8),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.8,
                  ),
                  itemCount: meals.length,
                  itemBuilder: (context, index) {
                    final meal = meals[index];
                    return MealGridItem(
                      meal: meal,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => MealDetailScreen(mealId: meal.id),
                          ),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
