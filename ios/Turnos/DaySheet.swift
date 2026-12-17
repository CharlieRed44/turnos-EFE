import SwiftUI

struct DaySheet: View {
    @EnvironmentObject var store: Store
    @Environment(\.dismiss) private var dismiss
    let day: Int

    @State private var xi = 8 * 60
    @State private var xt = 12 * 60
    @State private var reason = extraReasons[0]
    @State private var note = ""
    @State private var didInit = false

    var body: some View {
        let c = store.code(day)
        let r = store.compute(day, day)[day] ?? Acc()
        let off = !c.isWorkShift
        let items = store.data.ex.filter { $0.day == day }
        let needsNote = off && note.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        NavigationStack {
            Form {
                Section {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("\(c.name)\(store.schedule(c).isEmpty ? "" : " · " + store.schedule(c))").font(.headline)
                        if let h = store.holName(day) { Text("Feriado: \(h)").foregroundStyle(accent) }
                        if store.data.ovr[Day.key(day)] != nil { Text("Turno cambiado a mano").font(.caption).foregroundStyle(.secondary) }
                    }
                    LazyVGrid(columns: [GridItem(.flexible()), GridItem(.flexible()), GridItem(.flexible())], spacing: 8) {
                        stat("Turno", r.w); stat("Extra", r.x); stat("Nocturnas", r.n)
                        stat("Bono noct.", r.bono); stat("Feriado", r.f + r.fx); stat("Domingo", r.dom)
                    }
                }

                Section("Turno de este día") {
                    LazyVGrid(columns: [GridItem(.adaptive(minimum: 96))], spacing: 8) {
                        ForEach(Code.allCases) { k in
                            Button { store.setCode(day, k) } label: {
                                Text(k.name).font(.subheadline.weight(.semibold)).frame(maxWidth: .infinity, minHeight: 40)
                                    .foregroundStyle(k.fg).background(k.bg, in: RoundedRectangle(cornerRadius: 10))
                                    .overlay(RoundedRectangle(cornerRadius: 10).stroke(Color.primary, lineWidth: k == c ? 3 : 0))
                            }
                            .buttonStyle(.plain)
                        }
                    }
                    if store.data.ovr[Day.key(day)] != nil {
                        Button("Volver al ciclo (\(store.cyc(day).name))") { store.setCode(day, nil) }
                    }
                }

                if !items.isEmpty {
                    Section("Horas extra registradas") {
                        ForEach(items) { e in
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(hhmm(e.i))–\(hhmm(e.t)) · \(fh(e.minutes)) h").bold()
                                if !e.reason.isEmpty { Text(e.reason).font(.subheadline) }
                                if !e.note.isEmpty { Text(e.note).font(.subheadline).foregroundStyle(.secondary) }
                            }
                        }
                        .onDelete { idx in
                            let ids = idx.map { items[$0].id }
                            store.data.ex.removeAll { ids.contains($0.id) }
                        }
                    }
                }

                Section {
                    DatePicker("Desde", selection: timeBinding(get: { xi }, set: { xi = $0 }), displayedComponents: .hourAndMinute)
                    DatePicker("Hasta", selection: timeBinding(get: { xt }, set: { xt = $0 }), displayedComponents: .hourAndMinute)
                    Picker("Motivo", selection: $reason) { ForEach(extraReasons, id: \.self) { Text($0) } }
                    TextField(off ? "Justificación (obligatoria)" : "Justificación (opcional)", text: $note, axis: .vertical)
                        .lineLimit(2...6)
                    Button {
                        store.data.ex.append(Extra(day: day, i: xi, t: xt, note: note.trimmingCharacters(in: .whitespacesAndNewlines),
                                                   reason: reason, offShift: off))
                        note = ""
                    } label: {
                        Label("Agregar \(fh(xt > xi ? xt - xi : xt + 1440 - xi)) h extra", systemImage: "plus.circle.fill")
                    }
                    .disabled(xi == xt || needsNote)
                } header: {
                    Text(off ? "Trabajo en día sin turno" : "Agregar horas extra")
                } footer: {
                    Text(off
                         ? "Hoy no tienes turno (\(c.name)). Escribe qué hiciste y por qué; todas estas horas cuentan como extra y aparecen en el informe."
                         : "Alargue de turno, doblaje u otra hora fuera del horario. Si termina después de medianoche, se cuenta hasta el día siguiente.")
                }
            }
            .navigationTitle(Day.long(day).capitalized)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .confirmationAction) { Button("Listo") { dismiss() } } }
            .onAppear {
                guard !didInit else { return }
                didInit = true
                switch c {
                case .D: xi = store.data.cfg.dF; xt = store.data.cfg.dF + 60
                case .N: xi = store.data.cfg.nF; xt = store.data.cfg.nF + 60
                default: xi = 8 * 60; xt = 12 * 60
                }
            }
        }
        .presentationDetents([.medium, .large])
    }

    private func stat(_ t: String, _ m: Int) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(fh(m)).font(.title3.weight(.heavy))
            Text(t).font(.caption).foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
