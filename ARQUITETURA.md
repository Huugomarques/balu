# Arquitetura

```mermaid
flowchart LR
  Mac[Teclado, mouse, bateria, janelas] --> App
  App[App: ciclo de vida e quadros] --> Robo[Robo: modelo 3D e poses]
  App --> Telas
  Telas[Telas: janela, painel e balão] <--> Dados
  Dados[Dados: notas, tarefas, conversa] <--> IA
  Servicos[Servicos: calendário, notas, segurança] --> Dados
  IA --> Conta[Conta do usuário]
  IA --> Local[Modelo no próprio Mac]
```

## Pastas

    Sources/
      App/         ciclo de vida, barra de menus, janelas e avisos
      Robo/        modelo 3D, poses, objetos e gestos
      Dados/       notas, tarefas, conversa e tempo de uso
      IA/          contas conectadas e modelo local
      Servicos/    calendário, segurança, notificações e atualização
      Telas/
        Estilo/    cores, botões e retratos do robô
        Janela/    janela principal e navegação
        Inicio/    a tela do dia
        Conversa/  conversa e balão do robô
        Ajustes/   configurações
        Guia/      explicação guiada de cada página
    Recursos/      Info.plist, motor e modelo
    Testes/        colisão e sincronização
    scripts/       compilar e testar

São cerca de 9.700 linhas, contando testes e scripts.

## Decisões

**Um robô só.** O app pega uma trava do sistema ao abrir. Uma segunda cópia, mesmo em outra pasta, só pede que a primeira apareça e sai.

**A IA muda sozinha.** Com uma conta conectada, ela responde. Sem internet, o modelo do Mac assume.

**Os dados não se perdem.** A gravação é atômica. Se o arquivo não abrir, o app guarda uma cópia dele antes de gravar um novo.

**A sincronização respeita quem usa.** O que foi editado no Balu não é trocado pela versão de fora, e o que foi apagado não volta. O teste em `codigo/Sincronia.swift` cobre os dois casos.

**Atualizar sem interromper.** A versão nova é copiada ao lado e trocada no fim. O app percebe a troca, espera o robô ficar livre e reabre.

## Privacidade

- Notas e tarefas ficam no Mac.
- Calendário, Lembretes e Notas da Apple são só lidos, e nada deles vai para a IA.
- Do teclado, o robô lê só quantas teclas foram usadas, nunca quais.
- Não há servidor próprio, anúncios nem estatísticas.
