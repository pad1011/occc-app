import Foundation

struct ScheduledItem: Identifiable, Codable, Hashable {
    let id: String
    let title: String
    let startDate: Date
    let endDate: Date
    let location: String
}

@MainActor
final class ScheduleStore: ObservableObject {
    static let shared = ScheduleStore()

    @Published private(set) var items: [ScheduledItem] = []

    private let storageKey = "scheduled_events"

    private init() {
        load()
    }

    func isScheduled(_ event: Event) -> Bool {
        items.contains(where: { $0.id == event.id })
    }

    func toggle(event: Event) {
        if isScheduled(event) {
            remove(id: event.id)
        } else {
            add(item: ScheduledItem(
                id: event.id,
                title: event.title,
                startDate: event.startDate,
                endDate: event.endDate,
                location: event.location.displayName
            ))
        }
    }

    func remove(id: String) {
        items.removeAll { $0.id == id }
        persist()
    }

    private func add(item: ScheduledItem) {
        items.removeAll { $0.id == item.id }
        items.append(item)
        items.sort { $0.startDate < $1.startDate }
        persist()
    }

    private func load() {
        guard let data = UserDefaults.standard.data(forKey: storageKey) else { return }
        do {
            items = try JSONDecoder().decode([ScheduledItem].self, from: data)
        } catch {
            items = []
        }
    }

    private func persist() {
        do {
            let data = try JSONEncoder().encode(items)
            UserDefaults.standard.set(data, forKey: storageKey)
        } catch {
            UserDefaults.standard.removeObject(forKey: storageKey)
        }
    }
}
