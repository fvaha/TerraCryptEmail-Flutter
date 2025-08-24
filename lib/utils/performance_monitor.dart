import 'dart:async';
import 'dart:developer' as developer;

class PerformanceMonitor {
  static final PerformanceMonitor _instance = PerformanceMonitor._internal();
  factory PerformanceMonitor() => _instance;
  PerformanceMonitor._internal();

  // Performance tracking
  final Map<String, List<Duration>> _operation_times = {};
  final Map<String, int> _operation_counts = {};
  final Map<String, int> _error_counts = {};
  final Map<String, DateTime> _last_operation_times = {};
  
  // Memory tracking
  int _peak_memory_usage_mb = 0;
  int _current_memory_usage_mb = 0;
  final List<int> _memory_usage_history = [];
  static const int _max_memory_history = 100;
  
  // Connection health tracking
  int _total_connection_attempts = 0;
  int _successful_connections = 0;
  int _failed_connections = 0;
  DateTime? _last_connection_attempt;
  DateTime? _last_successful_connection;
  
  // Performance thresholds
  static const Duration _slow_operation_threshold = Duration(milliseconds: 1000);
  static const Duration _very_slow_operation_threshold = Duration(milliseconds: 5000);
  static const int _memory_warning_threshold_mb = 80;
  static const int _memory_critical_threshold_mb = 95;
  
  // Timer for periodic reporting
  Timer? _reporting_timer;
  static const Duration _reporting_interval = Duration(minutes: 5);

  // Initialize monitoring
  void initialize() {
    _start_periodic_reporting();
    print('Performance monitoring initialized');
  }

  // Track operation performance
  void track_operation(String operation_name, Duration duration, {bool is_error = false}) {
    // Initialize lists if needed
    _operation_times.putIfAbsent(operation_name, () => []);
    _operation_counts.putIfAbsent(operation_name, () => 0);
    _error_counts.putIfAbsent(operation_name, () => 0);
    
    // Record operation data
    _operation_times[operation_name]!.add(duration);
    _operation_counts[operation_name] = _operation_counts[operation_name]! + 1;
    _last_operation_times[operation_name] = DateTime.now();
    
    if (is_error) {
      _error_counts[operation_name] = _error_counts[operation_name]! + 1;
    }
    
    // Check for slow operations
    _check_slow_operation(operation_name, duration);
    
    // Limit history size
    if (_operation_times[operation_name]!.length > 100) {
      _operation_times[operation_name]!.removeAt(0);
    }
  }

  // Track memory usage
  void track_memory_usage(int memory_mb) {
    _current_memory_usage_mb = memory_mb;
    
    if (memory_mb > _peak_memory_usage_mb) {
      _peak_memory_usage_mb = memory_mb;
    }
    
    _memory_usage_history.add(memory_mb);
    if (_memory_usage_history.length > _max_memory_history) {
      _memory_usage_history.removeAt(0);
    }
    
    // Check memory thresholds
    _check_memory_thresholds(memory_mb);
  }

  // Track connection attempt
  void track_connection_attempt({bool is_successful = false}) {
    _total_connection_attempts++;
    _last_connection_attempt = DateTime.now();
    
    if (is_successful) {
      _successful_connections++;
      _last_successful_connection = DateTime.now();
    } else {
      _failed_connections++;
    }
  }

  // Check for slow operations
  void _check_slow_operation(String operation_name, Duration duration) {
    if (duration > _very_slow_operation_threshold) {
      print('⚠️ VERY SLOW OPERATION: $operation_name took ${duration.inMilliseconds}ms');
      developer.log('Very slow operation detected', name: 'PerformanceMonitor');
    } else if (duration > _slow_operation_threshold) {
      print('⚠️ SLOW OPERATION: $operation_name took ${duration.inMilliseconds}ms');
      developer.log('Slow operation detected', name: 'PerformanceMonitor');
    }
  }

  // Check memory thresholds
  void _check_memory_thresholds(int memory_mb) {
    if (memory_mb > _memory_critical_threshold_mb) {
      print('🚨 CRITICAL MEMORY USAGE: ${memory_mb}MB (${_memory_critical_threshold_mb}MB threshold)');
      developer.log('Critical memory usage detected', name: 'PerformanceMonitor');
    } else if (memory_mb > _memory_warning_threshold_mb) {
      print('⚠️ HIGH MEMORY USAGE: ${memory_mb}MB (${_memory_warning_threshold_mb}MB threshold)');
      developer.log('High memory usage detected', name: 'PerformanceMonitor');
    }
  }

  // Get performance summary
  Map<String, dynamic> get_performance_summary() {
    final total_operations = _operation_counts.values.fold(0, (sum, count) => sum + count);
    final total_errors = _error_counts.values.fold(0, (sum, count) => sum + count);
    final error_rate = total_operations > 0 ? (total_errors / total_operations) * 100 : 0;
    
    // Calculate average operation times
    final operation_averages = <String, double>{};
    for (final entry in _operation_times.entries) {
      if (entry.value.isNotEmpty) {
        final total_time = entry.value.fold(
          Duration.zero, 
          (sum, duration) => sum + duration
        );
        operation_averages[entry.key] = total_time.inMilliseconds / entry.value.length;
      }
    }
    
    return {
      'total_operations': total_operations,
      'total_errors': total_errors,
      'error_rate_percent': error_rate.roundToDouble(),
      'operation_averages_ms': operation_averages,
      'memory_usage': {
        'current_mb': _current_memory_usage_mb,
        'peak_mb': _peak_memory_usage_mb,
        'average_mb': _calculate_average_memory_usage(),
      },
      'connection_stats': {
        'total_attempts': _total_connection_attempts,
        'successful': _successful_connections,
        'failed': _failed_connections,
        'success_rate_percent': _total_connection_attempts > 0 
          ? (_successful_connections / _total_connection_attempts) * 100 
          : 0,
        'last_attempt': _last_connection_attempt?.toIso8601String(),
        'last_successful': _last_successful_connection?.toIso8601String(),
      },
      'slow_operations': _get_slow_operations(),
      'error_breakdown': _error_counts,
    };
  }

  // Calculate average memory usage
  double _calculate_average_memory_usage() {
    if (_memory_usage_history.isEmpty) return 0.0;
    
    final total = _memory_usage_history.fold(0, (sum, usage) => sum + usage);
    return total / _memory_usage_history.length;
  }

  // Get slow operations
  List<Map<String, dynamic>> _get_slow_operations() {
    final slow_operations = <Map<String, dynamic>>[];
    
    for (final entry in _operation_times.entries) {
      final slow_times = entry.value.where((duration) => duration > _slow_operation_threshold).toList();
      if (slow_times.isNotEmpty) {
        slow_operations.add({
          'operation': entry.key,
          'count': slow_times.length,
          'slowest_time_ms': slow_times.map((d) => d.inMilliseconds).reduce((a, b) => a > b ? a : b),
          'average_slow_time_ms': slow_times.fold(0, (sum, d) => sum + d.inMilliseconds) / slow_times.length,
        });
      }
    }
    
    // Sort by count of slow operations
    slow_operations.sort((a, b) => (b['count'] as int).compareTo(a['count'] as int));
    return slow_operations;
  }

  // Get operation details
  Map<String, dynamic> get_operation_details(String operation_name) {
    if (!_operation_times.containsKey(operation_name)) {
      return {
        'operation': operation_name,
        'count': 0,
        'error_count': 0,
        'average_time_ms': 0,
        'fastest_time_ms': 0,
        'slowest_time_ms': 0,
        'last_execution': null,
      };
    }
    
    final times = _operation_times[operation_name]!;
    final count = _operation_counts[operation_name] ?? 0;
    final error_count = _error_counts[operation_name] ?? 0;
    
    if (times.isEmpty) {
      return {
        'operation': operation_name,
        'count': count,
        'error_count': error_count,
        'average_time_ms': 0,
        'fastest_time_ms': 0,
        'slowest_time_ms': 0,
        'last_execution': _last_operation_times[operation_name]?.toIso8601String(),
      };
    }
    
    final total_time = times.fold(Duration.zero, (sum, duration) => sum + duration);
    final average_time = total_time.inMilliseconds / times.length;
    final fastest_time = times.map((d) => d.inMilliseconds).reduce((a, b) => a < b ? a : b);
    final slowest_time = times.map((d) => d.inMilliseconds).reduce((a, b) => a > b ? a : b);
    
    return {
      'operation': operation_name,
      'count': count,
      'error_count': error_count,
      'average_time_ms': average_time.round(),
      'fastest_time_ms': fastest_time,
      'slowest_time_ms': slowest_time,
      'last_execution': _last_operation_times[operation_name]?.toIso8601String(),
      'recent_times_ms': times.take(10).map((d) => d.inMilliseconds).toList(),
    };
  }

  // Get memory usage trends
  Map<String, dynamic> get_memory_trends() {
    if (_memory_usage_history.length < 2) {
      return {
        'trend': 'insufficient_data',
        'change_percent': 0.0,
        'history': _memory_usage_history,
      };
    }
    
    final recent = _memory_usage_history.take(10).toList();
    final older = _memory_usage_history.skip(10).take(10).toList();
    
    if (older.isEmpty) {
      return {
        'trend': 'insufficient_data',
        'change_percent': 0.0,
        'history': _memory_usage_history,
      };
    }
    
    final recent_avg = recent.fold(0, (sum, usage) => sum + usage) / recent.length;
    final older_avg = older.fold(0, (sum, usage) => sum + usage) / older.length;
    
    final change_percent = older_avg > 0 ? ((recent_avg - older_avg) / older_avg) * 100 : 0.0;
    
    String trend;
    if (change_percent > 10) {
      trend = 'increasing';
    } else if (change_percent < -10) {
      trend = 'decreasing';
    } else {
      trend = 'stable';
    }
    
    return {
      'trend': trend,
      'change_percent': change_percent.roundToDouble(),
      'recent_average_mb': recent_avg.round(),
      'older_average_mb': older_avg.round(),
      'history': _memory_usage_history,
    };
  }

  // Start periodic reporting
  void _start_periodic_reporting() {
    _reporting_timer = Timer.periodic(_reporting_interval, (timer) {
      _generate_performance_report();
    });
  }

  // Generate performance report
  void _generate_performance_report() {
    final summary = get_performance_summary();
    final memory_trends = get_memory_trends();
    
    print('📊 PERFORMANCE REPORT (${DateTime.now().toIso8601String()})');
    print('Operations: ${summary['total_operations']} | Errors: ${summary['total_errors']} | Error Rate: ${summary['error_rate_percent']}%');
    print('Memory: ${summary['memory_usage']['current_mb']}MB (Peak: ${summary['memory_usage']['peak_mb']}MB) | Trend: ${memory_trends['trend']}');
    print('Connections: ${summary['connection_stats']['success_rate_percent']}% success rate');
    
    // Log slow operations
    final slow_ops = summary['slow_operations'] as List;
    if (slow_ops.isNotEmpty) {
      print('⚠️ SLOW OPERATIONS:');
      for (final op in slow_ops.take(3)) {
        print('  - ${op['operation']}: ${op['count']} slow executions (avg: ${op['average_slow_time_ms'].round()}ms)');
      }
    }
    
    print('---');
  }

  // Reset all metrics
  void reset_metrics() {
    _operation_times.clear();
    _operation_counts.clear();
    _error_counts.clear();
    _last_operation_times.clear();
    _memory_usage_history.clear();
    _peak_memory_usage_mb = 0;
    _current_memory_usage_mb = 0;
    _total_connection_attempts = 0;
    _successful_connections = 0;
    _failed_connections = 0;
    _last_connection_attempt = null;
    _last_successful_connection = null;
    
    print('Performance metrics reset');
  }

  // Dispose resources
  void dispose() {
    _reporting_timer?.cancel();
    _reporting_timer = null;
    print('Performance monitoring disposed');
  }

  // Get singleton instance
  static PerformanceMonitor get instance => _instance;
}
