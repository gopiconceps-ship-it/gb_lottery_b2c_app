import 'package:equatable/equatable.dart';

class OrderResponse extends Equatable {
  final List<Order> orders;
  final Meta meta;

  const OrderResponse({
    required this.orders,
    required this.meta,
  });

  OrderResponse copyWith({
    List<Order>? orders,
    Meta? meta,
  }) {
    return OrderResponse(
      orders: orders ?? this.orders,
      meta: meta ?? this.meta,
    );
  }

  factory OrderResponse.fromJson(Map<String, dynamic> json) {
    final data = json['data'] ?? {};

    return OrderResponse(
      orders: (data['data'] as List? ?? [])
          .map((e) => Order.fromJson(e))
          .toList(),
      meta: Meta.fromJson(data['meta'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() => {
        "data": orders.map((e) => e.toJson()).toList(),
        "meta": meta.toJson(),
      };

  factory OrderResponse.empty() {
    return OrderResponse(
      orders: const [],
      meta: Meta.empty(),
    );
  }

  @override
  List<Object?> get props => [orders, meta];
}

class Meta extends Equatable {
  final int total;
  final int page;
  final int limit;
  final int totalPages;

  const Meta({
    required this.total,
    required this.page,
    required this.limit,
    required this.totalPages,
  });

  Meta copyWith({
    int? total,
    int? page,
    int? limit,
    int? totalPages,
  }) {
    return Meta(
      total: total ?? this.total,
      page: page ?? this.page,
      limit: limit ?? this.limit,
      totalPages: totalPages ?? this.totalPages,
    );
  }

  factory Meta.fromJson(Map<String, dynamic> json) {
    return Meta(
      total: json['total'] ?? 0,
      page: json['page'] ?? 1,
      limit: json['limit'] ?? 0,
      totalPages: json['totalPages'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "total": total,
        "page": page,
        "limit": limit,
        "totalPages": totalPages,
      };

  factory Meta.empty() {
    return const Meta(
      total: 0,
      page: 1,
      limit: 0,
      totalPages: 0,
    );
  }

  @override
  List<Object?> get props => [total, page, limit, totalPages];
}

class Order extends Equatable {
  final String id;
  final String stateName;
  final String status;
  final int totalAmount;
  final String drawName;
  final String drawTime;
  final String timestamp;
  final List<OrderItem> orderItems;

  const Order({
    required this.id,
    required this.stateName,
    required this.status,
    required this.totalAmount,
    required this.drawName,
    required this.drawTime,
    required this.timestamp,
    required this.orderItems,
  });

  Order copyWith({
    String? id,
    String? stateName,
    String? status,
    int? totalAmount,
    String? drawName,
    String? drawTime,
    String? timestamp,
    List<OrderItem>? orderItems,
  }) {
    return Order(
      id: id ?? this.id,
      stateName: stateName ?? this.stateName,
      status: status ?? this.status,
      totalAmount: totalAmount ?? this.totalAmount,
      drawName: drawName ?? this.drawName,
      drawTime: drawTime ?? this.drawTime,
      timestamp: timestamp ?? this.timestamp,
      orderItems: orderItems ?? this.orderItems,
    );
  }

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: json['id'] ?? '',
      stateName: json['stateName'] ?? '',
      status: json['status'] ?? '',
      totalAmount: json['totalAmount'] is int ? json['totalAmount'] : 0,
      drawName: json['lottery']?['drawName']?.toString() ?? '',
      drawTime: json['round']?['drawTime']?.toString() ?? '',
      timestamp: json['timestamp']?.toString() ?? '',
      orderItems: (json['orderItems'] as List? ?? [])
          .map((e) => OrderItem.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        "id": id,
        "stateName": stateName,
        "status": status,
        "totalAmount": totalAmount,
        "drawName": drawName,
        "drawTime": drawTime,
        "timestamp": timestamp,
        "orderItems": orderItems.map((e) => e.toJson()).toList(),
      };

  factory Order.empty() {
    return const Order(
      id: '',
      stateName: '',
      status: '',
      totalAmount: 0,
      drawName: '',
      drawTime: '',
      timestamp: '',
      orderItems: [],
    );
  }

  @override
  List<Object?> get props => [
        id,
        stateName,
        status,
        totalAmount,
        drawName,
        drawTime,
        timestamp,
        orderItems,
      ];
}

class OrderItem extends Equatable {
  final String gameName;
  final int digits;
  final int price;
  final List<Ticket> tickets;

  const OrderItem({
    required this.gameName,
    required this.digits,
    required this.price,
    required this.tickets,
  });

  OrderItem copyWith({
    String? gameName,
    int? digits,
    int? price,
    List<Ticket>? tickets,
  }) {
    return OrderItem(
      gameName: gameName ?? this.gameName,
      digits: digits ?? this.digits,
      price: price ?? this.price,
      tickets: tickets ?? this.tickets,
    );
  }

  factory OrderItem.fromJson(Map<String, dynamic> json) {
    return OrderItem(
      gameName: json['game']?['name'] ?? '',
      digits: json['game']?['digits'] ?? 0,
      price: json['price'] is int ? json['price'] : 0,
      tickets: (json['tickets'] as List? ?? [])
          .map((e) => Ticket.fromJson(e))
          .toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        "gameName": gameName,
        "digits": digits,
        "price": price,
        "tickets": tickets.map((e) => e.toJson()).toList(),
      };

  @override
  List<Object?> get props => [gameName, digits, price, tickets];
}

class Ticket extends Equatable {
  final String label;
  final int quantity;

  const Ticket({
    required this.label,
    required this.quantity,
  });

  Ticket copyWith({
    String? label,
    int? quantity,
  }) {
    return Ticket(
      label: label ?? this.label,
      quantity: quantity ?? this.quantity,
    );
  }

  factory Ticket.fromJson(Map<String, dynamic> json) {
    return Ticket(
      label: json['label'] ?? '',
      quantity: json['quantity'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        "label": label,
        "quantity": quantity,
      };

  @override
  List<Object?> get props => [label, quantity];
}