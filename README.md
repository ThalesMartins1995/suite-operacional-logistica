# Suíte de Controle Operacional & Automação Logística

**Autor:** Thales Martins | Analista Operacional ([LinkedIn](https://www.linkedin.com/in/thales-martins-94532922b/))  
**Foco:** Controle Operacional, Análise de KPIs (PPH / Produtividade), Rastreabilidade SQL (BigQuery) e Automação Front-end para Hubs Logísticos de Alto Volume.

> **Aviso de Confidencialidade & Compliance**  
> Todos os dados, esquemas de banco de dados, nomes de tabelas, metas operacionais e fluxos exibidos neste repositório foram **100% sanitizados e construídos com dados sintéticos** exclusivos para demonstração de portfólio técnico. Nenhuma informação proprietária, código de unidade real, métrica confidencial ou regra de negócio restrita de empresas anteriores ou atuais está presente neste projeto.

---

## Demonstração Interativa (GitHub Pages)

Após ativar o **GitHub Pages** nas configurações deste repositório (`Settings > Pages > Deploy from branch: main`), o portfólio completo e interativo ficará acessível diretamente no navegador — sem necessidade de backend ou instalação:

`https://ThalesMartins1995.github.io/suite-operacional-logistica/`

---

## Ferramentas Incluídas

### 1. Painel de Projeção Operacional & Monitoramento de PPH (Multi-Turno)
Aplicação web *client-side* projetada para acompanhamento tático em tempo real durante operações de *sorting* e expedição em múltiplos turnos.

* **Persistência Isolada por Turno (`AM`, `PM`, `SD`):** Alternância rápida entre turnos com estado salvo individualmente via `localStorage`.
* **Gráfico de Tendência de PPH (Linhas + Média Móvel):** Visualização clara da evolução horária de produtividade (peças por hora/homem) comparada à linha de meta configurável.
* **Calculadora Reversa de Headcount:** Calcula automaticamente o efetivo exato necessário para absorver o volume restante dentro da janela operacional do turno, indicando déficit ou superávit de colaboradores.
* **Controle de Buffers por Linha:** Monitoramento separado de acúmulo em linhas de escoamento (`Buffer Linha A` e `Buffer Linha B`) com alertas visuais de capacidade.

### 2. Audit & Rastreio de Checkpoints + Gerador Dinâmico de SQL (BigQuery)
Ferramenta de 3 módulos desenvolvida para reduzir o tempo de investigação de pacotes sem movimentação, divergências de *sorting* e auditoria de fechamento de contêineres/gaiolas.

* **Extrator e Higienizador de IDs:** Recebe textos não estruturados (e-mails, logs ou planilhas coladas), extrai códigos de rastreio via RegEx, remove duplicidades e formata a lista instantaneamente.
* **Gerador de Query BigQuery:** Gera consultas otimizadas prontas para execução utilizando `UNNEST` para listas em lote e `QUALIFY ROW_NUMBER()` para captura exata do último evento (`último bipe`) por pacote.
* **Conciliador de Fechamento de Contêineres:** Cruza listagens esperadas contra status de fechamento (`close`, `auto-close`, `auto-close-with-missing-units`), classificando anomalias e permitindo exportação direta em `.csv`.

### 3. Templates SQL de Auditoria Operacional (`/sql`)
Consultas estruturadas em padrão **Google BigQuery** para:
* Rastreamento de último checkpoint e tempo de permanência (*dwell time*) em etapa de etiquetagem/triagem (`sql/checkpoint_ultimo_bipe.sql`).
* Auditoria de taxa de fechamento automático com divergência de unidades por turno (`sql/auditoria_fechamento_conteiner.sql`).

---

## Arquitetura do Repositório

```text
├── index.html                           # Portfólio interativo + Demos funcionais (GitHub Pages)
├── README.md                            # Documentação executiva e técnica
├── LICENSE                              # Licença MIT
├── sql/
│   ├── checkpoint_ultimo_bipe.sql       # Query BigQuery sanitizada (UNNEST + QUALIFY)
│   └── auditoria_fechamento_conteiner.sql # Query BigQuery sanitizada (Auditoria de fechamentos)
└── docs/
    └── GUIA_PUBLICACAO_GITHUB.md        # Passo a passo de publicação + sugestão de post para LinkedIn
```

---

## Stack & Competências Demonstradas

* **Front-end & UI Operacional:** HTML5, CSS3 (layout responsivo limpo focado em leitura rápida de chão de fábrica), JavaScript ES6+, Chart.js.
* **Dados & Analytics:** Google BigQuery SQL (`CTEs`, `UNNEST`, `QUALIFY`, Window Functions), modelagem de KPIs operacionais (PPH, Backlog, Capacidade, SLA).
* **Automação & Produtividade:** Padrões de coleta assistida, conciliação instantânea no navegador e eliminação de rotinas manuais repetitivas em planilhas.

---

## Como Executar Localmente

1. Faça o download ou clone este repositório.
2. Abra o arquivo `index.html` diretamente em qualquer navegador moderno (Chrome, Edge ou Firefox).
3. Utilize os botões **"Carregar Cenário Exemplo"** dentro das abas para testar os gráficos, projeções e conciliações imediatamente.

---

## Contato

**Thales Martins** — Analista Operacional  
* LinkedIn: [https://www.linkedin.com/in/thales-martins-94532922b/](https://www.linkedin.com/in/thales-martins-94532922b/)
