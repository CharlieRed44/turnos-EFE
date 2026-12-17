import SwiftUI

struct SummaryScreen: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let (a, b) = store.period(store.vy, store.vm)
        let t = store.summary(a, b)
        let xs = store.extras(a, b)
        let ta = Day.ymd(a), tb = Day.ymd(b)

        NavigationStack {
            List {
                Section {
                    BrandHeader()
                        .listRowInsets(EdgeInsets(top: 8, leading: 12, bottom: 8, trailing: 12))
                    MonthHeader()
                    Text("Del \(ta.d) de \(Day.months[ta.m - 1]) al \(tb.d) de \(Day.months[tb.m - 1]) de \(String(tb.y))")
                        .font(.subheadline).foregroundStyle(.secondary)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Horas extra").font(.subheadline)
                        Text(fh(t.he)).font(.system(size: 60, weight: .heavy))
                        if store.data.cfg.sueldo > 0 {
                            Text("Valor estimado \(clp(store.hourValue * (1 + store.data.cfg.rec / 100) * Double(t.he) / 60))")
                                .font(.subheadline.weight(.semibold))
                        }
                    }
                    .foregroundStyle(.white)
                    .padding()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(accent, in: RoundedRectangle(cornerRadius: 18))
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                }

                Section("Desglose de horas extra") {
                    row("Registradas (con justificación)", t.x)
                    row("Turno en feriado", t.heF)
                    if store.data.cfg.heS { row("Exceso semanal", t.heS) }
                }

                Section("Horas del período") {
                    row("Horas de turno trabajadas", t.w + t.x)
                    row("Horas nocturnas trabajadas", t.n)
                    row("Bono nocturno (reposo y 1.er descanso)", t.bono)
                    row("Total horas nocturnas", t.n + t.bono)
                    row("Horas en feriado", t.f + t.fx)
                    row("Horas en domingo", t.dom)
                    if store.data.cfg.sueldo > 0 {
                        LabeledContent("Valor hora ordinaria", value: clp(store.hourValue))
                    }
                }

                Section {
                    if xs.isEmpty {
                        Text("Aún no registras horas extra en este período. Toca un día del calendario para agregarlas.")
                            .foregroundStyle(.secondary)
                    }
                    ForEach(xs) { e in
                        VStack(alignment: .leading, spacing: 3) {
                            HStack {
                                Text("\(Day.long(e.day))").bold()
                                Spacer()
                                Text("\(fh(e.minutes)) h").bold().foregroundStyle(accent)
                            }
                            Text("\(hhmm(e.i))–\(hhmm(e.t)) · \(store.code(e.day).name)\(e.offShift ? " (sin turno)" : "")")
                                .font(.subheadline).foregroundStyle(.secondary)
                            if !e.reason.isEmpty { Text(e.reason).font(.subheadline.weight(.semibold)) }
                            if !e.note.isEmpty { Text(e.note).font(.subheadline) }
                        }
                    }
                    .onDelete { idx in
                        let ids = idx.map { xs[$0].id }
                        store.data.ex.removeAll { ids.contains($0.id) }
                    }
                } header: {
                    Text("Horas extra registradas")
                }

                Section {
                    ShareLink(item: store.report(a, b)) { Label("Enviar informe de horas extra", systemImage: "doc.text") }
                    ShareLink(item: store.csv(a, b)) { Label("Compartir detalle diario (CSV)", systemImage: "tablecells") }
                }
            }
            .navigationTitle("Resumen")
        }
    }

    private func row(_ t: String, _ m: Int) -> some View {
        LabeledContent(t) { Text("\(fh(m)) h").bold() }
    }
}
