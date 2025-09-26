/*import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'services/api_service.dart';
import 'models/chart_config.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<ChartConfig> charts = [];
  Map<String, List<Map<String, dynamic>>> chartData = {};
  List<AvailableColumn> availableColumns = [];
  bool isLoading = false;
  bool isInitialLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    print('_loadDashboard called');
    setState(() {
      isInitialLoading = true;
    });

    try {
      // Load available columns
      print('Loading available columns...');
      final columns = await ApiService.getAvailableColumns();
      print('Loaded ${columns.length} available columns');
      setState(() {
        availableColumns =
            columns.map((col) => AvailableColumn.fromJson(col)).toList();
      });

      // Load saved layout
      print('Loading layout...');
      final layoutData = await ApiService.getLayout();
      print('Layout data: ${layoutData.length} items');
      if (layoutData.isNotEmpty) {
        final loadedCharts = layoutData.map((item) =>
            ChartConfig.fromJson(item)).toList();
        print('Loaded ${loadedCharts.length} charts from layout');
        setState(() {
          charts = loadedCharts;
        });

        // Fetch data for all charts
        await _fetchAllChartData();
      } else {
        print('No layout data, creating default charts');
        // Create default charts if no layout exists
        _createDefaultCharts();
      }
    } catch (e) {
      print('Error loading dashboard: $e');
      _createDefaultCharts();
    } finally {
      setState(() {
        isInitialLoading = false;
      });
    }
  }

  void _createDefaultCharts() {
    setState(() {
      charts = [
        ChartConfig(
          id: 'bar-chart-1',
          type: 'bar',
          title: 'Sales by Month',
          xField: 'BayCode',
          yField: 'GrossQuantity',
          height: 300.0,
        ),
        ChartConfig(
          id: 'line-chart-1',
          type: 'line',
          title: 'User Growth',
          xField: 'BaseProductCode',
          yField: 'FlowRate',
          height: 300.0,
        ),
      ];
    });
    _fetchAllChartData();
  }

  Future<void> _fetchAllChartData() async {
    print('_fetchAllChartData called with ${charts.length} charts');
    setState(() {
      isLoading = true;
    });

    try {
      for (final chart in charts) {
        print('Processing chart: ${chart.id}, xField: ${chart
            .xField}, yField: ${chart.yField}');
        if (chart.xField != null && chart.yField != null) {
          print('Fetching data for chart: ${chart.id} with xAxis: ${chart
              .yField}, yAxis: ${chart.xField}');
          final data = await ApiService.getChartData(
            xAxis: chart.yField!, // Swap: yField becomes xAxis (categories)
            yAxis: chart.xField!, // Swap: xField becomes yAxis (values)
            filters: chart.filters,
          );
          print('Received ${data.length} data points for chart ${chart.id}');
          if (data.isNotEmpty) {
            print('Sample data: ${data.first}');
          }
          setState(() {
            chartData[chart.id] = data;
          });
        } else {
          print('Chart ${chart.id} has null xField or yField');
        }
      }
    } catch (e) {
      print('Error fetching chart data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _refreshDashboard() async {
    await _fetchAllChartData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Dashboard Builder',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFE53E3E), // Vibrant red matching Honeywell logo
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshDashboard,
          ),
        ],
      ),
      body: isInitialLoading
          ? const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF48C8C)),
        ),
      )
          : charts.isEmpty
          ? const Center(
        child: Text(
          'No charts configured',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: charts.map((chart) => _buildChartCard(chart)).toList(),
        ),
      ),
    );
  }

  Widget _buildChartCard(ChartConfig chart) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE53E3E).withValues(alpha: 0.3),
              blurRadius: 15,
              spreadRadius: 5,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${chart.type.toUpperCase()} Chart',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                chart.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: chart.height,
                child: _buildChart(chart),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChart(ChartConfig chart) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE53E3E)),
        ),
      );
    }

    final data = chartData[chart.id] ?? [];
    print('Building chart ${chart.id}: ${data.length} data points');
    if (data.isEmpty) {
      print('No data available for chart ${chart.id}');
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    switch (chart.type) {
      case 'bar':
        return _buildBarChart(data, chart);
      case 'line':
        return _buildLineChart(data, chart);
      case 'pie':
        return _buildPieChart(data, chart);
      default:
        return const Center(
          child: Text(
            'Unsupported chart type',
            style: TextStyle(color: Colors.grey),
          ),
        );
    }
  }

  Widget _buildBarChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    // Filter out invalid data and convert to double
    final validData = data.where((d) {
      final yValue = d['y_value'];
      if (yValue is num) return true;
      if (yValue is String) {
        final parsed = double.tryParse(yValue);
        return parsed != null;
      }
      return false;
    }).toList();

    // Scale down the data for better visualization
    final scaledData = validData.take(30)
        .toList(); // Show only first 30 bars for clarity

    final maxY = scaledData.isNotEmpty
        ? scaledData.map((d) {
      final yValue = d['y_value'];
      if (yValue is num) return yValue.toDouble();
      if (yValue is String) return double.parse(yValue);
      return 0.0;
    }).reduce((a, b) => a > b ? a : b)
        : 100.0;

    // Define 3 shades of navy blue (going lighter)
    final navyShades = [
      const Color(0xFF1A365D), // Dark navy blue
      const Color(0xFF2D4A6B), // Medium navy blue
      const Color(0xFF4A6FA5), // Light navy blue
    ];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 9, color: Colors.grey),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                // Show only the attribute name once at the center
                if (value == scaledData.length / 2) {
                  return Text(
                    chart.yField ?? 'X-Axis',
                    style: const TextStyle(fontSize: 9, color: Colors.grey),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: maxY / 8,
          verticalInterval: scaledData.length / 8,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
          getDrawingVerticalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
        ),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (touchedSpot) => Colors.black,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final xValue = scaledData[groupIndex]['x_value']?.toString() ??
                  '';
              final yValue = scaledData[groupIndex]['y_value']?.toString() ??
                  '';
              return BarTooltipItem(
                '${chart.yField}: $xValue\n${chart.xField}: $yValue',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        barGroups: scaledData
            .asMap()
            .entries
            .map((entry) {
          final index = entry.key;
          final item = entry.value;
          final yValue = item['y_value'];
          double yDouble;
          if (yValue is num) {
            yDouble = yValue.toDouble();
          } else if (yValue is String) {
            yDouble = double.parse(yValue);
          } else {
            yDouble = 0.0;
          }

          // Cycle through navy blue shades
          final colorIndex = index % navyShades.length;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: yDouble,
                color: navyShades[colorIndex],
                width: 3, // One pixel thicker
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(2),
                  topRight: Radius.circular(2),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLineChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    // Filter out invalid data and convert to double
    final validData = data.where((d) {
      final yValue = d['y_value'];
      if (yValue is num) return true;
      if (yValue is String) {
        final parsed = double.tryParse(yValue);
        return parsed != null;
      }
      return false;
    }).toList();

    // Scale down the data for better visualization
    final scaledData = validData.take(50)
        .toList(); // Show only first 50 points for clarity

    final maxY = scaledData.isNotEmpty
        ? scaledData.map((d) {
      final yValue = d['y_value'];
      if (yValue is num) return yValue.toDouble();
      if (yValue is String) return double.parse(yValue);
      return 0.0;
    }).reduce((a, b) => a > b ? a : b)
        : 100.0;
    final minY = scaledData.isNotEmpty
        ? scaledData.map((d) {
      final yValue = d['y_value'];
      if (yValue is num) return yValue.toDouble();
      if (yValue is String) return double.parse(yValue);
      return 0.0;
    }).reduce((a, b) => a < b ? a : b)
        : 0.0;

    // Define new gradient shades for line chart
    final gradientColors = [
      const Color(0xFF2D3748), // Dark blue-gray
      const Color(0xFF4A5568), // Medium blue-gray
      const Color(0xFF718096), // Light blue-gray
    ];

    return LineChart(
      LineChartData(
        maxY: maxY * 1.2,
        minY: minY * 0.8,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 9, color: Colors.grey),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                // Show only the attribute name once at the center
                if (value == scaledData.length / 2) {
                  return Text(
                    chart.yField ?? 'X-Axis',
                    style: const TextStyle(fontSize: 9, color: Colors.grey),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(
              sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: (maxY - minY) / 8,
          verticalInterval: scaledData.length / 8,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
          getDrawingVerticalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (touchedSpot) => Colors.black,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((touchedSpot) {
                final index = touchedSpot.x.toInt();
                if (index >= 0 && index < scaledData.length) {
                  final xValue = scaledData[index]['x_value']?.toString() ?? '';
                  final yValue = scaledData[index]['y_value']?.toString() ?? '';
                  return LineTooltipItem(
                    '${chart.yField}: $xValue\n${chart.xField}: $yValue',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }
                return null;
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: scaledData
                .asMap()
                .entries
                .map((entry) {
              final index = entry.key;
              final item = entry.value;
              final yValue = item['y_value'];
              double yDouble;
              if (yValue is num) {
                yDouble = yValue.toDouble();
              } else if (yValue is String) {
                yDouble = double.parse(yValue);
              } else {
                yDouble = 0.0;
              }
              return FlSpot(
                index.toDouble(),
                yDouble,
              );
            }).toList(),
            isCurved: true,
            color: gradientColors[0],
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: gradientColors[1],
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  gradientColors[0].withValues(alpha: 0.3),
                  gradientColors[0].withValues(alpha: 0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /*  Widget _buildPieChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    // Filter out invalid data and convert to double
    final validData = data.where((d) {
      final yValue = d['y_value'];
      if (yValue is num) return true;
      if (yValue is String) {
        final parsed = double.tryParse(yValue);
        return parsed != null;
      }
      return false;
    }).toList();

    // Scale down the data for better visualization and ensure we have data
    final scaledData = validData.take(10).toList(); // Show only first 10 segments for clarity
    
    if (scaledData.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Define 3 shades of navy blue (going lighter)
    final navyShades = [
      const Color(0xFF1A365D), // Dark navy blue
      const Color(0xFF2D4A6B), // Medium navy blue
      const Color(0xFF4A6FA5), // Light navy blue
    ];

    return PieChart(
      PieChartData(
        sections: scaledData.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final yValue = item['y_value'];
          double yDouble;
          if (yValue is num) {
            yDouble = yValue.toDouble();
          } else if (yValue is String) {
            yDouble = double.parse(yValue);
          } else {
            yDouble = 0.0;
          }
          
          // Cycle through navy blue shades
          final colorIndex = index % navyShades.length;
          
          return PieChartSectionData(
            value: yDouble,
            title: (item['x_value'] ?? '').toString(),
            color: navyShades[colorIndex],
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        pieTouchData: PieTouchData(
          enabled: true,
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            // Handle touch events for tooltips
          },
        ),
      ),
    );
  } */
  Widget _buildPieChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    // Filter out invalid data and convert to double
    final validData = data.where((d) {
      final yValue = d['y_value'];
      if (yValue is num) return true;
      if (yValue is String) {
        final parsed = double.tryParse(yValue);
        return parsed != null;
      }
      return false;
    }).toList();

    // Scale down the data for better visualization and ensure we have data
    final scaledData = validData.take(10).toList();

    if (scaledData.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Define 3 shades of navy blue
    final navyShades = [
      const Color(0xFF1A365D), // Dark navy blue
      const Color(0xFF2D4A6B), // Medium navy blue
      const Color(0xFF4A6FA5), // Light navy blue
    ];

    return PieChart(
      PieChartData(
        sections: scaledData
            .asMap()
            .entries
            .map((entry) {
          final index = entry.key;
          final item = entry.value;
          final yValue = item['y_value'];
          double yDouble;

          if (yValue is num) {
            yDouble = yValue.toDouble();
          } else if (yValue is String) {
            yDouble = double.tryParse(yValue) ?? 0.0; // Safe parsing
          } else {
            yDouble = 0.0;
          }

          // Cycle through navy blue shades
          final colorIndex = index % navyShades.length;

          return PieChartSectionData(
            value: yDouble,
            title: (item['x_value'] ?? '').toString(),
            color: navyShades[colorIndex],
            radius: 50,
            titleStyle: const TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          );
        }).toList(),
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        pieTouchData: PieTouchData(
          enabled: true,
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            // Handle touch events for tooltips
          },
        ),
      ),
    );
  }
}
  */

  import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'services/api_service.dart';
import 'models/chart_config.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  List<ChartConfig> charts = [];
  Map<String, List<Map<String, dynamic>>> chartData = {};
  List<AvailableColumn> availableColumns = [];
  bool isLoading = false;
  bool isInitialLoading = true;
  int touchedIndex = -1; // For pie chart touch handling

  @override
  void initState() {
    super.initState();
    _loadDashboard();
  }

  Future<void> _loadDashboard() async {
    print('_loadDashboard called');
    setState(() {
      isInitialLoading = true;
    });

    try {
      // Load available columns
      print('Loading available columns...');
      final columns = await ApiService.getAvailableColumns();
      print('Loaded ${columns.length} available columns');
      setState(() {
        availableColumns =
            columns.map((col) => AvailableColumn.fromJson(col)).toList();
      });

      // Load saved layout
      print('Loading layout...');
      final layoutData = await ApiService.getLayout();
      print('Layout data: ${layoutData.length} items');
      if (layoutData.isNotEmpty) {
        final loadedCharts = layoutData.map((item) =>
            ChartConfig.fromJson(item)).toList();
        print('Loaded ${loadedCharts.length} charts from layout');
        setState(() {
          charts = loadedCharts;
        });

        // Fetch data for all charts
        await _fetchAllChartData();
      } else {
        print('No layout data, creating default charts');
        // Create default charts if no layout exists
        _createDefaultCharts();
      }
    } catch (e) {
      print('Error loading dashboard: $e');
      _createDefaultCharts();
    } finally {
      setState(() {
        isInitialLoading = false;
      });
    }
  }

  void _createDefaultCharts() {
    setState(() {
      charts = [
        ChartConfig(
          id: 'bar-chart-1',
          type: 'bar',
          title: 'Sales by Month',
          xField: 'BayCode',
          yField: 'GrossQuantity',
          height: 300.0,
        ),
        ChartConfig(
          id: 'line-chart-1',
          type: 'line',
          title: 'User Growth',
          xField: 'BaseProductCode',
          yField: 'FlowRate',
          height: 300.0,
        ),
        ChartConfig(
          id: 'pie-chart-1',
          type: 'pie',
          title: 'Category Distribution',
          xField: 'Category',
          yField: 'Count',
          height: 300.0,
        ),
      ];
    });
    _fetchAllChartData();
  }

  Future<void> _fetchAllChartData() async {
    print('_fetchAllChartData called with ${charts.length} charts');
    setState(() {
      isLoading = true;
    });

    try {
      for (final chart in charts) {
        print('Processing chart: ${chart.id}, xField: ${chart.xField}, yField: ${chart.yField}');
        if (chart.xField != null && chart.yField != null) {
          print('Fetching data for chart: ${chart.id} with xAxis: ${chart.yField}, yAxis: ${chart.xField}');
          final data = await ApiService.getChartData(
            xAxis: chart.yField!, // Swap: yField becomes xAxis (categories)
            yAxis: chart.xField!, // Swap: xField becomes yAxis (values)
            filters: chart.filters,
          );
          print('Received ${data.length} data points for chart ${chart.id}');
          if (data.isNotEmpty) {
            print('Sample data: ${data.first}');
          }
          setState(() {
            chartData[chart.id] = data;
          });
        } else {
          print('Chart ${chart.id} has null xField or yField');
        }
      }
    } catch (e) {
      print('Error fetching chart data: $e');
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _refreshDashboard() async {
    await _fetchAllChartData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: const Text(
          'Dashboard Builder',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: const Color(0xFFE53E3E), // Vibrant red matching Honeywell logo
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _refreshDashboard,
          ),
        ],
      ),
      body: isInitialLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFF48C8C)),
              ),
            )
          : charts.isEmpty
              ? const Center(
                  child: Text(
                    'No charts configured',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: charts.map((chart) => _buildChartCard(chart)).toList(),
                  ),
                ),
    );
  }

  Widget _buildChartCard(ChartConfig chart) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16.0),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFFE53E3E).withOpacity(0.3),
              blurRadius: 15,
              spreadRadius: 5,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${chart.type.toUpperCase()} Chart',
                style: const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                chart.title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                '${chart.yField ?? 'X-Axis'} × ${chart.xField ?? 'Y-Axis'}',
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: chart.height,
                child: _buildChart(chart),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChart(ChartConfig chart) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE53E3E)),
        ),
      );
    }

    final data = chartData[chart.id] ?? [];
    print('Building chart ${chart.id}: ${data.length} data points');
    if (data.isEmpty) {
      print('No data available for chart ${chart.id}');
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    switch (chart.type) {
      case 'bar':
        return _buildBarChart(data, chart);
      case 'line':
        return _buildLineChart(data, chart);
      case 'pie':
        return _buildPieChart(data, chart);
      case 'scatter':
        return _buildScatterChart(data, chart);
      default:
        return const Center(
          child: Text(
            'Unsupported chart type',
            style: TextStyle(color: Colors.grey),
          ),
        );
    }
  }

  Widget _buildBarChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    // Filter out invalid data and convert to double
    final validData = data.where((d) {
      final yValue = d['y_value'];
      if (yValue is num) return true;
      if (yValue is String) {
        final parsed = double.tryParse(yValue);
        return parsed != null;
      }
      return false;
    }).toList();

    // Scale down the data for better visualization
    final scaledData = validData.take(30).toList(); // Show only first 30 bars for clarity

    if (scaledData.isEmpty) {
      return const Center(
        child: Text(
          'No valid data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final maxY = scaledData.isNotEmpty
        ? scaledData.map((d) {
            final yValue = d['y_value'];
            if (yValue is num) return yValue.toDouble();
            if (yValue is String) return double.tryParse(yValue) ?? 0.0;
            return 0.0;
          }).reduce((a, b) => a > b ? a : b)
        : 100.0;

    // Define 3 shades of navy blue (going lighter)
    final navyShades = [
      const Color(0xFF1A365D), // Dark navy blue
      const Color(0xFF2D4A6B), // Medium navy blue
      const Color(0xFF4A6FA5), // Light navy blue
    ];

    return BarChart(
      BarChartData(
        alignment: BarChartAlignment.spaceAround,
        maxY: maxY * 1.2,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 9, color: Colors.grey),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                // Show only the attribute name once at the center
                if (value.toInt() == scaledData.length ~/ 2) {
                  return Text(
                    chart.yField ?? 'X-Axis',
                    style: const TextStyle(fontSize: 9, color: Colors.grey),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: maxY / 8,
          verticalInterval: scaledData.length.toDouble() / 8,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
          getDrawingVerticalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
        ),
        barTouchData: BarTouchData(
          enabled: true,
          touchTooltipData: BarTouchTooltipData(
            getTooltipColor: (touchedSpot) => Colors.black,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItem: (group, groupIndex, rod, rodIndex) {
              final xValue = scaledData[groupIndex]['x_value']?.toString() ?? '';
              final yValue = scaledData[groupIndex]['y_value']?.toString() ?? '';
              return BarTooltipItem(
                '${chart.yField}: $xValue\n${chart.xField}: $yValue',
                const TextStyle(
                  color: Colors.white,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              );
            },
          ),
        ),
        barGroups: scaledData.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final yValue = item['y_value'];
          double yDouble;
          if (yValue is num) {
            yDouble = yValue.toDouble();
          } else if (yValue is String) {
            yDouble = double.tryParse(yValue) ?? 0.0;
          } else {
            yDouble = 0.0;
          }

          // Cycle through navy blue shades
          final colorIndex = index % navyShades.length;

          return BarChartGroupData(
            x: index,
            barRods: [
              BarChartRodData(
                toY: yDouble,
                color: navyShades[colorIndex],
                width: 3, // One pixel thicker
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(2),
                  topRight: Radius.circular(2),
                ),
              ),
            ],
          );
        }).toList(),
      ),
    );
  }

  Widget _buildLineChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    // Filter out invalid data and convert to double
    final validData = data.where((d) {
      final yValue = d['y_value'];
      if (yValue is num) return true;
      if (yValue is String) {
        final parsed = double.tryParse(yValue);
        return parsed != null;
      }
      return false;
    }).toList();

    // Scale down the data for better visualization
    final scaledData = validData.take(50).toList(); // Show only first 50 points for clarity

    if (scaledData.isEmpty) {
      return const Center(
        child: Text(
          'No valid data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    final maxY = scaledData.isNotEmpty
        ? scaledData.map((d) {
            final yValue = d['y_value'];
            if (yValue is num) return yValue.toDouble();
            if (yValue is String) return double.tryParse(yValue) ?? 0.0;
            return 0.0;
          }).reduce((a, b) => a > b ? a : b)
        : 100.0;
    final minY = scaledData.isNotEmpty
        ? scaledData.map((d) {
            final yValue = d['y_value'];
            if (yValue is num) return yValue.toDouble();
            if (yValue is String) return double.tryParse(yValue) ?? 0.0;
            return 0.0;
          }).reduce((a, b) => a < b ? a : b)
        : 0.0;

    // Define new gradient shades for line chart
    final gradientColors = [
      const Color(0xFF2D3748), // Dark blue-gray
      const Color(0xFF4A5568), // Medium blue-gray
      const Color(0xFF718096), // Light blue-gray
    ];

    return LineChart(
      LineChartData(
        maxY: maxY * 1.2,
        minY: minY * 0.8,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 9, color: Colors.grey),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                // Show only the attribute name once at the center
                if (value.toInt() == scaledData.length ~/ 2) {
                  return Text(
                    chart.yField ?? 'X-Axis',
                    style: const TextStyle(fontSize: 9, color: Colors.grey),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: (maxY - minY) / 8,
          verticalInterval: scaledData.length.toDouble() / 8,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
          getDrawingVerticalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
        ),
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipColor: (touchedSpot) => Colors.black,
            tooltipRoundedRadius: 8,
            tooltipPadding: const EdgeInsets.all(8),
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((touchedSpot) {
                final index = touchedSpot.x.toInt();
                if (index >= 0 && index < scaledData.length) {
                  final xValue = scaledData[index]['x_value']?.toString() ?? '';
                  final yValue = scaledData[index]['y_value']?.toString() ?? '';
                  return LineTooltipItem(
                    '${chart.yField}: $xValue\n${chart.xField}: $yValue',
                    const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }
                return null;
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: scaledData.asMap().entries.map((entry) {
              final index = entry.key;
              final item = entry.value;
              final yValue = item['y_value'];
              double yDouble;
              if (yValue is num) {
                yDouble = yValue.toDouble();
              } else if (yValue is String) {
                yDouble = double.tryParse(yValue) ?? 0.0;
              } else {
                yDouble = 0.0;
              }
              return FlSpot(
                index.toDouble(),
                yDouble,
              );
            }).toList(),
            isCurved: true,
            color: gradientColors[0],
            barWidth: 3,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) {
                return FlDotCirclePainter(
                  radius: 3,
                  color: gradientColors[1],
                  strokeWidth: 2,
                  strokeColor: Colors.white,
                );
              },
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  gradientColors[0].withOpacity(0.3),
                  gradientColors[0].withOpacity(0.1),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    if (data.isEmpty) {
      return const Center(
        child: Text(
          'No data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Count occurrences of each BayCode (using x_value since both x_value and y_value are the same)
    final Map<String, int> bayCodeCounts = {};
    for (final item in data) {
      final bayCode = item['x_value']?.toString() ?? 'Unknown';
      bayCodeCounts[bayCode] = (bayCodeCounts[bayCode] ?? 0) + 1;
    }

    // Convert to list and sort by count (descending)
    final bayCodeEntries = bayCodeCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    // Take top 10 for better visualization
    final topBayCodes = bayCodeEntries.take(10).toList();

    if (topBayCodes.isEmpty) {
      return const Center(
        child: Text(
          'No valid data for pie chart',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Calculate total count for percentage calculation
    final totalCount = topBayCodes.fold<int>(0, (sum, entry) => sum + entry.value);

    if (totalCount == 0) {
      return const Center(
        child: Text(
          'No valid data for pie chart',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Define 3 shades of navy blue (going lighter)
    final navyShades = [
      const Color(0xFF1A365D), // Dark navy blue
       Colors.green, // Medium navy blue
      const Color(0xFF4A6FA5), // Light navy blue
    ];

    // Create pie chart sections
    final sections = topBayCodes.asMap().entries.map((entry) {
      final index = entry.key;
      final bayCodeEntry = entry.value;
      final bayCode = bayCodeEntry.key;
      final count = bayCodeEntry.value;
      final percentage = (count / totalCount * 100).toStringAsFixed(1);
      
      // Cycle through navy blue shades
      final colorIndex = index % navyShades.length;
      
      return PieChartSectionData(
        value: count.toDouble(),
        title: '$bayCode\n$percentage%',
        color: navyShades[colorIndex],
        radius: 100,
        titleStyle: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
          shadows: [Shadow(color: Colors.black, blurRadius: 2)],
        ),
        titlePositionPercentageOffset: 0.55,
      );
    }).toList();

    return PieChart(
      PieChartData(
        pieTouchData: PieTouchData(
          enabled: true,
          touchCallback: (FlTouchEvent event, pieTouchResponse) {
            // Handle touch events for tooltips
          },
        ),
        borderData: FlBorderData(show: false),
        sectionsSpace: 2,
        centerSpaceRadius: 5,
        sections: sections,
      ),
    );
  }

  Widget _buildScatterChart(List<Map<String, dynamic>> data, ChartConfig chart) {
    // Filter out invalid data and convert to double
    final validData = data.where((d) {
      final yValue = d['y_value'];
      if (yValue is num) return true;
      if (yValue is String) {
        final parsed = double.tryParse(yValue);
        return parsed != null;
      }
      return false;
    }).toList();

    // Scale down the data for better visualization
    final scaledData = validData.take(100).toList(); // Show only first 100 points

    if (scaledData.isEmpty) {
      return const Center(
        child: Text(
          'No valid data available',
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    // Calculate min/max for both axes
    final yValues = scaledData.map((d) {
      final yValue = d['y_value'];
      if (yValue is num) return yValue.toDouble();
      if (yValue is String) return double.tryParse(yValue) ?? 0.0;
      return 0.0;
    }).toList();

    final maxY = yValues.reduce((a, b) => a > b ? a : b);
    final minY = yValues.reduce((a, b) => a < b ? a : b);
    final maxX = scaledData.length.toDouble();

    // Define color gradient for scatter points
    final scatterColors = [
      const Color(0xFF1A365D), // Dark navy blue
      const Color(0xFF2D4A6B), // Medium navy blue
      const Color(0xFF4A6FA5), // Light navy blue
    ];

    return ScatterChart(
      ScatterChartData(
        minX: 0,
        maxX: maxX,
        minY: minY * 0.8,
        maxY: maxY * 1.2,
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 40,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 9, color: Colors.grey),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, meta) {
                if (value.toInt() == scaledData.length ~/ 2) {
                  return Text(
                    chart.yField ?? 'X-Axis',
                    style: const TextStyle(fontSize: 9, color: Colors.grey),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(
          show: true,
          border: Border.all(color: Colors.grey[300]!, width: 1),
        ),
        gridData: FlGridData(
          show: true,
          drawHorizontalLine: true,
          drawVerticalLine: true,
          horizontalInterval: (maxY - minY) / 8,
          verticalInterval: maxX / 8,
          getDrawingHorizontalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
          getDrawingVerticalLine: (value) {
            return FlLine(color: Colors.grey[200]!, strokeWidth: 0.5);
          },
        ),
        scatterSpots: scaledData.asMap().entries.map((entry) {
          final index = entry.key;
          final item = entry.value;
          final yValue = item['y_value'];
          
          double yDouble;
          if (yValue is num) {
            yDouble = yValue.toDouble();
          } else if (yValue is String) {
            yDouble = double.tryParse(yValue) ?? 0.0;
          } else {
            yDouble = 0.0;
          }

          final colorIndex = index % scatterColors.length;

          return ScatterSpot(
            index.toDouble(),
            yDouble,
            dotPainter: FlDotCirclePainter(
              color: scatterColors[colorIndex],
              radius: 4,
              strokeWidth: 1,
              strokeColor: Colors.white,
            ),
          );
        }).toList(),
        scatterTouchData: ScatterTouchData(
          enabled: true,
          touchTooltipData: ScatterTouchTooltipData(
            getTooltipColor: (ScatterSpot touchedSpot) => Colors.black,
            tooltipRoundedRadius: 8,
            getTooltipItems: (ScatterSpot touchedSpot) {
              final index = touchedSpot.x.toInt();
              if (index >= 0 && index < scaledData.length) {
                final xValue = scaledData[index]['x_value']?.toString() ?? '';
                final yValue = scaledData[index]['y_value']?.toString() ?? '';
                return ScatterTooltipItem(
                  '${chart.yField}: $xValue\n${chart.xField}: $yValue',
                  textStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                );
              }
              return ScatterTooltipItem('', textStyle: const TextStyle());
            },
          ),
        ),
      ),
    );
  }
}