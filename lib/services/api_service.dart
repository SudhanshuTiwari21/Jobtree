import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:jobtree/data/job_taxonomy_catalog.dart';
import 'package:url_launcher/url_launcher.dart';
import 'auth_service.dart';

/// API Configuration
class ApiConfig {
  // Change this to your backend URL
  // Development: http://localhost:3000/api or http://10.0.2.2:3000/api (Android emulator)
  // Production: https://your-api-domain.com/api
  static const String baseUrl = 'http://13.201.127.250:3000/api';
  
  // Timeout durations
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);

  /// Same host/port as [baseUrl], path `/ws/chat?token=…` (not under `/api`).
  static Uri webSocketChatUri(String accessToken) {
    final api = Uri.parse(ApiConfig.baseUrl);
    final wsScheme = api.scheme == 'https' ? 'wss' : 'ws';
    return Uri(
      scheme: wsScheme,
      host: api.host,
      port: api.hasPort ? api.port : null,
      path: '/ws/chat',
      queryParameters: {'token': accessToken},
    );
  }
}

/// API Response wrapper
class ApiResponse<T> {
  final bool success;
  final T? data;
  final String? message;
  final String? errorCode;
  final int? attemptsRemaining;
  final int? waitSeconds;

  ApiResponse({
    required this.success,
    this.data,
    this.message,
    this.errorCode,
    this.attemptsRemaining,
    this.waitSeconds,
  });

  factory ApiResponse.fromJson(Map<String, dynamic> json, T Function(Map<String, dynamic>)? fromJsonT) {
    return ApiResponse(
      success: json['success'] ?? false,
      data: json['data'] != null && fromJsonT != null ? fromJsonT(json['data']) : json['data'],
      message: json['message'],
      errorCode: json['errorCode'],
      attemptsRemaining: json['attemptsRemaining'],
      waitSeconds: json['waitSeconds'],
    );
  }

  factory ApiResponse.error(String message, {String? errorCode}) {
    return ApiResponse(
      success: false,
      message: message,
      errorCode: errorCode,
    );
  }
}

/// Main API Service
class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  final AuthService _authService = AuthService();

  /// Get headers for API requests
  Future<Map<String, String>> _getHeaders({bool requireAuth = false}) async {
    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    if (requireAuth) {
      final token = await _authService.getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }

    return headers;
  }

  /// Make GET request
  Future<ApiResponse<T>> get<T>(
    String endpoint, {
    bool requireAuth = false,
    T Function(Map<String, dynamic>)? fromJson,
    Map<String, String>? queryParams,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      
      // Build URI with query parameters
      final uri = Uri.parse('${ApiConfig.baseUrl}$endpoint');
      final uriWithParams = queryParams != null && queryParams.isNotEmpty
          ? uri.replace(queryParameters: queryParams)
          : uri;
      
      final response = await http
          .get(
            uriWithParams,
            headers: headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response, fromJson);
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } on HttpException {
      return ApiResponse.error('Server error', errorCode: 'HTTP_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Make POST request
  Future<ApiResponse<T>> post<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = false,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}$endpoint'),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response, fromJson);
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } on HttpException {
      return ApiResponse.error('Server error', errorCode: 'HTTP_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Make PATCH request
  Future<ApiResponse<T>> patch<T>(
    String endpoint, {
    Map<String, dynamic>? body,
    bool requireAuth = true,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await http
          .patch(
            Uri.parse('${ApiConfig.baseUrl}$endpoint'),
            headers: headers,
            body: body != null ? json.encode(body) : null,
          )
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response, fromJson);
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } on HttpException {
      return ApiResponse.error('Server error', errorCode: 'HTTP_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Make DELETE request
  Future<ApiResponse<T>> delete<T>(
    String endpoint, {
    bool requireAuth = true,
    T Function(Map<String, dynamic>)? fromJson,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: requireAuth);
      final response = await http
          .delete(
            Uri.parse('${ApiConfig.baseUrl}$endpoint'),
            headers: headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      return _handleResponse(response, fromJson);
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } on HttpException {
      return ApiResponse.error('Server error', errorCode: 'HTTP_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Handle HTTP response
  ApiResponse<T> _handleResponse<T>(
    http.Response response,
    T Function(Map<String, dynamic>)? fromJson,
  ) {
    final Map<String, dynamic> responseBody;
    
    try {
      responseBody = json.decode(response.body);
    } catch (e) {
      return ApiResponse.error('Invalid response from server', errorCode: 'PARSE_ERROR');
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      // Determine the data source: use 'data' field if present, otherwise use root response
      T? parsedData;
      if (fromJson != null) {
        // If there's a 'data' field, use it; otherwise parse from root
        final dataSource = responseBody['data'] != null 
            ? (responseBody['data'] is Map<String, dynamic> ? responseBody['data'] : responseBody)
            : responseBody;
        try {
          parsedData = fromJson(dataSource as Map<String, dynamic>);
        } catch (e) {
          // If parsing fails, return error
          return ApiResponse.error('Failed to parse response: ${e.toString()}', errorCode: 'PARSE_ERROR');
        }
      } else if (responseBody['data'] != null) {
        parsedData = responseBody['data'] as T?;
      }
      
      return ApiResponse(
        success: responseBody['success'] ?? true,
        data: parsedData,
        message: responseBody['message'],
      );
    } else if (response.statusCode == 401) {
      // Token expired - try to refresh
      _authService.clearTokens();
      return ApiResponse.error(
        responseBody['message'] ?? 'Session expired. Please login again.',
        errorCode: 'UNAUTHORIZED',
      );
    } else if (response.statusCode == 429) {
      // Rate limited
      return ApiResponse(
        success: false,
        message: responseBody['message'] ?? 'Too many requests. Please try again later.',
        errorCode: 'RATE_LIMITED',
        waitSeconds: responseBody['waitSeconds'],
      );
    } else {
      return ApiResponse(
        success: false,
        message: responseBody['message'] ?? responseBody['error']?['message'] ?? 'Request failed',
        errorCode: responseBody['errorCode'] ?? 'API_ERROR',
        attemptsRemaining: responseBody['attemptsRemaining'],
      );
    }
  }

  // ============== AUTH ENDPOINTS ==============

  /// Send OTP to phone number. [smsAppHash]: Android-only 11-char SMS Retriever hash from [SmsAutoFill.getAppSignature].
  Future<ApiResponse> sendOtp(
    String phoneNumber, {
    String countryCode = '+91',
    String? smsAppHash,
  }) async {
    final body = <String, dynamic>{
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
    };
    if (smsAppHash != null && smsAppHash.length == 11) {
      body['smsAppHash'] = smsAppHash;
    }
    return post('/auth/send-otp', body: body);
  }

  /// Resend OTP
  Future<ApiResponse> resendOtp(
    String phoneNumber, {
    String countryCode = '+91',
    String? smsAppHash,
  }) async {
    final body = <String, dynamic>{
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
    };
    if (smsAppHash != null && smsAppHash.length == 11) {
      body['smsAppHash'] = smsAppHash;
    }
    return post('/auth/resend-otp', body: body);
  }

  /// Verify OTP and login/signup
  Future<ApiResponse<AuthResult>> verifyOtp(
    String phoneNumber,
    String otp, {
    String countryCode = '+91',
  }) async {
    final response = await post<AuthResult>(
      '/auth/verify-otp',
      body: {
        'phoneNumber': phoneNumber,
        'otp': otp,
        'countryCode': countryCode,
      },
      fromJson: AuthResult.fromJson,
    );

    // Save tokens on successful verification
    if (response.success && response.data != null) {
      await _authService.saveTokens(
        response.data!.accessToken,
        response.data!.refreshToken,
      );
      await _authService.saveSalonData(response.data!.salon);
      // Save role based on existing profiles
      if (response.data!.ownerExists) {
        await _authService.saveUserRole('salon');
      } else if (response.data!.seekerExists) {
        await _authService.saveUserRole('seeker');
      }
      // Default role will be set when user picks a role on RoleSelectionScreen
    }

    return response;
  }

  /// Refresh access token
  Future<ApiResponse> refreshToken() async {
    final refreshToken = await _authService.getRefreshToken();
    if (refreshToken == null) {
      return ApiResponse.error('No refresh token', errorCode: 'NO_TOKEN');
    }

    final response = await post(
      '/auth/refresh',
      body: {'refreshToken': refreshToken},
    );

    if (response.success && response.data != null) {
      await _authService.saveAccessToken(response.data['accessToken']);
    }

    return response;
  }

  /// Switch role to seeker - gets a seeker JWT using existing salon auth
  Future<ApiResponse<SeekerAuthResult>> switchToSeeker() async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/switch-role'),
            headers: headers,
            body: json.encode({'role': 'seeker'}),
          )
          .timeout(ApiConfig.connectionTimeout);

      final responseBody = json.decode(httpResponse.body);
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final result = SeekerAuthResult.fromJson(responseBody);
        // Save seeker tokens (replace salon tokens)
        await _authService.saveTokens(result.accessToken, result.refreshToken);
        await _authService.saveSeekerData(result.seeker);
        await _authService.saveUserRole('seeker');
        return ApiResponse(success: true, data: result);
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to switch role');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  /// Logout
  Future<ApiResponse> logout() async {
    final response = await post('/auth/logout', requireAuth: true);
    await _authService.clearTokens();
    return response;
  }

  // ============== SALON ENDPOINTS ==============

  /// Get current salon profile
  Future<ApiResponse<SalonProfile>> getSalonProfile() async {
    return get<SalonProfile>(
      '/salon/me',
      requireAuth: true,
      fromJson: SalonProfile.fromJson,
    );
  }

  /// Update salon profile (partial update)
  Future<ApiResponse<SalonProfile>> updateSalonProfile(Map<String, dynamic> updates) async {
    // Only send non-null values
    final cleanUpdates = Map<String, dynamic>.from(updates)
      ..removeWhere((key, value) => value == null);

    if (cleanUpdates.isEmpty) {
      return ApiResponse.error('No fields to update');
    }

    return patch<SalonProfile>(
      '/salon/profile',
      body: cleanUpdates,
      requireAuth: true,
      fromJson: SalonProfile.fromJson,
    );
  }

  /// Get profile completion status
  Future<ApiResponse<ProfileCompletion>> getProfileCompletion() async {
    return get<ProfileCompletion>(
      '/salon/completion',
      requireAuth: true,
      fromJson: ProfileCompletion.fromJson,
    );
  }

  // ============== MEDIA ENDPOINTS ==============

  /// Get presigned URL for media upload
  Future<ApiResponse<PresignedUrl>> getMediaPresignedUrl({
    required String mediaType,
    required String contentType,
    String? filename,
  }) async {
    return post<PresignedUrl>(
      '/salon/media/presign',
      body: {
        'mediaType': mediaType,
        'contentType': contentType,
        if (filename != null) 'filename': filename,
      },
      requireAuth: true,
      fromJson: PresignedUrl.fromJson,
    );
  }

  /// Presigned upload for seeker profile photo (PUT file, then PATCH profile with fileUrl).
  Future<ApiResponse<PresignedUrl>> getSeekerMediaPresignedUrl({
    required String mediaType,
    required String contentType,
    String? filename,
  }) async {
    return post<PresignedUrl>(
      '/seeker/media/presign',
      body: {
        'mediaType': mediaType,
        'contentType': contentType,
        if (filename != null) 'filename': filename,
      },
      requireAuth: true,
      fromJson: PresignedUrl.fromJson,
    );
  }

  /// Save media record after upload
  Future<ApiResponse> saveMediaRecord({
    required String mediaType,
    required String mediaUrl,
    bool isPrimary = false,
  }) async {
    return post(
      '/salon/media',
      body: {
        'mediaType': mediaType,
        'mediaUrl': mediaUrl,
        'isPrimary': isPrimary,
      },
      requireAuth: true,
    );
  }

  static const Duration _mediaUploadTimeout = Duration(seconds: 120);

  /// Upload salon image/video through API (server writes to S3; returns saved media row).
  Future<ApiResponse<Map<String, dynamic>>> uploadSalonMediaDirect({
    required List<int> bodyBytes,
    required String contentType,
    required String mediaType,
    bool isPrimary = false,
    String? filename,
  }) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        return ApiResponse.error('Not authenticated', errorCode: 'UNAUTHORIZED');
      }
      final uri = Uri.parse('${ApiConfig.baseUrl}/salon/media/upload');
      final headers = <String, String>{
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': contentType,
        'X-Media-Type': mediaType,
        if (isPrimary) 'X-Is-Primary': 'true',
        if (filename != null && filename.isNotEmpty) 'X-Filename': filename,
      };
      final response = await http
          .post(uri, headers: headers, body: bodyBytes)
          .timeout(_mediaUploadTimeout);
      return _handleResponse(response, (m) => Map<String, dynamic>.from(m));
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Upload seeker image/video through API (server writes to S3).
  Future<ApiResponse<Map<String, dynamic>>> uploadSeekerMediaDirect({
    required List<int> bodyBytes,
    required String contentType,
    required String mediaType,
    String? filename,
  }) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        return ApiResponse.error('Not authenticated', errorCode: 'UNAUTHORIZED');
      }
      final uri = Uri.parse('${ApiConfig.baseUrl}/seeker/media/upload');
      final headers = <String, String>{
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': contentType,
        'X-Media-Type': mediaType,
        if (filename != null && filename.isNotEmpty) 'X-Filename': filename,
      };
      final response = await http
          .post(uri, headers: headers, body: bodyBytes)
          .timeout(_mediaUploadTimeout);
      return _handleResponse(response, (m) => Map<String, dynamic>.from(m));
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Upload KYC / business proof (image or PDF) for salon verification review.
  Future<ApiResponse<Map<String, dynamic>>> uploadSalonVerificationDocument({
    required List<int> bodyBytes,
    required String contentType,
    required String docType,
    String? docLast4,
    String? filename,
  }) async {
    try {
      final token = await _authService.getAccessToken();
      if (token == null) {
        return ApiResponse.error('Not authenticated', errorCode: 'UNAUTHORIZED');
      }
      final uri = Uri.parse('${ApiConfig.baseUrl}/salon/verification/upload');
      final headers = <String, String>{
        'Authorization': 'Bearer $token',
        'Accept': 'application/json',
        'Content-Type': contentType,
        'X-Doc-Type': docType,
        if (docLast4 != null && docLast4.trim().isNotEmpty) 'X-Doc-Last-4': docLast4.trim(),
        if (filename != null && filename.isNotEmpty) 'X-Filename': filename,
      };
      final response = await http
          .post(uri, headers: headers, body: bodyBytes)
          .timeout(_mediaUploadTimeout);
      return _handleResponse(response, (m) => Map<String, dynamic>.from(m));
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Delete media
  Future<ApiResponse> deleteMedia(String mediaId) async {
    return delete('/salon/media/$mediaId', requireAuth: true);
  }

  /// Delete verification document
  Future<ApiResponse> deleteSalonVerificationDocument(String docId) async {
    return delete('/salon/verification-docs/$docId', requireAuth: true);
  }

  // ============== JOB ENDPOINTS ==============

  /// Create a new job posting
  Future<ApiResponse<Job>> createJob({
    required String jobRole,
    String? otherCategory,
    String? customRoleName,
    List<String>? skills,
    required String location,
    int numberOfStaff = 1,
    required double salaryMin,
    required double salaryMax,
    required String workType,
    required String experience,
    String? accommodation,
    String? preferredGender,
    String? shiftType,
    List<String>? weeklyOff,
    List<String>? facilities,
    String? description,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: true);

      final body = {
        'jobRole': jobRole,
        if (otherCategory != null) 'otherCategory': otherCategory,
        if (customRoleName != null && customRoleName.isNotEmpty) 'customRoleName': customRoleName,
        if (skills != null && skills.isNotEmpty) 'skills': skills,
        'location': location,
        'numberOfStaff': numberOfStaff,
        'salaryMin': salaryMin,
        'salaryMax': salaryMax,
        'workType': workType,
        'experience': experience,
        if (accommodation != null) 'accommodation': accommodation,
        if (preferredGender != null) 'preferredGender': preferredGender,
        if (shiftType != null) 'shiftType': shiftType,
        if (weeklyOff != null && weeklyOff.isNotEmpty) 'weeklyOff': weeklyOff,
        if (facilities != null && facilities.isNotEmpty) 'facilities': facilities,
        if (description != null && description.isNotEmpty) 'description': description,
      };
      
      print('Creating job with data: $body');
      
      final httpResponse = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/jobs'),
            headers: headers,
            body: json.encode(body),
          )
          .timeout(ApiConfig.connectionTimeout);

      // Parse response body
      final Map<String, dynamic> responseBody;
      try {
        responseBody = json.decode(httpResponse.body);
        print('Create job API raw response: ${httpResponse.body}');
      } catch (e) {
        print('Failed to parse create job response: $e');
        return ApiResponse.error('Invalid response from server', errorCode: 'PARSE_ERROR');
      }

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        // Backend returns: { success: true, message: '...', job: {...} }
        final jobData = responseBody['job'] as Map<String, dynamic>?;
        
        if (jobData != null) {
          try {
            final job = Job.fromJson(jobData);
            print('Successfully created job: ${job.id}');
            return ApiResponse(
              success: true,
              data: job,
              message: responseBody['message'] ?? 'Job created successfully',
            );
          } catch (e) {
            print('Error parsing created job: $e');
            return ApiResponse.error('Failed to parse created job: ${e.toString()}', errorCode: 'PARSE_ERROR');
          }
        } else {
          print('No job field in response');
          return ApiResponse.error('Invalid response format', errorCode: 'PARSE_ERROR');
        }
      } else {
        final errorMsg = responseBody['message'] ?? 'Failed to create job';
        print('Create job API error: ${httpResponse.statusCode} - $errorMsg');
        return ApiResponse.error(errorMsg, errorCode: 'HTTP_ERROR');
      }
    } on SocketException {
      print('Network error creating job');
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } on HttpException catch (e) {
      print('HTTP error creating job: $e');
      return ApiResponse.error('Server error', errorCode: 'HTTP_ERROR');
    } catch (e, stackTrace) {
      print('Unexpected error creating job: $e');
      print('Stack trace: $stackTrace');
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Get all jobs for current salon
  Future<ApiResponse<List<Job>>> getJobs() async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .get(
            Uri.parse('${ApiConfig.baseUrl}/jobs/my-jobs'),
            headers: headers,
          )
          .timeout(ApiConfig.connectionTimeout);

      // Parse response body
      final Map<String, dynamic> responseBody;
      try {
        responseBody = json.decode(httpResponse.body);
        print('Jobs API raw response: ${httpResponse.body}');
      } catch (e) {
        print('Failed to parse jobs response: $e');
        return ApiResponse.error('Invalid response from server', errorCode: 'PARSE_ERROR');
      }

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        // Backend returns: { success: true, jobs: [...], total: ..., ... }
        final success = responseBody['success'] ?? true;
        final jobsList = responseBody['jobs'] as List<dynamic>?;
        
        if (jobsList != null) {
          try {
            final jobs = jobsList
                .map((item) {
                  try {
                    return Job.fromJson(item as Map<String, dynamic>);
                  } catch (e) {
                    print('Error parsing job item: $e');
                    print('Job item: $item');
                    return null;
                  }
                })
                .whereType<Job>()
                .toList();
            
            print('Successfully parsed ${jobs.length} jobs');
            return ApiResponse(
              success: true,
              data: jobs,
              message: 'Jobs loaded successfully',
            );
          } catch (e) {
            print('Error parsing jobs list: $e');
            return ApiResponse.error('Failed to parse jobs: ${e.toString()}', errorCode: 'PARSE_ERROR');
          }
        } else {
          print('No jobs field in response, returning empty list');
          return ApiResponse(
            success: true,
            data: [],
            message: 'No jobs found',
          );
        }
      } else {
        final errorMsg = responseBody['message'] ?? 'Failed to load jobs';
        print('Jobs API error: ${httpResponse.statusCode} - $errorMsg');
        return ApiResponse.error(errorMsg, errorCode: 'HTTP_ERROR');
      }
    } on SocketException {
      print('Network error loading jobs');
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } on HttpException catch (e) {
      print('HTTP error loading jobs: $e');
      return ApiResponse.error('Server error', errorCode: 'HTTP_ERROR');
    } catch (e, stackTrace) {
      print('Unexpected error loading jobs: $e');
      print('Stack trace: $stackTrace');
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Get single job by ID
  Future<ApiResponse<Job>> getJobById(String jobId) async {
    return get<Job>(
      '/jobs/$jobId',
      requireAuth: true,
      fromJson: Job.fromApiEnvelope,
    );
  }

  /// Update a job posting
  Future<ApiResponse<Job>> updateJob({
    required String jobId,
    Map<String, dynamic>? updates,
  }) async {
    return patch<Job>(
      '/jobs/$jobId',
      body: updates,
      requireAuth: true,
      fromJson: Job.fromApiEnvelope,
    );
  }

  // ============== NOTIFICATIONS ==============

  /// Get notifications for authenticated salon
  Future<ApiResponse<List<AppNotification>>> getNotifications({
    int limit = 50,
    int offset = 0,
    bool unreadOnly = false,
  }) async {
    final queryParams = {
      'limit': limit.toString(),
      'offset': offset.toString(),
      'unreadOnly': unreadOnly.toString(),
    };
    
    final response = await get<Map<String, dynamic>>(
      '/notifications',
      requireAuth: true,
      queryParams: queryParams,
    );

    if (response.success && response.data != null) {
      final notificationsData = response.data!['notifications'] as List?;
      final notifications = notificationsData != null
          ? notificationsData.map((json) => AppNotification.fromJson(json)).toList()
          : <AppNotification>[];
      
      return ApiResponse(
        success: true,
        data: notifications,
      );
    }

    return ApiResponse(
      success: false,
      message: response.message ?? 'Failed to fetch notifications',
      data: [],
    );
  }

  /// Get unread notification count
  Future<ApiResponse<int>> getUnreadNotificationCount() async {
    final response = await get<Map<String, dynamic>>(
      '/notifications/unread-count',
      requireAuth: true,
    );

    if (response.success && response.data != null) {
      final count = response.data!['count'] as int? ?? 0;
      return ApiResponse(success: true, data: count);
    }

    return ApiResponse(success: false, data: 0);
  }

  /// Mark notification as read
  Future<ApiResponse<AppNotification>> markNotificationAsRead(String notificationId) async {
    return patch<AppNotification>(
      '/notifications/$notificationId/read',
      requireAuth: true,
      fromJson: AppNotification.fromJson,
    );
  }

  /// Mark all notifications as read
  Future<ApiResponse> markAllNotificationsAsRead() async {
    return patch(
      '/notifications/read-all',
      requireAuth: true,
    );
  }

  /// Get notification preferences
  Future<ApiResponse<NotificationPreferences>> getNotificationPreferences() async {
    return get<NotificationPreferences>(
      '/notifications/preferences',
      requireAuth: true,
      fromJson: NotificationPreferences.fromJson,
    );
  }

  /// Update notification preferences
  Future<ApiResponse<NotificationPreferences>> updateNotificationPreferences({
    bool? jobTips,
    bool? profileImprovements,
    bool? accountAlerts,
    bool? promotions,
  }) async {
    final body = <String, dynamic>{};
    if (jobTips != null) body['job_tips'] = jobTips;
    if (profileImprovements != null) body['profile_improvements'] = profileImprovements;
    if (accountAlerts != null) body['account_alerts'] = accountAlerts;
    if (promotions != null) body['promotions'] = promotions;

    return patch<NotificationPreferences>(
      '/notifications/preferences',
      body: body,
      requireAuth: true,
      fromJson: NotificationPreferences.fromJson,
    );
  }

  /// Register push token (legacy owner-only endpoint)
  Future<ApiResponse> registerPushToken({
    required String deviceType,
    required String pushToken,
  }) async {
    return post(
      '/notifications/push-token',
      body: {
        'device_type': deviceType,
        'push_token': pushToken,
      },
      requireAuth: true,
    );
  }

  /// Register FCM device token (owner or seeker). Use after login for push notifications.
  Future<ApiResponse> registerFcmDevice({
    required String fcmToken,
    required String platform,
  }) async {
    return post(
      '/device/register',
      body: {
        'fcmToken': fcmToken,
        'platform': platform,
      },
      requireAuth: true,
    );
  }

  /// Unregister FCM device (e.g. on logout). Optionally pass current fcmToken.
  Future<ApiResponse> unregisterFcmDevice({String? fcmToken}) async {
    return post(
      '/device/unregister',
      body: fcmToken != null ? {'fcmToken': fcmToken} : null,
      requireAuth: true,
    );
  }

  /// Send a test push notification to the current user's device(s). For debugging FCM.
  Future<ApiResponse> sendTestPush() async {
    return post(
      '/device/test-push',
      requireAuth: true,
    );
  }

  // ============== SUPPORT ==============

  /// Create a support ticket
  Future<ApiResponse> createSupportTicket({
    required String issueType,
    String? description,
    String? appVersion,
    String? deviceInfo,
  }) async {
    return post(
      '/support/ticket',
      body: {
        'issue_type': issueType,
        'description': description,
        'app_version': appVersion,
        'device_info': deviceInfo,
      },
      requireAuth: true,
    );
  }

  /// Get support configuration (phone, WhatsApp)
  Future<ApiResponse<Map<String, dynamic>>> getSupportConfig() async {
    return get<Map<String, dynamic>>(
      '/support/config',
      requireAuth: true,
    );
  }

  // ============== SEEKER ENDPOINTS ==============

  /// Verify OTP as a job seeker (role='seeker')
  Future<ApiResponse<SeekerAuthResult>> verifySeekerOtp(
    String phoneNumber,
    String otp, {
    String countryCode = '+91',
  }) async {
    try {
      final headers = await _getHeaders();
      final httpResponse = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/auth/verify-otp'),
            headers: headers,
            body: json.encode({
              'phoneNumber': phoneNumber,
              'otp': otp,
              'countryCode': countryCode,
              'role': 'seeker',
            }),
          )
          .timeout(ApiConfig.connectionTimeout);

      final Map<String, dynamic> responseBody;
      try {
        responseBody = json.decode(httpResponse.body);
      } catch (e) {
        return ApiResponse.error('Invalid response from server', errorCode: 'PARSE_ERROR');
      }

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        // New API: role=seeker returns seeker JWT + profile directly.
        if (responseBody['seeker'] != null) {
          final result = SeekerAuthResult.fromJson(responseBody);
          await _authService.saveTokens(result.accessToken, result.refreshToken);
          await _authService.saveSeekerData(result.seeker);
          return ApiResponse(success: true, data: result, message: responseBody['message']);
        }

        // Legacy API: salon JWT from unified login → exchange for seeker JWT.
        final unified = AuthResult.fromJson(responseBody);
        await _authService.saveTokens(unified.accessToken, unified.refreshToken);
        await _authService.saveSalonData(unified.salon);

        final switchRes = await switchToSeeker();
        if (switchRes.success && switchRes.data != null) {
          return ApiResponse(
            success: true,
            data: switchRes.data,
            message: responseBody['message'],
          );
        }
        return ApiResponse.error(
          switchRes.message ?? 'Failed to start seeker session',
        );
      } else {
        return ApiResponse(
          success: false,
          message: responseBody['message'] ?? 'Verification failed',
          attemptsRemaining: responseBody['attemptsRemaining'],
        );
      }
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Get seeker profile
  Future<ApiResponse<SeekerProfile>> getSeekerProfile() async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/seeker/profile'), headers: headers)
          .timeout(ApiConfig.connectionTimeout);

      final responseBody = json.decode(httpResponse.body);
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final seekerData = responseBody['seeker'] as Map<String, dynamic>?;
        if (seekerData != null) {
          final profile = SeekerProfile.fromJson(seekerData);
          await _authService.saveSeekerData(profile);
          return ApiResponse(success: true, data: profile);
        }
        return ApiResponse.error('No seeker data');
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load profile');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  /// Create / update seeker profile
  Future<ApiResponse<SeekerProfile>> updateSeekerProfile(Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/seeker/profile'),
            headers: headers,
            body: json.encode(data),
          )
          .timeout(ApiConfig.connectionTimeout);

      final responseBody = json.decode(httpResponse.body);
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final seekerData = responseBody['seeker'] as Map<String, dynamic>?;
        if (seekerData != null) {
          final profile = SeekerProfile.fromJson(seekerData);
          await _authService.saveSeekerData(profile);
          return ApiResponse(success: true, data: profile, message: responseBody['message']);
        }
        return ApiResponse.error('No seeker data in response');
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to update profile');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  /// Patch seeker profile (partial update)
  Future<ApiResponse<SeekerProfile>> patchSeekerProfile(Map<String, dynamic> data) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .patch(
            Uri.parse('${ApiConfig.baseUrl}/seeker/profile'),
            headers: headers,
            body: json.encode(data),
          )
          .timeout(ApiConfig.connectionTimeout);

      final responseBody = json.decode(httpResponse.body);
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final seekerData = responseBody['seeker'] as Map<String, dynamic>?;
        if (seekerData != null) {
          final profile = SeekerProfile.fromJson(seekerData);
          await _authService.saveSeekerData(profile);
          return ApiResponse(success: true, data: profile, message: responseBody['message']);
        }
        return ApiResponse.error('No seeker data in response');
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to update profile');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  /// Get seeker profile completion
  Future<ApiResponse<Map<String, dynamic>>> getSeekerCompletion() async {
    return get<Map<String, dynamic>>('/seeker/completion', requireAuth: true);
  }

  /// Get job feed for seekers
  Future<ApiResponse<List<SeekerJobItem>>> getSeekerJobs({
    String? city,
    String? role,
    bool browseAll = false,
    int limit = 20,
    int offset = 0,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final queryParams = <String, String>{
        'limit': limit.toString(),
        'offset': offset.toString(),
      };
      if (browseAll) queryParams['browseAll'] = 'true';
      if (city != null && city.isNotEmpty) queryParams['city'] = city;
      if (role != null && role.isNotEmpty) queryParams['role'] = role;

      final uri = Uri.parse('${ApiConfig.baseUrl}/seeker/jobs').replace(queryParameters: queryParams);
      final httpResponse = await http.get(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final jobsList = responseBody['jobs'] as List<dynamic>? ?? [];
        final jobs = jobsList.map((j) => SeekerJobItem.fromJson(j as Map<String, dynamic>)).toList();
        return ApiResponse(success: true, data: jobs, message: '${jobs.length} jobs found');
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load jobs');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  /// Apply to a job - returns application payload when successful.
  Future<ApiResponse<Map<String, dynamic>>> applyToJob(String jobId) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final uri = Uri.parse('${ApiConfig.baseUrl}/seeker/apply');
      final httpResponse = await http
          .post(uri, headers: headers, body: json.encode({'jobId': jobId}))
          .timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body) as Map<String, dynamic>;
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final app = responseBody['application'];
        return ApiResponse(
          success: true,
          data: app is Map ? Map<String, dynamic>.from(app) : null,
          message: responseBody['message']?.toString(),
        );
      }
      return ApiResponse.error(responseBody['message']?.toString() ?? 'Failed to apply');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  /// Get seeker's applications
  Future<ApiResponse<List<Map<String, dynamic>>>> getSeekerApplications({int limit = 20, int offset = 0}) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final uri = Uri.parse('${ApiConfig.baseUrl}/seeker/applications')
          .replace(queryParameters: {'limit': limit.toString(), 'offset': offset.toString()});
      final httpResponse = await http.get(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final apps = (responseBody['applications'] as List<dynamic>? ?? [])
            .map((a) => Map<String, dynamic>.from(a as Map))
            .toList();
        return ApiResponse(success: true, data: apps);
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load applications');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  /// Update seeker preferences
  Future<ApiResponse> updateSeekerPreferences(Map<String, dynamic> data) async {
    return patch('/seeker/preferences', body: data, requireAuth: true);
  }

  /// Public job details (description/skills/etc.) - used as a fallback to
  /// hydrate a "thin" job map (e.g. from an older applications payload).
  /// Only works while the job is still active; safe to ignore failures.
  Future<ApiResponse<Map<String, dynamic>>> getPublicJobDetails(String jobId) async {
    try {
      final uri = Uri.parse('${ApiConfig.baseUrl}/jobs/public/$jobId');
      final httpResponse = await http.get(uri).timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final job = responseBody['job'];
        return ApiResponse(
          success: true,
          data: job is Map ? Map<String, dynamic>.from(job) : null,
        );
      }
      return ApiResponse.error(responseBody['message']?.toString() ?? 'Failed to load job');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}');
    }
  }

  // ============== OWNER CANDIDATE MANAGEMENT ==============

  /// List chat threads (applications) for the logged-in owner or seeker.
  Future<ApiResponse<List<Map<String, dynamic>>>> getChatThreads() async {
    Future<ApiResponse<List<Map<String, dynamic>>>> once() async {
      final headers = await _getHeaders(requireAuth: true);
      final uri = Uri.parse('${ApiConfig.baseUrl}/chat/threads');
      final httpResponse = await http.get(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      Map<String, dynamic> responseBody = {};
      try {
        final decoded = json.decode(httpResponse.body);
        if (decoded is Map<String, dynamic>) {
          responseBody = decoded;
        }
      } catch (_) {
        return ApiResponse.error(
          'Could not read chat response (${httpResponse.statusCode})',
          errorCode: 'CHAT_PARSE_ERROR',
        );
      }
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final threads = (responseBody['threads'] as List<dynamic>? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        return ApiResponse(success: true, data: threads);
      }
      if (httpResponse.statusCode == 401) {
        return ApiResponse.error(
          responseBody['message'] ?? 'Please log in again to open chat',
          errorCode: 'UNAUTHORIZED',
        );
      }
      return ApiResponse.error(
        responseBody['message'] ?? 'Failed to load conversations',
        errorCode: 'CHAT_ERROR',
      );
    }

    try {
      var result = await once();
      // One automatic retry for transient network / 5xx style failures.
      if (!result.success &&
          result.errorCode != 'UNAUTHORIZED' &&
          result.errorCode != 'CHAT_PARSE_ERROR') {
        await Future<void>.delayed(const Duration(milliseconds: 600));
        result = await once();
      }
      return result;
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } on TimeoutException {
      return ApiResponse.error('Chat is taking too long - pull to refresh', errorCode: 'TIMEOUT');
    } catch (e) {
      return ApiResponse.error('Could not load chat: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Chat history for one application (oldest → newest).
  Future<ApiResponse<List<Map<String, dynamic>>>> getChatMessages(String applicationId, {int limit = 50}) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final uri = Uri.parse('${ApiConfig.baseUrl}/chat/applications/$applicationId/messages')
          .replace(queryParameters: {'limit': limit.toString()});
      final httpResponse = await http.get(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);
      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final messages = (responseBody['messages'] as List<dynamic>? ?? [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();
        return ApiResponse(success: true, data: messages);
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load messages');
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Browse all job seekers on the platform (owner talent search).
  Future<ApiResponse<Map<String, dynamic>>> getOwnerAllSeekers({
    String? jobRole,
    String? location,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final queryParams = <String, String>{
        'limit': limit.toString(),
        'offset': offset.toString(),
      };
      if (jobRole != null && jobRole.isNotEmpty) queryParams['jobRole'] = jobRole;
      if (location != null && location.isNotEmpty) queryParams['location'] = location;

      final uri = Uri.parse('${ApiConfig.baseUrl}/owner/seekers')
          .replace(queryParameters: queryParams);
      final httpResponse = await http.get(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        return ApiResponse(success: true, data: Map<String, dynamic>.from(responseBody));
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load candidates');
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Single seeker public profile for salon owners (reels / explore).
  Future<ApiResponse<Map<String, dynamic>>> getOwnerSeekerById(String seekerId) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .get(Uri.parse('${ApiConfig.baseUrl}/owner/seekers/$seekerId'), headers: headers)
          .timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        final seeker = responseBody['seeker'];
        if (seeker is Map) {
          return ApiResponse(success: true, data: Map<String, dynamic>.from(seeker));
        }
        return ApiResponse.error('Seeker not found');
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load profile');
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// All applicants across the owner's jobs (optional job role / city filters).
  Future<ApiResponse<Map<String, dynamic>>> getOwnerAllApplications({
    String? jobRole,
    String? location,
    String? status,
    int limit = 100,
    int offset = 0,
  }) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final queryParams = <String, String>{
        'limit': limit.clamp(1, 500).toString(),
        'offset': offset.toString(),
      };
      if (jobRole != null && jobRole.isNotEmpty) queryParams['jobRole'] = jobRole;
      if (location != null && location.isNotEmpty) queryParams['location'] = location;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;

      final uri = Uri.parse('${ApiConfig.baseUrl}/owner/applications')
          .replace(queryParameters: queryParams);
      final httpResponse = await http.get(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        return ApiResponse(success: true, data: Map<String, dynamic>.from(responseBody));
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load applicants');
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Pages through owner applications until exhausted (or [maxPages] reached).
  Future<List<Map<String, dynamic>>> fetchAllOwnerApplications({
    String? jobRole,
    String? location,
    String? status,
    int pageSize = 200,
    int maxPages = 10,
  }) async {
    final all = <Map<String, dynamic>>[];
    var offset = 0;
    final size = pageSize.clamp(1, 500);
    for (var page = 0; page < maxPages; page++) {
      final res = await getOwnerAllApplications(
        jobRole: jobRole,
        location: location,
        status: status,
        limit: size,
        offset: offset,
      );
      if (!res.success || res.data == null) break;
      final apps = (res.data!['applications'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      all.addAll(apps);
      if (apps.length < size) break;
      offset += size;
    }
    return all;
  }

  /// Get candidates (applications) for a specific job owned by the salon owner
  Future<ApiResponse<Map<String, dynamic>>> getJobCandidates(String jobId, {String? status, int limit = 50, int offset = 0}) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final queryParams = <String, String>{
        'limit': limit.clamp(1, 500).toString(),
        'offset': offset.toString(),
      };
      if (status != null && status.isNotEmpty) {
        queryParams['status'] = status;
      }

      final uri = Uri.parse('${ApiConfig.baseUrl}/owner/jobs/$jobId/applications')
          .replace(queryParameters: queryParams);
      final httpResponse = await http.get(uri, headers: headers).timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        return ApiResponse(success: true, data: Map<String, dynamic>.from(responseBody));
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to load candidates');
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Pages through candidates for a job until exhausted.
  Future<Map<String, dynamic>?> fetchAllJobCandidates(String jobId, {String? status}) async {
    Map<String, dynamic>? jobInfo;
    final all = <Map<String, dynamic>>[];
    var offset = 0;
    const size = 200;
    for (var page = 0; page < 10; page++) {
      final res = await getJobCandidates(jobId, status: status, limit: size, offset: offset);
      if (!res.success || res.data == null) {
        if (all.isEmpty) return null;
        break;
      }
      if (jobInfo == null && res.data!['job'] is Map) {
        jobInfo = Map<String, dynamic>.from(res.data!['job'] as Map);
      }
      final apps = (res.data!['applications'] as List<dynamic>? ?? [])
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
      all.addAll(apps);
      if (apps.length < size) break;
      offset += size;
    }
    return {
      'job': jobInfo,
      'applications': all,
    };
  }

  /// Update candidate application status
  Future<ApiResponse<Map<String, dynamic>>> updateCandidateStatus(String applicationId, String status) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .patch(
            Uri.parse('${ApiConfig.baseUrl}/owner/applications/$applicationId/status'),
            headers: headers,
            body: json.encode({'status': status}),
          )
          .timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        return ApiResponse(success: true, data: Map<String, dynamic>.from(responseBody), message: responseBody['message']);
      }
      return ApiResponse.error(responseBody['message'] ?? 'Failed to update status');
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  // ============== INTERVIEW SCHEDULING ==============

  /// Schedule interview for a shortlisted candidate
  Future<ApiResponse<Map<String, dynamic>>> scheduleInterview(
    String applicationId, {
    required String interviewAt,
    String? mode,
    String? notes,
  }) async {
    return post<Map<String, dynamic>>(
      '/owner/applications/$applicationId/schedule-interview',
      body: {
        'interviewAt': interviewAt,
        if (mode != null) 'mode': mode,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
      requireAuth: true,
    );
  }

  /// Reschedule an existing interview
  Future<ApiResponse<Map<String, dynamic>>> rescheduleInterview(
    String applicationId, {
    required String interviewAt,
    String? mode,
    String? notes,
  }) async {
    return patch<Map<String, dynamic>>(
      '/owner/applications/$applicationId/reschedule-interview',
      body: {
        'interviewAt': interviewAt,
        if (mode != null) 'mode': mode,
        if (notes != null && notes.isNotEmpty) 'notes': notes,
      },
      requireAuth: true,
    );
  }

  /// Mark interview as completed
  Future<ApiResponse<Map<String, dynamic>>> completeInterview(String applicationId) async {
    return patch<Map<String, dynamic>>(
      '/owner/applications/$applicationId/complete-interview',
      requireAuth: true,
    );
  }

  // ============== CALL MASKING ==============

  /// Initiate a masked call to a candidate
  /// Only works for shortlisted/interview candidates.
  /// Rate limited to 3 calls/candidate/day.
  /// Seeker initiates a masked call to the salon owner for their application.
  /// Neither party sees the other's real number (routed via the proxy number).
  Future<ApiResponse<Map<String, dynamic>>> initiateSeekerSecureCall(String applicationId) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/calls/seeker/initiate/$applicationId'),
            headers: headers,
          )
          .timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        return ApiResponse(
          success: true,
          data: Map<String, dynamic>.from(responseBody),
          message: responseBody['message'],
        );
      }
      return ApiResponse.error(
        responseBody['message'] ?? 'Failed to initiate call',
        errorCode: responseBody['error']?['code'] ?? 'CALL_ERROR',
      );
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  Future<ApiResponse<Map<String, dynamic>>> initiateSecureCall(String applicationId) async {
    try {
      final headers = await _getHeaders(requireAuth: true);
      final httpResponse = await http
          .post(
            Uri.parse('${ApiConfig.baseUrl}/calls/initiate/$applicationId'),
            headers: headers,
          )
          .timeout(ApiConfig.connectionTimeout);
      final responseBody = json.decode(httpResponse.body);

      if (httpResponse.statusCode >= 200 && httpResponse.statusCode < 300) {
        return ApiResponse(
          success: true,
          data: Map<String, dynamic>.from(responseBody),
          message: responseBody['message'],
        );
      }
      return ApiResponse.error(
        responseBody['message'] ?? 'Failed to initiate call',
        errorCode: responseBody['error']?['code'] ?? 'CALL_ERROR',
      );
    } on SocketException {
      return ApiResponse.error('No internet connection', errorCode: 'NETWORK_ERROR');
    } catch (e) {
      return ApiResponse.error('Something went wrong: ${e.toString()}', errorCode: 'UNKNOWN_ERROR');
    }
  }

  /// Opens the native dialer with the masked Twilio proxy number from a call-initiate response.
  /// Returns true if the dialer was opened.
  static Future<bool> openMaskedCallDialer(Map<String, dynamic>? callResponse) async {
    if (callResponse == null) return false;
    final proxy = (callResponse['proxyNumber'] ?? callResponse['proxy_number'])?.toString().trim();
    if (proxy == null || proxy.isEmpty) return false;
    final uri = Uri.parse(proxy.startsWith('tel:') ? proxy : 'tel:$proxy');
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      return false;
    }
  }

  // ============== HEALTH CHECK ==============

  /// Check API health
  Future<ApiResponse> healthCheck() async {
    return get('/health');
  }
}

// ============== DATA MODELS ==============

/// Auth result from verify-otp
class AuthResult {
  final bool isNewUser;
  final bool ownerExists;
  final bool seekerExists;
  final String accessToken;
  final String refreshToken;
  final String expiresIn;
  final SalonProfile salon;

  AuthResult({
    required this.isNewUser,
    this.ownerExists = false,
    this.seekerExists = false,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.salon,
  });

  factory AuthResult.fromJson(Map<String, dynamic> json) {
    return AuthResult(
      isNewUser: json['isNewUser'] ?? false,
      ownerExists: json['ownerExists'] ?? false,
      seekerExists: json['seekerExists'] ?? false,
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      expiresIn: json['expiresIn'] ?? '7d',
      salon: SalonProfile.fromJson(json['salon'] ?? {}),
    );
  }
}

/// Uploaded salon image (from `GET /salon/me` → `media` array).
class SalonMediaItem {
  final String id;
  final String mediaType;
  final String mediaUrl;
  final String? thumbnailUrl;
  final bool isPrimary;
  final int displayOrder;

  SalonMediaItem({
    required this.id,
    required this.mediaType,
    required this.mediaUrl,
    this.thumbnailUrl,
    this.isPrimary = false,
    this.displayOrder = 0,
  });

  factory SalonMediaItem.fromJson(Map<String, dynamic> json) {
    return SalonMediaItem(
      id: json['id']?.toString() ?? '',
      mediaType: json['mediaType']?.toString() ?? json['media_type']?.toString() ?? 'photo',
      mediaUrl: json['mediaUrl']?.toString() ?? json['media_url']?.toString() ?? '',
      thumbnailUrl: json['thumbnailUrl']?.toString() ?? json['thumbnail_url']?.toString(),
      isPrimary: json['isPrimary'] == true || json['is_primary'] == true,
      displayOrder: (json['displayOrder'] ?? json['display_order'] ?? 0) is int
          ? (json['displayOrder'] ?? json['display_order']) as int
          : int.tryParse('${json['displayOrder'] ?? json['display_order'] ?? 0}') ?? 0,
    );
  }

  bool get isImage => mediaType == 'photo' || mediaType == 'logo';
  bool get isVideo => mediaType == 'video';
}

/// KYC / business document row from `GET /salon/me` → `verificationDocs`.
class SalonVerificationDoc {
  final String id;
  final String docType;
  final String? docLast4;
  final String status;
  final String? rejectionReason;
  final DateTime? createdAt;
  final DateTime? reviewedAt;
  final String? docFileUrl;

  SalonVerificationDoc({
    required this.id,
    required this.docType,
    this.docLast4,
    required this.status,
    this.rejectionReason,
    this.createdAt,
    this.reviewedAt,
    this.docFileUrl,
  });

  factory SalonVerificationDoc.fromJson(Map<String, dynamic> json) {
    return SalonVerificationDoc(
      id: json['id']?.toString() ?? '',
      docType: json['docType']?.toString() ?? json['doc_type']?.toString() ?? 'other',
      docLast4: json['docLast4']?.toString() ?? json['doc_last_4']?.toString(),
      status: json['status']?.toString() ?? json['verification_status']?.toString() ?? 'pending',
      rejectionReason: json['rejectionReason']?.toString() ?? json['rejection_reason']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : (json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null),
      reviewedAt: json['reviewedAt'] != null
          ? DateTime.tryParse(json['reviewedAt'].toString())
          : (json['reviewed_at'] != null ? DateTime.tryParse(json['reviewed_at'].toString()) : null),
      docFileUrl: json['docFileUrl']?.toString() ?? json['doc_file_url']?.toString(),
    );
  }
}

/// Salon profile data
class SalonProfile {
  final String id;
  final String phoneNumber;
  final String? countryCode;
  final String? salonName;
  final String? ownerName;
  final String? city;
  final String? area;
  final String? fullAddress;
  final double? latitude;
  final double? longitude;
  final String verificationStatus;
  final int profileCompletionPercent;
  final bool isProfileComplete;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final List<SalonMediaItem> media;
  final List<SalonVerificationDoc> verificationDocs;

  SalonProfile({
    required this.id,
    required this.phoneNumber,
    this.countryCode,
    this.salonName,
    this.ownerName,
    this.city,
    this.area,
    this.fullAddress,
    this.latitude,
    this.longitude,
    this.verificationStatus = 'unverified',
    this.profileCompletionPercent = 0,
    this.isProfileComplete = false,
    this.createdAt,
    this.updatedAt,
    this.media = const [],
    this.verificationDocs = const [],
  });

  bool get isSalonVerified => verificationStatus == 'verified';

  /// Primary salon photo/logo for header avatar (primary image, else first image).
  String? get displayAvatarUrl {
    SalonMediaItem? chosen;
    for (final x in media) {
      if (x.isImage && x.isPrimary && x.mediaUrl.trim().isNotEmpty) {
        chosen = x;
        break;
      }
    }
    chosen ??= () {
      for (final x in media) {
        if (x.isImage && x.mediaUrl.trim().isNotEmpty) return x;
      }
      return null;
    }();
    if (chosen == null) return null;
    final thumb = chosen.thumbnailUrl?.trim();
    if (thumb != null && thumb.isNotEmpty) return thumb;
    return chosen.mediaUrl.trim();
  }

  factory SalonProfile.fromJson(Map<String, dynamic> json) {
    final mediaList = (json['media'] as List<dynamic>?)
            ?.map((e) => SalonMediaItem.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    final docsList = (json['verificationDocs'] as List<dynamic>?)
            ?.map((e) => SalonVerificationDoc.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [];
    return SalonProfile(
      id: json['id'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      countryCode: json['countryCode'],
      salonName: json['salonName'],
      ownerName: json['ownerName'],
      city: json['city'],
      area: json['area'],
      fullAddress: json['fullAddress'],
      latitude: json['latitude']?.toDouble(),
      longitude: json['longitude']?.toDouble(),
      verificationStatus: json['verificationStatus'] ?? 'unverified',
      profileCompletionPercent: json['profileCompletionPercent'] ?? 0,
      isProfileComplete: json['isProfileComplete'] ?? false,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
      media: mediaList,
      verificationDocs: docsList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'countryCode': countryCode,
      'salonName': salonName,
      'ownerName': ownerName,
      'city': city,
      'area': area,
      'fullAddress': fullAddress,
      'latitude': latitude,
      'longitude': longitude,
      'verificationStatus': verificationStatus,
      'profileCompletionPercent': profileCompletionPercent,
      'isProfileComplete': isProfileComplete,
    };
  }
}

/// Profile completion status
class ProfileCompletion {
  final int completionPercent;
  final bool isComplete;
  final List<String> missing; // Missing field keys
  final String upsellStage; // 'early' | 'activation' | 'trust' | 'ready'
  
  // Legacy fields (for backward compatibility)
  final Map<String, bool> fields;
  final List<NextStep> nextSteps;

  ProfileCompletion({
    required this.completionPercent,
    required this.isComplete,
    required this.missing,
    required this.upsellStage,
    this.fields = const {},
    this.nextSteps = const [],
  });

  factory ProfileCompletion.fromJson(Map<String, dynamic> json) {
    final fieldsMap = <String, bool>{};
    if (json['fields'] != null) {
      (json['fields'] as Map<String, dynamic>).forEach((key, value) {
        fieldsMap[key] = value == true;
      });
    }

    return ProfileCompletion(
      completionPercent: json['completionPercent'] ?? 0,
      isComplete: json['isComplete'] ?? false,
      missing: (json['missing'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      upsellStage: json['upsellStage'] ?? 'early',
      fields: fieldsMap,
      nextSteps: (json['nextSteps'] as List<dynamic>?)
              ?.map((e) => NextStep.fromJson(e))
              .toList() ??
          [],
    );
  }
}

/// Next step suggestion
class NextStep {
  final String field;
  final String label;

  NextStep({required this.field, required this.label});

  factory NextStep.fromJson(Map<String, dynamic> json) {
    return NextStep(
      field: json['field'] ?? '',
      label: json['label'] ?? '',
    );
  }
}

/// Presigned URL for S3 upload
class PresignedUrl {
  final String uploadUrl;
  final String fileUrl;
  final String fileKey;
  final int expiresIn;
  final String method;
  final String contentType;

  PresignedUrl({
    required this.uploadUrl,
    required this.fileUrl,
    required this.fileKey,
    required this.expiresIn,
    required this.method,
    required this.contentType,
  });

  factory PresignedUrl.fromJson(Map<String, dynamic> json) {
    return PresignedUrl(
      uploadUrl: json['uploadUrl'] ?? '',
      fileUrl: json['fileUrl'] ?? '',
      fileKey: json['fileKey'] ?? '',
      expiresIn: json['expiresIn'] ?? 3600,
      method: json['method'] ?? 'PUT',
      contentType: json['contentType'] ?? 'application/octet-stream',
    );
  }
}

/// Job data model
class Job {
  final String id;
  final String salonId;
  final String jobRole;
  final String? otherCategory;
  final String? customRoleName;
  final List<String> skills;
  final String location;
  final int numberOfStaff;
  final double salaryMin;
  final double salaryMax;
  final String workType;
  final String experience;
  final String? accommodation;
  final String? preferredGender;
  final String status;
  final bool isFeatured;
  final int viewsCount;
  final int applicationsCount;
  final String? description;
  final String? shiftType;
  final List<String> weeklyOff;
  final List<String> facilities;
  final int completionPercent;
  final int vacancyCount;
  final int totalApplications;
  final int shortlistedCount;
  final int interviewCount;
  final int hiredCount;
  final DateTime? expiresAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Job({
    required this.id,
    required this.salonId,
    required this.jobRole,
    this.otherCategory,
    this.customRoleName,
    this.skills = const [],
    required this.location,
    this.numberOfStaff = 1,
    required this.salaryMin,
    required this.salaryMax,
    required this.workType,
    required this.experience,
    this.accommodation,
    this.preferredGender,
    this.status = 'active',
    this.isFeatured = false,
    this.viewsCount = 0,
    this.applicationsCount = 0,
    this.description,
    this.shiftType,
    this.weeklyOff = const [],
    this.facilities = const [],
    this.completionPercent = 40,
    this.vacancyCount = 1,
    this.totalApplications = 0,
    this.shortlistedCount = 0,
    this.interviewCount = 0,
    this.hiredCount = 0,
    this.expiresAt,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Parses a job from either a raw job map or API envelopes `{ job: {...} }` / `{ data: {...} }`.
  factory Job.fromApiEnvelope(Map<String, dynamic> json) {
    final nested = json['job'];
    if (nested is Map<String, dynamic>) {
      return Job.fromJson(nested);
    }
    final data = json['data'];
    if (data is Map<String, dynamic>) {
      return Job.fromJson(data);
    }
    return Job.fromJson(json);
  }

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] ?? '',
      salonId: json['salonId'] ?? '',
      jobRole: json['jobRole'] ?? '',
      otherCategory: json['otherCategory'],
      customRoleName: json['customRoleName'],
      skills: json['skills'] != null 
          ? List<String>.from(json['skills']) 
          : [],
      location: json['location'] ?? '',
      numberOfStaff: json['numberOfStaff'] ?? 1,
      salaryMin: (json['salaryMin'] ?? 0).toDouble(),
      salaryMax: (json['salaryMax'] ?? 0).toDouble(),
      workType: json['workType'] ?? 'full_time',
      experience: json['experience'] ?? 'fresher_ok',
      accommodation: json['accommodation'],
      preferredGender: json['preferredGender'],
      status: json['status'] ?? 'active',
      isFeatured: json['isFeatured'] ?? false,
      viewsCount: json['viewsCount'] ?? 0,
      applicationsCount: json['applicationsCount'] ?? 0,
      description: json['description'],
      shiftType: json['shiftType'],
      weeklyOff: json['weeklyOff'] != null 
          ? List<String>.from(json['weeklyOff']) 
          : [],
      facilities: json['facilities'] != null 
          ? List<String>.from(json['facilities']) 
          : [],
      completionPercent: json['completionPercent'] ?? 40,
      vacancyCount: json['vacancyCount'] ?? json['numberOfStaff'] ?? 1,
      totalApplications: json['totalApplications'] ?? json['applicationsCount'] ?? 0,
      shortlistedCount: json['shortlistedCount'] ?? 0,
      interviewCount: json['interviewCount'] ?? 0,
      hiredCount: json['hiredCount'] ?? 0,
      expiresAt: json['expiresAt'] != null 
          ? DateTime.parse(json['expiresAt']) 
          : null,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : DateTime.now(),
      updatedAt: json['updatedAt'] != null 
          ? DateTime.parse(json['updatedAt']) 
          : DateTime.now(),
    );
  }

  String get displayRole {
    if (customRoleName != null && customRoleName!.isNotEmpty) {
      return customRoleName!;
    }
    final id = JobTaxonomyCatalog.effectiveCategoryId(
      jobRole: jobRole,
      skills: skills,
    );
    return id.isNotEmpty ? id : jobRole;
  }
}

/// Notification Model (renamed to avoid conflict with Flutter's Notification)
class AppNotification {
  final String id;
  final String salonId;
  final String type;
  final String title;
  final String message;
  final String? deepLink;
  final bool isRead;
  final DateTime createdAt;

  AppNotification({
    required this.id,
    required this.salonId,
    required this.type,
    required this.title,
    required this.message,
    this.deepLink,
    required this.isRead,
    required this.createdAt,
  });

  factory AppNotification.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map ? json['data'] as Map<String, dynamic> : null;
    return AppNotification(
      id: json['id'] ?? '',
      salonId: json['salon_id'] ?? json['user_id'] ?? '',
      type: json['type'] ?? '',
      title: json['title'] ?? '',
      message: json['message'] ?? json['body'] ?? '',
      deepLink: json['deep_link'] ?? data?['deepLink'],
      isRead: json['is_read'] ?? false,
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'])
          : DateTime.now(),
    );
  }
}

/// Notification Preferences Model
class NotificationPreferences {
  final String salonId;
  final bool hiringUpdates;
  final bool jobTips;
  final bool profileImprovements;
  final bool accountAlerts;
  final bool promotions;
  final DateTime updatedAt;

  NotificationPreferences({
    required this.salonId,
    required this.hiringUpdates,
    required this.jobTips,
    required this.profileImprovements,
    required this.accountAlerts,
    required this.promotions,
    required this.updatedAt,
  });

  factory NotificationPreferences.fromJson(Map<String, dynamic> json) {
    return NotificationPreferences(
      salonId: json['salon_id'] ?? '',
      hiringUpdates: json['hiring_updates'] ?? true,
      jobTips: json['job_tips'] ?? true,
      profileImprovements: json['profile_improvements'] ?? true,
      accountAlerts: json['account_alerts'] ?? true,
      promotions: json['promotions'] ?? false,
      updatedAt: json['updated_at'] != null
          ? DateTime.parse(json['updated_at'])
          : DateTime.now(),
    );
  }
}

// ============== SEEKER DATA MODELS ==============

/// Single work sample (image or short video) for a seeker portfolio.
class SeekerPortfolioItem {
  final String url;
  final String kind;

  SeekerPortfolioItem({required this.url, this.kind = 'image'});

  Map<String, dynamic> toJson() => {'url': url, 'kind': kind};
}

/// Auth result from verify-otp for seekers
class SeekerAuthResult {
  final bool isNewUser;
  final bool seekerProfileExists;
  final String accessToken;
  final String refreshToken;
  final String expiresIn;
  final SeekerProfile seeker;

  SeekerAuthResult({
    required this.isNewUser,
    required this.seekerProfileExists,
    required this.accessToken,
    required this.refreshToken,
    required this.expiresIn,
    required this.seeker,
  });

  factory SeekerAuthResult.fromJson(Map<String, dynamic> json) {
    return SeekerAuthResult(
      isNewUser: json['isNewUser'] ?? false,
      seekerProfileExists:
          json['seekerProfileExists'] ?? json['seekerExists'] ?? false,
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      expiresIn: json['expiresIn'] ?? '7d',
      seeker: SeekerProfile.fromJson(json['seeker'] ?? {}),
    );
  }
}

/// Seeker profile model
class SeekerProfile {
  final String id;
  final String phoneNumber;
  final String? fullName;
  final String? gender;
  final String? city;
  final String? preferredRole;
  final String? experience;
  final int? experienceYears;
  final double? expectedSalary;
  final double? expectedSalaryMax;
  final double? currentSalary;
  final String? maritalStatus;
  final String? email;
  final bool? hasProfessionalCourse;
  final String? professionalCourseCertificateUrl;
  final List<SeekerPortfolioItem> workPortfolioUrls;
  final List<String> skills;
  final String? profilePhotoUrl;
  final int profileCompletionPercent;
  final String? jobType;
  final List<String> preferredCities;
  final bool immediateJoin;
  final double? preferredSalary;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SeekerProfile({
    required this.id,
    required this.phoneNumber,
    this.fullName,
    this.gender,
    this.city,
    this.preferredRole,
    this.experience,
    this.experienceYears,
    this.expectedSalary,
    this.expectedSalaryMax,
    this.currentSalary,
    this.maritalStatus,
    this.email,
    this.hasProfessionalCourse,
    this.professionalCourseCertificateUrl,
    this.workPortfolioUrls = const [],
    this.skills = const [],
    this.profilePhotoUrl,
    this.profileCompletionPercent = 0,
    this.jobType,
    this.preferredCities = const [],
    this.immediateJoin = false,
    this.preferredSalary,
    this.createdAt,
    this.updatedAt,
  });

  bool get hasBasicProfile => fullName != null && city != null && preferredRole != null;

  static List<SeekerPortfolioItem> _parsePortfolio(dynamic raw) {
    if (raw is! List<dynamic>) return [];
    final out = <SeekerPortfolioItem>[];
    for (final e in raw) {
      if (e is Map) {
        final u = e['url']?.toString() ?? '';
        if (u.isEmpty) continue;
        final k = e['kind']?.toString() == 'video' ? 'video' : 'image';
        out.add(SeekerPortfolioItem(url: u, kind: k));
      } else if (e is String && e.isNotEmpty) {
        out.add(SeekerPortfolioItem(url: e));
      }
    }
    return out;
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw == null) return [];
    if (raw is String) {
      final t = raw.trim();
      if (t.isEmpty) return [];
      try {
        final decoded = json.decode(t);
        return _parseStringList(decoded);
      } catch (_) {
        return t
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();
      }
    }
    if (raw is! List) return [];
    return raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
  }

  factory SeekerProfile.fromJson(Map<String, dynamic> json) {
    return SeekerProfile(
      id: json['id'] ?? '',
      phoneNumber: json['phoneNumber'] ?? '',
      fullName: json['fullName'],
      gender: json['gender'],
      city: json['city'],
      preferredRole: json['preferredRole'],
      experience: json['experience'],
      experienceYears: json['experienceYears'] is int ? json['experienceYears'] as int : int.tryParse(json['experienceYears']?.toString() ?? ''),
      expectedSalary: json['expectedSalary'] != null ? (json['expectedSalary'] as num).toDouble() : null,
      expectedSalaryMax: json['expectedSalaryMax'] != null ? (json['expectedSalaryMax'] as num).toDouble() : null,
      currentSalary: json['currentSalary'] != null ? (json['currentSalary'] as num).toDouble() : null,
      maritalStatus: json['maritalStatus'],
      email: json['email'],
      hasProfessionalCourse: json['hasProfessionalCourse'] is bool ? json['hasProfessionalCourse'] as bool : null,
      professionalCourseCertificateUrl: json['professionalCourseCertificateUrl'],
      workPortfolioUrls: _parsePortfolio(json['workPortfolioUrls']),
      skills: _parseStringList(json['skills']),
      profilePhotoUrl: json['profilePhotoUrl'],
      profileCompletionPercent: json['profileCompletionPercent'] ?? 0,
      jobType: json['jobType'],
      preferredCities: _parseStringList(json['preferredCities']),
      immediateJoin: json['immediateJoin'] is bool ? json['immediateJoin'] as bool : false,
      preferredSalary: json['preferredSalary'] != null ? (json['preferredSalary'] as num).toDouble() : null,
      createdAt: json['createdAt'] != null ? DateTime.parse(json['createdAt']) : null,
      updatedAt: json['updatedAt'] != null ? DateTime.parse(json['updatedAt']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phoneNumber': phoneNumber,
      'fullName': fullName,
      'gender': gender,
      'city': city,
      'preferredRole': preferredRole,
      'experience': experience,
      'experienceYears': experienceYears,
      'expectedSalary': expectedSalary,
      'expectedSalaryMax': expectedSalaryMax,
      'currentSalary': currentSalary,
      'maritalStatus': maritalStatus,
      'email': email,
      'hasProfessionalCourse': hasProfessionalCourse,
      'professionalCourseCertificateUrl': professionalCourseCertificateUrl,
      'workPortfolioUrls': workPortfolioUrls.map((e) => e.toJson()).toList(),
      'skills': skills,
      'profilePhotoUrl': profilePhotoUrl,
      'profileCompletionPercent': profileCompletionPercent,
      'jobType': jobType,
      'preferredCities': preferredCities,
      'immediateJoin': immediateJoin,
      'preferredSalary': preferredSalary,
    };
  }
}

/// Job item as seen by a seeker (includes hasApplied flag + salon name)
class SeekerJobItem {
  final String id;
  final String jobRole;
  final String? customRoleName;
  final String location;
  final double salaryMin;
  final double salaryMax;
  final String workType;
  final String experience;
  final String? salonName;
  final String? salonPhone;
  final String? description;
  final String status;
  final bool hasApplied;
  /// Pipeline status for this seeker's application on the job (null if not applied).
  final String? applicationStatus;
  final String? applicationId;
  final DateTime createdAt;
  /// Public salon / workspace photos (from `GET /seeker/jobs`).
  final List<String> salonPhotoUrls;
  final String salonVerificationStatus;
  final List<String> skills;
  final String? shiftType;
  final List<String> weeklyOff;
  final List<String> facilities;
  final int? numberOfStaff;
  final String? accommodation;

  SeekerJobItem({
    required this.id,
    required this.jobRole,
    this.customRoleName,
    required this.location,
    required this.salaryMin,
    required this.salaryMax,
    required this.workType,
    required this.experience,
    this.salonName,
    this.salonPhone,
    this.description,
    this.status = 'active',
    this.hasApplied = false,
    this.applicationStatus,
    this.applicationId,
    required this.createdAt,
    this.salonPhotoUrls = const [],
    this.salonVerificationStatus = 'unverified',
    this.skills = const [],
    this.shiftType,
    this.weeklyOff = const [],
    this.facilities = const [],
    this.numberOfStaff,
    this.accommodation,
  });

  bool get isSalonVerified => salonVerificationStatus == 'verified';

  /// Call/Chat unlock only after employer shortlists (or later pipeline stages).
  bool get callChatUnlocked {
    final s = (applicationStatus ?? '').toLowerCase();
    return s == 'shortlisted' || s == 'interview' || s == 'hired';
  }

  String get displayRole {
    if (customRoleName != null && customRoleName!.isNotEmpty) return customRoleName!;
    return jobRole.replaceAll('_', ' ').split(' ').map((w) =>
      w.isEmpty ? '' : '${w[0].toUpperCase()}${w.substring(1).toLowerCase()}'
    ).join(' ');
  }

  String get postedAgo {
    final diff = DateTime.now().difference(createdAt);
    if (diff.inDays > 0) return '${diff.inDays}d ago';
    if (diff.inHours > 0) return '${diff.inHours}h ago';
    if (diff.inMinutes > 0) return '${diff.inMinutes}m ago';
    return 'Just now';
  }

  factory SeekerJobItem.fromJson(Map<String, dynamic> json) {
    final rawPhotos = json['salonPhotoUrls'] ?? json['salon_photo_urls'];
    List<String> photos = const [];
    if (rawPhotos is List) {
      photos = rawPhotos.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    }
    return SeekerJobItem(
      id: json['id'] ?? '',
      jobRole: json['jobRole'] ?? json['job_role'] ?? '',
      customRoleName: json['customRoleName'] ?? json['custom_role_name'],
      location: json['location'] ?? '',
      salaryMin: (json['salaryMin'] ?? json['salary_min'] ?? 0).toDouble(),
      salaryMax: (json['salaryMax'] ?? json['salary_max'] ?? 0).toDouble(),
      workType: json['workType'] ?? json['work_type'] ?? 'full_time',
      experience: json['experience'] ?? 'fresher_ok',
      salonName: json['salonName'] ?? json['salon_name'],
      salonPhone: json['salonPhone']?.toString() ?? json['salon_phone']?.toString(),
      description: json['description'],
      status: json['status'] ?? 'active',
      hasApplied: json['hasApplied'] ?? false,
      applicationStatus: json['applicationStatus']?.toString() ?? json['application_status']?.toString(),
      applicationId: json['applicationId']?.toString() ?? json['application_id']?.toString(),
      createdAt: json['createdAt'] != null
          ? DateTime.parse(json['createdAt'])
          : (json['created_at'] != null ? DateTime.parse(json['created_at']) : DateTime.now()),
      salonPhotoUrls: photos,
      salonVerificationStatus:
          json['salonVerificationStatus']?.toString() ?? json['salon_verification_status']?.toString() ?? 'unverified',
      skills: _parseStringList(json['skills']),
      shiftType: json['shiftType']?.toString() ?? json['shift_type']?.toString(),
      weeklyOff: _parseStringList(json['weeklyOff'] ?? json['weekly_off']),
      facilities: _parseStringList(json['facilities']),
      numberOfStaff: json['numberOfStaff'] is num
          ? (json['numberOfStaff'] as num).toInt()
          : (json['number_of_staff'] is num ? (json['number_of_staff'] as num).toInt() : null),
      accommodation: json['accommodation']?.toString(),
    );
  }

  static List<String> _parseStringList(dynamic raw) {
    if (raw is List) return raw.map((e) => e.toString()).where((s) => s.isNotEmpty).toList();
    if (raw is String && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is List) return decoded.map((e) => e.toString()).toList();
      } catch (_) {}
    }
    return const [];
  }
}


