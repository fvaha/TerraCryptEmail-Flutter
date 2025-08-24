import 'dart:async';
import 'dart:io';

enum ErrorSeverity {
  low,
  medium,
  high,
  critical,
}

enum ErrorCategory {
  connection,
  authentication,
  network,
  timeout,
  ssl,
  memory,
  cache,
  operation,
  unknown,
}

class ErrorInfo {
  final String message;
  final String operation;
  final ErrorSeverity severity;
  final ErrorCategory category;
  final DateTime timestamp;
  final StackTrace? stack_trace;
  final Map<String, dynamic>? context;
  final int retry_count;

  ErrorInfo({
    required this.message,
    required this.operation,
    required this.severity,
    required this.category,
    required this.timestamp,
    this.stack_trace,
    this.context,
    this.retry_count = 0,
  });

  Map<String, dynamic> to_map() {
    return {
      'message': message,
      'operation': operation,
      'severity': severity.name,
      'category': category.name,
      'timestamp': timestamp.toIso8601String(),
      'stack_trace': stack_trace?.toString(),
      'context': context,
      'retry_count': retry_count,
    };
  }

  @override
  String toString() {
    return 'ErrorInfo(operation: $operation, severity: $severity, category: $category, message: $message)';
  }
}

class ErrorHandler {
  static final ErrorHandler _instance = ErrorHandler._internal();
  factory ErrorHandler() => _instance;
  ErrorHandler._internal();

  // Error tracking
  final List<ErrorInfo> _error_history = [];
  final Map<String, int> _error_counts_by_operation = {};
  final Map<String, int> _error_counts_by_category = {};
  
  // Recovery strategies
  final Map<ErrorCategory, List<RecoveryStrategy>> _recovery_strategies = {};
  
  // Error thresholds
  static const int _max_error_history = 1000;
  static const int _max_errors_per_operation = 10;
  static const Duration _error_reset_interval = Duration(minutes: 30);
  
  // Timer for error count reset
  Timer? _error_reset_timer;

  // Initialize error handler
  void initialize() {
    _setup_recovery_strategies();
    _start_error_reset_timer();
    print('Error handler initialized');
  }

  // Setup recovery strategies for each error category
  void _setup_recovery_strategies() {
    // Connection errors
    _recovery_strategies[ErrorCategory.connection] = [
      RecoveryStrategy(
        name: 'retry_with_backoff',
        description: 'Retry connection with exponential backoff',
        action: _retry_connection_with_backoff,
        max_attempts: 3,
      ),
      RecoveryStrategy(
        name: 'switch_to_fallback_server',
        description: 'Try alternative server configuration',
        action: _switch_to_fallback_server,
        max_attempts: 2,
      ),
    ];

    // Authentication errors
    _recovery_strategies[ErrorCategory.authentication] = [
      RecoveryStrategy(
        name: 'refresh_credentials',
        description: 'Refresh authentication credentials',
        action: _refresh_credentials,
        max_attempts: 2,
      ),
      RecoveryStrategy(
        name: 'reconnect_session',
        description: 'Establish new session',
        action: _reconnect_session,
        max_attempts: 1,
      ),
    ];

    // SSL errors
    _recovery_strategies[ErrorCategory.ssl] = [
      RecoveryStrategy(
        name: 'verify_certificate',
        description: 'Verify SSL certificate validity',
        action: _verify_ssl_certificate,
        max_attempts: 1,
      ),
      RecoveryStrategy(
        name: 'update_ssl_config',
        description: 'Update SSL configuration',
        action: _update_ssl_config,
        max_attempts: 1,
      ),
    ];

    // Memory errors
    _recovery_strategies[ErrorCategory.memory] = [
      RecoveryStrategy(
        name: 'clear_cache',
        description: 'Clear message cache to free memory',
        action: _clear_cache,
        max_attempts: 1,
      ),
      RecoveryStrategy(
        name: 'garbage_collection',
        description: 'Force garbage collection',
        action: _force_garbage_collection,
        max_attempts: 1,
      ),
    ];

    // Timeout errors
    _recovery_strategies[ErrorCategory.timeout] = [
      RecoveryStrategy(
        name: 'increase_timeout',
        description: 'Increase operation timeout',
        action: _increase_timeout,
        max_attempts: 2,
      ),
      RecoveryStrategy(
        name: 'retry_with_shorter_timeout',
        description: 'Retry with shorter timeout',
        action: _retry_with_shorter_timeout,
        max_attempts: 2,
      ),
    ];
  }

  // Handle error with categorization and recovery
  Future<void> handle_error(
    dynamic error,
    String operation, {
    Map<String, dynamic>? context,
    StackTrace? stack_trace,
  }) async {
    final error_info = _categorize_error(error, operation, context, stack_trace);
    
    // Add to error history
    _add_error_to_history(error_info);
    
    // Log error
    _log_error(error_info);
    
    // Check if we should attempt recovery
    if (_should_attempt_recovery(error_info)) {
      await _attempt_recovery(error_info);
    }
    
    // Check if we should trigger graceful degradation
    if (_should_trigger_degradation(error_info)) {
      await _trigger_graceful_degradation(error_info);
    }
  }

  // Categorize error based on type and message
  ErrorInfo _categorize_error(
    dynamic error,
    String operation,
    Map<String, dynamic>? context,
    StackTrace? stack_trace,
  ) {
    ErrorSeverity severity = ErrorSeverity.medium;
    ErrorCategory category = ErrorCategory.unknown;
    
    // Determine severity
    if (error is SocketException) {
      severity = ErrorSeverity.high;
      category = ErrorCategory.connection;
    } else if (error is TimeoutException) {
      severity = ErrorSeverity.medium;
      category = ErrorCategory.timeout;
    } else if (error.toString().toLowerCase().contains('ssl') || 
               error.toString().toLowerCase().contains('certificate')) {
      severity = ErrorSeverity.high;
      category = ErrorCategory.ssl;
    } else if (error.toString().toLowerCase().contains('auth') ||
               error.toString().toLowerCase().contains('login')) {
      severity = ErrorSeverity.high;
      category = ErrorCategory.authentication;
    } else if (error.toString().toLowerCase().contains('memory') ||
               error.toString().toLowerCase().contains('out of memory')) {
      severity = ErrorSeverity.critical;
      category = ErrorCategory.memory;
    } else if (error.toString().toLowerCase().contains('network') ||
               error.toString().toLowerCase().contains('connection')) {
      severity = ErrorSeverity.high;
      category = ErrorCategory.network;
    }
    
    // Check retry count to adjust severity
    final retry_count = _error_counts_by_operation[operation] ?? 0;
    if (retry_count > 3) {
      severity = ErrorSeverity.critical;
    } else if (retry_count > 1) {
      severity = ErrorSeverity.high;
    }
    
    return ErrorInfo(
      message: error.toString(),
      operation: operation,
      severity: severity,
      category: category,
      timestamp: DateTime.now(),
      stack_trace: stack_trace,
      context: context,
      retry_count: retry_count,
    );
  }

  // Add error to history
  void _add_error_to_history(ErrorInfo error_info) {
    _error_history.add(error_info);
    
    // Limit history size
    if (_error_history.length > _max_error_history) {
      _error_history.removeAt(0);
    }
    
    // Update error counts
    _error_counts_by_operation[error_info.operation] = 
      (_error_counts_by_operation[error_info.operation] ?? 0) + 1;
    
    _error_counts_by_category[error_info.category.name] = 
      (_error_counts_by_category[error_info.category.name] ?? 0) + 1;
  }

  // Log error with appropriate level
  void _log_error(ErrorInfo error_info) {
    final timestamp = error_info.timestamp.toIso8601String();
    final severity_icon = _get_severity_icon(error_info.severity);
    
    print('$severity_icon ERROR [${error_info.category.name.toUpperCase()}] $timestamp');
    print('  Operation: ${error_info.operation}');
    print('  Message: ${error_info.message}');
    print('  Severity: ${error_info.severity.name}');
    print('  Retry Count: ${error_info.retry_count}');
    
    if (error_info.context != null) {
      print('  Context: ${error_info.context}');
    }
    
    if (error_info.severity == ErrorSeverity.critical) {
      print('🚨 CRITICAL ERROR - Immediate attention required!');
    }
  }

  // Get severity icon
  String _get_severity_icon(ErrorSeverity severity) {
    switch (severity) {
      case ErrorSeverity.low:
        return 'ℹ️';
      case ErrorSeverity.medium:
        return '⚠️';
      case ErrorSeverity.high:
        return '🚨';
      case ErrorSeverity.critical:
        return '💥';
    }
  }

  // Check if recovery should be attempted
  bool _should_attempt_recovery(ErrorInfo error_info) {
    // Don't attempt recovery for authentication failures - they won't succeed
    if (error_info.category == ErrorCategory.authentication) {
      print('Authentication error detected - skipping recovery attempts');
      return false;
    }
    
    // Don't attempt recovery for critical errors that might cause more problems
    if (error_info.severity == ErrorSeverity.critical && 
        error_info.category == ErrorCategory.memory) {
      return false;
    }
    
    // Don't attempt recovery if we've tried too many times
    if (error_info.retry_count >= _max_errors_per_operation) {
      return false;
    }
    
    return true;
  }

  // Attempt recovery using available strategies
  Future<void> _attempt_recovery(ErrorInfo error_info) async {
    final strategies = _recovery_strategies[error_info.category];
    if (strategies == null || strategies.isEmpty) {
      print('No recovery strategies available for ${error_info.category.name} errors');
      return;
    }
    
    print('🔄 Attempting recovery for ${error_info.category.name} error...');
    
    for (final strategy in strategies) {
      if (strategy.attempts >= strategy.max_attempts) {
        continue;
      }
      
      try {
        print('  Trying: ${strategy.description}');
        await strategy.action(error_info);
        strategy.attempts++;
        
        if (strategy.attempts >= strategy.max_attempts) {
          print('  Strategy ${strategy.name} reached max attempts');
        }
        
        // If recovery was successful, break
        break;
        
      } catch (recovery_error) {
        print('  Recovery strategy ${strategy.name} failed: $recovery_error');
        strategy.attempts++;
      }
    }
  }

  // Check if graceful degradation should be triggered
  bool _should_trigger_degradation(ErrorInfo error_info) {
    // Trigger degradation for critical errors or high retry counts
    if (error_info.severity == ErrorSeverity.critical) {
      return true;
    }
    
    if (error_info.retry_count >= _max_errors_per_operation) {
      return true;
    }
    
    // Check if we have too many errors in a category
    final category_errors = _error_counts_by_category[error_info.category.name] ?? 0;
    if (category_errors > 20) {
      return true;
    }
    
    return false;
  }

  // Trigger graceful degradation
  Future<void> _trigger_graceful_degradation(ErrorInfo error_info) async {
    print('🔄 Triggering graceful degradation for ${error_info.operation}');
    
    switch (error_info.category) {
      case ErrorCategory.connection:
        await _degrade_connection_operations();
        break;
      case ErrorCategory.memory:
        await _degrade_memory_intensive_operations();
        break;
      case ErrorCategory.ssl:
        await _degrade_ssl_operations();
        break;
      default:
        await _degrade_general_operations();
        break;
    }
  }

  // Recovery strategy implementations
  Future<void> _retry_connection_with_backoff(ErrorInfo error_info) async {
    print('  Retrying connection with exponential backoff...');
    await Future.delayed(Duration(seconds: 2 * (error_info.retry_count + 1)));
  }

  Future<void> _switch_to_fallback_server(ErrorInfo error_info) async {
    print('  Switching to fallback server configuration...');
    // Implementation would switch to alternative server settings
  }

  Future<void> _refresh_credentials(ErrorInfo error_info) async {
    print('  Refreshing authentication credentials...');
    // Implementation would refresh stored credentials
  }

  Future<void> _reconnect_session(ErrorInfo error_info) async {
    print('  Establishing new session...');
    // Implementation would create new connection session
  }

  Future<void> _verify_ssl_certificate(ErrorInfo error_info) async {
    print('  Verifying SSL certificate...');
    // Implementation would verify certificate validity
  }

  Future<void> _update_ssl_config(ErrorInfo error_info) async {
    print('  Updating SSL configuration...');
    // Implementation would update SSL settings
  }

  Future<void> _clear_cache(ErrorInfo error_info) async {
    print('  Clearing cache to free memory...');
    // Implementation would clear message cache
  }

  Future<void> _force_garbage_collection(ErrorInfo error_info) async {
    print('  Forcing garbage collection...');
    // Implementation would trigger GC if available
  }

  Future<void> _increase_timeout(ErrorInfo error_info) async {
    print('  Increasing operation timeout...');
    // Implementation would increase timeout values
  }

  Future<void> _retry_with_shorter_timeout(ErrorInfo error_info) async {
    print('  Retrying with shorter timeout...');
    // Implementation would retry with reduced timeout
  }

  // Degradation implementations
  Future<void> _degrade_connection_operations() async {
    print('  Degrading connection operations - using cached data and offline mode');
  }

  Future<void> _degrade_memory_intensive_operations() async {
    print('  Degrading memory-intensive operations - reducing cache size and batch operations');
  }

  Future<void> _degrade_ssl_operations() async {
    print('  Degrading SSL operations - using basic authentication and reduced security');
  }

  Future<void> _degrade_general_operations() async {
    print('  Degrading general operations - using simplified functionality and reduced features');
  }

  // Get error statistics
  Map<String, dynamic> get_error_statistics() {
    final total_errors = _error_history.length;
    final errors_by_severity = <String, int>{};
    final errors_by_category = <String, int>{};
    final errors_by_operation = <String, int>{};
    
    for (final error in _error_history) {
      errors_by_severity[error.severity.name] = 
        (errors_by_severity[error.severity.name] ?? 0) + 1;
      errors_by_category[error.category.name] = 
        (errors_by_category[error.category.name] ?? 0) + 1;
      errors_by_operation[error.operation] = 
        (errors_by_operation[error.operation] ?? 0) + 1;
    }
    
    return {
      'total_errors': total_errors,
      'errors_by_severity': errors_by_severity,
      'errors_by_category': errors_by_category,
      'errors_by_operation': errors_by_operation,
      'recent_errors': _error_history.take(10).map((e) => e.to_map()).toList(),
    };
  }

  // Get error history for specific operation
  List<ErrorInfo> get_errors_for_operation(String operation) {
    return _error_history.where((e) => e.operation == operation).toList();
  }

  // Get error history for specific category
  List<ErrorInfo> get_errors_for_category(ErrorCategory category) {
    return _error_history.where((e) => e.category == category).toList();
  }

  // Clear error history
  void clear_error_history() {
    _error_history.clear();
    _error_counts_by_operation.clear();
    _error_counts_by_category.clear();
    print('Error history cleared');
  }

  // Start error reset timer
  void _start_error_reset_timer() {
    _error_reset_timer = Timer.periodic(_error_reset_interval, (timer) {
      _reset_error_counts();
    });
  }

  // Reset error counts periodically
  void _reset_error_counts() {
    _error_counts_by_operation.clear();
    _error_counts_by_category.clear();
    print('Error counts reset (periodic cleanup)');
  }

  // Dispose resources
  void dispose() {
    _error_reset_timer?.cancel();
    _error_reset_timer = null;
    print('Error handler disposed');
  }

  // Get singleton instance
  static ErrorHandler get instance => _instance;
}

// Recovery strategy class
class RecoveryStrategy {
  final String name;
  final String description;
  final Future<void> Function(ErrorInfo) action;
  final int max_attempts;
  int attempts = 0;

  RecoveryStrategy({
    required this.name,
    required this.description,
    required this.action,
    required this.max_attempts,
  });
}
