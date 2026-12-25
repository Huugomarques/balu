import Foundation

// Confere como notas e lembretes de fora entram nos dados, num arquivo temporário.

let arquivo = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString + "/dados.json")
let dados = Dados(arquivo: arquivo)
let ontem = Date(timeIntervalSince1970: 1_700_000_000.123)
let hoje = ontem.addingTimeInterval(3600)
func nota(_ id: String, _ texto: String, _ data: Date) -> Nota { Nota(texto: texto, data: data, origem: id) }

// Lembretes: entra, muda de nome, conclui e não repete
dados.salvo.tarefas = [Tarefa(texto: "Pão")]
dados.recebe(lembretes: [Lembrete(id: "1", texto: "Pão"), Lembrete(id: "2", texto: "Leite")])
precondition(dados.salvo.tarefas.map(\.texto) == ["Pão", "Leite"] && dados.salvo.tarefas[0].origem == "1")
dados.recebe(lembretes: [Lembrete(id: "1", texto: "Pão integral")])
precondition(dados.salvo.tarefas.map(\.texto) == ["Pão integral", "Leite"] && !dados.salvo.tarefas[1].feita, "sumir não é concluir")
dados.recebe(lembretes: [], concluidos: ["2"])
precondition(dados.salvo.tarefas.map(\.feita) == [false, true])

// Feita aqui continua feita; apagada aqui não volta
dados.salvo.tarefas[0].feita = true
dados.salvo.tarefas.removeAll { $0.origem == "2" }
dados.recebe(lembretes: [Lembrete(id: "1", texto: "Pão integral"), Lembrete(id: "2", texto: "Leite")])
precondition(dados.salvo.tarefas.count == 1 && dados.salvo.tarefas[0].feita)

// Notas: a cópia antiga é reconhecida, a mudança chega e a edição feita aqui fica
dados.salvo.notas = [Nota(texto: "Antiga", data: ontem)]
precondition(dados.recebe(notas: [nota("a", "Antiga", ontem), nota("b", "Ideias", ontem)]) == 1)
precondition(dados.recebe(notas: [nota("a", "Antiga 2", hoje), nota("b", "Ideias", ontem)]) == 0)
precondition(dados.salvo.notas.map(\.texto) == ["Antiga 2", "Ideias"])
dados.texto(dados.salvo.notas[1].id).wrappedValue = "Ideias minhas"
dados.recebe(notas: [nota("b", "Ideias de lá", hoje)])
precondition(dados.salvo.notas[1].texto == "Ideias minhas")

// Apagada aqui não volta, nem depois de reabrir o app
dados.salvo.notas.removeAll { $0.origem == "a" }
let reaberto = Dados(arquivo: arquivo)
precondition(reaberto.salvo == dados.salvo)
reaberto.recebe(notas: [nota("a", "Antiga 3", hoje)])
precondition(reaberto.salvo.notas.map(\.texto) == ["Ideias minhas"])

// Arquivo de uma versão anterior, sem os campos novos
let antigo =
    #"{"notas":[{"id":"\#(UUID().uuidString)","texto":"x","data":0}],"tarefas":[{"id":"\#(UUID().uuidString)","texto":"y","feita":false}]}"#
try! Data(antigo.utf8).write(to: arquivo)
precondition(Dados(arquivo: arquivo).salvo.notas.first?.texto == "x")
print("sincronia ok")
