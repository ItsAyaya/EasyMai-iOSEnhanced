import Foundation

protocol CacheProvider {
    associatedtype Key: Hashable
    associatedtype Value
    func get(_ key: Key) -> Value?
    func set(_ key: Key, value: Value)
}

final class InMemoryCache: CacheProvider {
    private var store: [String: Any] = [:]
    func get(_ key: String) -> Any? { store[key] }
    func set(_ key: String, value: Any) { store[key] = value }
}
