import Foundation
import SwiftUI

// MARK: - Códigos de turno

enum Code: String, Codable, CaseIterable, Identifiable {
    case D, N, R, L, V, LM, P
    var id: String { rawValue }

    var name: String {
        switch self {
        case .D: return "Día"
        case .N: return "Noche"
        case .R: return "Reposo"
        case .L: return "Descanso"
        case .V: return "Vacaciones"
        case .LM: return "Licencia"
        case .P: return "Permiso"
        }
    }

    var bg: Color {
        switch self {
        case .D: return Color(red: 1.00, green: 0.69, blue: 0.00)
        case .N: return Color(red: 0.17, green: 0.18, blue: 0.66)
        case .R: return Color(red: 0.48, green: 0.25, blue: 0.94)
        case .L: return Color(.secondarySystemBackground)
        default: return Color(red: 0.06, green: 0.54, blue: 0.42)
        }
    }

    var fg: Color {
        switch self {
        case .D: return Color(red: 0.11, green: 0.08, blue: 0.0)
        case .L: return .primary
        default: return .white
        }
    }
}

let accent = Color(red: 1.0, green: 0.29, blue: 0.11)

// MARK: - Fechas como número de día (días desde 1970-01-01), sin husos horarios

enum Day {
    static func index(_ y0: Int, _ m: Int, _ d: Int) -> Int {
        let y = m <= 2 ? y0 - 1 : y0
        let era = (y >= 0 ? y : y - 399) / 400
        let yoe = y - era * 400
        let doy = (153 * (m > 2 ? m - 3 : m + 9) + 2) / 5 + d - 1
        let doe = yoe * 365 + yoe / 4 - yoe / 100 + doy
        return era * 146097 + doe - 719468
    }

    static func ymd(_ z0: Int) -> (y: Int, m: Int, d: Int) {
        let z = z0 + 719468
        let era = (z >= 0 ? z : z - 146096) / 146097
        let doe = z - era * 146097
        let yoe = (doe - doe / 1460 + doe / 36524 - doe / 146096) / 365
        let y = yoe + era * 400
        let doy = doe - (365 * yoe + yoe / 4 - yoe / 100)
        let mp = (5 * doy + 2) / 153
        let d = doy - (153 * mp + 2) / 5 + 1
        let m = mp < 10 ? mp + 3 : mp - 9
        return (m <= 2 ? y + 1 : y, m, d)
    }

    /// 0 = domingo … 6 = sábado
    static func weekday(_ i: Int) -> Int { ((i % 7 + 7) % 7 + 4) % 7 }

    static func key(_ i: Int) -> String {
        let t = ymd(i)
        return String(format: "%04d-%02d-%02d", t.y, t.m, t.d)
    }

    static func fromKey(_ s: String) -> Int? {
        let p = s.split(separator: "-").compactMap { Int($0) }
        guard p.count == 3 else { return nil }
        return index(p[0], p[1], p[2])
    }

    static func from(date: Date) -> Int {
        let c = Calendar.current.dateComponents([.year, .month, .day], from: date)
        return index(c.year!, c.month!, c.day!)
    }

    static func date(_ i: Int) -> Date {
        let t = ymd(i)
        return Calendar.current.date(from: DateComponents(year: t.y, month: t.m, day: t.d, hour: 12))!
    }

    static var today: Int { from(date: Date()) }

    static let months = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
                         "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
    static let weekdays = ["domingo", "lunes", "martes", "miércoles", "jueves", "viernes", "sábado"]

    static func long(_ i: Int) -> String {
        let t = ymd(i)
        return "\(weekdays[weekday(i)]) \(t.d) de \(months[t.m - 1])"
    }
}

// MARK: - Datos guardados

struct CustomHoliday: Codable, Hashable, Identifiable {
    var f: String      // "AAAA-MM-DD"
    var n: String
    var id: String { f }
}

struct Config: Codable, Equatable {
    var start: Int? = nil          // día de un 1.er turno de Día
    var dI = 7 * 60, dF = 19 * 60  // turno Día
    var nI = 23 * 60, nF = 7 * 60  // turno Noche
    var ns = 22 * 60, ne = 7 * 60  // rango nocturno
    var bR = 9.0                   // bono nocturno día de reposo (h)
    var bL = 9.0                   // bono nocturno 1.er descanso (h)
    var jor = 42.0                 // jornada semanal ordinaria (h)
    var sueldo = 0.0
    var rec = 50.0                 // recargo hora extra (%)
    var heF = true                 // horas en feriado = extra
    var heS = false                // exceso semanal = extra
    var corte = 1                  // día de corte del período
    var fx: [CustomHoliday] = []   // feriados propios
    var fq: [String] = []          // feriados quitados
    var name: String? = nil        // nombre de quien usa la app
    var ob: Bool? = nil            // bienvenida completada
}

let extraReasons = ["Llamado de emergencia", "Cobertura de turno", "Falla o contingencia en el SEP",
                     "Trabajo programado", "Capacitación", "Reunión", "Otro"]

struct Extra: Codable, Identifiable, Hashable {
    var id = UUID()
    var day: Int
    var i: Int          // minutos desde 00:00
    var t: Int
    var note: String    // justificación
    var reason: String = ""
    var offShift = false  // registrado en un día sin turno

    var minutes: Int { t > i ? t - i : t + 1440 - i }

    init(day: Int, i: Int, t: Int, note: String, reason: String, offShift: Bool) {
        self.day = day; self.i = i; self.t = t; self.note = note; self.reason = reason; self.offShift = offShift
    }

    init(from d: Decoder) throws {
        let c = try d.container(keyedBy: CodingKeys.self)
        id = try c.decodeIfPresent(UUID.self, forKey: .id) ?? UUID()
        day = try c.decode(Int.self, forKey: .day)
        i = try c.decode(Int.self, forKey: .i)
        t = try c.decode(Int.self, forKey: .t)
        note = try c.decodeIfPresent(String.self, forKey: .note) ?? ""
        reason = try c.decodeIfPresent(String.self, forKey: .reason) ?? ""
        offShift = try c.decodeIfPresent(Bool.self, forKey: .offShift) ?? false
    }
}

extension Code {
    var isWorkShift: Bool { self == .D || self == .N }
}

struct AppData: Codable {
    var cfg = Config()
    var ovr: [String: Code] = [:]
    var ex: [Extra] = []
}

// MARK: - Formato

let clLocale = Locale(identifier: "es_CL")

func fh(_ m: Int) -> String {
    let v = (Double(m) / 6).rounded() / 10
    return v.formatted(.number.precision(.fractionLength(0...1)).locale(clLocale))
}

func hhmm(_ m: Int) -> String { String(format: "%02d:%02d", (m / 60) % 24, m % 60) }

func clp(_ v: Double) -> String { "$" + Int(v.rounded()).formatted(.number.locale(clLocale)) }

func timeBinding(get: @escaping () -> Int, set: @escaping (Int) -> Void) -> Binding<Date> {
    Binding(
        get: {
            let m = get()
            return Calendar.current.date(bySettingHour: m / 60, minute: m % 60, second: 0, of: Date()) ?? Date()
        },
        set: {
            let c = Calendar.current.dateComponents([.hour, .minute], from: $0)
            set((c.hour ?? 0) * 60 + (c.minute ?? 0))
        }
    )
}
