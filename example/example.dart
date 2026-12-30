import 'package:socialmediascraper/socialmediascraper.dart';

Future<void> main() async {
  final client = SocialMediaScraperClient(apiKey: 'demo-key');
  print('Configured baseUrl: ${client.baseUrl}');
  client.close();
}
