import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import '../core/api/dio_client.dart';
import '../core/api/api_endpoints.dart';
import '../models/hotel_models.dart';
import 'dart:io';

class GalleryProvider with ChangeNotifier {
  final DioClient _dioClient = DioClient();

  List<Gallery> _hotelGallery = [];
  bool _isLoading = false;
  String? _error;

  List<Gallery> get hotelGallery => _hotelGallery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> fetchHotelGallery(int hotelId) async {
    _isLoading = true;
    notifyListeners();
    try {
      final response = await _dioClient.get('${ApiEndpoints.apiPrefix}/gallery/hotel/$hotelId');
      _hotelGallery = (response.data as List).map((e) => Gallery.fromJson(e)).toList();
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _error = 'Failed to load gallery';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> uploadMultipleImages(int hotelId, List<File> images, String category) async {
    _isLoading = true;
    notifyListeners();
    try {
      List<MultipartFile> multipartFiles = [];
      for (var image in images) {
        multipartFiles.add(await MultipartFile.fromFile(image.path, filename: 'gallery_${DateTime.now().millisecondsSinceEpoch}.jpg'));
      }

      FormData formData = FormData.fromMap({
        'images': multipartFiles,
        'category': category,
      });

      await _dioClient.postMultipart('${ApiEndpoints.apiPrefix}/gallery/upload/multiple/$hotelId', formData);
      await fetchHotelGallery(hotelId);
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = 'Failed to upload images';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteImage(int imageId, int hotelId) async {
    try {
      await _dioClient.delete('${ApiEndpoints.apiPrefix}/gallery/$imageId');
      _hotelGallery.removeWhere((item) => item.id == imageId);
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }
}
