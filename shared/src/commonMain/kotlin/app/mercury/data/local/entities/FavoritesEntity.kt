//
//  FavoriteEntity.kt
//  iosApp
//
//  Created by Panferov Stanislav on 03.12.2026.
//
package app.mercury.data.local.entities

import androidx.room.Embedded
import androidx.room.Entity
import androidx.room.ForeignKey
import androidx.room.ForeignKey.Companion.CASCADE
import androidx.room.Index
import androidx.room.PrimaryKey
import androidx.room.Relation
import kotlinx.datetime.LocalDateTime
import kotlinx.datetime.TimeZone
import kotlinx.datetime.toLocalDateTime
import kotlinx.serialization.Serializable
import kotlin.time.Instant
import app.mercury.ui.FavoriteUIState

@Serializable
@Entity(
    tableName = "favorites",
    foreignKeys = [
        ForeignKey(
            entity = ProductEntity::class,
            parentColumns = ["id"],
            childColumns = ["productId"],
            onDelete = CASCADE,
            onUpdate = CASCADE
        )
    ],
    indices = [Index(value = ["productId"]), Index(value = ["dateAdded"])]
)
data class FavoriteEntity (
    @PrimaryKey
    val productId : Int = 0,
    val dateAdded : LocalDateTime = Instant.fromEpochMilliseconds(0).toLocalDateTime(TimeZone.currentSystemDefault()),
    val comment : String = ""
) {
	fun toFavoriteUIState() : FavoriteUIState {
		return FavoriteUIState (
					productId = productId,
					dateAdded = dateAdded,
					comment = comment
				)
	}
}
data class FavoriteWithDetails (
    @Embedded
    val favoriteItem : FavoriteEntity,
    @Relation(
        parentColumn = "productId",
        entityColumn = "id"
    )
    val product : ProductEntity
)
