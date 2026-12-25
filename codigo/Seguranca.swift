import AppKit
import SwiftUI

/// Exame de segurança do Mac: só lê o que o macOS informa, sem senha de administrador. Nada sai daqui.
final class Seguranca: ObservableObject {
    static let eu = Seguranca()
    struct Ponto: Identifiable, Equatable {
        let id: String, icone: String, bom: String, ruim: String, ajustes: String?
        var certo: Bool?
    }

    static let lista = [
        Ponto(
            id: "Disco cifrado",
            icone: "lock.fill",
            bom: "Sem a senha, ninguém lê seus arquivos.",
            ruim: "Ligue o FileVault: se o Mac for roubado, os arquivos ficam abertos.",
            ajustes: "com.apple.settings.PrivacySecurity.extension?FileVault"
        ),
        Ponto(
            id: "Firewall",
            icone: "flame",
            bom: "Conexões que chegam de fora são filtradas.",
            ruim: "Ligue para filtrar conexões que chegam de fora.",
            ajustes: "com.apple.Network-Settings.extension?Firewall"
        ),
        Ponto(
            id: "Senha ao voltar",
            icone: "key",
            bom: "O Mac pede a senha depois que a tela apaga.",
            ruim: "Peça a senha em até 5 minutos depois que a tela apaga.",
            ajustes: "com.apple.Lock-Screen-Settings.extension"
        ),
        Ponto(
            id: "macOS em dia",
            icone: "arrow.down.circle",
            bom: "Nenhuma atualização desta versão esperando.",
            ruim: "Há uma atualização do macOS esperando.",
            ajustes: "com.apple.Software-Update-Settings.extension"
        ),
        Ponto(
            id: "Correções automáticas",
            icone: "bandage",
            bom: "Correções de segurança entram sozinhas.",
            ruim: "Ligue as respostas de segurança nas atualizações automáticas.",
            ajustes: "com.apple.Software-Update-Settings.extension"
        ),
        Ponto(
            id: "Acesso remoto",
            icone: "antenna.radiowaves.left.and.right",
            bom: "Login remoto e compartilhamento de tela desligados.",
            ruim: "Login remoto ou compartilhamento de tela está ligado. Desligue se não usa.",
            ajustes: "com.apple.Sharing-Settings.extension"
        ),
        Ponto(
            id: "Apps verificados",
            icone: "checkmark.seal",
            bom: "O macOS confere os apps antes de abrir.",
            ruim: "O Gatekeeper está desligado: qualquer app abre sem conferência.",
            ajustes: "com.apple.settings.PrivacySecurity.extension?Security"
        ),
        Ponto(
            id: "Sistema protegido",
            icone: "shield",
            bom: "Os arquivos do macOS não podem ser alterados.",
            ruim: "A proteção do sistema (SIP) está desligada. Só dá para ligar na Recuperação do macOS.",
            ajustes: nil
        ),
    ]
    @Published var pontos = Seguranca.lista
    @Published var olhando = false
    var lidos: Int { pontos.filter { $0.certo != nil }.count }
    var certos: Int { pontos.filter { $0.certo == true }.count }

    @MainActor func examina() async {
        guard !olhando else { return }
        olhando = true
        let r = await Task.detached { Self.le() }.value
        pontos = Self.lista.map {
            var p = $0
            p.certo = r[p.id]
            return p
        }
        olhando = false
    }

    static func roda(_ programa: String, _ a: String...) -> String {
        let p = Process()
        let sai = Pipe()
        p.executableURL = URL(fileURLWithPath: programa)
        p.arguments = a
        p.standardOutput = sai
        p.standardError = sai
        p.standardInput = FileHandle.nullDevice
        guard (try? p.run()) != nil else { return "" }
        let d = sai.fileHandleForReading.readDataToEndOfFile()
        p.waitUntilExit()
        return String(data: d, encoding: .utf8) ?? ""
    }

    /// Sim, não ou nil quando a resposta não é nenhuma das conhecidas.
    static func diz(_ t: String, _ sim: String, _ nao: String) -> Bool? { t.contains(sim) ? true : t.contains(nao) ? false : nil }

    static func tela(_ t: String) -> Bool? {
        if t.contains("screenLock is off") { return false }
        if t.contains("immediate") { return true }
        guard let q = t.range(of: "[0-9]+(?= seconds)", options: .regularExpression) else { return nil }
        return Int(t[q]).map { $0 <= 300 }
    }

    static func emDia(_ d: [String: Any]) -> Bool? {
        guard d["LastSuccessfulDate"] != nil || d["LastFullSuccessfulDate"] != nil || d["RecommendedUpdates"] != nil else { return nil }
        return !(d["RecommendedUpdates"] as? [[String: Any]] ?? []).contains {
            let k = $0["Product Key"] as? String ?? ""
            return k.hasPrefix("MSU_") && !k.hasSuffix("_major")
        }  // trocar para o macOS seguinte é escolha da pessoa
    }

    static func aberta(_ porta: UInt16) -> Bool {
        let s = socket(AF_INET, SOCK_STREAM, 0)
        defer { close(s) }
        var a = sockaddr_in()
        a.sin_family = sa_family_t(AF_INET)
        a.sin_addr.s_addr = inet_addr("127.0.0.1")
        a.sin_port = porta.bigEndian
        return withUnsafePointer(to: &a) {
            $0.withMemoryRebound(to: sockaddr.self, capacity: 1) { connect(s, $0, socklen_t(MemoryLayout<sockaddr_in>.size)) == 0 }
        }
    }

    static func le() -> [String: Bool] {
        var r: [String: Bool] = [:]
        r["Disco cifrado"] = diz(roda("/usr/bin/fdesetup", "status"), "FileVault is On", "FileVault is Off")
        r["Firewall"] = diz(roda("/usr/libexec/ApplicationFirewall/socketfilterfw", "--getglobalstate"), "enabled", "disabled")
        r["Apps verificados"] = diz(roda("/usr/sbin/spctl", "--status"), "assessments enabled", "assessments disabled")
        r["Sistema protegido"] = diz(roda("/usr/bin/csrutil", "status"), "status: enabled", "status: disabled")
        r["Senha ao voltar"] = tela(roda("/usr/sbin/sysadminctl", "-screenLock", "status"))
        if let d = NSDictionary(contentsOfFile: "/Library/Preferences/com.apple.SoftwareUpdate.plist") as? [String: Any] {
            r["macOS em dia"] = emDia(d)
            if let a = d["CriticalUpdateInstall"] as? Bool { r["Correções automáticas"] = a && d["ConfigDataInstall"] as? Bool != false }
        }
        r["Acesso remoto"] = !aberta(22) && !aberta(5900)
        return r
    }
}
