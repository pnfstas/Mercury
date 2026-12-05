//
//  FavoritesDao.kt
//  iosApp
//
//  Created by Panferov Stanislav on 03.12.2026.
//
package app.mercury.data.local.dao

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Transaction
import androidx.room.Upsert
import app.mercury.data.local.entities.FavoriteEntity
import app.mercury.data.local.entities.FavoriteWithDetails
import kotlinx.coroutines.flow.Flow

@Dao
interface FavoritesDao {
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(favoriteEntity : List<FavoriteEntity>): List<Long>

    @Upsert
    suspend fun upsertFavoriteItem(favoriteEntity: FavoriteEntity) : Long

    @Upsert
    suspend fun upsertAll(favoritesEntities: List<FavoriteEntity>) : List<Long>

	@Query("UPDATE favorites SET comment = :comment WHERE productId = :productId")
	suspend fun updateComment(productId : Int, comment : String) : Int
	
	@Delete
    suspend fun delete(favoriteEntity: FavoriteEntity)

    @Query("DELETE FROM favorites WHERE productId = :productId")
    suspend fun deleteById(productId : Int) : Int

	@Query("DELETE FROM favorites")
	suspend fun deleteAll() : Int

    @Query("SELECT * FROM favorites")
    fun getAll() : Flow<List<FavoriteEntity>>

    @Transaction
    @Query("SELECT * FROM favorites")
    fun getAllWithDetails() : Flow<List<FavoriteWithDetails>>

    @Query("SELECT * FROM favorites WHERE productId = :productId LIMIT 1")
    fun getOne(productId : Int) : Flow<FavoriteEntity>

    @Transaction
    @Query("SELECT * FROM favorites WHERE productId = :productId LIMIT 1")
    fun getOneWithDetails(productId : Int) : Flow<FavoriteWithDetails>
}
