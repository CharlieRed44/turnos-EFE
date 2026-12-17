import SwiftUI

struct SelDay: Identifiable { let id: Int }
struct HolItem: Identifiable { let day: Int; let name: String; var id: Int { day } }

struct CalendarScreen: View {
    @EnvironmentObject var store: Store
    @State private var sel: SelDay?
    private let cols = Array(repeating: GridItem(.flexible(), spacing: 4), count: 7)

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    BrandHeader()
                    TodayCard()
                    if store.data.cfg.start == nil {
                        Text("Ve a Ajustes e indica la fecha de tu primer turno de Día de un ciclo para que el calendario calce con tu rotación.")
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(.white)
                            .padding()
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(accent, in: RoundedRectangle(cornerRadius: 14))
                    }
                    MonthHeader()
                    grid
                    legend
                    holidayList
                }
                .padding()
            }
            .navigationTitle(store.firstName.isEmpty ? "Mis turnos" : "Turnos de \(store.firstName)")
            .sheet(item: $sel) { d in DaySheet(day: d.id) }
        }
    }

    private var grid: some View {
        let (a, b) = store.monthRange
        let R = store.compute(a, b)
        let off = (Day.weekday(a) + 6) % 7
        return VStack(spacing: 4) {
            LazyVGrid(columns: cols, spacing: 4) {
                ForEach(Array(["L", "M", "X", "J", "V", "S", "D"].enumerated()), id: \.offset) { pair in
                    Text(pair.element).font(.caption.weight(.semibold)).foregroundStyle(.secondary)
                }
            }
            LazyVGrid(columns: cols, spacing: 4) {
                ForEach(0..<off, id: \.self) { _ in Color.clear.frame(height: 10) }
                ForEach(a...b, id: \.self) { i in
                    Button { sel = SelDay(id: i) } label: {
                        DayCell(i: i, code: store.code(i), hol: store.holName(i), extra: R[i]?.x ?? 0)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private var legend: some View {
        HStack(spacing: 12) {
            ForEach([Code.D, .N, .R, .L], id: \.self) { c in
                HStack(spacing: 4) {
                    RoundedRectangle(cornerRadius: 3).fill(c.bg).frame(width: 12, height: 12)
                        .overlay(RoundedRectangle(cornerRadius: 3).stroke(Color.secondary.opacity(0.3)))
                    Text("\(c.rawValue) \(c.name)")
                }
            }
            HStack(spacing: 4) { RoundedRectangle(cornerRadius: 3).fill(accent).frame(width: 12, height: 12); Text("Feriado") }
        }
        .font(.caption)
        .foregroundStyle(.secondary)
    }

    private var holidayList: some View {
        let (a, b) = store.monthRange
        let items: [HolItem] = (a...b).compactMap { i in store.holName(i).map { HolItem(day: i, name: $0) } }
        return VStack(alignment: .leading, spacing: 8) {
            Text("Feriados del mes").font(.headline)
            if items.isEmpty { Text("Sin feriados este mes.").foregroundStyle(.secondary) }
            ForEach(items) { item in
                let i = item.day, n = item.name
                HStack {
                    Text("\(Day.ymd(i).d)").bold().foregroundStyle(accent)
                    VStack(alignment: .leading) {
                        Text(n)
                        Text("Tu turno: \(store.code(i).name)").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Button("No aplica") { store.data.cfg.fq.append(Day.key(i)) }.font(.caption)
                }
                Divider()
            }
        }
    }
}

struct DayCell: View {
    let i: Int, code: Code, hol: String?, extra: Int

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top) {
                Text("\(Day.ymd(i).d)").font(.subheadline.weight(.bold))
                    .foregroundStyle(hol != nil && code == .L ? accent : code.fg)
                Spacer(minLength: 0)
                if extra > 0 {
                    Text("+\(fh(extra))").font(.system(size: 9, weight: .bold)).foregroundStyle(.white)
                        .padding(.horizontal, 3).background(accent, in: RoundedRectangle(cornerRadius: 4))
                }
            }
            Spacer(minLength: 0)
            Text(code.rawValue).font(.system(size: 20, weight: .heavy)).foregroundStyle(code.fg)
        }
        .padding(5)
        .frame(maxWidth: .infinity)
        .aspectRatio(0.9, contentMode: .fit)
        .background(code.bg, in: RoundedRectangle(cornerRadius: 10))
        .overlay(alignment: .bottom) {
            if hol != nil { Rectangle().fill(accent).frame(height: 4).clipShape(RoundedRectangle(cornerRadius: 2)) }
        }
        .overlay {
            if i == Day.today { RoundedRectangle(cornerRadius: 10).stroke(Color.primary, lineWidth: 3) }
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("\(Day.long(i)): \(code.name)\(hol.map { ", feriado \($0)" } ?? "")")
    }
}

struct TodayCard: View {
    @EnvironmentObject var store: Store

    var body: some View {
        let t = Day.today, c = store.code(t)
        let next = ((t + 1)..<(t + 20)).first { store.code($0).isWorkShift }
        HStack(spacing: 14) {
            Text(c.rawValue).font(.system(size: 30, weight: .heavy)).foregroundStyle(c == .L ? .white : c.fg)
                .frame(width: 62, height: 62)
                .background(c == .L ? Color(white: 0.25) : c.bg, in: RoundedRectangle(cornerRadius: 14))
            VStack(alignment: .leading, spacing: 2) {
                Text("Hoy: \(c.name)\(store.schedule(c).isEmpty ? "" : " · " + store.schedule(c))").font(.headline)
                if let h = store.holName(t) { Text("Feriado: \(h)").font(.subheadline).foregroundStyle(accent) }
                if let n = next {
                    let nc = store.code(n)
                    Text("Próximo: \(nc.name) el \(Day.long(n)) (\(store.schedule(nc)))").font(.subheadline).foregroundStyle(.secondary)
                }
            }
            Spacer(minLength: 0)
        }
        .padding()
        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 16))
    }
}
