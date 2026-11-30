import 'package:sqflite/sqflite.dart';

import '../../../../entities/order.dart';
import '../../../../entities/order_item.dart';
import '../../../database/database_helper.dart';
import 'order_spec.dart';

/// SQLite-backed implementation of [OrderRepository].
class OrderRepositoryImpl implements OrderRepository {
  /// Database provider used to execute order and order-item queries.
  final DatabaseHelper databaseHelper;

  /// Creates an [OrderRepositoryImpl] with the given [databaseHelper].
  OrderRepositoryImpl({required this.databaseHelper});

  @override
  Future<List<Order>> getAllOrders() async {
    final db = await databaseHelper.database;

    final orderMaps = await db.query(
      'orders',
      where: 'is_deleted = ?',
      whereArgs: [0],
    );

    final orders = <Order>[];
    for (final map in orderMaps) {
      final orderId = map['id'] as int;
      final items = await getItemsForOrder(orderId);
      orders.add(Order.fromMap(map, items: items));
    }

    return orders;
  }

  @override
  Future<Order?> getOrderById(int id) async {
    final db = await databaseHelper.database;

    final result = await db.query(
      'orders',
      where: 'id = ? AND is_deleted = ?',
      whereArgs: [id, 0],
      limit: 1,
    );

    if (result.isEmpty) {
      return null;
    }

    final items = await getItemsForOrder(id);
    return Order.fromMap(result.first, items: items);
  }

  @override
  Future<int> saveOrder(Order order, List<OrderItem> items) async {
    final db = await databaseHelper.database;
    final orderMap = order.toMap();

    var orderId = 0;

    await db.transaction((txn) async {
      if (order.id == null) {
        orderId = await txn.insert(
          'orders',
          orderMap,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      } else {
        orderId = order.id!;
        orderMap['id'] = orderId;
        await txn.update(
          'orders',
          orderMap,
          where: 'id = ?',
          whereArgs: [orderId],
        );

        // Replace existing items to match the updated order item list.
        await txn.delete(
          'order_items',
          where: 'order_id = ?',
          whereArgs: [orderId],
        );
      }

      for (final item in items) {
        final itemMap = item.toMap();
        itemMap['order_id'] = orderId;
        // Let autoincrement assign fresh primary keys on re-insertion.
        itemMap.remove('id');

        await txn.insert(
          'order_items',
          itemMap,
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });

    return order.id ?? orderId;
  }

  @override
  Future<void> deleteOrder(int id) async {
    final db = await databaseHelper.database;

    await db.transaction((txn) async {
      // Soft-delete both parent order and child items to keep history intact.
      await txn.update(
        'orders',
        {'is_deleted': 1},
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.update(
        'order_items',
        {'is_deleted': 1},
        where: 'order_id = ?',
        whereArgs: [id],
      );
    });
  }

  @override
  Future<List<OrderItem>> getItemsForOrder(int orderId) async {
    final db = await databaseHelper.database;

    final itemMaps = await db.query(
      'order_items',
      where: 'order_id = ? AND is_deleted = ?',
      whereArgs: [orderId, 0],
    );

    return itemMaps.map(OrderItem.fromMap).toList();
  }
}