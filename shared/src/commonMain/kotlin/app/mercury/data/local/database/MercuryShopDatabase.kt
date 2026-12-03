//
//  MercuryShopDatabase.kt
//  iosApp
//
//  Created by Panferov Stanislav on 03.08.2026.
//
package app.mercury.data.local.database

import androidx.room.ConstructedBy
import androidx.room.Database
import androidx.room.RoomDatabase
import androidx.room.RoomDatabaseConstructor
import androidx.room.TypeConverters
import app.mercury.data.local.dao.FavoritesDao
import app.mercury.data.local.dao.OrderItemsDao
import app.mercury.data.local.dao.OrdersDao
import app.mercury.data.local.dao.ProductsDao
import app.mercury.data.local.dao.ShoppingCartDao
import app.mercury.data.local.entities.FavoritesEntity
import app.mercury.data.local.entities.ProductEntity
import app.mercury.data.local.entities.ShoppingCartEntity
import app.mercury.data.local.entities.OrderEntity
import app.mercury.data.local.entities.OrderItemEntity

@Database(entities = [ProductEntity::class, ShoppingCartEntity::class, OrderEntity::class, OrderItemEntity::class, FavoritesEntity::class],
	version = 12, exportSchema = false)
@ConstructedBy(MercuryShopDatabaseConstructor::class)
@TypeConverters(MercuryShopTypeConverters::class)
abstract class MercuryShopDatabase : RoomDatabase() {
	abstract fun productsDao(): ProductsDao
	abstract fun shoppingCartDao(): ShoppingCartDao
	abstract fun ordersDao(): OrdersDao
	abstract fun orderItemsDao() : OrderItemsDao
	abstract fun favoritesDao() : FavoritesDao
}

@Suppress("NO_ACTUAL_FOR_EXPECT")
expect object MercuryShopDatabaseConstructor : RoomDatabaseConstructor<MercuryShopDatabase> {
	override fun initialize(): MercuryShopDatabase
}
expect fun getDatabaseBuilder(): RoomDatabase.Builder<MercuryShopDatabase>
