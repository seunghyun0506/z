import 'dart:async';

import 'dart:convert';

import 'package:assign_0506/detail.dart';

import 'package:cached_network_image/cached_network_image.dart';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

import 'package:dio/dio.dart';

void main() => runApp(const MyApp());

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late Future<List<Recipe>> futureRecipe;

  @override
  void initState() {
    super.initState();

    futureRecipe = fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fetch Data Example',
      home: Scaffold(
        appBar: AppBar(title: const Text('Fetch Data Examples')),
        body: FutureBuilder<List<Recipe>>(
          future: futureRecipe,
          builder: (context, snapshot) {
            if (snapshot.hasData) {
              print(snapshot.data!.length);

              return ListView.builder(
                itemCount:
                    snapshot.data!.length, //snapshot.data == List<Recipe>

                itemBuilder: (context, index) {
                  return Card(
                    elevation: 2.0,

                    margin: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),

                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),

                    clipBehavior: Clip.antiAlias, // 테두리를 깔끔하게 자름

                    child: InkWell(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const DetailScreen(),
                            settings:
                                RouteSettings(arguments: snapshot.data![index]),
                          ),
                        );
                      },

// onTap: () {

// _showAlertDialog(

// context,

// snapshot.data![index],

// ); // fill~

// },

                      child: Padding(
                        padding: const EdgeInsets.all(16.0), // 카드 내부 전체 여백

                        child: Row(
                          children: [
// 1. 완벽한 원형 이미지 (Container로 크기 고정)

                            Container(
                              width: 70,
                              height: 70,
                              decoration: const BoxDecoration(
                                shape: BoxShape.circle,

                                color: Colors.black12, // 로딩 전 배경색
                              ),
                              child: ClipOval(
                                child: CachedNetworkImage(
                                  imageUrl: snapshot.data![index].image,

                                  fit: BoxFit.cover, // 원형을 꽉 채움

                                  placeholder: (context, url) => const Center(
                                    child: SizedBox(
                                      width: 20,
                                      height: 20,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ),

                                  errorWidget: (context, url, error) =>
                                      const Icon(Icons.error),
                                ),
                              ),
                            ),

                            const SizedBox(width: 16), // 이미지와 텍스트 사이 간격

// 2. 중앙 텍스트 영역

                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    snapshot.data![index].name,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    "${snapshot.data![index].prepTimeMinutes + snapshot.data![index].cookTimeMinutes}분", //fill~

                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: Colors.green,
                                    ),
                                  ),
                                ],
                              ),
                            ),

// 3. 오른쪽 별점 영역

                            Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 26,
                                ),
                                Text(
                                  snapshot.data![index].rating.toString(),
                                  style: const TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            } else if (snapshot.hasError) {
              return Text('${snapshot.error}');
            }

// By default, show a loading spinner.

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }

  void _showAlertDialog(BuildContext context, Recipe mydata) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          scrollable: true,

// 배경을 둥글게 깎고 싶다면 shape 속성 사용

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15),
          ),

          content: Column(
            mainAxisSize: MainAxisSize.min, // 내용물 크기만큼만 다이얼로그 크기 조절

            crossAxisAlignment: CrossAxisAlignment.center,

            children: [
// 1. 음식이름

              Text(
                mydata.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

// 2. 이미지 (URL 형태이므로 Image.network 사용)

              Image.network(mydata.image, fit: BoxFit.cover),

              const SizedBox(height: 15),

// 3. 걸리는 시간 (준비 시간 + 조리 시간)

              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(width: 8),
                  Text(
                    '${mydata.prepTimeMinutes + mydata.cookTimeMinutes}',
                    style: const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                ],
              ),
            ],
          ),

          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기'),
            ),
          ],
        );
      },
    );
  }

  Future<List<Recipe>> fetchData() async {
    final dio = Dio();

    Response response = await dio.get('https://dummyjson.com/recipes');

    if (response.statusCode == 200) {
// If the server did return a 200 OK response,

// then parse the JSON.

// store json data into list

// dio package 경우 모델링 1번 라인에서 => 다음의 내용을 가지고 와서 decode 부분 대체

// => 뒷부분 List<Product>.from(json.decode(str).map((x) => Product.fromJson(x)));

//json.decode(str) 을 response.data 로 대체

//final myprods = List<Product>.from((response.data).map((x) => Product.fromJson(x)));

      ///Product productFromJson(String str) => Product.fromJson(json.decode(str));

      final prod = Recipes.fromJson(response.data);

      print(prod.total);

      final myprods = prod.recipes;

//List<Product> myprods = List<Product>.from((response.data).map((x) => Product.fromJson(x)));

      /// 아래 코드와 동일해요

/* List<Product> myprods = [];

for (final prod1 in response.data) {

final item = Product.fromJson(prod1);

myprods.add(item);

} */

      return myprods;
    } else {
// If the server did not return a 200 OK response,

// then throw an exception.

      throw Exception('Failed to load data');
    }
  }
}

/// https://app.quicktype.io/

/// 'types only' 메뉴는 false!!

// To parse this JSON data, do

//

// final recipes = recipesFromJson(jsonString);

//import 'dart:convert';

Recipes recipesFromJson(String str) => Recipes.fromJson(json.decode(str));

String recipesToJson(Recipes data) => json.encode(data.toJson());

class Recipes {
  List<Recipe> recipes;

  int total;

  int skip;

  int limit;

  Recipes({
    required this.recipes,
    required this.total,
    required this.skip,
    required this.limit,
  });

  factory Recipes.fromJson(Map<String, dynamic> json) => Recipes(
        recipes:
            List<Recipe>.from(json["recipes"].map((x) => Recipe.fromJson(x))),
        total: json["total"],
        skip: json["skip"],
        limit: json["limit"],
      );

  Map<String, dynamic> toJson() => {
        "recipes": List<dynamic>.from(recipes.map((x) => x.toJson())),
        "total": total,
        "skip": skip,
        "limit": limit,
      };
}

class Recipe {
  int id;

  String name;

  List<String> ingredients;

  List<String> instructions;

  int prepTimeMinutes;

  int cookTimeMinutes;

  int servings;

  Difficulty difficulty;

  String cuisine;

  int caloriesPerServing;

  List<String> tags;

  int userId;

  String image;

  double rating;

  int reviewCount;

  List<String> mealType;

  Recipe({
    required this.id,
    required this.name,
    required this.ingredients,
    required this.instructions,
    required this.prepTimeMinutes,
    required this.cookTimeMinutes,
    required this.servings,
    required this.difficulty,
    required this.cuisine,
    required this.caloriesPerServing,
    required this.tags,
    required this.userId,
    required this.image,
    required this.rating,
    required this.reviewCount,
    required this.mealType,
  });

  factory Recipe.fromJson(Map<String, dynamic> json) => Recipe(
        id: json["id"],
        name: json["name"],
        ingredients: List<String>.from(json["ingredients"].map((x) => x)),
        instructions: List<String>.from(json["instructions"].map((x) => x)),
        prepTimeMinutes: json["prepTimeMinutes"],
        cookTimeMinutes: json["cookTimeMinutes"],
        servings: json["servings"],
        difficulty: difficultyValues.map[json["difficulty"]]!,
        cuisine: json["cuisine"],
        caloriesPerServing: json["caloriesPerServing"],
        tags: List<String>.from(json["tags"].map((x) => x)),
        userId: json["userId"],
        image: json["image"],
        rating: json["rating"]?.toDouble(),
        reviewCount: json["reviewCount"],
        mealType: List<String>.from(json["mealType"].map((x) => x)),
      );

  Map<String, dynamic> toJson() => {
        "id": id,
        "name": name,
        "ingredients": List<dynamic>.from(ingredients.map((x) => x)),
        "instructions": List<dynamic>.from(instructions.map((x) => x)),
        "prepTimeMinutes": prepTimeMinutes,
        "cookTimeMinutes": cookTimeMinutes,
        "servings": servings,
        "difficulty": difficultyValues.reverse[difficulty],
        "cuisine": cuisine,
        "caloriesPerServing": caloriesPerServing,
        "tags": List<dynamic>.from(tags.map((x) => x)),
        "userId": userId,
        "image": image,
        "rating": rating,
        "reviewCount": reviewCount,
        "mealType": List<dynamic>.from(mealType.map((x) => x)),
      };
}

enum Difficulty { EASY, MEDIUM }

final difficultyValues = EnumValues({
  "Easy": Difficulty.EASY,
  "Medium": Difficulty.MEDIUM,
});

class EnumValues<T> {
  Map<String, T> map;

  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));

    return reverseMap;
  }
}
