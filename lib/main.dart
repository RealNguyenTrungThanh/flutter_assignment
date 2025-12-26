
import 'dart:convert';
import 'dart:io';

// --- Data Models ---

/// Represents an available product for ordering.
class Product {
  final String itemCode;
  final String name;
  final double price;
  final String currency;

  Product(this.itemCode, this.name, this.price, {this.currency = "USD"});

  // Methods for JSON serialization
  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      json['itemCode'],
      json['name'],
      (json['price'] as num).toDouble(),
      currency: json['currency'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'itemCode': itemCode,
      'name': name,
      'price': price,
      'currency': currency,
    };
  }
}

/// Represents a customer's order.
class Order {
  String itemCode;
  String itemName;
  double price;
  String currency;
  int quantity;

  Order({
    required this.itemCode,
    required this.itemName,
    required this.price,
    required this.currency,
    required this.quantity,
  });

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      itemCode: json['Item'],
      itemName: json['ItemName'],
      price: (json['Price'] as num).toDouble(),
      currency: json['Currency'],
      quantity: json['Quantity'] as int,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Item': itemCode,
      'ItemName': itemName,
      'Price': price,
      'Currency': currency,
      'Quantity': quantity,
    };
  }
}

// --- Core Functions for Data Persistence ---

/// Loads products from 'products.json'. Returns a default list if file doesn't exist.
List<Product> loadProducts() {
  final file = File('products.json');
  if (!file.existsSync()) {
    // Create a default list if the file doesn't exist
    final defaultProducts = [
      Product("A1000", "iPhone 15", 1200.00),
      Product("A1001", "iPhone 16", 1500.00),
      Product("S2000", "Samsung S24", 1100.00),
      Product("P3000", "Google Pixel 9", 1050.00),
    ];
    saveProducts(defaultProducts);
    return defaultProducts;
  }
  try {
    final jsonString = file.readAsStringSync();
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => Product.fromJson(json)).toList();
  } catch (e) {
    print("Error loading products: $e. Starting with an empty list.");
    return [];
  }
}

/// Saves the list of products to 'products.json'.
void saveProducts(List<Product> products) {
  final file = File('products.json');
  final jsonList = products.map((p) => p.toJson()).toList();
  final jsonString = JsonEncoder.withIndent('  ').convert(jsonList);
  try {
    file.writeAsStringSync(jsonString);
  } catch (e) {
    print("Error saving products: $e");
  }
}

/// Loads orders from 'order.json'. Returns an empty list if file doesn't exist.
List<Order> loadOrders() {
  final file = File('order.json');
  if (!file.existsSync()) {
    return [];
  }
  try {
    final jsonString = file.readAsStringSync();
    final List<dynamic> jsonList = jsonDecode(jsonString);
    return jsonList.map((json) => Order.fromJson(json)).toList();
  } catch (e) {
    print("Error loading orders: $e. Starting with an empty list.");
    return [];
  }
}

/// Saves the list of orders to 'order.json'.
void saveOrders(List<Order> orders) {
  final file = File('order.json');
  final jsonList = orders.map((order) => order.toJson()).toList();
  final jsonString = JsonEncoder.withIndent('  ').convert(jsonList);
  try {
    file.writeAsStringSync(jsonString);
    print("Orders successfully saved to order.json");
  } catch (e) {
    print("Error saving orders: $e");
  }
}

// --- UI Functions ---

/// Displays the list of available products.
void showProducts(List<Product> products) {
  print("\n--- Available Products ---");
  print("-" * 50);
  print("No. | Item Code | Name           | Price");
  print("-" * 50);
  for (int i = 0; i < products.length; i++) {
    final p = products[i];
    print("${(i + 1).toString().padRight(4)}| ${p.itemCode.padRight(10)}| ${p.name.padRight(15)}| \$${p.price.toStringAsFixed(2)}");
  }
  print("-" * 50);
}

/// Displays the current list of placed orders.
void showOrders(List<Order> orders) {
  if (orders.isEmpty) {
    print("\nNo orders have been placed yet.");
    return;
  }
  print("\n--- Current Orders ---");
  print("-" * 70);
  print("Item Code | Item Name      | Price      | Currency | Quantity");
  print("-" * 70);
  for (var order in orders) {
    print(
        "${order.itemCode.padRight(10)}| ${order.itemName.padRight(15)}| ${order.price.toString().padRight(11)}| ${order.currency.padRight(9)}| ${order.quantity}");
  }
  print("-" * 70);
}

/// Guides the user to create a new order.
void createNewOrder(List<Order> orders, List<Product> products) {
  print("\n--- Create New Order ---");
  showProducts(products);
  
  if (products.isEmpty) {
    print("There are no products available to order.");
    return;
  }

  int productIndex = -1;
  while (productIndex < 0 || productIndex >= products.length) {
    stdout.write("Enter the No. of the product you want to order: ");
    final input = stdin.readLineSync();
    try {
      final choice = int.parse(input ?? '-1');
      if (choice > 0 && choice <= products.length) {
        productIndex = choice - 1;
      } else {
        print("Invalid number. Please enter a number from the list.");
      }
    } catch (e) {
      print("Invalid input. Please enter a number.");
    }
  }

  final selectedProduct = products[productIndex];
  
  int quantity = 0;
  while (quantity <= 0) {
    stdout.write("Enter Quantity: ");
    final input = stdin.readLineSync();
    try {
      quantity = int.parse(input ?? '0');
      if (quantity <= 0) {
        print("Quantity must be greater than zero.");
      }
    } catch (e) {
      print("Invalid quantity. Please enter an integer.");
    }
  }

  final newOrder = Order(
    itemCode: selectedProduct.itemCode,
    itemName: selectedProduct.name,
    price: selectedProduct.price,
    currency: selectedProduct.currency,
    quantity: quantity,
  );

  orders.add(newOrder);
  print("\nOrder for ${selectedProduct.name} added successfully!");
  saveOrders(orders); // Auto-save after adding an order
}

/// Prompts user to add a new product to the available products list.
void addNewProduct(List<Product> products) {
  print("\n--- Add New Product ---");

  String itemCode = '';
  while (itemCode.isEmpty) {
    stdout.write("Enter Item Code: ");
    itemCode = stdin.readLineSync() ?? "";
    if (products.any((p) => p.itemCode.toLowerCase() == itemCode.toLowerCase())) {
      print("Item code '$itemCode' already exists. Please use a different one.");
      itemCode = ''; // Reset to loop again
    }
  }

  String name = '';
  while (name.isEmpty) {
    stdout.write("Enter Product Name: ");
    name = stdin.readLineSync() ?? "";
  }

  double? price;
  while (price == null) {
    stdout.write("Enter Price: ");
    final priceInput = stdin.readLineSync() ?? "";
    try {
      price = double.parse(priceInput);
    } catch (e) {
      print("Invalid price. Please enter a number.");
    }
  }

  final newProduct = Product(itemCode, name, price);
  products.add(newProduct);
  saveProducts(products);
  print("\nProduct '${newProduct.name}' added successfully!");
}

void main() {
  // Load products and orders from files
  final List<Product> availableProducts = loadProducts();
  final List<Order> orders = loadOrders();
  print("Order Management System Initialized.");

  while (true) {
    print("\n--- Main Menu ---");
    print("1: Show Available Products");
    print("2: Show Orders");
    print("3: Create New Order");
    print("4: Add New Product");
    print("5: Exit");
    stdout.write("Please select an option: ");

    final choice = stdin.readLineSync();

    switch (choice) {
      case '1':
        showProducts(availableProducts);
        break;
      case '2':
        showOrders(orders);
        break;
      case '3':
        createNewOrder(orders, availableProducts);
        break;
      case '4':
        addNewProduct(availableProducts);
        break;
      case '5':
        print("Exiting application.");
        return; // Exit the main function
      default:
        print("Invalid option. Please try again.");
    }
  }
}
