//
//  MercuryShopViewModel.swift
//  iosApp
//
//  Created by Panferov Stanislav on 03.08.2026.
//
import SwiftUI
import shared

enum AppScreens : Hashable, CaseIterable {
    case main
    case catalog
    case favorites
    case shoppingCart
    case orders
    case about
    case contacts
    case questions
    var description : String {
        return switch self {
        case .main: "Главная"
        case .catalog: "Каталог"
        case .favorites: "Избранное"
        case .shoppingCart: "Корзина"
        case .orders: "Заказы"
        case .about: "Об организации"
        case .contacts: "Контакты"
        case .questions: "Частые вопросы"
        }
    }
    var buttonImageName : String {
        return switch self {
        case .catalog: "Catalog"
        case .favorites: "Favorites"
        case .shoppingCart: "ShoppingCart"
        case .orders: "OrderList"
        default: ""
        }
    }
    var buttonBackgroundColor : Color {
        return switch self {
        case .catalog: .main
        default: .clear
        }
    }
    var buttonForegroundColor : Color {
        return switch self {
        case .catalog: Color.white
        default: Color.black
        }
    }
 }

extension String {
    func trimmed() -> String {
        return self.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

extension Date {
    private static let defaultDateFormatter : DateFormatter = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy HH:mm:ss"
        return dateFormatter
    }()
    func toLocalDateTime() -> Kotlinx_datetimeLocalDateTime {
        let components = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute, .second, .nanosecond], from: self)
        let year : Int32 = Int32(components.year ?? 1970)
        let month : Int32 = Int32(components.month ?? 1)
        let day : Int32 = Int32(components.day ?? 1)
        let hour : Int32 = Int32(components.hour ?? 0)
        let minute : Int32 = Int32(components.minute ?? 0)
        let second : Int32 = Int32(components.second ?? 0)
        let nanosecond : Int32 = Int32(components.nanosecond ?? 0)
        return Kotlinx_datetimeLocalDateTime(
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            nanosecond: nanosecond)
    }
    func toString() -> String {
        return Self.defaultDateFormatter.string(from: self)
    }
}
extension Kotlinx_datetimeLocalDateTime {
    func toDate() -> Date {
        let calendar : Calendar = Calendar.current
        let year : Int = Int(self.year)
        let month : Int = Int(self.month.ordinal) + 1
        let day : Int = Int(self.day)
        let hour : Int = Int(self.hour)
        let minute : Int = Int(self.minute)
        let second : Int = Int(self.second)
        let nanosecond : Int = Int(self.nanosecond)
        let components : DateComponents = DateComponents(
            calendar: calendar,
            year: year,
            month: month,
            day: day,
            hour: hour,
            minute: minute,
            second: second,
            nanosecond: nanosecond
        )
        return Calendar.current.date(from: components) ?? Date()
    }
    func toFormattedString() -> String {
        return self.toDate().toString()
    }
}

extension OrderUIState {
    func `with`(
        id : Int32? = nil,
        amount : Float? = nil,
        clientName : String? = nil,
        clientContacts : [ContactType : String]? = nil,
        creationDate : Kotlinx_datetimeLocalDateTime? = nil,
        completionDate : Kotlinx_datetimeLocalDateTime? = nil,
        status : OrderStatus? = nil,
        items : [OrderItemUIState]? = nil) -> OrderUIState {
            return self.doCopy(
                id: id ?? self.id,
                amount: amount ?? self.amount,
                clientName: clientName ?? self.clientName,
                clientContacts: clientContacts ?? self.clientContacts,
                creationDate: creationDate ?? self.creationDate,
                completionDate: completionDate ?? self.completionDate,
                status: status ?? self.status,
                items : items ?? self.items)
        }
}

extension OrderItemUIState {
    func `with`(
        orderId : Int32? = nil,
        productId : Int32? = nil,
        quantity : Float? = nil,
        amount : Float? = nil) -> OrderItemUIState {
            return self.doCopy(
                orderId : orderId ?? self.orderId,
                productId : productId ?? self.productId,
                quantity : quantity ?? self.quantity,
                amount : amount ?? self.amount)
        }
}

extension FavoriteUIState : @retroactive Identifiable {
    public var id : Int32 {
        self.productId
    }
    func `with`(
        productId : Int32? = nil,
        dateAdded : Kotlinx_datetimeLocalDateTime? = nil,
        comment : String = "") -> FavoriteUIState {
            return self.doCopy(
                productId : productId ?? self.productId,
                dateAdded : dateAdded ?? self.dateAdded,
                comment : !comment.isEmpty ? comment : self.comment)
        }
}

struct ProductUIStateItem : Identifiable, Equatable {
    let id : Int
    let uiState : ProductUIState
}

@Observable
final class MercuryShopViewModel {
    let defaultDateStr : String = {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd.MM.yyyy HH:mm:ss"
        return dateFormatter
    }().string(from: Date())
    private var mercuryShopInteractor : MercuryShopInteractor
    var productUIStates : [ProductUIStateItem] = []
    var cartUIStates : [ShoppingCartUIState] = []
    var orderUIStates : [OrderUIState] = []
    var favoriteUIStates : [FavoriteUIState] = []
    var taskObserveProductUIStates : Task<Void, Never>? = nil
    var taskObserveCartUIStates : Task<Void, Never>? = nil
    var taskObserveOrderUIStates : Task<Void, Never>? = nil
    var taskObserveFavoriteUIStates : Task<Void, Never>? = nil
    var navigationPath : [AppScreens] = []
    var currentScreen : AppScreens = AppScreens.main
    var currentOrder : OrderUIState? = nil {
        didSet {
            guard let currentOrder else { return }
            self.isOrderEditable = currentOrder.id == 0
        }
    }
    var editingFavorite : FavoriteUIState? = nil
    var selectedProduct : ProductUIStateItem? = nil
    var searchedProduct : ProductUIStateItem? = nil
    var selectedCartItem : ShoppingCartUIState? = nil
    var selectedOrder : OrderUIState? = nil
    var selectedOrderItem : OrderItemUIState? = nil
    var selectedFavoriteProduct : FavoriteUIState? = nil
    var isOrderEditable : Bool = false
    var isMenuOpen : Bool = false
    var isShoppingCartOpen : Bool = false
    var isOrderListOpen : Bool = false
    var isOrderOpen : Bool {
        get { return currentOrder != nil }
    }
    var isOrderItemsOpen : Bool = false
    var isFavoritesOpen : Bool = false
    var deleteShoppingCartItemOpacity : CGFloat {
        get { return selectedCartItem != nil ? 1 : 0.5 }
    }
    var deleteAllShoppingCartItemsOpacity : CGFloat {
        get { return cartUIStates.count > 0 ? 1 : 0.5 }
    }
    var cancelOrderOpacity : CGFloat {
        get { return if let selectedOrder, selectedOrder.status.name == OrderStatus.created.name  { 1 } else { 0.5 } }
    }
    var deleteOrderOpacity : CGFloat {
        get { return selectedOrder != nil ? 1 : 0.5 }
    }
    var deleteAllOrdersOpacity : CGFloat {
        get { return !orderUIStates.isEmpty ? 1 : 0.5 }
    }
    var deleteItemOfCurrentOrderOpacity : CGFloat {
        get { return currentOrder != nil && selectedOrderItem != nil ? 1 : 0.5 }
    }
    var deleteAllItemsOfCurrentOrderOpacity : CGFloat {
        get { return if let currentOrder, currentOrder.items.count > 0 { 1 } else { 0.5 } }
    }
    var removeProductFromFavoritesOpacity : CGFloat {
        get { return selectedFavoriteProduct != nil ? 1 : 0.5 }
    }
    var removeAllFromFavoritesOpacity : CGFloat {
        get { return favoriteUIStates.count > 0 ? 1 : 0.5 }
    }
    init() {
        let koinHelper : KoinHelper = KoinHelper()
        mercuryShopInteractor = koinHelper.getMercuryShopInteractor()
    }
    deinit {
        taskObserveProductUIStates?.cancel()
        taskObserveCartUIStates?.cancel()
        taskObserveOrderUIStates?.cancel()
        taskObserveFavoriteUIStates?.cancel()
    }
    func observeProductUIStates() {
        taskObserveProductUIStates?.cancel()
        taskObserveProductUIStates = Task { @MainActor [weak self] in
            guard let flow = self?.mercuryShopInteractor.productUIStates else { return }
            for await curProductUIStates in flow {
                guard let self else { break }
                let nsDictionary : NSDictionary = curProductUIStates as NSDictionary
                self.productUIStates = nsDictionary.compactMap { key, value -> ProductUIStateItem? in
                    if let numberKey = key as? NSNumber, let state = value as? ProductUIState { ProductUIStateItem(id: numberKey.intValue, uiState: state) }
                    else { nil } }.sorted { $0.uiState.elite && !$1.uiState.elite } // && $0.id < $1.id }
                self.updateSelectedProduct(self.selectedProduct)
            }
        }
    }
    func observeCartUIStates() {
        taskObserveCartUIStates?.cancel()
        taskObserveCartUIStates = Task { @MainActor [weak self] in
            guard let flow = self?.mercuryShopInteractor.cartUIStates else { return }
            for await curCartUIStates in flow {
                guard let self else { break }
                self.cartUIStates = curCartUIStates
                self.updateSelectedCartItem(self.selectedCartItem)
            }
        }
    }
    func observeOrderUIStates() {
        taskObserveOrderUIStates?.cancel()
        taskObserveOrderUIStates = Task { @MainActor [weak self] in
            guard let flow = self?.mercuryShopInteractor.orderUIStates else { return }
            for await curOrderUIStates in flow {
                guard let self else { break }
                self.orderUIStates = curOrderUIStates.compactMap { $0 as? OrderUIState }
                self.updateSelectedOrder(self.selectedOrder)
                self.updateSelectedOrderItem(self.selectedOrderItem)
            }
        }
    }
    func observeFavoriteUIStates() {
        taskObserveFavoriteUIStates?.cancel()
        taskObserveFavoriteUIStates = Task { @MainActor [weak self] in
            guard let flow = self?.mercuryShopInteractor.favoriteUIStates else { return }
            for await curFavoriteUIStates in flow {
                guard let self else { break }
                self.favoriteUIStates = curFavoriteUIStates
                self.updateSelectedFavoriteProduct(self.selectedFavoriteProduct)
            }
        }
    }
    func updateSelectedProduct(_ selectedProduct: ProductUIStateItem?) {
        self.selectedProduct = selectedProduct.flatMap { current in self.productUIStates.first { $0.id == current.id } } ?? self.productUIStates.first
    }
    func updateSelectedCartItem(_ selectedCartItem: ShoppingCartUIState?) {
        self.selectedCartItem = selectedCartItem.flatMap { current in self.cartUIStates.first { $0.productId == current.productId } } ?? self.cartUIStates.first
    }
    func updateSelectedOrder(_ selectedOrder: OrderUIState?) {
        self.selectedOrder = selectedOrder.flatMap { current in self.orderUIStates.first { $0.id == current.id } } ?? self.orderUIStates.first
    }
    func updateSelectedOrderItem(_ selectedOrderItem: OrderItemUIState?) {
        self.selectedOrderItem = selectedOrderItem.flatMap { current in self.orderUIStates.lazy.flatMap { $0.items }
            .first { $0.orderId == current.orderId && $0.productId == current.productId } } ??  currentOrder.flatMap { current in current.items.first }
    }
    func updateSelectedFavoriteProduct(_ selectedFavoriteProduct: FavoriteUIState?) {
        self.selectedFavoriteProduct = selectedFavoriteProduct.flatMap { current in self.favoriteUIStates.first { $0.productId == current.productId } } ?? self.favoriteUIStates.first
    }
    func bindSearchedProduct() -> Binding<String> {
        return Binding(
            get: {
                self.searchedProduct?.uiState.title ?? ""
            },
            set: { newValue in
                self.searchProduct(newValue)
            }
        )
    }
    func bindSearchedProductId() -> Binding<Int?> {
        return Binding(
            get: {
                self.searchedProduct?.id
            },
            set: { newValue in
                if let productId = newValue {
                    self.searchedProduct = self.productUIStates.first { $0.uiState.id == productId }
                    self.updateSelectedProduct(self.searchedProduct)
                }
            }
        )
    }
    func searchProduct(_ searchedString : String? = nil) {
        let searchedProductId : Int = self.searchedProduct?.id ?? 0
        guard searchedString != nil || searchedProductId > 0 else { return }
        if let searchedString {
            if let searchedProductId = Int(searchedString), searchedProductId > 0 {
                self.searchedProduct = self.productUIStates.first { $0.uiState.id == searchedProductId }
            }
            else {
                let searchedStringNormalized = searchedString.lowercased().trimmed()
                self.searchedProduct = self.productUIStates.first { $0.uiState.title.lowercased().trimmed().contains(searchedStringNormalized) || $0.uiState.descr.lowercased().trimmed().contains(searchedStringNormalized) }
            }
        }
        else if searchedProductId > 0 {
            self.searchedProduct = self.productUIStates.first { $0.uiState.id == searchedProductId }
        }
        self.updateSelectedProduct(self.searchedProduct)
    }
    func cancelSearchProduct() {
        if self.searchedProduct != nil {
            self.searchedProduct = nil
            self.updateSelectedProduct(self.searchedProduct)
        }
    }
    func increaseEnteredQuantity(productUIState: ProductUIState) {
        mercuryShopInteractor.stepEnteredQuantity(productUIState: productUIState, decrease: false)
    }
    func decreaseEnteredQuantity(productUIState: ProductUIState) {
        mercuryShopInteractor.stepEnteredQuantity(productUIState: productUIState, decrease: true)
    }
    func bindEnteredQuantity(productUIState: ProductUIState) -> Binding<Float> {
        return Binding(
            get: {
                productUIState.enteredQuantity
            },
            set: { newValue in
                self.mercuryShopInteractor.updateEnteredQuantity(productId: productUIState.id, quantity: newValue)
            }
        )
    }
    func addToShoppingCart(productUIState: ProductUIState) {
        Task {
            try? await mercuryShopInteractor.addToShoppingCart(productUIState: productUIState)
        }
    }
    func deleteShoppingCartItem() {
        Task {
            _ = try? await mercuryShopInteractor.deleteShoppingCartItem(cartUIState : self.selectedCartItem)
        }
    }
    func deleteAllShoppingCartItems() {
        Task {
            try? await mercuryShopInteractor.deleteAllShoppingCartItems()
        }
    }
    func increaseShoppingCartQuantity(_ cartUIState : ShoppingCartUIState) {
        Task {
            try? await mercuryShopInteractor.stepShoppingCartQuantity(cartUIState : cartUIState, decrease: false)
        }
    }
    func decreaseShoppingCartQuantity(_ cartUIState : ShoppingCartUIState) {
        Task {
            try? await mercuryShopInteractor.stepShoppingCartQuantity(cartUIState : cartUIState, decrease: true)
        }
    }
    func bindShoppingCartQuantity(_ cartUIState: ShoppingCartUIState) -> Binding<Float> {
        return Binding(
            get: {
                cartUIState.quantity
            },
            set: { [weak self] newValue in
                Task { [weak self] in
                    try? await self?.mercuryShopInteractor.updateShoppingCartQuantity(productId: cartUIState.productId, quantity: newValue)
                }
            }
        )
    }
    func createOrder() {
        Task {
            currentOrder = try? await mercuryShopInteractor.createOrder()
            isOrderEditable = currentOrder != nil
        }
    }
    func saveOrder(_ close : Bool = false) {
        Task {
            self.currentOrder = !close ? try? await mercuryShopInteractor.saveOrder(orderUIState : self.currentOrder) : nil
            //self.isOrderEditable = self.currentOrder != nil && savedOrder == nil
        }
    }
    func cancelOrder() {
        Task {
            if let orderUIState = selectedOrder  {
                _ = try? await mercuryShopInteractor.cancelOrder(orderUIState : orderUIState)
            }
        }
    }
    func deleteOrder() {
        Task {
            if let selectedOrder  {
                let orderId = selectedOrder.id
                if let count = try? await mercuryShopInteractor.deleteOrder(orderUIState : selectedOrder), Int(truncating : count) > 0 {
                    if let currentOrder, currentOrder.id == orderId {
                        self.currentOrder = nil
                    }
                    updateSelectedOrder(selectedOrder)
                }
            }
        }
    }
    func deleteAllOrders() {
        Task {
            if let count = try? await mercuryShopInteractor.deleteAllOrders(), Int(truncating : count) > 0 {
                currentOrder = nil
                selectedOrder = nil
            }
        }
    }
    func bindOrderClientName() -> Binding<String> {
        return Binding(
            get: {
                self.currentOrder?.clientName ?? ""
            },
            set: { newValue in
                self.currentOrder = self.currentOrder?.with(clientName: newValue)
            }
        )
    }
    func bindOrderAmount() -> Binding<Float> {
        return Binding(
            get: {
                self.currentOrder?.amount ?? 0.0
            },
            set: { newValue in
                self.currentOrder = self.currentOrder?.with(amount: newValue)
            }
        )
    }
    func bindOrderStatus() -> Binding<OrderStatus> {
        return Binding(
            get: {
                self.currentOrder?.status ?? .none
            },
            set: { newValue in
                self.currentOrder = self.currentOrder?.with(status: newValue)
            }
        )
    }
    func increaseOrderItemQuantity(_ orderItemUIState : OrderItemUIState) {
        Task {
            try? await mercuryShopInteractor.stepOrderItemQuantity(orderItemUIState : orderItemUIState, decrease: false)
        }
    }
    func decreaseOrderItemQuantity(_ orderItemUIState : OrderItemUIState) {
        Task {
            try? await mercuryShopInteractor.stepOrderItemQuantity(orderItemUIState : orderItemUIState, decrease: true)
        }
    }
    func bindOrderItemQuantity(_ orderItemUIState : OrderItemUIState) -> Binding<Float> {
        return Binding(
            get: {
                orderItemUIState.quantity
            },
            set: { newValue in
                if let currentOrder = self.currentOrder, currentOrder.id == orderItemUIState.orderId {
                    let currentItems : [OrderItemUIState] = currentOrder.items
                    if let index = currentItems.firstIndex(of: orderItemUIState)  {
                        let newOrderItem : OrderItemUIState = orderItemUIState.with(quantity : newValue)
                        var newItems : [OrderItemUIState] = currentItems
                        newItems[index] = newOrderItem
                        self.currentOrder = currentOrder.with(items: newItems)
                    }
                }
            }
        )
    }
    func deleteItemOfCurrentOrder() {
        Task {
            if let selectedOrderItem {
                if let count = try? await mercuryShopInteractor.deleteOrderItem(orderItemUIState : selectedOrderItem), Int(truncating : count) > 0 {
                    updateSelectedOrderItem(selectedOrderItem)
                }
            }
        }
    }
    func deleteAllItemsOfCurrentOrder() {
        Task {
            if let currentOrder {
                if let count = try? await mercuryShopInteractor.deleteAllItemsOfOrder(orderUIState : currentOrder), Int(truncating : count) > 0 {
                    self.selectedOrderItem = nil
                }
            }
        }
    }
    func addProductToFavorites(productUIState: ProductUIState, comment : String = "") {
        Task {
            _ = try? await mercuryShopInteractor.addProductToFavorites(productUIState: productUIState, comment : comment)
        }
    }
    func removeProductFromFavorites() {
        Task {
            if let selectedFavoriteProduct {
                _ = try? await mercuryShopInteractor.removeProductFromFavorites(productId: selectedFavoriteProduct.productId)
            }
        }
    }
    func changeProductFavoriteState(_ productUIState: ProductUIState) {
        Task {
            _ = try? await mercuryShopInteractor.changeProductFavoriteState(productUIState: productUIState)
        }
    }
    func removeAllFromFavorites() {
        Task {
            _ = try? await mercuryShopInteractor.removeAllFromFavorites()
        }
        
    }
    func bindEditingFavorite() -> Binding<FavoriteUIState?> {
        return Binding(
            get: {
                self.editingFavorite
            },
            set: { newValue in
                self.editingFavorite = newValue
            }
        )
    }
    func bindFavoriteComment() -> Binding<String> {
        return Binding(
            get: {
                self.editingFavorite?.comment ?? ""
            },
            set: { newValue in
                if let curEditingFavorite = self.editingFavorite {
                    self.editingFavorite = curEditingFavorite.with(comment: newValue)
                }
            }
        )
    }
    func applyFavoriteEditing() {
        Task {
            _ = try? await self.mercuryShopInteractor.updateFavoriteComment(favoriteUIState : self.editingFavorite)
            self.editingFavorite = nil
        }
    }
}
