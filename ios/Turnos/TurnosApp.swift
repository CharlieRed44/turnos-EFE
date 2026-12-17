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
            .fullScreenCover(isPresented: Binding(get: { store.data.cfg.ob != true }, set: { _ in })) {
                WelcomeView().environmentObject(store)
            }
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

struct WelcomeView: View {
    @EnvironmentObject var store: Store
    @State private var name = ""
    @State private var start = Date()
    @FocusState private var focused: Bool

    private let navy = Color(red: 0.12, green: 0.18, blue: 0.31)
    private let red = Color(red: 0.89, green: 0.06, blue: 0.18)

    var body: some View {
        ZStack {
            navy.ignoresSafeArea()
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    Spacer(minLength: 40)
                    Image("EFELogo").resizable().scaledToFit().frame(height: 48)
                        .padding(10).background(Color.white, in: RoundedRectangle(cornerRadius: 12))
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Turnos").font(.system(size: 52, weight: .heavy))
                        Text("Tráfico Alameda").font(.system(size: 28, weight: .heavy))
                            .foregroundStyle(Color(red: 1, green: 0.84, blue: 0.87))
                    }
                    RoundedRectangle(cornerRadius: 3).fill(red).frame(width: 120, height: 6)
                    Text("Bienvenido. Personaliza la app para empezar.")
                    VStack(alignment: .leading, spacing: 6) {
                        Text("¿Cómo te llamas?").font(.subheadline)
                        TextField("", text: $name, prompt: Text("Nombre y apellido").foregroundColor(.gray))
                            .textContentType(.name)
                            .focused($focused)
                            .padding(14)
                            .foregroundStyle(.black)
                            .background(Color.white, in: RoundedRectangle(cornerRadius: 12))
                    }
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Fecha de tu 1.er turno de Día de un ciclo").font(.subheadline)
                        DatePicker("", selection: $start, displayedComponents: .date)
                            .labelsHidden()
                            .colorScheme(.dark)
                    }
                    Text("Puedes cambiar ambos datos después en Ajustes.").font(.footnote).opacity(0.8)
                    Button {
                        let n = name.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !n.isEmpty else { focused = true; return }
                        store.data.cfg.name = String(n.prefix(60))
                        store.data.cfg.start = Day.from(date: start)
                        store.data.cfg.ob = true
                    } label: {
                        Text("Comenzar").font(.headline).frame(maxWidth: .infinity, minHeight: 52)
                            .background(red, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .disabled(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                    .opacity(name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.6 : 1)
                }
                .foregroundStyle(.white)
                .padding(24)
                .frame(maxWidth: 480)
                .frame(maxWidth: .infinity)
            }
        }
        .onAppear {
            name = store.data.cfg.name ?? ""
            if let s = store.data.cfg.start { start = Day.date(s) }
        }
        .interactiveDismissDisabled()
    }
}
