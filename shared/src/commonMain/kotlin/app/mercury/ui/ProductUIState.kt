//
//  ProductUIState.kt
//  iosApp
//
//  Created by Panferov Stanislav on 22.11.2026.
//
package app.mercury.ui

import app.mercury.data.local.entities.FavoritesEntity
import app.mercury.data.local.entities.ShoppingCartEntity
import kotlinx.datetime.LocalDateTime
import kotlinx.datetime.TimeZone
import kotlinx.datetime.toLocalDateTime
import kotlin.time.Clock
import kotlin.time.ExperimentalTime

data class ProductUIState (
	val id : Int = 0,
	val sku : String = "",
	val title : String = "",
	val descr : String = "",
	val elite : Boolean = false,
	val portion : Float = 0f,
	val unit : String = "",
	val single : Boolean = false,
	val price : Float = 0f,
	val oldPrice : Float = 0f,
	val quantity : Float = 0f,
	val image : String = "",
	val url : String = "",
    val quantityInStock : Float = 0f,
    val enteredQuantity : Float = 0f,
	val isFavorite : Boolean = false
) {
    val inStock : Boolean
        get() = quantityInStock > 0
	val priceDescr : String
		get() {
			var price_descr : String = "$price р."
			if(portion > 0f && !unit.isEmpty()) {
				price_descr += " / $portion $unit"
			}
			return price_descr
		}
	fun toShoppingCartUIState() : ShoppingCartUIState {
		return ShoppingCartUIState(
			productId = id,
			quantity = enteredQuantity,
			amount = enteredQuantity * price
		)
	}
	fun toShoppingCartEntity(currentQuantity : Float = 0f) : ShoppingCartEntity {
		return ShoppingCartEntity(
			productId = id,
			quantity = currentQuantity + enteredQuantity,
			amount = (currentQuantity + enteredQuantity) * price
		)
	}
	@OptIn(ExperimentalTime::class)
	fun toFavoritesEntity(comment : String? = null, dateAdded : LocalDateTime? = null) : FavoritesEntity {
		return FavoritesEntity (
			productId = id,
			dateAdded = dateAdded ?: Clock.System.now().toLocalDateTime(TimeZone.currentSystemDefault()),
			comment = comment
		)
	}
}
