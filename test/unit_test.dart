import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:dio/dio.dart';
import 'package:hive/hive.dart';
import 'package:meal_app/data/repositories/meal_repository_impl.dart';
import 'package:meal_app/data/models/meal_model.dart';

class MockDio extends Mock implements Dio {}
class MockBox<T> extends Mock implements Box<T> {}
class FakeMealModel extends Fake implements MealModel {}
class FakeRequestOptions extends Fake implements RequestOptions {}

void main() {
  late MockDio mockDio;
  late MockBox<MealModel> mockBox;
  late MealRepositoryImpl repository;

  setUpAll(() {
    registerFallbackValue(FakeMealModel());
    registerFallbackValue(FakeRequestOptions());
  });

  setUp(() {
    mockDio = MockDio();
    mockBox = MockBox<MealModel>();
    repository = MealRepositoryImpl(
      dio: mockDio, 
      favoritesBox: mockBox,
      cachedMealsBox: mockBox,
    );
  });

  group('MealModel Serialization', () {
    test('should return a valid model from JSON', () {
      final Map<String, dynamic> jsonMap = {
        'idMeal': '52772',
        'strMeal': 'Teriyaki Chicken Casserole',
        'strCategory': 'Chicken',
        'strArea': 'Japanese',
        'strInstructions': 'Take some chicken...',
        'strMealThumb': 'https://www.themealdb.com/images/media/meals/adxcvx1614356946.jpg',
        'strYoutube': 'https://www.youtube.com/watch?v=4aZr5hZXP_s',
        'strIngredient1': 'soy sauce',
        'strMeasure1': '3/4 cup',
      };

      final result = MealModel.fromJson(jsonMap);

      expect(result.id, '52772');
      expect(result.name, 'Teriyaki Chicken Casserole');
      expect(result.youtubeUrl, 'https://www.youtube.com/watch?v=4aZr5hZXP_s');
      expect(result.ingredients.first.name, 'soy sauce');
    });
  });

  group('MealRepository', () {
    test('searchMeals returns list of meals when status code is 200', () async {
      when(() => mockDio.get(
            any(), 
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          ))
          .thenAnswer((_) async => Response(
                data: {
                  'meals': [
                    {
                      'idMeal': '1', 
                      'strMeal': 'Test', 
                      'strCategory': 'Cat', 
                      'strArea': 'Area', 
                      'strInstructions': 'Inst', 
                      'strMealThumb': 'Thumb'
                    }
                  ]
                },
                statusCode: 200,
                requestOptions: RequestOptions(path: ''),
              ));

      final result = await repository.searchMeals('test');

      expect(result, isA<List>());
      expect(result.first.name, 'Test');
    });

    test('getMealsByCategory returns list of meals when status code is 200', () async {
      when(() => mockDio.get(
            any(), 
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          ))
          .thenAnswer((_) async => Response(
                data: {
                  'meals': [
                    {
                      'idMeal': '1', 
                      'strMeal': 'Test', 
                      'strCategory': 'Beef', 
                      'strArea': '', 
                      'strInstructions': '', 
                      'strMealThumb': ''
                    }
                  ]
                },
                statusCode: 200,
                requestOptions: RequestOptions(path: ''),
              ));

      final result = await repository.getMealsByCategory('Beef');

      expect(result, isA<List>());
      expect(result.first.category, 'Beef');
    });

    test('getMealsByArea returns list of meals when status code is 200', () async {
      when(() => mockDio.get(
            any(), 
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          ))
          .thenAnswer((_) async => Response(
                data: {
                  'meals': [
                    {
                      'idMeal': '1', 
                      'strMeal': 'Test', 
                      'strCategory': '', 
                      'strArea': 'American', 
                      'strInstructions': '', 
                      'strMealThumb': ''
                    }
                  ]
                },
                statusCode: 200,
                requestOptions: RequestOptions(path: ''),
              ));

      final result = await repository.getMealsByArea('American');

      expect(result, isA<List>());
      expect(result.first.area, 'American');
    });

    test('getAreas returns list of strings when status code is 200', () async {
      when(() => mockDio.get(
            any(), 
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          ))
          .thenAnswer((_) async => Response(
                data: {
                  'meals': [
                    {'strArea': 'American'}, 
                    {'strArea': 'British'}
                  ]
                },
                statusCode: 200,
                requestOptions: RequestOptions(path: ''),
              ));

      final result = await repository.getAreas();

      expect(result, isA<List<String>>());
      expect(result, contains('American'));
    });
  });

  group('MealRepository Caching', () {
    late MockBox<MealModel> mockCacheBox;
    late MealRepositoryImpl repoWithCache;

    setUp(() {
      mockCacheBox = MockBox<MealModel>();
      repoWithCache = MealRepositoryImpl(
        dio: mockDio, 
        favoritesBox: mockBox,
        cachedMealsBox: mockCacheBox,
      );
    });

    test('getMealDetails saves to cache on success', () async {
      when(() => mockDio.get(
            any(), 
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          ))
          .thenAnswer((_) async => Response(
                data: {
                  'meals': [
                    {
                      'idMeal': '52772', 
                      'strMeal': 'Test', 
                      'strCategory': 'Cat', 
                      'strArea': 'Area', 
                      'strInstructions': 'Inst', 
                      'strMealThumb': 'Thumb'
                    }
                  ]
                },
                statusCode: 200,
                requestOptions: RequestOptions(path: ''),
              ));
      when(() => mockCacheBox.put(any(), any())).thenAnswer((_) async => {});

      await repoWithCache.getMealDetails('52772');

      verify(() => mockCacheBox.put('52772', any())).called(1);
    });

    test('getMealDetails returns from cache on network failure', () async {
      when(() => mockDio.get(
            any(), 
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options'),
            cancelToken: any(named: 'cancelToken'),
            onReceiveProgress: any(named: 'onReceiveProgress'),
          ))
          .thenThrow(DioException(requestOptions: RequestOptions(path: '')));
          
      const cachedMeal = MealModel(
        id: '52772', 
        name: 'Cached', 
        category: '', 
        area: '', 
        instructions: '', 
        thumbnailUrl: '', 
        ingredientModels: []
      );
      when(() => mockCacheBox.get('52772')).thenReturn(cachedMeal);

      final result = await repoWithCache.getMealDetails('52772');

      expect(result?.name, 'Cached');
      verify(() => mockCacheBox.get('52772')).called(1);
    });
  });
}
