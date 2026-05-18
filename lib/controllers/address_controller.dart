import 'package:flutter/foundation.dart';
import '../data/repositories/address_repository.dart';
import '../data/models/address_model.dart';

class AddressController extends ChangeNotifier {
  final AddressRepository _addressRepository;
  final String userId;

  AddressController({
    required AddressRepository addressRepository,
    required this.userId,
  }) : _addressRepository = addressRepository {
    loadAddresses();
  }

  List<AddressModel> _addresses = [];
  AddressModel? _selectedAddress;
  AddressModel? _defaultAddress;
  bool _isLoading = false;
  String? _errorMessage;

  List<AddressModel> get addresses => _addresses;
  AddressModel? get selectedAddress => _selectedAddress;
  AddressModel? get defaultAddress => _defaultAddress;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadAddresses() async {
    try {
      _isLoading = true;
      _errorMessage = null;
      notifyListeners();

      _addresses = await _addressRepository.getShippingAddresses(userId);
      _defaultAddress = _addresses.firstWhere(
        (addr) => addr.isDefault,
        orElse: () => _addresses.isNotEmpty ? _addresses.first : null as AddressModel,
      );

      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  Stream<List<AddressModel>> getAddressesStream() {
    return _addressRepository.getShippingAddressesStream(userId);
  }

  Future<String?> addAddress(AddressModel address) async {
    try {
      _errorMessage = null;
      notifyListeners();

      final addressId = await _addressRepository.addShippingAddress(userId, address);
      await loadAddresses();

      return addressId;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return null;
    }
  }

  Future<bool> updateAddress(String addressId, Map<String, dynamic> data) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _addressRepository.updateShippingAddress(
        userId: userId,
        addressId: addressId,
        data: data,
      );
      await loadAddresses();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteAddress(String addressId) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _addressRepository.deleteShippingAddress(userId, addressId);
      await loadAddresses();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<bool> setDefaultAddress(String addressId) async {
    try {
      _errorMessage = null;
      notifyListeners();

      await _addressRepository.setDefaultAddress(userId, addressId);
      await loadAddresses();

      return true;
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
      return false;
    }
  }

  Future<void> loadDefaultAddress() async {
    try {
      _defaultAddress = await _addressRepository.getDefaultAddress(userId);
      notifyListeners();
    } catch (e) {
      _errorMessage = e.toString();
      notifyListeners();
    }
  }

  void selectAddress(AddressModel address) {
    _selectedAddress = address;
    notifyListeners();
  }

  void clearSelectedAddress() {
    _selectedAddress = null;
    notifyListeners();
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
