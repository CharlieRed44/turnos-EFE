import SwiftUI

@main
struct TurnosApp: App {
    @StateObject private var store = Store()

    var body: some Scene {
        WindowGroup {
            TabView {
                CalendarScreen()
                    .tabItem { Label("Calendario", systemImage: "calendar") }
                SummaryScreen()
                    .tabItem { Label("Resumen", systemImage: "clock.badge.checkmark") }
                SettingsScreen()
                    .tabItem { Label("Ajustes", systemImage: "gearshape") }
            }
            .environmentObject(store)
            .tint(accent)
        }
    }
}

struct MonthHeader: View {
    @EnvironmentObject var store: Store
    var body: some View {
        HStack {
            Button { store.shiftMonth(-1) } label: { Image(systemName: "chevron.left").frame(width: 44, height: 44) }
                .accessibilityLabel("Mes anterior")
            Spacer()
            Text("\(Day.months[store.vm - 1].capitalized) \(String(store.vy))")
                .font(.title2.weight(.heavy))
            Spacer()
            Button { store.shiftMonth(1) } label: { Image(systemName: "chevron.right").frame(width: 44, height: 44) }
                .accessibilityLabel("Mes siguiente")
        }
    }
}
