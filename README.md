<p align="center"><img src="imagens/icone.png" width="112" alt="Ícone do Balu"></p>

# Balu

Um robô 3D que mora na tela do seu Mac. Ele anda, reage ao que você faz, responde perguntas e cuida de notas, tarefas e agenda.

Site: [hibalu.com](https://hibalu.com) · Instagram: [@balu_robot](https://www.instagram.com/balu_robot/)

![Início](imagens/inicio.png)

> Este repositório é uma vitrine. Ele mostra como o Balu é feito, com imagens, a arquitetura e dois arquivos do projeto. O código completo do app não é público.

## O que ele faz

- **Responde sem internet.** Vem com um modelo de IA que roda no próprio Mac.
- **Usa a sua conta, se você quiser.** ChatGPT, Grok ou Gemini.
- **Mostra o seu dia.** Notas, tarefas, clima e agenda numa tela só.
- **Examina a segurança do Mac.** Oito pontos, sem pedir senha de administrador.
- **Sabe ficar quieto.** 25 minutos, uma hora ou até de manhã.

| Ele responde na tela | Foco |
|---|---|
| ![O painel da barra do Mac e o Balu respondendo num balão](imagens/resposta.png) | ![Foco](imagens/foco.png) |

## As poses

![Poses do Balu](imagens/poses.png)

O robô é desenhado por código em SceneKit, e um teste confere se os objetos que ele segura não atravessam o corpo.

## Tecnologia

Swift, AppKit, SceneKit e SwiftUI, sem bibliotecas de terceiros no código do app. A IA local usa o [llama.cpp](https://github.com/ggml-org/llama.cpp) com o modelo Gemma. Feito para Apple Silicon e macOS 26.

## O que há aqui

- [ARQUITETURA.md](ARQUITETURA.md): como as partes se encaixam e a árvore de pastas
- [codigo/Seguranca.swift](codigo/Seguranca.swift): o exame de segurança do Mac
- [codigo/Sincronia.swift](codigo/Sincronia.swift): o teste da sincronização de notas e lembretes
- [CHANGELOG.md](CHANGELOG.md): histórico de versões

Os dois arquivos de código são para leitura: dependem do resto do app para compilar.

## Licença

Todos os direitos reservados. Veja [LICENSE](LICENSE).

Criado por Hugo Marques.
