import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:test/test.dart';
import 'package:meteo/weather_service.dart';

void main() {
  group('WeatherService - Tests Unitaires Purs', () {
    const double testLatitude = 48.8534;
    const double testLongitude = 2.3488;

    final expectedUrl = Uri.parse(
      'http://www.infoclimat.fr/public-api/gfs/json?_ll=$testLatitude,$testLongitude&_auth=AxlSRQZ4VnQFKAcwB3EHLgVtAzYKfFN0CnYEZwxpUy4HbANiD29SNANtUC1VegI0VHkHZAA7UmIAa1AoWykDYgNpUj4GbVYxBWoHYgcoBywFKwNiCipTdAprBH0MZlMuB2UDYw9kUi4Da1AxVXoCKVRmB2AAOlJsAGtQN1s2A2kDYVI%2FBnpWKwVsB20HZQc1BWcDZAo8U2wKagQ2DGhTNQdlA24PclI4A2pQMFVjAj5UbgdmADtSdQB8UE5bRQN9AyBSdAYwVnIFdwcwB2kHZw%3D%3D&_c=065e4f3c457c83bbec8740383c98fe55',
    );

    late WeatherService weatherService;
    late MockClient mockClient;

    test(
        'fetchWeather devrait retourner une Map<String, dynamic> en cas de succès (status code 200)',
            () async {
          final mockApiResponse = {
            "request_state": 200,
            "request_key": "some_key",
            "message": "",
            "model_run": "2023-10-27 12:00:00",
            "source": "http://www.infoclimat.fr",
            "2023-10-27 15:00:00": {
              "temperature": {"2m": 288.15} // Exemple: 15°C
            }
          };
          final mockResponseBody = jsonEncode(mockApiResponse);

          // 2. Créer un MockClient
          // Le MockClient prend une fonction qui sera appelée chaque fois que client.get() est utilisé.
          // Cette fonction reçoit la requête (request) et doit retourner une Future<http.Response>.
          mockClient = MockClient((request) async {
            // Optionnel mais recommandé : vérifier que l'URL appelée est celle attendue
            expect(request.url, equals(expectedUrl));
            // Simuler une réponse HTTP réussie
            return http.Response(mockResponseBody, 200);
          });

          // 3. Créer une instance de WeatherService en lui injectant le MockClient
          weatherService = WeatherService(httpClient: mockClient);

          // Act
          // Appeler la méthode que l'on veut tester
          final Map<String, dynamic> result = await weatherService.fetchWeather(
            latitude: testLatitude,
            longitude: testLongitude,
          );

          // Assert
          // Vérifier que le résultat retourné est bien la map que nous avons définie
          expect(result, equals(mockApiResponse));
        });

    test(
        'fetchWeather devrait lever une Exception si le status code de la réponse n\'est pas 200 (ex: 404)',
            () async {
          // Arrange
          const int statusCode = 404;
          const String responseBody = 'Not Found';

          mockClient = MockClient((request) async {
            expect(request.url, equals(expectedUrl));
            // Simuler une réponse d'erreur
            return http.Response(responseBody, statusCode);
          });

          weatherService = WeatherService(httpClient: mockClient);

          // Act & Assert
          // On s'attend à ce que l'appel à fetchWeather lève une Exception.
          // `throwsA` est un Matcher qui vérifie qu'une exception est levée.
          // `isA<Exception>()` vérifie que l'exception est du type `Exception`.
          // Le `.having` permet de vérifier une propriété de l'exception levée (ici son message).
          expect(
            // La fonction à tester doit être appelée à l'intérieur d'une fonction anonyme () => ...
                () => weatherService.fetchWeather(
              latitude: testLatitude,
              longitude: testLongitude,
            ),
            throwsA(isA<Exception>().having(
                  (e) => e.toString(), // La propriété de l'exception à vérifier (le message complet)
              'message', // Un nom pour cette propriété dans le message d'erreur du test
              'Exception: Erreur API: $statusCode', // La valeur attendue pour cette propriété
            )),
          );
        });

    test(
        'fetchWeather devrait lever une Exception pour un autre status code d\'erreur (ex: 500)',
            () async {
          // Arrange
          const int statusCode = 500;
          const String responseBody = 'Internal Server Error';

          mockClient = MockClient((request) async {
            expect(request.url, equals(expectedUrl));
            return http.Response(responseBody, statusCode);
          });

          weatherService = WeatherService(httpClient: mockClient);

          // Act & Assert
          expect(
                () => weatherService.fetchWeather(
              latitude: testLatitude,
              longitude: testLongitude,
            ),
            throwsA(isA<Exception>().having(
                  (e) => e.toString(),
              'message',
              'Exception: Erreur API: $statusCode',
            )),
          );
        });

    test(
        'fetchWeather devrait lever une FormatException si le corps de la réponse (status 200) n\'est pas un JSON valide',
            () async {
          // Arrange
          // Simuler un corps de réponse qui n'est pas un JSON valide, mais avec un statut 200
          const String invalidJsonBody = 'Ceci n\'est pas du JSON valide {';

          mockClient = MockClient((request) async {
            expect(request.url, equals(expectedUrl));
            return http.Response(invalidJsonBody, 200);
          });

          weatherService = WeatherService(httpClient: mockClient);

          // Act & Assert
          // jsonDecode devrait lever une FormatException dans ce cas.
          expect(
                () => weatherService.fetchWeather(
              latitude: testLatitude,
              longitude: testLongitude,
            ),
            throwsA(isA<FormatException>()),
          );
        });

    // Test supplémentaire : que se passe-t-il si la réponse est un JSON valide, mais pas une Map ?
    // Par exemple, si l'API retourne une liste JSON au lieu d'un objet JSON.
    // Votre code fait `as Map<String, dynamic>`, ce qui lèverait une _TypeError (ou CastError) si le JSON n'est pas une Map.
    test(
        'fetchWeather devrait lever une erreur de type si le JSON retourné (status 200) n\'est pas une Map',
            () async {
          // Arrange
          // Simuler une réponse JSON qui est une liste, pas une map.
          final List<dynamic> listJsonResponse = [1, 2, 3];
          final String listJsonBody = jsonEncode(listJsonResponse);

          mockClient = MockClient((request) async {
            expect(request.url, equals(expectedUrl));
            return http.Response(listJsonBody, 200);
          });

          weatherService = WeatherService(httpClient: mockClient);

          // Act & Assert
          // Le cast `as Map<String, dynamic>` échouera.
          expect(
                () => weatherService.fetchWeather(
              latitude: testLatitude,
              longitude: testLongitude,
            ),
            // En fonction de la version de Dart/SDK, cela peut être un _TypeError ou un CastError.
            // isA<TypeError>() est souvent le cas.
            throwsA(isA<TypeError>()),
          );
        });
  });
}
