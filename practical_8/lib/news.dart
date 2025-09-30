import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'models/article.dart';

class NetworkImageWithFallback extends StatelessWidget {
  final String? imageUrl;
  final double width;
  final double height;

  const NetworkImageWithFallback({
    Key? key,
    required this.imageUrl,
    required this.width,
    required this.height,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.0),
        color: Colors.grey[300],
      ),
      child: imageUrl != null && imageUrl!.isNotEmpty
          ? ClipRRect(
              borderRadius: BorderRadius.circular(8.0),
              child: FadeInImage.assetNetwork(
                placeholder: 'assets/news_screen.png', // Using your existing asset as placeholder
                image: imageUrl!,
                width: width,
                height: height,
                fit: BoxFit.cover,
                imageErrorBuilder: (context, error, stackTrace) {
                  print('Image loading error for $imageUrl: $error');
                  return Container(
                    width: width,
                    height: height,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(8.0),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.article,
                          color: Colors.grey[600],
                          size: 30,
                        ),
                        SizedBox(height: 4),
                        Text(
                          'News',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            )
          : Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(8.0),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.article,
                    color: Colors.grey[600],
                    size: 30,
                  ),
                  SizedBox(height: 4),
                  Text(
                    'News',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}

class NewsScreen extends StatelessWidget {
  Future<NewsResponse> fetchNews() async {
    final apiUrl = dotenv.env['NEWS_API_1'] ?? '';
    
    // Debug: Print the API URL to check if it's loaded correctly
    print('API URL: $apiUrl');
    
    if (apiUrl.isEmpty) {
      throw Exception('API URL not found in environment variables');
    }
    
    final response = await http.get(Uri.parse(apiUrl));
    
    // Debug: Print response info
    print('Response status: ${response.statusCode}');
    print('Response body preview: ${response.body.substring(0, response.body.length > 100 ? 100 : response.body.length)}');

    if (response.statusCode == 200) {
      return NewsResponse.fromJson(json.decode(response.body));
    } else {
      throw Exception('Failed to load news: ${response.statusCode}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('News')),
      body: FutureBuilder<NewsResponse>(
        future: fetchNews(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData) {
            final newsResponse = snapshot.data!;
            return ListView.builder(
              padding: EdgeInsets.all(8.0),
              itemCount: newsResponse.articles?.length ?? 0,
              itemBuilder: (context, index) {
                final article = newsResponse.articles![index];
                return Card(
                  margin: EdgeInsets.symmetric(vertical: 8.0, horizontal: 4.0),
                  child: Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Image with fallback handling
                        NetworkImageWithFallback(
                          imageUrl: article.urlToImage,
                          width: 100,
                          height: 80,
                        ),
                        SizedBox(width: 12.0),
                        // Text content
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                article.title ?? 'No Title',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16.0,
                                ),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                              ),
                              SizedBox(height: 8.0),
                              Text(
                                article.description ?? 'No Description',
                                style: TextStyle(
                                  color: Colors.grey[600],
                                  fontSize: 14.0,
                                ),
                                maxLines: 3,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            );
          } else {
            return Center(child: Text('No data'));
          }
        },
      ),
    );
  }
}
