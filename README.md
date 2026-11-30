<div align="center">

<img src="assets/images/logo.png" alt="TripWise" width="260">

### Planeje melhor. Viaje mais.

Aplicativo de recomendação e planejamento personalizado de viagens.

![Flutter](https://img.shields.io/badge/Flutter-3.x-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)
![SQLite](https://img.shields.io/badge/banco-SQLite-003B57?logo=sqlite&logoColor=white)
![Plataformas](https://img.shields.io/badge/plataformas-Android%20%7C%20Web-2E7C64)
![Status](https://img.shields.io/badge/status-entrega%20final%20(Sprint%204)-FD5B44)

</div>

---

## Comece por aqui

| Quero… | Abra |
|---|---|
| **Instalar tudo do zero e rodar o app** (Windows, passo a passo) | 📘 [Manual de instalação](docs/INSTALACAO.md) |
| **Apresentar o app em aula** (celular ou emulador) e provar que os dados ficam salvos | 🎤 [Manual de demonstração](docs/DEMONSTRACAO.md) |
| **Ver o app funcionando** sem instalar nada | 🎬 [Vídeo de demonstração](docs/demo-tripwise.mp4) |
| **Entender o banco de dados** (tabelas e CRUD) | 🗄️ [Banco de dados](docs/BANCO_DE_DADOS.md) |
| **Ver as entregas** de cada sprint (PDFs, slides e vídeo) | 📄 [Entregas](#entregas) |

**Já tem o Flutter instalado?** Então são só quatro comandos:

```powershell
git clone https://github.com/analuribasp/tripwise.git
cd tripwise
flutter pub get
flutter run -d chrome          # ou: flutter run -d emulator-5554 (celular virtual)
```

---

## Sobre o projeto

A maioria dos apps de viagem começa pela pergunta *“para onde você quer ir?”*. O **TripWise** inverte essa lógica: o usuário informa **perfil, preferências, orçamento e período**, e o app encontra os destinos mais compatíveis, com estimativa de custos e roteiro sugerido.

> **O usuário não precisa saber para onde quer ir. Ele só precisa saber como quer viajar.**

```text
Perfil + Preferências + Orçamento + Período
                    │
                    ▼
              Travel Match  ──►  destinos ordenados por % de compatibilidade
                    │
                    ▼
     Estimativa de gastos  ──►  Viagem salva  ──►  Roteiro dia a dia
```

## Telas

🎬 **Vídeo de demonstração:** [`docs/demo-tripwise.mp4`](docs/demo-tripwise.mp4)

| Início | Cadastro | Home | Preferências |
|:---:|:---:|:---:|:---:|
| <img src="docs/screenshots/01-inicio.png" width="190"> | <img src="docs/screenshots/02-cadastro.png" width="190"> | <img src="docs/screenshots/03-home.png" width="190"> | <img src="docs/screenshots/04-preferencias.png" width="190"> |
| **Travel Match** | **Destino** | **Planejar viagem** | **Minhas viagens** |
| <img src="docs/screenshots/05-travel-match.png" width="190"> | <img src="docs/screenshots/06-destino.png" width="190"> | <img src="docs/screenshots/11-planejar-viagem.png" width="190"> | <img src="docs/screenshots/09-minhas-viagens.png" width="190"> |
| **Viagem + roteiro** | **Favoritos** | **Perfil** | **Alterar senha** |
| <img src="docs/screenshots/10-viagem-roteiro.png" width="190"> | <img src="docs/screenshots/13-favoritos.png" width="190"> | <img src="docs/screenshots/12-perfil.png" width="190"> | <img src="docs/screenshots/14-alterar-senha.png" width="190"> |

## O que o app faz

**Conta e sessão**
- Cadastro com perfil de viajante, login e perfil editável
- Alterar senha, sair e excluir a conta
- O app lembra quem está logado, mesmo depois de fechado

**Travel Match**
- Questionário: origem, orçamento, duração, viajantes, tipo de viagem e prioridade (lembra a última busca)
- Ranking de destinos por **% de compatibilidade**, calculado com os dados do banco
- Detalhe do destino com motivos do match, estimativa de gastos e favorito (♥)
- Tela **Favoritos** com os destinos salvos (coração no topo da Home)
- Atalhos "Inspire-se por estilo" na Home já abrem o questionário com o tipo escolhido

**Viagens**
- Planejar uma viagem (datas, pessoas, orçamento, status, observações)
- Listar, editar e excluir viagens
- Roteiro dia a dia: adicionar, editar, marcar como feita e excluir atividades

## Persistência de dados

- **SQLite** com `sqflite`: banco `tripwise.db` com **10 tabelas**, chaves estrangeiras e `ON DELETE CASCADE`
- **CRUD completo** em usuários, viagens, itens do roteiro e favoritos
- **SharedPreferences** para a sessão do usuário logado
- Senhas guardadas como **hash SHA-256**, nunca em texto puro
- **91 testes automáticos** organizados por camada em `test/` (banco, modelos, regras do Travel Match e telas), com banco em memória (`flutter test`)

Detalhes em **[docs/BANCO_DE_DADOS.md](docs/BANCO_DE_DADOS.md)**.

## Estrutura do código

```text
lib/
├── main.dart                # início do app (tema, idioma e rotas)
├── app_routes.dart          # rotas nomeadas e barra de abas
├── data/                    # banco SQLite, repositórios (CRUD) e sessão
├── models/                  # usuário, destino, viagem e preferências
├── screens/                 # 14 telas, uma por arquivo
├── theme/                   # cores, fontes e estilo visual
└── widgets/                 # componentes reutilizáveis (botões, cartões…)
assets/                      # fontes e logo
docs/                        # manuais, PDFs das entregas e prints
test/                        # testes automáticos (banco/, modelos/, regras/, telas/)
web/                         # versão web (inclui o SQLite para navegador)
android/                     # versão Android
```

## Comandos úteis

| Comando | O que faz |
|---|---|
| `flutter pub get` | Baixa as bibliotecas do projeto |
| `flutter run -d chrome` | Abre o app no navegador |
| `flutter devices` | Lista os aparelhos disponíveis (emulador, celular, Chrome) |
| `flutter run -d emulator-5554` | Abre o app no celular virtual |
| `flutter test` | Roda os testes automáticos |
| `flutter build apk --release` | Gera o instalador (APK) para celular Android |
| `r` / `R` / `q` (com o app rodando) | Recarregar / reiniciar / fechar o app |

Algum erro? Veja a tabela **[Deu erro? Problemas comuns](docs/INSTALACAO.md#10-deu-erro-problemas-comuns)**.

## Entregas

| Etapa | Entrega | Material |
|---|---|---|
| Proposta | Apresentação do projeto | [`docs/apresentacao-tripwise.pdf`](docs/apresentacao-tripwise.pdf) |
| Sprint 2 | Interface do app e navegação em Flutter | [`docs/sprint2-interface-do-app.pdf`](docs/sprint2-interface-do-app.pdf) |
| Sprint 3 | Armazenamento e persistência (SQLite + CRUD) | [`docs/sprint3-armazenamento-e-persistencia.pdf`](docs/sprint3-armazenamento-e-persistencia.pdf) |
| Sprint 4 | Entrega final: documentação do sistema, slides e vídeo de demonstração | [`documentação`](docs/sprint4-documentacao-do-sistema.pdf) · [`slides (PDF)`](docs/apresentacao-final.pdf) · [`slides com vídeo (PowerPoint)`](docs/apresentacao-final.pptx) · [`vídeo`](docs/demo-tripwise.mp4) |

## Equipe

Projeto Integrado · Desenvolvimento Móvel · PUC Minas · 2026/2

Repositório: [github.com/analuribasp/tripwise](https://github.com/analuribasp/tripwise)

- Ana Luiza Ribas
- Ana Paula Lopes
- Débora Lino
- Thiago Bahia
