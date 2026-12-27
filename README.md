<p align="center"><img src="imagens/icone.png" width="112" alt="Balu icon"></p>

# Balu

A 3D robot that lives on your Mac screen. It walks around, reacts to what you do, answers questions, and takes care of notes, tasks and your calendar.

Website: [hibalu.com](https://hibalu.com) · Instagram: [@balu_robot](https://www.instagram.com/balu_robot/)

![Home](imagens/inicio.png)

> This repository is a showcase. It shows how Balu is made, with images, the architecture and two files from the project. The app's full source code is not public.

## What it does

- **Answers without internet.** It comes with an AI model that runs on the Mac itself.
- **Uses your account, if you want.** ChatGPT, Grok or Gemini.
- **Shows your day.** Notes, tasks, weather and calendar on a single screen.
- **Checks your Mac's security.** Eight checks, without asking for an administrator password.
- **Knows how to stay quiet.** 25 minutes, an hour, or until morning.

| It answers on screen | Focus |
|---|---|
| ![The Mac menu bar panel and Balu answering in a speech bubble](imagens/resposta.png) | ![Focus](imagens/foco.png) |

## The poses

![Balu's poses](imagens/poses.png)

The robot is drawn in code with SceneKit, and a test checks that the objects it holds don't clip through its body.

## Technology

Swift, AppKit, SceneKit and SwiftUI, with no third-party libraries in the app code. The local AI uses [llama.cpp](https://github.com/ggml-org/llama.cpp) with the Gemma model. Built for Apple Silicon and macOS 26.

## What's here

- [ARQUITETURA.md](ARQUITETURA.md): how the parts fit together and the folder tree
- [codigo/Seguranca.swift](codigo/Seguranca.swift): the Mac security check
- [codigo/Sincronia.swift](codigo/Sincronia.swift): the notes and reminders sync test
- [CHANGELOG.md](CHANGELOG.md): version history

The two code files are for reading: they depend on the rest of the app to compile.

## License

All rights reserved. See [LICENSE](LICENSE).

Created by Hugo Marques.
