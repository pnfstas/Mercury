//
//  FavoriteUIState.kt
//  iosApp
//
//  Created by Panferov Stanislav on 03.12.2026.
//
package app.mercury.ui

import app.mercury.data.local.entities.FavoriteEntity
import kotlinx.datetime.LocalDateTime
import kotlinx.datetime.TimeZone
import kotlinx.datetime.toLocalDateTime
import kotlin.time.Instant

data class FavoriteUIState (
    val productId : Int = 0,
    val dateAdded : LocalDateTime = Instant.fromEpochMilliseconds(0).toLocalDateTime(TimeZone.currentSystemDefault()),
    val comment : String = ""
) {
	fun toFavoriteEntity() : FavoriteEntity {
		return FavoriteEntity (
			productId = productId,
			dateAdded = dateAdded,
			comment = comment
		)
	}
}
