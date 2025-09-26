import 'dart:convert';
import 'package:http/http.dart' as http;

class ApiService {
  static const String baseUrl = 'http://10.12.9.101:4000/api';
  static const Duration timeout = Duration(seconds: 10);

  // Get chart data based on x and y axes
  static Future<List<Map<String, dynamic>>> getChartData({
    required String xAxis,
    required String yAxis,
    int limit = 1000,
    Map<String, dynamic>? filters,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/shipments/chart-data').replace(
        queryParameters: {
          'xAxis': xAxis,
          'yAxis': yAxis,
          'limit': limit.toString(),
          if (filters?['xMin'] != null) 'xMin': filters!['xMin'].toString(),
          if (filters?['xMax'] != null) 'xMax': filters!['xMax'].toString(),
          if (filters?['yMin'] != null) 'yMin': filters!['yMin'].toString(),
          if (filters?['yMax'] != null) 'yMax': filters!['yMax'].toString(),
        },
      );

      print('API Request URL: $uri');
      final response = await http.get(uri).timeout(timeout);
      print('API Response Status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        print(
            'API Response Data: ${data['success']}, Data length: ${data['data']
                ?.length ?? 0}');
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      } else {
        print('API Error: ${response.statusCode} - ${response.body}');
      }
      return [];
    } catch (e) {
      print('Error fetching chart data: $e');
      return [];
    }
  }

  // Get aggregated data
  static Future<List<Map<String, dynamic>>> getAggregatedData({
    required String xAxis,
    required String yAxis,
    String aggregation = 'COUNT',
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/shipments/aggregated').replace(
        queryParameters: {
          'xAxis': xAxis,
          'yAxis': yAxis,
          'aggregation': aggregation,
        },
      );

      final response = await http.get(uri).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching aggregated data: $e');
      return [];
    }
  }

  // Get shipment statistics
  static Future<Map<String, dynamic>?> getShipmentStats() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/shipments/stats'),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return data['stats'];
        }
      }
      return null;
    } catch (e) {
      print('Error fetching shipment stats: $e');
      return null;
    }
  }

  // Get shipments with pagination
  static Future<List<Map<String, dynamic>>> getShipments({
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      final uri = Uri.parse('$baseUrl/shipments').replace(
        queryParameters: {
          'limit': limit.toString(),
          'offset': offset.toString(),
        },
      );

      final response = await http.get(uri).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching shipments: $e');
      return [];
    }
  }

  // Get shipments by product
  static Future<List<Map<String, dynamic>>> getShipmentsByProduct() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/shipments/by-product'),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching shipments by product: $e');
      return [];
    }
  }

  // Get shipments by bay
  static Future<List<Map<String, dynamic>>> getShipmentsByBay() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/shipments/by-bay'),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['data']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching shipments by bay: $e');
      return [];
    }
  }

  // Get available columns for chart axes
  static Future<List<Map<String, dynamic>>> getAvailableColumns() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/shipments/columns'),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          return List<Map<String, dynamic>>.from(data['columns']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching available columns: $e');
      return [];
    }
  }

  // Layout persistence methods
  static Future<List<Map<String, dynamic>>> getLayout() async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/layout'),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['success'] == true && data['layout'] != null) {
          return List<Map<String, dynamic>>.from(data['layout']);
        }
      }
      return [];
    } catch (e) {
      print('Error fetching layout: $e');
      return [];
    }
  }

  static Future<bool> saveLayout(List<Map<String, dynamic>> layout) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/layout'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode({'layout': layout}),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error saving layout: $e');
      return false;
    }
  }

  static Future<bool> clearLayout() async {
    try {
      final response = await http.delete(
        Uri.parse('$baseUrl/layout'),
      ).timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['success'] == true;
      }
      return false;
    } catch (e) {
      print('Error clearing layout: $e');
      return false;
    }
  }
}
