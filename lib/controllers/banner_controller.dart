import 'package:flutter/foundation.dart';
import '../data/repositories/banner_repository.dart';
import '../data/models/banner_model.dart';

class BannerController extends ChangeNotifier {
  final BannerRepository _bannerRepository;

  BannerController({required BannerRepository bannerRepository})
      : _bannerRepository = bannerRepository {
    loadActiveBanners();
  }

  List<BannerModel> _banners = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<BannerModel> get banners => _banners;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadActiveBanners() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _banners = await _bannerRepository.getActiveBanners();

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<BannerModel>> getActiveBannersStream() {
    return _bannerRepository.getActiveBannersStream();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
