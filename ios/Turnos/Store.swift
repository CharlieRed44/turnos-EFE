import Foundation
import SwiftUI

struct Acc {
    var w = 0, x = 0, n = 0, f = 0, fx = 0, dom = 0, bono = 0
}

struct Summary {
    var w = 0, x = 0, n = 0, f = 0, fx = 0, dom = 0, bono = 0
    var ws = 0, heF = 0, heS = 0, he = 0
}

final class Store: ObservableObject {
    @Published var data: AppData {
        didSet { holCache.removeAll(); save() }
    }
    @Published var vy: Int
    @Published var vm: Int   // 1…12

    private var holCache: [Int: [String: String]] = [:]
    private let url = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        .appendingPathComponent("turnos.json")

    static let cycle: [Code] = [.D, .D, .D, .D, .L, .L, .L, .L, .N, .N, .N, .N, .R, .L, .L, .L]

    init() {
        if let d = try? Data(contentsOf: url), let v = try? JSONDecoder().decode(AppData.self, from: d) {
            data = v
        } else {
            data = AppData()
        }
        let t = Day.ymd(Day.today)
        vy = t.y
        vm = t.m
    }

    private func save() {
        if let d = try? JSONEncoder().encode(data) { try? d.write(to: url, options: .atomic) }
    }

    func shiftMonth(_ delta: Int) {
        var m = vm + delta, y = vy
        if m < 1 { m = 12; y -= 1 }
        if m > 12 { m = 1; y += 1 }
        vy = y; vm = m
    }

    var monthRange: (Int, Int) {
        let a = Day.index(vy, vm, 1)
        let b = (vm == 12 ? Day.index(vy + 1, 1, 1) : Day.index(vy, vm + 1, 1)) - 1
        return (a, b)
    }

    // MARK: Turnos

    var firstName: String {
        (data.cfg.name ?? "").split(separator: " ").first.map(String.init) ?? ""
    }

    var startIndex: Int { data.cfg.start ?? Day.today }

    func cyc(_ i: Int) -> Code {
        Store.cycle[((i - startIndex) % 16 + 16) % 16]
    }

    func code(_ i: Int) -> Code { data.ovr[Day.key(i)] ?? cyc(i) }

    func setCode(_ i: Int, _ c: Code?) {
        let k = Day.key(i)
        if let c = c, c != cyc(i) { data.ovr[k] = c } else { data.ovr[k] = nil }
    }

    func schedule(_ c: Code) -> String {
        switch c {
        case .D: return "\(hhmm(data.cfg.dI))–\(hhmm(data.cfg.dF))"
        case .N: return "\(hhmm(data.cfg.nI))–\(hhmm(data.cfg.nF))"
        default: return ""
        }
    }

    // MARK: Feriados de Chile

    static func easter(_ y: Int) -> Int {
        let a = y % 19, b = y / 100, c = y % 100, d = b / 4, e = b % 4
        let f = (b + 8) / 25, g = (b - f + 1) / 3
        let h = (19 * a + b - d - g + 15) % 30
        let i = c / 4, k = c % 4
        let l = (32 + 2 * e + 2 * i - h - k) % 7
        let m = (a + 11 * h + 22 * l) / 451
        let mo = (h + l - 7 * m + 114) / 31
        let da = (h + l - 7 * m + 114) % 31 + 1
        return Day.index(y, mo, da)
    }

    /// Día del solsticio de invierno en Chile (Día de los Pueblos Indígenas)
    static let solstice: [Int: Int] = [2024: 20, 2025: 20, 2026: 21, 2027: 21, 2028: 20, 2029: 20, 2030: 21,
                                       2031: 21, 2032: 20, 2033: 20, 2034: 21, 2035: 21, 2036: 20,
                                       2037: 20, 2038: 21, 2039: 21, 2040: 20]

    func holidays(_ y: Int) -> [String: String] {
        if let h = holCache[y] { return h }
        var m: [String: String] = [:]
        func add(_ mo: Int, _ d: Int, _ n: String) { m[Day.key(Day.index(y, mo, d))] = n }

        add(1, 1, "Año Nuevo")
        add(5, 1, "Día del Trabajo")
        add(5, 21, "Día de las Glorias Navales")
        add(6, Store.solstice[y] ?? 21, "Día de los Pueblos Indígenas")
        add(7, 16, "Virgen del Carmen")
        add(8, 15, "Asunción de la Virgen")
        add(9, 18, "Independencia Nacional")
        add(9, 19, "Glorias del Ejército")
        add(11, 1, "Todos los Santos")
        add(12, 8, "Inmaculada Concepción")
        add(12, 25, "Navidad")

        let e = Store.easter(y)
        m[Day.key(e - 2)] = "Viernes Santo"
        m[Day.key(e - 1)] = "Sábado Santo"

        // Ley 19.668: martes, miércoles o jueves → lunes anterior; viernes → lunes siguiente
        func moved(_ mo: Int, _ d: Int, _ n: String) {
            var i = Day.index(y, mo, d)
            let w = Day.weekday(i)
            if (2...4).contains(w) { i -= w - 1 } else if w == 5 { i += 3 }
            m[Day.key(i)] = n
        }
        moved(6, 29, "San Pedro y San Pablo")
        moved(10, 12, "Encuentro de Dos Mundos")

        // Ley 20.299: martes → viernes anterior; miércoles → viernes siguiente
        var o = Day.index(y, 10, 31)
        let wo = Day.weekday(o)
        if wo == 2 { o -= 4 } else if wo == 3 { o += 2 }
        m[Day.key(o)] = "Día de las Iglesias Evangélicas"

        // Fiestas Patrias adicionales (leyes 20.215 y 20.983)
        let w18 = Day.weekday(Day.index(y, 9, 18))
        if w18 == 2 || w18 == 6 { add(9, 17, "Fiestas Patrias (adicional)") }
        if Day.weekday(Day.index(y, 9, 19)) == 4 { add(9, 20, "Fiestas Patrias (adicional)") }

        for f in data.cfg.fx where f.f.hasPrefix("\(y)-") { m[f.f] = f.n.isEmpty ? "Feriado" : f.n }
        for f in data.cfg.fq { m[f] = nil }

        holCache[y] = m
        return m
    }

    func holName(_ i: Int) -> String? { holidays(Day.ymd(i).y)[Day.key(i)] }

    // MARK: Cálculo de horas

    func compute(_ a: Int, _ b: Int) -> [Int: Acc] {
        var R: [Int: Acc] = [:]
        for i in a...b { R[i] = Acc() }
        let c = data.cfg

        func iv(_ i: Int, _ s0: Int, _ e0: Int, _ x: Bool) -> (s: Int, e: Int, x: Bool) {
            let s = i * 1440 + s0
            var e = i * 1440 + e0
            if e <= s { e += 1440 }
            return (s, e, x)
        }
        func ovl(_ s: Int, _ e: Int, _ p: Int, _ q: Int) -> Int { max(0, min(e, q) - max(s, p)) }

        var L: [(s: Int, e: Int, x: Bool)] = []
        for i in (a - 1)...b {
            switch code(i) {
            case .D: L.append(iv(i, c.dI, c.dF, false))
            case .N: L.append(iv(i, c.nI, c.nF, false))
            default: break
            }
        }
        for e in data.ex where e.day >= a - 1 && e.day <= b { L.append(iv(e.day, e.i, e.t, true)) }

        for v in L {
            for k in (v.s / 1440)...((v.e - 1) / 1440) {
                guard var r = R[k] else { continue }
                let b0 = k * 1440
                let s = max(v.s, b0), e = min(v.e, b0 + 1440), len = e - s
                if len <= 0 { continue }
                if v.x { r.x += len } else { r.w += len }
                r.n += c.ne <= c.ns
                    ? ovl(s, e, b0, b0 + c.ne) + ovl(s, e, b0 + c.ns, b0 + 1440)
                    : ovl(s, e, b0 + c.ns, b0 + c.ne)
                if holName(k) != nil { if v.x { r.fx += len } else { r.f += len } }
                if Day.weekday(k) == 0 { r.dom += len }
                R[k] = r
            }
        }
        for i in a...b {
            let cd = code(i)
            if cd == .R { R[i]!.bono += Int(c.bR * 60) }
            else if cd == .L && code(i - 1) == .R { R[i]!.bono += Int(c.bL * 60) }
        }
        return R
    }

    func period(_ y: Int, _ m: Int) -> (Int, Int) {
        let c = min(28, max(1, data.cfg.corte))
        if c == 1 {
            let a = Day.index(y, m, 1)
            let b = (m == 12 ? Day.index(y + 1, 1, 1) : Day.index(y, m + 1, 1)) - 1
            return (a, b)
        }
        let (py, pm) = m == 1 ? (y - 1, 12) : (y, m - 1)
        return (Day.index(py, pm, c), Day.index(y, m, c) - 1)
    }

    func summary(_ a: Int, _ b: Int) -> Summary {
        let R = compute(a - 6, b + 6)
        var t = Summary()
        for i in a...b {
            let r = R[i]!
            t.w += r.w; t.x += r.x; t.n += r.n; t.f += r.f; t.fx += r.fx; t.dom += r.dom; t.bono += r.bono
        }
        for i in a...b where Day.weekday(i) == 0 {
            var s = 0
            for j in (i - 6)...i { s += R[j]!.w - R[j]!.f }
            t.ws += max(0, s - Int(data.cfg.jor * 60))
        }
        t.heF = data.cfg.heF ? t.f : 0
        t.heS = data.cfg.heS ? t.ws : 0
        t.he = t.x + t.heF + t.heS
        return t
    }

    var hourValue: Double {
        let j = data.cfg.jor > 0 ? data.cfg.jor : 42
        return data.cfg.sueldo / 30 * 28 / (j * 4)
    }

    // MARK: Exportar

    func csv(_ a: Int, _ b: Int) -> String {
        let R = compute(a, b)
        var rows = ["Fecha;Día;Turno;Horas turno;Horas extra;Horas nocturnas;Bono nocturno;Feriado;Horas en feriado"]
        for i in a...b {
            let r = R[i]!
            rows.append([Day.key(i), Day.weekdays[Day.weekday(i)], code(i).name, fh(r.w), fh(r.x),
                         fh(r.n), fh(r.bono), holName(i) ?? "", fh(r.f + r.fx)].joined(separator: ";"))
        }
        return rows.joined(separator: "\n")
    }

    func extras(_ a: Int, _ b: Int) -> [Extra] {
        data.ex.filter { $0.day >= a && $0.day <= b }.sorted { ($0.day, $0.i) < ($1.day, $1.i) }
    }

    /// Informe de horas extra con motivo y justificación, listo para enviar.
    func report(_ a: Int, _ b: Int) -> String {
        let xs = extras(a, b)
        let nm = (data.cfg.name ?? "").trimmingCharacters(in: .whitespaces)
        var s = "EFE Trenes de Chile · Tráfico Alameda\nINFORME DE HORAS EXTRA\n" + (nm.isEmpty ? "" : "Trabajador: \(nm)\n") + "Período: \(Day.key(a)) al \(Day.key(b))\n\n"
        if xs.isEmpty { return s + "Sin horas extra registradas.\n" }
        var total = 0
        for e in xs {
            total += e.minutes
            let c = code(e.day)
            s += "• \(Day.long(e.day)) — \(hhmm(e.i)) a \(hhmm(e.t)) (\(fh(e.minutes)) h)\n"
            s += "  Turno del día: \(c.name)\(e.offShift ? " (día sin turno)" : "")\n"
            if !e.reason.isEmpty { s += "  Motivo: \(e.reason)\n" }
            if !e.note.isEmpty { s += "  Justificación: \(e.note)\n" }
            s += "\n"
        }
        return s + "Total registrado: \(fh(total)) h\n"
    }

    func backupURL() -> URL {
        let u = FileManager.default.temporaryDirectory.appendingPathComponent("Respaldo turnos.json")
        if let d = try? JSONEncoder().encode(data) { try? d.write(to: u, options: .atomic) }
        return u
    }

    func restore(from u: URL) -> Bool {
        let ok = u.startAccessingSecurityScopedResource()
        defer { if ok { u.stopAccessingSecurityScopedResource() } }
        guard let d = try? Data(contentsOf: u), let v = try? JSONDecoder().decode(AppData.self, from: d) else { return false }
        data = v
        return true
    }
}
