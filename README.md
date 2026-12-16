# Sistema de PDI

Sistema web para cadastro e acompanhamento de **Plano de Desenvolvimento Individual (PDI)**, em português do Brasil. Colaboradores planejam competências e ações no modelo **70-20-10**, gestores aprovam e registram as 1:1, e o RH / T&D acompanha adesão, exporta relatórios e controla a conformidade com a **LGPD**.

O repositório tem duas camadas:

| Pasta | O que é | Estado |
| --- | --- | --- |
| [`prototipo/`](prototipo/) | Protótipo funcional em um único `index.html` (HTML + CSS + JavaScript puro, sem build) | Pronto para testar |
| [`db/`](db/) | Esquema PostgreSQL com triggers, views e Row Level Security, mais dados mockados | Testado em PostgreSQL 16 |

A especificação completa (stack, fluxo de status, API REST, componentes e regras) está no documento **Sistema de PDI: arquitetura e especificação**.

---

## Funcionalidades

**Colaborador**
- Assistente de cadastro em 5 etapas: dados, competências, ações 70-20-10, marcos de revisão, revisão e envio.
- Validação em tempo real: limite de 3 competências por ciclo, bloqueio de ações genéricas ("melhorar comunicação"), exigência de evidência mensurável e prazo dentro do ciclo.
- Atualização do % de conclusão das ações e registro de evidências (links e anexos).
- Envio para aprovação e pedido de revisão.

**Gestor / Liderança**
- Aprovar ou devolver PDIs com comentário.
- Registrar atas de 1:1 com perguntas de reflexão (registro imutável, correções por adendo).
- Validar marcos e evidências.
- Tabela comparativa da equipe com alertas de atraso e estagnação (30+ dias sem atualização).

**RH / T&D**
- Painel da empresa com filtros por área, gestor e status, e adesão por área.
- Catálogo de competências (criar, ativar, desativar).
- Exportação CSV e PDF, com opção de mascarar nomes.
- Tela de LGPD: varredura de dados sensíveis, matriz de acesso por papel e log de acessos.

**Comum a todas as telas:** estados de carregamento, vazio e erro; layout responsivo; aviso antes de salvar registros imutáveis.

---

## Fluxo do PDI

```
Rascunho ──enviar──▶ Em aprovação ──aprovar──▶ Ativo ──solicitar revisão──▶ Em revisão ──concluir──▶ Concluído
    ▲                     │                                                   │   │
    └──────devolver───────┘◀──────────────reabrir para ajustes────────────────┘   └──manter ativo──▶ Ativo
```

Toda transição fica registrada no histórico com autor, data e comentário.

---

## Como rodar o protótipo

O protótipo não tem dependências nem build. Os dados ficam no `localStorage` do navegador.

```bash
# opção 1: abrir direto
open prototipo/index.html          # macOS
xdg-open prototipo/index.html      # Linux

# opção 2: servidor local
npx serve prototipo
# ou
python3 -m http.server 8080 --directory prototipo
```

Use o seletor **Entrar como** no topo para trocar de papel. Roteiro sugerido:

| Entrar como | Papel | O que testar |
| --- | --- | --- |
| Ana Beatriz Souza | Colaboradora | PDI ativo, atualizar progresso, adicionar evidência |
| Eduarda Nunes | Colaboradora | Rascunho com ação genérica bloqueada pela validação |
| Henrique Prado | Colaborador | Criar um PDI do zero no assistente |
| Carlos Mendes | Gestor | Aprovar o PDI da Camila, registrar 1:1, ver estagnação do Bruno |
| Renata Oliveira | RH | Catálogo, adesão por área, exportações e LGPD |

Para voltar ao estado inicial, clique em **Restaurar dados de exemplo** no rodapé.

> A exportação em PDF carrega o [jsPDF](https://github.com/parallax/jsPDF) e o jsPDF-AutoTable pelo cdnjs na primeira vez, então precisa de internet. No protótipo, anexos guardam apenas o nome do arquivo.

---

## Como rodar o banco

Requer PostgreSQL 16 (ou Docker).

```bash
docker run -d --name pdi-db -e POSTGRES_PASSWORD=pdi -p 5432:5432 postgres:16

psql "postgresql://postgres:pdi@localhost:5432/postgres" -v ON_ERROR_STOP=1 -f db/schema.sql
psql "postgresql://postgres:pdi@localhost:5432/postgres" -v ON_ERROR_STOP=1 -f db/seed.sql
```

Consultas para conferir:

```sql
-- resumo por PDI: progresso, atrasadas, estagnação, próximo marco
SELECT u.nome, r.status, r.progresso, r.acoes_atrasadas, r.estagnado, r.proximo_marco
FROM vw_pdi_resumo r JOIN usuario u ON u.id = r.colaborador_id;

-- adesão por área no ciclo atual
SELECT * FROM vw_adesao_area WHERE ciclo_id = '30000000-0000-0000-0000-000000000002';
```

Regras que o próprio banco garante:

- **Limite de competências:** o trigger `tg_limite_competencias` recusa a 4ª competência de um PDI (limite configurável por ciclo).
- **Atas imutáveis:** `ata_one_on_one`, `adendo_ata` e `historico_pdi` não aceitam `UPDATE` nem `DELETE`.
- **Um PDI por colaborador por ciclo:** restrição `UNIQUE (colaborador_id, ciclo_id)`.
- **Evidências:** link só `https://`; anexo de até 10 MB, guardado no storage e referenciado por chave.
- **Controle de acesso:** Row Level Security em `pdi`. A API define o usuário da sessão com `SET LOCAL app.usuario_id` e `SET LOCAL app.papel`.

### Modelo de dados

| Tabela | Função |
| --- | --- |
| `area`, `usuario` | Estrutura organizacional (sem CPF, nascimento ou endereço) |
| `ciclo` | Período, limite de competências e intervalo entre marcos |
| `competencia`, `pergunta_reflexao` | Catálogos geridos pelo RH |
| `pdi`, `pdi_competencia` | O plano e as competências escolhidas, com justificativa |
| `acao`, `evidencia` | Ações 70-20-10 e o checklist de evidências |
| `marco`, `ata_one_on_one`, `adendo_ata` | Checkpoints, atas de 1:1 e correções |
| `historico_pdi`, `log_acesso` | Linha do tempo e trilha de auditoria LGPD |

---

## Stack recomendada para produção

| Camada | Escolha |
| --- | --- |
| Front-end | Next.js (App Router) + React + TypeScript |
| UI | Tailwind CSS + shadcn/ui |
| Formulários e validação | React Hook Form + Zod (mesmo schema no wizard e na API) |
| Estado de servidor | TanStack Query |
| API | Route Handlers REST em `/api/v1` |
| ORM | Prisma ou Drizzle (SQL puro para triggers e RLS) |
| Banco | PostgreSQL 16 |
| Autenticação | Auth.js com login corporativo único (Microsoft Entra ID ou Google Workspace) |
| Arquivos | S3 ou GCS com URL pré-assinada |
| Relatórios | CSV via stream; PDF com @react-pdf/renderer |
| Testes | Vitest (regras) + Playwright (fluxos por papel) |

Estrutura sugerida:

```text
src/
  app/(app)/page.tsx            dashboard
  app/(app)/pdis/...            novo, [id], [id]/editar
  app/(app)/acompanhamento/
  app/(app)/rh/competencias/    rh/lgpd/
  app/api/v1/...                endpoints REST
  domain/pdi/                   validarPdi, transicoes, statusAcao, estagnacao
  domain/lgpd/                  detectarDadoSensivel, mascarar
  schemas/                      Zod compartilhado
  components/
  lib/db.ts                     Prisma + SET LOCAL para RLS
```

---

## LGPD

- **Minimização:** só dados profissionais. Nada de CPF, saúde, salário ou avaliação de desempenho.
- **Dados sensíveis:** atas e textos com termos como saúde, diagnóstico, licença médica, religião ou filiação sindical são barrados ao salvar. O RH tem uma varredura dos registros existentes.
- **Acesso:** cada papel vê só o que lhe cabe (RBAC na API + RLS no banco). Visualizações do RH e exportações vão para `log_acesso`.
- **Exportações:** opção de mascarar nomes.
- **Retenção:** sugestão de 5 anos para PDIs concluídos, depois anonimização.

> Antes de ir para produção, valide com o jurídico ou o encarregado de dados (DPO) a base legal, o prazo de retenção e o procedimento para remover um dado sensível de um registro imutável.

---

## Dados de exemplo

Todos os nomes, e-mails e empresas são fictícios. As datas são relativas ao dia de hoje, para que atrasos e marcos façam sentido em qualquer data.

## Licença

Defina a licença do projeto antes de publicar (por exemplo, MIT para código aberto ou "todos os direitos reservados" para uso interno).