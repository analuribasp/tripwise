# Banco de dados

Resumo do banco SQLite do TripWise. O projeto completo (diagrama entidade-relacionamento, dicionário de dados e matriz CRUD) está na **[documentação da Sprint 4](sprint4-documentacao-do-sistema.pdf)**; o SQL de criação está também no **[PDF da Sprint 3](sprint3-armazenamento-e-persistencia.pdf)**.

## Visão geral

- **Banco:** SQLite, arquivo `tripwise.db`, gravado no próprio aparelho.
- **Pacote:** [`sqflite`](https://pub.dev/packages/sqflite) (no navegador: `sqflite_common_ffi_web`).
- **Sessão do usuário:** [`shared_preferences`](https://pub.dev/packages/shared_preferences), chave `usuario_id`.
- **Versão do esquema:** 1 (criado em `onCreate`; mudanças futuras devem usar `onUpgrade`).
- **Chaves estrangeiras ativadas** com `PRAGMA foreign_keys = ON`.

```text
Telas  ──►  Repositórios (lib/data/*_repository.dart)  ──►  DatabaseHelper  ──►  SQLite (tripwise.db)
   └────►  Session (lib/data/session.dart)  ──────────────────────────────►  SharedPreferences
```

## Tabelas

| Tabela | Para que serve | Relações |
|---|---|---|
| `usuarios` | Contas (nome, e-mail único, hash da senha, cidade) | 1:N com viagens, buscas e favoritos |
| `estilos` | Catálogo de estilos de viajante | N:N com usuários |
| `usuario_estilos` | Liga usuários aos estilos | FK → usuarios, estilos |
| `destinos` | Destinos avaliados pelo Travel Match | 1:N com custos e roteiro modelo |
| `custos_destino` | Custos de referência (passagem, hospedagem…) com unidade de cálculo | FK → destinos |
| `roteiro_modelo` | Roteiro sugerido de cada destino | FK → destinos |
| `buscas` | Histórico do questionário do match | FK → usuarios |
| `viagens` | Viagens planejadas (datas, pessoas, orçamento, status) | FK → usuarios, destinos |
| `roteiro_itens` | Atividades do roteiro de cada viagem | FK → viagens (cascade) |
| `favoritos` | Destinos favoritados | FK → usuarios, destinos |

O SQL completo de criação está em [`lib/data/schema.dart`](../lib/data/schema.dart).

## Onde está cada operação (CRUD)

| Tabela | Create | Read | Update | Delete |
|---|---|---|---|---|
| `usuarios` | Cadastro | Login, Home, Perfil | Perfil (dados e **alterar senha**) | Perfil → Excluir conta |
| `usuario_estilos` | Cadastro | Perfil | Perfil (troca de estilos) | Cascata ao excluir conta |
| `viagens` | Planejar esta viagem | Home, Minhas Viagens, Viagem | Editar viagem | Minhas Viagens, Viagem |
| `roteiro_itens` | + Atividade / cópia do roteiro sugerido | Tela da viagem | Editar atividade, marcar feita | Lixeira da atividade |
| `favoritos` | ♥ no destino | Tela **Favoritos**, ♥ preenchido | — | ♥ de novo |
| `buscas` | Encontrar meu match | Preenche o questionário | — | Cascata ao excluir conta |

## Arquivos do código

| Arquivo | Conteúdo |
|---|---|
| `lib/data/schema.dart` | `CREATE TABLE` das 10 tabelas e dados iniciais (8 destinos) |
| `lib/data/database_helper.dart` | Abre o banco, ativa as chaves estrangeiras, cria tabelas e dados |
| `lib/data/usuario_repository.dart` | CRUD de usuários e estilos, hash da senha e alterar senha |
| `lib/data/viagem_repository.dart` | CRUD de viagens e itens do roteiro |
| `lib/data/destino_repository.dart` | Destinos, cálculo do Travel Match, buscas e favoritos (incluindo a lista de favoritos) |
| `lib/data/session.dart` | Sessão com SharedPreferences |
| `lib/data/db_factory_web.dart` / `db_factory_stub.dart` | Escolhe o SQLite do navegador (web) ou o nativo (Android) |
| `test/banco/` | 30 testes do banco em memória: CRUD, cascata, restrições, favoritos, buscas, senha, perfil e sessão |

## Ver os dados no celular virtual

```powershell
$adb = "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe"
& $adb shell "run-as br.pucminas.tripwise sqlite3 databases/tripwise.db '.tables'"
& $adb shell "run-as br.pucminas.tripwise sqlite3 databases/tripwise.db 'SELECT * FROM viagens;'"
```

Mais detalhes no **[Manual de demonstração](DEMONSTRACAO.md#4-provar-que-os-dados-estão-gravados)**.


## Versão 2 do banco: plano do usuário

A versão 2 acrescenta a coluna `plano` na tabela `usuarios`:

| Coluna | Tipo | Restrições |
|---|---|---|
| `plano` | TEXT | obrigatório, padrão `'gratis'`, `CHECK (plano IN ('gratis', 'premium'))` |

- **Migração:** `DatabaseHelper._migrar` aplica `migracaoV2` (em `schema.dart`) no `onUpgrade`. Bancos novos passam pelo mesmo caminho: criam o esquema da versão 1 e aplicam a migração.
- **Regra do plano Grátis:** até 3 viagens salvas ao mesmo tempo (`PlanoRepository.podeSalvarViagem`). O plano Premium não tem limite e não vê o banner de anúncios.
- **A assinatura é simulada:** a tela de planos só grava o plano no banco, sem cobrança real.
