import SwiftUI
import UniformTypeIdentifiers

struct SettingsScreen: View {
    @EnvironmentObject var store: Store
    @State private var hDate = Date()
    @State private var hName = ""
    @State private var importing = false
    @State private var msg = ""

    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Tu nombre", text: Binding(
                        get: { store.data.cfg.name ?? "" },
                        set: { store.data.cfg.name = String($0.prefix(60)) }))
                        .textContentType(.name)
                } header: { Text("Usuario") } footer: {
                    Text("Aparece en el título y en el informe de horas extra.")
                }

                Section {
                    DatePicker("1.er turno de Día", selection: Binding(
                        get: { Day.date(store.data.cfg.start ?? Day.today) },
                        set: { store.data.cfg.start = Day.from(date: $0) }), displayedComponents: .date)
                    time("Día desde", \.dI); time("Día hasta", \.dF)
                    time("Noche desde", \.nI); time("Noche hasta", \.nF)
                } header: { Text("Rotación") } footer: {
                    Text("Ciclo de 16 días: 4 Día · 4 Descanso · 4 Noche · 1 Reposo · 3 Descanso. Elige cualquier fecha en que hayas tenido tu primer turno de Día de un ciclo. La Noche se anota en el día en que empieza.")
                }

                Section("Horas nocturnas") {
                    time("Nocturno desde", \.ns); time("Nocturno hasta", \.ne)
                    number("Bono día de reposo (h)", $store.data.cfg.bR)
                    number("Bono 1.er descanso (h)", $store.data.cfg.bL)
                }

                Section {
                    Toggle("Horas de turno en feriado son extra", isOn: $store.data.cfg.heF)
                    Toggle("Exceso sobre jornada semanal es extra", isOn: $store.data.cfg.heS)
                    number("Jornada semanal (h)", $store.data.cfg.jor)
                    Stepper("Día de corte: \(store.data.cfg.corte)", value: $store.data.cfg.corte, in: 1...28)
                } header: { Text("Horas extra") } footer: {
                    Text("Las horas que registras a mano en un día (con su motivo y justificación) siempre cuentan como extra.")
                }

                Section {
                    number("Sueldo base mensual ($)", $store.data.cfg.sueldo)
                    number("Recargo hora extra (%)", $store.data.cfg.rec)
                } header: { Text("Valor estimado") } footer: {
                    Text("Valor hora = sueldo ÷ 30 × 28 ÷ (jornada semanal × 4). Hora extra = valor hora × (1 + recargo).")
                }

                Section {
                    DatePicker("Fecha", selection: $hDate, displayedComponents: .date)
                    TextField("Nombre (ej. Elecciones)", text: $hName)
                    Button("Agregar feriado") {
                        let k = Day.key(Day.from(date: hDate))
                        store.data.cfg.fx.removeAll { $0.f == k }
                        store.data.cfg.fx.append(CustomHoliday(f: k, n: hName.trimmingCharacters(in: .whitespaces)))
                        store.data.cfg.fq.removeAll { $0 == k }
                        hName = ""
                    }
                    ForEach(store.data.cfg.fx.sorted { $0.f < $1.f }) { f in
                        LabeledContent(f.n.isEmpty ? "Feriado" : f.n, value: f.f)
                    }
                    .onDelete { idx in
                        let s = store.data.cfg.fx.sorted { $0.f < $1.f }
                        let ks = idx.map { s[$0].f }
                        store.data.cfg.fx.removeAll { ks.contains($0.f) }
                    }
                    ForEach(store.data.cfg.fq.sorted(), id: \.self) { k in
                        HStack {
                            Text("\(k) quitado").foregroundStyle(.secondary)
                            Spacer()
                            Button("Restaurar") { store.data.cfg.fq.removeAll { $0 == k } }
                        }
                    }
                } header: { Text("Feriados propios") } footer: {
                    Text("Para elecciones, feriados regionales o fechas que la app no tenga. Desliza para borrar.")
                }

                Section {
                    ShareLink(item: store.backupURL()) { Label("Exportar respaldo", systemImage: "square.and.arrow.up") }
                    Button { importing = true } label: { Label("Restaurar respaldo", systemImage: "square.and.arrow.down") }
                    if !msg.isEmpty { Text(msg).font(.footnote).foregroundStyle(.secondary) }
                } header: { Text("Respaldo") }
            }
            .navigationTitle("Ajustes")
            .fileImporter(isPresented: $importing, allowedContentTypes: [.json]) { r in
                if case .success(let u) = r { msg = store.restore(from: u) ? "Respaldo restaurado." : "El archivo no es un respaldo válido." }
            }
        }
    }

    private func time(_ t: String, _ kp: WritableKeyPath<Config, Int>) -> some View {
        DatePicker(t, selection: timeBinding(get: { store.data.cfg[keyPath: kp] },
                                             set: { store.data.cfg[keyPath: kp] = $0 }),
                   displayedComponents: .hourAndMinute)
    }

    private func number(_ t: String, _ v: Binding<Double>) -> some View {
        LabeledContent(t) {
            TextField("0", value: v, format: .number)
                .keyboardType(.decimalPad)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: 120)
        }
    }
}
