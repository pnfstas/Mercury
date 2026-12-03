package app.mercury.data.local.dao

import androidx.room.Dao
import androidx.room.Delete
import androidx.room.Insert
import androidx.room.OnConflictStrategy
import androidx.room.Query
import androidx.room.Transaction
import androidx.room.Upsert
import app.mercury.data.local.entities.FavoritesEntity
import app.mercury.data.local.entities.FavoritesWithDetails
import kotlinx.coroutines.flow.Flow

@Dao
interface FavoritesDao {
    @Insert(onConflict = OnConflictStrategy.REPLACE)
    suspend fun insertAll(favoritesEntity : List<FavoritesEntity>): List<Long>

    @Upsert
    suspend fun upsertFavoriteItem(favoritesEntity: FavoritesEntity) : Long

    @Upsert
    suspend fun upsertAll(favoritesEntities: List<FavoritesEntity>) : List<Long>

    @Delete
    suspend fun delete(favoritesEntity: FavoritesEntity)

    @Query("DELETE FROM favorites WHERE productId = :productId")
    suspend fun deleteById(productId : Int) : Int

    @Delete
    suspend fun deleteAll(favoritesEntities : List<FavoritesEntity>) : Int

    @Query("SELECT * FROM favorites")
    fun getAll() : Flow<List<FavoritesEntity>>

    @Transaction
    @Query("SELECT * FROM favorites")
    fun getAllWithDetails() : Flow<List<FavoritesWithDetails>>

    @Query("SELECT * FROM favorites WHERE productId = :productId LIMIT 1")
    fun getOne(productId : Int) : Flow<FavoritesEntity>

    @Transaction
    @Query("SELECT * FROM favorites WHERE productId = :productId LIMIT 1")
    fun getOneWithDetails(productId : Int) : Flow<FavoritesWithDetails>
}