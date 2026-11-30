import '../model/product.dart';
import 'database_service.dart';

class InventoryService {
  final DataService dataService;

  InventoryService(this.dataService);


  bool stockIn(int productId, int quantity) {


    if (quantity <= 0) {
      return false;
    }

    final product = dataService.getProductById(productId);

    if (product == null) {
      return false;
    }

   
    return true;
  }


  bool stockOut(int productId, int quantity) {
   
    if (quantity <= 0) {
      return false;
    }

    final product = dataService.getProductById(productId);

    if (product == null) {
      return false;
    }

    if (product.quantity < quantity) {
      return false;
    }


    return true;
  }

  int getCurrentStock(int productId) {
    final product = dataService.getProductById(productId);

    if (product == null) {
      return 0;
    }

    return product.quantity;
  }
}
