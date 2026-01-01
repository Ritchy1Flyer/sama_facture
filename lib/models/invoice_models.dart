// Modèle du Profil Artisan
class Profile {
  String name;
  String profession;
  String address;
  String phone;
  String? logoPath;

  Profile({
    this.name = "",
    this.profession = "",
    this.address = "",
    this.phone = "",
    this.logoPath,
  });

  Map<String, dynamic> toMap() => {
    'id': 1,
    'name': name,
    'profession': profession,
    'address': address,
    'phone': phone,
    'logoPath': logoPath,
  };

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      name: map['name'],
      profession: map['profession'],
      address: map['address'],
      phone: map['phone'],
    );
  }
}

// Modèle Facture
class Invoice {
  int? id;
  String clientName;
  String clientPhone;
  double laborCost;
  String date;
  List<InvoiceItem> items;

  Invoice({
    this.id,
    required this.clientName,
    required this.clientPhone,
    required this.laborCost,
    required this.date,
    this.items = const [],
  });

  double get subTotal => items.fold(0, (sum, item) => sum + item.total);
  double get total => subTotal + laborCost;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'clientName': clientName,
      'clientPhone': clientPhone,
      'laborCost': laborCost,
      'date': date,
    };
  }

  factory Invoice.fromMap(Map<String, dynamic> map) {
    return Invoice(
      id: map['id'],
      clientName: map['clientName'],
      clientPhone: map['clientPhone'],
      laborCost: map['laborCost'],
      date: map['date'],
    );
  }
}

// Modèle Article
class InvoiceItem {
  int? id;
  int? invoiceId;
  String designation;
  int quantity;
  double unitPrice;

  InvoiceItem({
    this.id,
    this.invoiceId,
    required this.designation,
    required this.quantity,
    required this.unitPrice,
  });

  double get total => quantity * unitPrice;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'invoice_id': invoiceId,
      'designation': designation,
      'quantity': quantity,
      'unitPrice': unitPrice,
    };
  }

  factory InvoiceItem.fromMap(Map<String, dynamic> map) {
    return InvoiceItem(
      id: map['id'],
      invoiceId: map['invoice_id'],
      designation: map['designation'],
      quantity: map['quantity'],
      unitPrice: map['unitPrice'],
    );
  }
}