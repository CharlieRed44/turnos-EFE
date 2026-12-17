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

struct BrandHeader: View {
    var body: some View {
        HStack(spacing: 14) {
            Image("EFELogo")
                .resizable()
                .scaledToFit()
                .frame(height: 44)
                .accessibilityLabel("EFE Trenes de Chile")
            Rectangle()
                .fill(Color(red: 0.89, green: 0.06, blue: 0.18))
                .frame(width: 3, height: 34)
            Text("Tráfico Alameda")
                .font(.system(size: 26, weight: .heavy))
                .foregroundStyle(Color(red: 0.12, green: 0.18, blue: 0.31))
                .lineLimit(1)
                .minimumScaleFactor(0.6)
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 14)
        .padding(.vertical, 10)
        .background(Color.white, in: RoundedRectangle(cornerRadius: 14))
        .overlay(RoundedRectangle(cornerRadius: 14).stroke(Color.black.opacity(0.08)))
    }
}
