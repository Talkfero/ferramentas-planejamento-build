# Estado — ferramentas-planejamento-build

Inventário de 09/09/2026. Revalidar fatos mutáveis ao retomar.

HEAD local `8b6618a`, branch `main`. Existe instalador local não rastreado em `publish/`; não foi modificado. README/workflow têm validações de layout e self-test; conferir a receita vigente quando houver pedido de build. Nenhum build/publicação executado nesta organização.

Decisões e aprendizados novos seguem o padrão comum. Não há tarefa de produto
automaticamente autorizada por este inventário.

## Contrato ONNX do Cadastro — 10/09/2026

Alteração local autorizada junto com a implementação PDF/SAP do Cadastro,
na branch `melhoria/leitura-pdf-sap-vetorial`, base `62280a5`. Lock/spec passam
a usar ONNX Runtime, Tokenizers e Hugging Face Hub; retiradas dependências
diretas Torch/ST/Transformers/Optimum/exportação ONNX. A análise do Cadastro
exclui esses módulos e o validador exige `mw_semantic.py` no fonte clonado.
AST do spec e contrato com o fonte atual do Cadastro validados sem build.
O cache de bundle já inclui hash de lock/spec/requirements, evitando reutilizar
um bundle com contrato anterior. Instalador local preexistente preservado.
Sem commit ou publicação. Pendente validar executável e tamanho após pedido de
build; integrar em conjunto com a branch correspondente do Cadastro.

## Integração autorizada — 14/09/2026

Usuário autorizou commit/push/merge do trabalho pendente. Contrato de arquivos
e requirements do Cadastro e sintaxe do spec revalidados contra a origem.
Commit inclui somente fonte e documentação; instalador preexistente continua
fora do Git. Integração remota na sessão cf559c. Nenhum build será disparado.

## Requirements e sincronizacao — 21/09/2026

Branch `main`, HEAD `1a26c90` no inicio da sessao, arvore limpa fora do
instalador `publish/FerramentasCompartilhadas-Setup-1.3.4.exe`, que continua
nao rastreado. `fetch` feito: `main` igual a `origin/main`. O HEAD `8b6618a`
citado no inventario de 09/09 esta superado por este registro.

Conferencia de requirements (script proprio, somente leitura): o lock foi
comparado com os requirements de origem de cada app que `build_all_shared.bat`
instala — launcher, diagnostico, coplan (web + build), cadastro, elexplan,
unificador e imagedx. Antes: dois pacotes ficavam fora da trava.

- `playwright` — entra pelo `requirements.txt` do Elexplan e pelo
  `_collect_all_required("playwright")` do PIM em `multi_apps.spec`.
- `pyqtgraph` — entra pelo frontend Qt legado do Elexplan.

Ambos eram instalados sem `PIP_CONSTRAINT` efetivo, ou seja, o build pegava a
versao mais nova do dia. Pinados em `playwright==1.60.0` e `pyqtgraph==0.14.0`,
versoes do ambiente local — o mesmo ambiente bate exatamente com 81 dos 83
pacotes do lock que tem instalados, o que sustenta a escolha. Apos a mudanca,
os oito conjuntos de requirements sao satisfeitos pelo lock, sem pendencia.
**As duas pinagens nao passaram por build**: confirmar no proximo build pedido.

`scripts/validate_layout.py` local acusa `mw_semantic.py` e os tres pacotes
ONNX ausentes, mas isso e' o clone descartavel em `apps/cadastro_viabilidades`,
anterior a troca para ONNX. A origem satisfaz o contrato: `main_web/mw_semantic.py`
e' rastreado no Cadastro e o `requirements-web.txt` de la tem onnxruntime,
tokenizers e huggingface-hub. Em CI o `prepare_apps.ps1` reclona antes de validar.

Sem build e sem publicacao. Instalador 1.3.4 segue como ultimo artefato local;
o proximo tem de superar essa versao.

## Build e publicacao da 1.3.5 — 23/09/2026

Autorizado pelo usuario. Instalador `FerramentasCompartilhadas-Setup-1.3.5.exe`,
235.845.846 bytes, SHA-256 `0e9c6c68e22be9a2dc4ca36f8043660114a9d6475cde22c8d184f42e2801dbec`.
Publicado na pasta de rede; `latest.json` substituido, com backup
`latest.json.bak-20260923-092016`. Relido da rede e o SHA-256 recalculado
**no servidor** confere. Versoes: Coplan 1.3.2, Cadastro 1.2.3, Elexplan 1.1.0,
com `min_version` igual a `version` nos tres — **atualizacao obrigatoria**.

O build local foi usado, e nao o workflow do GitHub, porque a publicacao precisa
do arquivo nesta maquina. O usuario apontou que o costume era o CI; o script
local e' espelho declarado do workflow. Fica registrado para a proxima decisao.

**Tres tentativas ate passar, e as duas primeiras acharam defeito real:**

1. `WinError 3` no COLLECT. O `dist/` guardava `torch-2.13.0.dist-info`, de
   antes da migracao ONNX; as pastas de licenca do Torch somadas ao prefixo do
   OneDrive estouram os 260 caracteres do Windows, e nem o `rmtree` do
   PyInstaller limpava. O build passa a limpar `dist/` com robocopy.
2. `Elexplan.exe` nao abria: `ImportError: Can't determine version for pytz` no
   `import pandas`. O pandas 3.x importa pytz de forma lazy, o PyInstaller nao
   o via, e o hook do pytz criava `_internal/pytz/` sem `__init__.py`, que
   sombreava o modulo ausente. Atingia Elexplan, Diagnostico e Coplan;
   Unificador e Cadastro escaparam por acaso. Corrigido por hidden import.

Tamanho: caiu de 601 MB (1.3.2) para 225 MB. `torch`, `transformers` e
`sentence_transformers` estao ausentes do bundle, como a migracao ONNX
pretendia — **isso conclui a pendencia de validar tamanho apos build**.

**Limite da validacao, dito com todas as letras:** so Coplan e Elexplan tem
self-test, e o do Coplan **passaria com o app quebrado** — ele nao importa
pandas, e o pandas aparece em 24 arquivos do Coplan. Diagnostico, Unificador,
Cadastro e launcher **nao foram executados**. A regressao do pytz foi conferida
nos TOCs dos seis, mas isso nao substitui abrir os aplicativos.

## Publicacoes 1.3.6 e 1.3.7 — 25 e 28/09/2026

Consolidado em 29/09/2026 (sessao `2026-09-29-105926-claude-ferramentas-planejamento-build-cccb1e`)
a partir dos registros das sessoes que fizeram o trabalho e do Git. Nada foi
rebuildado nem relido da rede nesta consolidacao.

HEAD `a956692` em `main`. Commits desde o registro da 1.3.5 (`1f24ef5`):

- `1fe96e4` — instalador 1.3.6 (`Setup_turbinado.iss`), `[skip ci]`.
- `e321f94` — `scripts/check_latest_json.py` e passo novo em `docs/PUBLICAR.md`:
  valida o `latest.json` com as funcoes do proprio app antes e depois de publicar.
- `a956692` — instalador 1.3.7, `[skip ci]`.

| Instalador | Data | Coplan | Cadastro | Elexplan | SHA-256 | Backup do `latest.json` | Sessao |
|---|---|---|---|---|---|---|---|
| 1.3.6 | 25/09 | 1.3.3 | 1.2.3 | 1.2.0 | `f69bea6a…fb10ba` | `latest.json.bak-20260925-170740` | `2026-09-22-142711-claude-workspace-4dd754` |
| 1.3.7 | 28/09 | 1.3.3 | 1.2.3 | 1.2.1 | `c888a51e…b575a` | `latest.json.bak-20260928-154714` | `2026-09-28-152332-claude-elexplan-01e7dd` |

As duas tem `min_version` igual a `version` nos tres apps, ou seja,
atualizacao obrigatoria. O SHA-256 foi conferido na copia da rede nas duas.

**Por que surgiu o `check_latest_json.py`.** A 1.3.5 foi publicada com a url
comecando por uma contrabarra so, em vez de duas. O app recusava com
`url_invalida` e, como `min_version` obriga, o usuario ficou bloqueado. A
validacao da epoca so conferia o nome do arquivo. O defeito foi corrigido na
rede em 23/09. A 1.3.7 foi a primeira publicacao com o validador rodando antes
da copia e contra o arquivo publicado, com exit 0 nas duas vezes.

**Espaco na rede.** A copia da 1.3.6 falhou por disco cheio (0,15 GB livres de
150 GB). Com autorizacao, as seis versoes anteriores a 1.2.0 foram apagadas.
Depois da 1.3.7 restam cerca de 1,1 GB, o que da para umas quatro publicacoes
deste tamanho. O share inteiro esta cheio, entao o assunto e com a TI
(`WS-share-cheio`).

**Travas `playwright`/`pyqtgraph` (`WS-lock-sem-build`).** Continuam em
`requirements.lock.txt` (`playwright==1.60.0`, `pyqtgraph==0.14.0`), e os
builds da 1.3.5 a 1.3.7 passaram com elas, incluindo o self-test do Elexplan.
O caminho do PIM que usa o Playwright nao foi executado. Proposta: fechar a
pendencia quando o usuario confirmar que o PIM abre no app instalado.

**Limites que continuam valendo:**

- Nenhuma das duas versoes teve os apps abertos em janela real (`ELEX-ui-real`).
- So Coplan e Elexplan tem self-test, e o do Coplan nao importa o pandas.
  Diagnostico, Unificador, Cadastro e launcher nunca sao executados no build
  (`WS-validacao-so-dois-apps`).
- Os instaladores 1.3.5 a 1.3.7 nao estao em `publish/`, onde so ha o 1.3.4
  (nao rastreado, preservado) e `latest-1.3.2.json`.
- Branches locais extras: `build-incremental-cache` (tres commits nao
  mesclados, `WS-build-incremental-cache`), `fix/valida-playwright-elexplan` e
  `melhoria/leitura-pdf-sap-vetorial`. O destino delas nao foi revisado nesta
  consolidacao.

## Build e publicacao da 1.3.8 — 30/09/2026

Pedido do usuario: *"gerar instalador e publicar; tem que atualizar versao do
elexplan que mexi"*. Sessao `2026-09-29-105926-claude-ferramentas-planejamento-build-cccb1e`.

Origem conferida com `fetch` antes do build: launcher, Diagnostico, Coplan,
Cadastro e Elexplan limpos e iguais ao `origin`. No Elexplan sobravam so
`codigo1_web.py` (linha em branco no fim) e `interplan.py` (fim de linha),
herdados e sem efeito. O build local copia a arvore de trabalho, entao isso
foi conferido antes.

- Elexplan `APP_VERSION` 1.2.1 -> **1.3.0**, MINOR pela regra do `updates.py`
  (funcoes novas: comparacao PIM x rele e periodo do banco no Mercado).
  `0ac040c` no Elexplan, `[skip ci]`.
- Instalador -> **1.3.8** em `Setup_turbinado.iss`, `b288f46`, `[skip ci]`.

Build local (`build_all_local.ps1 -Apps all`), 10:09 a 10:36, terminou em
"BUILD ALL CONCLUIDO", exit 0, na primeira tentativa. Requirements e layout
verdes; self-test do Coplan OK; self-test do Elexplan OK ("Playwright e driver
disponiveis"); runtime pywebview OK em Elexplan, Coplan e Cadastro. Versoes nos
clones: Coplan 1.3.3, Cadastro 1.2.3, Elexplan 1.3.0.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.8 | 1.3.3 | 1.2.3 | 1.3.0 | 236.080.853 | `dee40652a835db79fa018dd54c55b15382c3915fff5b71c3558f1ad4fbb24b95` | `latest.json.bak-20260930-104218` |

Publicacao, na ordem do `docs/PUBLICAR.md`: copia para a rede com o SHA-256 da
copia igual ao local; backup; JSON montado a partir do backup trocando so o
nome do instalador na url; comparado campo a campo com o backup (mudaram so
url e sha256 nas tres secoes, e version, min_version e notes no Elexplan);
`check_latest_json.py` com exit 0 antes de publicar e de novo contra o arquivo
lido da rede. `min_version` do Elexplan = 1.3.0: **atualizacao obrigatoria**.
Espaco na rede depois: ~0,9 GB.

**Achados deste build:**

- **Os seis EXEs saem com `FileVersion` 0.0.0.** O `multi_apps.spec` le
  `APP_VERSION` do ambiente, que o workflow define e o `build_all_local.ps1`
  nao. CompanyName, ProductName e FileDescription estao preenchidos, que e o
  que resolveu o bloqueio do Defender em 04/08. **Nao e regressao:** a 1.3.7
  instalada nesta maquina tambem tem os seis com 0.0.0, assim como todo build
  local desde a 1.3.5. Correcao proposta: o script local exportar a versao do
  `.iss` antes do PyInstaller.
- A mensagem final do script diz "Instalador gerado: ...Setup-1.0.2.exe"; o
  ISCC gerou o 1.3.8. O script escolhe o arquivo errado de `Output/` so para
  imprimir. Nao afeta o artefato, mas engana quem le so o fim do log.

Continuam valendo: nenhum app aberto em janela real; Diagnostico, Unificador,
Cadastro e launcher nao sao executados no build.

## Republicacao da 1.3.8 com a mesma versao — 30/09/2026 (tarde)

Pedido do usuario: *"fiz uma mexida no elexplan e quero novo instalador mas
sem aplicar nova versao no elexplan; rebuilda e publica de novo a mesma
versao"*. Sessao `2026-09-30-151510-claude-ferramentas-planejamento-build-ec08e2`.
Excecao explicita a regra do `docs/PUBLICAR.md` de subir a versao do
instalador: continua **1.3.8**, com Elexplan **1.3.0**.

Entrou o Elexplan `112df01` (piso interno de 3% no IMPOSSIVEL do Mercado,
`PISO_DO_IMPOSSIVEL = 0.03`, conferido no clone). Notas da tela de
atualizacao **nao** mudaram: o usuario pediu que os 3% nao aparecam ("e' uma
regra interna").

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.8 (rebuild) | 1.3.3 | 1.2.3 | 1.3.0 | 236.065.146 | `0f0e7b236fe456154f6a2998d6e1fd32b0d453c0e41fcba106206b98924f98ad` | `latest.json.bak-20260930-162423` |

O 1.3.8 da manha (`dee40652…`) foi substituido na rede; copia local em
`Output/FerramentasCompartilhadas-Setup-1.3.8-anterior-dee40652.exe`.

Build: `APP_VERSION=1.3.8` definido no ambiente, como o workflow faz, e **os
seis EXEs sairam com FileVersion 1.3.8** — confirma a correcao proposta em
`WS-build-local-sem-versao-exe`, ainda nao incorporada ao script. Self-tests
Coplan e Elexplan OK, pywebview OK nos tres.

Tres tentativas, nenhuma por defeito de codigo:

1. O venv `%TEMP%\fplan_build_venv`, criado em 22/09, teve arquivos apagados
   as 12:39 por limpeza automatica de Temp (sumiram `pip/__main__.py` e
   `pywin32_bootstrap`); o script so confere a minor do Python e morreu em
   "Falha ao atualizar pip no venv". Refeito com `-RecreateVenv`.
2. Com o venv novo, o pip 26.2.1 travou num `access violation` de conexao
   (nao reproduziu em teste isolado); os dois processos do pip do proprio
   build foram encerrados e o bat seguiu. A rodada foi morta pelo limite de
   30 min das tarefas em segundo plano do agente, no ultimo EXE.
3. Disparada com `Start-Process`, fora desse limite: 15:52-16:22, exit 0.

Publicacao: instalador copiado como `.novo`, SHA da copia igual; backup;
troca 16:24:24; JSON a partir do backup trocando so o `sha256`; validador exit
0 antes; JSON publicado 16:24:33 (~9 s com sha antigo: o app recusaria o
download, sem instalar arquivo errado); relido e validado de novo.

**`min_version` do Elexplan.** De manha foi publicado 1.3.0; as 12:27 o
usuario baixou para 1.2.0 na rede, sem backup, "pra ninguem alterar"
enquanto a correcao nao saia. A republicacao preservou o 1.2.0. Pedido o
retorno, a escrita pelo agente foi bloqueada pelo controle de permissoes; o
**usuario editou as 17:05** e o relido da rede tem `min_version` 1.3.0,
validador exit 0, diferenca para o backup so nos `sha256` e nesse campo.

Quem ja tinha instalado o Elexplan 1.3.0 antes do rebuild **nao** recebe aviso
(mesma versao); so pega a correcao reinstalando pelo instalador da rede.
Rede: ~0,9 GB livres.

## Build e publicacao da 1.3.9 — 15 e 16/10/2026

Pedido do usuario (15/10): *"gerar novo build e publicar; fiz varias
atualizacoes na maioria dos aplicativos, leve em consideracao"*. Sessao
`2026-09-30-151510-claude-ferramentas-planejamento-build-ec08e2`.

Origem (fetch): Diagnostico `41cf432`, Coplan `d4ea669`, Cadastro `19070af`,
Elexplan `1cfd0b8`, launcher `b05c83d` sem mudanca. Nada removido ou
renomeado nos apps; `core.diagnostico` do Coplan entra pelo
`collect_submodules`, sem arquivos de dados; Diagnostico importa `roteiro` e
`tela` estaticamente. Sem ajuste no spec.

Versoes (semver de cada app, funcoes novas = MINOR), todas `[skip ci]`:

| App | Antes | Agora | Commit |
|---|---|---|---|
| Coplan (Diagnostico da Rede como modulo) | 1.3.3 | 1.4.0 | `ade8b68` |
| Cadastro (banco unico, demandas com codigo e cronometro) | 1.2.3 | 1.3.0 | `ae8976c` |
| Elexplan (manobra/socorro, teto dinamico, laudo gravado) | 1.3.0 | 1.4.0 | `0fb1f2c` |
| Instalador | 1.3.8 | 1.3.9 | `f697161` |

`min_version` = `version` nos tres (inclui `CAD-banco-unico-rollout`:
"atualizar todos juntos"). O commit do instalador so passou com
`git -c windows.appendAtomically=false` (Git no OneDrive falhou no reflog).

Build local 15/10 11:38-12:22 (43 min 45 s), com `-RecreateVenv` (a limpeza de
Temp apagou ate o `pyvenv.cfg`) e `APP_VERSION=1.3.9`, disparado com
`Start-Process`. Requirements e layout verdes; self-tests Coplan e Elexplan
OK; pywebview OK nos tres; os seis EXEs com FileVersion 1.3.9; bibliotecas
iguais ao lock.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.9 | 1.4.0 | 1.3.0 | 1.4.0 | 236.734.627 | `a33ea74fd1e1c6e17627e5684d5c8e5a82a53e83355daa5c7d1235b38889975b` | `latest.json.bak-20261016-081237` |

Publicado em 16/10 08:12:59: copia com SHA igual ao local; JSON a partir do
backup (url so troca o nome do instalador; notas novas dos tres, sem o piso
interno de 3% do Elexplan); diff campo a campo conferido; validador exit 0
antes e contra o relido da rede. **Atualizacao obrigatoria nos tres.** Rede
com ~575 MB livres depois (cerca de duas publicacoes).

### Local x GitHub, medido em 15/10

O usuario decidiu manter o build local e trocar para o GitHub se ele fosse
mais rapido; a pedido dele o workflow foi disparado em paralelo (run
`38755891771`, `apps=all`, mesmos commits):

| Caminho | Tempo |
|---|---|
| GitHub | 14 min 39 s de build + 33 s de download do instalador |
| Local, recriando o venv | 43 min 45 s (Inno Setup sozinho: 12 min) |
| Local, venv pronto (30/09) | 27-30 min |

**O GitHub e' mais rapido, mas o artefato dele nao e' equivalente: o workflow
nao aplica o `requirements.lock.txt`.** So o `build_all_local.ps1` define
`PIP_CONSTRAINT`. No GitHub entraram numpy 2.5.4, pandas 3.0.6, onnxruntime
1.31.0, playwright 1.64.0, snowflake-connector 5.0.0 e tokenizers 0.23.3, contra
2.4.6 / 3.0.3 / 1.27.0 / 1.60.0 / 4.7.1 / 0.22.2 do lock. Por isso a publicacao
usou o build local. A release `latest` do GitHub ficou com o 1.3.9 do CI
(SHA-256 `5f5d5b96…8ab2`, diferente do publicado na rede).
Pendencia `WS-ci-sem-lock`: com o lock aplicado no workflow, o GitHub passa a
ser o caminho mais rapido e equivalente.

**Publicacao da 1.3.9 recolhida em 16/10 08:18:43.** Depois de perguntar se
o Diagnostico avulso tinha saido do instalador (nao saiu: a Fase 6 do
`coplanweb/docs/MIGRACAO_DIAGNOSTICO.md` depende do usuario e a automacao do
Interplan, Fase 4, so existe no avulso), o usuario pediu: *"vamos ter que
republicar na mesma versao; primeiro vou corrigir; volte o latest agora para
ninguem atualizar rapido"*. O `latest.json` voltou ao backup
`latest.json.bak-20261016-081237` (1.3.8, `0f0e7b23`), validador exit 0; o
JSON da 1.3.9 ficou em `latest.json.bak-20261016-081843-v139`. O instalador
1.3.9 continua na pasta, sem ninguem apontando para ele. A 1.3.9 ficou
oferecida por ~6 min (08:12:59-08:18:43): quem atualizou nessa janela fica na
1.3.9 sem aviso (versao instalada maior que a publicada) e, numa republicacao
com as mesmas versoes, nao recebera aviso da correcao.

## Republicacao da 1.3.9 pelo GitHub — 19/10/2026

Pedido do usuario: *"ja atualizei o que tinha pra atualizar e ajustar; gerar
e publicar a 1.3.9 novamente"*; depois, *"entao faca os ajustes necessarios
para o github"*. Mesmas versoes: instalador 1.3.9, Coplan 1.4.0, Cadastro
1.3.0, Elexplan 1.4.0.

Entrou desde o recolhimento: Diagnostico avulso aposentado da suite (`9bceae3`,
merge `6955a26`: WantDiag=0, `[InstallDelete]` do exe e do atalho; o launcher
descobre os exes pela pasta e nao precisou mudar); Coplan `782f35a` (sem a
automacao do Interplan, banco "nao localizado", filtros em cascata); Cadastro
`6a47f60` (Mapa Termico por parametro, Snowflake por estado); Elexplan
`55b9d80` (teto automatico, demanda vazia com motivo, rebalanceamento minimo e
conjunto, Interplan do laudo gravado).

**Correcao do workflow (`ec52fb8`):** `PIP_CONSTRAINT` apontando para o
`requirements.lock.txt` no passo do `build_all_shared.bat`; novo
`scripts/check_bundle_lock.py` (passo "Conferir bibliotecas do bundle contra o
lock"), que le os `.dist-info` do bundle e falha se algum diverge do lock —
conferido com exit 1 nos nomes do bundle de 15/10 (13 divergentes) e exit 0
no bundle local; cache do bundle base `bundle-v1` -> `bundle-v2`. Limite: so
ve os ~21 pacotes cujos metadados o PyInstaller copia.

Dois builds em paralelo, mesmos commits:

| Caminho | Tempo | Lock | Instalador |
|---|---|---|---|
| GitHub, run `39250136183` | 10 min 48 s + ~35 s de download | 21/21 | 228.722.176 bytes, `73bae1a6…` |
| Local, venv pronto, `APP_VERSION=1.3.9` | 20 min 32 s (09:02:51-09:23:23) | 21/21 | `Output/...-1.3.9.exe` |

Comparacao arquivo a arquivo: nada so no local; o GitHub tem 48 DLLs de
runtime a mais (UCRT, `mfc140u`, `libcrypto`/`libssl` do Python do runner);
11 textos diferem so no fim de linha. Self-tests Coplan e Elexplan e
pywebview OK nos dois; cinco EXEs, sem o Diagnostico.

**Publicado o artefato do GitHub** (decisao `WS-20261015-build-local-ou-ci`):

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.9 (GitHub) | 1.4.0 | 1.3.0 | 1.4.0 | 228.722.176 | `73bae1a6cc882fd620150a4f40850d7aa76fece0a96aa2950c9fefb0bd4e203f` | `latest.json.bak-20261019-092820` |

O 1.3.9 de 15/10 (`a33ea74f`, sem referencia desde o recolhimento) foi
substituido na rede as 09:27:50; copia local em
`Output/FerramentasCompartilhadas-Setup-1.3.9-anterior-a33ea74f.exe`. JSON
montado do backup (url so troca o nome; notas novas, incluindo a saida do
Diagnostico avulso e que a automacao do Interplan nao veio para o Coplan);
validador exit 0 antes; publicado 09:28:34; relido e validado de novo.
**Atualizacao obrigatoria nos tres.** Rede: ~537 MB livres.

`docs/PUBLICAR.md` passa a ter o GitHub como caminho padrao da Parte 2.

## Build e publicacao da 1.3.10 — 30/10/2026

Pedido do usuario: *"gerar nova build e publicar"*. Sessao
`2026-10-30-154252-claude-ferramentas-planejamento-build-cb7a92`, logo depois
de a sessao `2026-10-22-152739-claude-elexplan-a4356a` encerrar (14:32) com
commits locais prontos em sistemadecadastro (1), coplanweb (2) e elexplan (2)
mas **sem push** (bloqueado na epoca pelo classificador de auto mode,
`LICAO-20261030-push-bloqueado-pelo-classificador-de-auto-mode`) e com
`multi_apps.spec` deste repo modificado sem commit (empacota a Ajuda do
Elexplan/Cadastro).

Nenhum dos tres apps tinha a constante de versao alterada nesses commits,
apesar de funcionalidade nova visivel ao usuario. Perguntado ao usuario antes
do build: confirmou bump MINOR nos tres, seguindo a convencao ja usada
(`WS-ci-sem-lock`/builds anteriores, "funcao nova = MINOR").

Versoes (semver de cada app):

| App | Antes | Agora | Commit |
|---|---|---|---|
| Coplan (log do fluxo/Regerar, Ajustar por ano, religador automatico, modulos CAPEX) | 1.4.0 | 1.5.0 | `aba3b0a` |
| Cadastro (alternativas gravadas, Ajuda/passo a passo, reserva por trafo) | 1.3.0 | 1.4.0 | `4cf739a` |
| Elexplan (enderecos do PIM no banco, Ajuda a vista, padrao visual) | 1.4.0 | 1.5.0 | `59020a9` |
| Instalador (`Setup_turbinado.iss` + `multi_apps.spec`) | 1.3.9 | 1.3.10 | `0ff26e1` |

Coplan **nao** leva o botao de Ajuda: ficou numa worktree separada
(`sessao/a4356a-coplan-ajuda`, commit `c1aff0b`) com merge abortado por 5
conflitos reais contra o `main` (`COPLAN-integracao-ajuda-e-acentos`,
pendente, nao resolvido nesta sessao). O `main` atual do Coplan nao tem a
feature; nada quebrado, so incompleto.

Push dos quatro `origin/main` (nao bloqueado desta vez, diferente do relato
da `a4356a`): sistemadecadastro `839217b..4cf739a`, coplanweb
`c644e8b..aba3b0a`, elexplan `1249baa..59020a9`,
ferramentas-planejamento-build `6253d9a..0ff26e1`.

Build pelo GitHub (caminho padrao): run `41110606791`, 10m34s. Log conferido:
`[versao] APP_VERSION=1.3.10`; self-tests Coplan e Elexplan OK (Elexplan:
"Playwright e driver disponiveis"); `[check_bundle_lock] 21 pacotes no
bundle, 21 travados no lock. bundle igual ao lock.`.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.10 | 1.5.0 | 1.4.0 | 1.5.0 | 229.319.000 | `5d196f2fcceec19d0d08e76776d9d267fee8a218086c85cd46ee78c8f24b3266` | `latest.json.bak-20261030-161310` |

VersionInfo/ProductVersion do `.exe` baixado da release: `1.3.10.0`.

**Espaco na rede (`WS-share-cheio`):** a copia falhou de primeira — so 150 MB
livres, menos que os ~537 MB de 19/10. Perguntado ao usuario; autorizado apagar
os cinco instaladores pre-1.3.5 (1.2.0, 1.2.1, 1.2.1-defender, 1.3.0, 1.3.2 —
~3,1 GB, todos de antes da migracao ONNX, substituidos ha tempo). Copia
parcial de uma tentativa anterior (157 MB) tambem removida antes. Depois de
apagar: ~3,1 GB livres; depois de copiar o 1.3.10: **~2,9 GB livres**. Ficou
sem explicacao um `FerramentasCompartilhadas-Setup-1.3.9.7z` (231 MB, 20/10)
que nenhuma sessao registrada criou — nao apagado, fora do pedido do usuario.

Publicacao: copia para a rede, SHA-256 da copia igual ao local e ao
VersionInfo; backup `latest.json.bak-20261030-161310`; JSON montado por
script a partir do backup (so troca o nome do instalador na url); diff campo
a campo contra o backup (so version/url/sha256/notes/min_version nos tres,
nada mais mudou); `check_latest_json.py` exit 0 antes de publicar e de novo
contra o arquivo relido da rede. **`min_version` = `version` nos tres:
atualizacao obrigatoria.**

Continuam valendo: nenhum app aberto em janela real nesta sessao (so os
self-tests do build); `WS-build-incremental-cache`,
`WS-validacao-so-dois-apps`, `WS-venv-do-build-no-temp` sem mudanca;
`COPLAN-integracao-ajuda-e-acentos` ainda pendente.

## Build e publicacao da 1.3.11 — 16-17/11/2026

Pedido do usuario: *"gerar novo instalador e publicar"*. Sessao
`2026-10-30-154252-claude-ferramentas-planejamento-build-cb7a92`. Fetch nos
cinco repos; as sessoes posteriores a 30/10 estavam encerradas, exceto a
`20f66a` do Elexplan (ativa, parada desde 05/11), cujo trabalho a `099a1d`
(Codex) ja tinha consolidado no `main`.

**Achado bloqueante no Coplan.** Desde `8dd18a7` (11/11) o
`backend/domains/diagnostico.py` do `main` importava, dentro das funcoes,
`core.diagnostico.gambiarra_plano`, `core.services.gambiarra_ticket_medio_service`
e `core.diagnostico.brt_corrente` — modulos que so existiam sem commit na
pasta (`COPLAN-20261111-backlog-sessoes-sem-registro`). O build clona o
`main`: as ETs de gambiarra e o BRT do Diagnostico dariam
`ModuleNotFoundError` no app instalado (o boot passa; o self-test do Coplan
nao pegaria). A 1.3.10 nao foi afetada. Achado com um verificador AST de
imports internos sobre `git archive origin/main` dos tres apps: Coplan com
7 imports sem resolver (so esses), Elexplan e Cadastro com 0. Por decisao do
usuario entraram so os 3 modulos e os 2 testes deles (`af2c7fe`); exportacao
limpa do commit com 0 imports sem resolver e suite Python 1594 passaram. O
resto do backlog, o item 10 de 13/11 (`_diag_interplan_rodando` e o teste
dele) e o `config.json` continuam na pasta do Coplan, sem commit.

**Ajustes no spec (`3da7d91`):**
- `core/diagnostico/gambiarra/*.ps1` + `lib/*.psm1` do Coplan (chamados por
  `subprocess`, resolvidos por `__file__` -> `_internal/core/diagnostico/
  gambiarra/`). Era uma mudanca de 04/11 sem commit e sem registro de sessao
  nesta pasta; revisada e mantida. O `Coplan.spec` do proprio Coplan tambem
  nao tem esses scripts (assunto do Coplan).
- `docs/CRITERIOS_TRANSFORMADORES.md` do Elexplan, aberto pela Ajuda
  (`get_doc("transformadores")`) e ja presente no `build-exe.yml` do Elexplan.
  Sem ele a Ajuda diria "arquivo nao encontrado nesta instalacao".

Dependencias novas: `numpy` (Coplan, declarado) e `pywin32` (Coplan e
Elexplan, DPAPI do "lembrar senha", import lazy com fallback) — ambos ja no
lock. `check_requirements.py` exit 0.

Versoes (usuario confirmou MINOR):

| App | Antes | Agora | Commit |
|---|---|---|---|
| Coplan (Status do plano, ETs de gambiarra, BRT, risco do corte, cabo suspeito, aceite visivel, visao RR) | 1.5.0 | 1.6.0 | `af2c7fe` |
| Cadastro (sem commit desde a 1.3.10) | 1.4.0 | 1.4.0 | — |
| Elexplan (Transformadores, Carregamento, PIM mais rapido, conversao do banco, Way2, taxas crua) | 1.5.0 | 1.6.0 | `a8d7388` |
| Instalador | 1.3.10 | 1.3.11 | `3da7d91` |

Push dos tres sem bloqueio. O workflow so tem `workflow_dispatch` (push nao
builda). Run `44074387592`, 8m19s: `[versao] APP_VERSION=1.3.11`; self-tests
Coplan e Elexplan OK; `check_bundle_lock` 21/21; nenhuma falha de
`collect_submodules` no log. O log do Inno Setup lista os 7 `.ps1` +
`InterplanDb.psm1`, `CRITERIOS_TRANSFORMADORES.md`, `win32\win32crypt.pyd` e
os JS novos do Elexplan.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.11 | 1.6.0 | 1.4.0 | 1.6.0 | 229.672.417 | `bb908add55c61cca55bf5e3568a8b436aadc15be87606f74ea972b087fa97456` | `latest.json.bak-20261117-084133` |

VersionInfo `1.3.11.0`. Publicacao em 17/11 08:42:40: copia com SHA-256
igual ao local; backup; JSON montado por script a partir do backup (url so
troca o nome; Cadastro muda so url/sha256; Coplan e Elexplan tambem
version/min_version/notes); `check_latest_json.py` exit 0 antes e contra o
relido da rede (identico ao montado). **Atualizacao obrigatoria** no Coplan
e no Elexplan; no Cadastro `min_version` segue 1.4.0. Rede: ~2,6 GB livres.

Continuam valendo: nenhum app aberto em janela real; so Coplan e Elexplan
tem self-test, e nenhum dos dois passa pelas funcoes novas.
**Proposta:** levar o verificador de imports internos para
`scripts/` e rodar no workflow — e a segunda vez que o `main` de um app
depende de arquivo nao commitado (a primeira foi o cabo suspeito, 16/11).

## Base publicada — versao de um app so' — 18/11/2026

Pedido do usuario: lancar versao de um app (ex.: Coplan) sem recompilar todos,
reaproveitando os que nao mudaram, sem aumentar o instalador (~230 MB).
Decisao `WS-20261118-base-publicada` (DECISOES do workspace): o usuario escolhe
os apps e o agente mostra o que mudou; instalador completo como hoje; implementar
**sem build de teste**. Sessao `2026-11-18-160340-claude-ferramentas-planejamento-build-d38691`.

Levantamento: o `rebuild_only` ja existia, com base no `actions/cache` do
ultimo build completo (cache `bundle-v2-...9a9ea3bf` de 17/11; expira com 7
dias sem uso, e a base podia ser um build de teste). Nenhuma publicacao o
usou. Tempos do run `44074387592` (1.3.11): PyInstaller+pip 5m16s, Inno 1m43s.

Branch `feat/base-publicada`:
- `scripts/bundle_manifest.py` (+ `tests/test_bundle_manifest.py`, 18 testes):
  `deps-hash`, `normalizar`, `ultima-base`, `fixar`, `gerar`, `pendentes`.
- `build-installer.yml`: modo decidido pela ultima `base-*`; nao escolhidos
  fixados no commit publicado; incremental so' com `deps-hash` igual; sem
  `actions/cache` do bundle; `manifest.json` na release; nao apaga `base-*`;
  input `completo` (plano B: tudo recompilado, nao escolhidos ainda fixados).
- `registrar-base.yml` (novo): promove a `latest` a `base-<versao>` se o
  SHA-256 do instalador for o publicado; guarda as 5 mais novas.
- `overlay_bundle.ps1` (so' comentario), `README.md`, `docs/PUBLICAR.md`
  (Parte 1 passo 0 `pendentes`; Parte 2 comandos; Parte 3 passo 7 registrar base).

Validado sem build: testes; parser PowerShell nos blocos do workflow (so' o
`??` preexistente do passo do Inno e' pwsh 7); `fixar` com clone raso real do
launcher (b05c83d -> 9bf5d9b); `tar.exe` extraiu o zip da 1.3.11 em 60 s
(8.004 arquivos); overlay de um Coplan falso sobre a base real -> 5 exes, Coplan
novo preservado; `gerar` incremental aprovou e reprovou com o Elexplan adulterado;
`pendentes` contra a base: so' o Coplan tem commits fora (d905f31, 5ffcb6e, bb00c17).
**Nao validado:** nenhum run do workflow; o caminho incremental do PyInstaller
no CI nunca rodou. Primeiro uso real: a proxima publicacao.

Semente `base-1.3.11`: zip da release `latest` do run `44074387592` (SHA-256
`3204a046…aafa8`; instalador da mesma release `bb908add…` = publicado);
manifesto montado dos commits do run (Coplan `af2c7fe`, Elexplan `a8d7388`,
Cadastro `4cf739a`, launcher `b05c83d`, build `3da7d91`), `deps_hash`
`7b4343d0…19b` sobre 18 arquivos. Release criada 16:31-16:41 (`gh release
create`, alvo `3da7d91`, `--latest=false`): `bundle.zip` 322.663.671 bytes,
digest do GitHub `3204a046…` (igual ao baixado); `manifest.json` `bb8b1aa6…`.
`ultima-base` devolve `base-1.3.11` e `pendentes` (sem `--manifest`) baixa o
manifesto dela. A `latest` (1.3.11) continua marcada como Latest.

Integracao autorizada pelo usuario: `feat/base-publicada` enviada e `main`
fast-forward `cb567a7..e54dddc` enviado. Nenhum build disparado; `gh workflow
list` mostra "Build installer" e "Registrar base publicada" ativos.

## Build e publicacao da 1.3.12 — primeiro uso da base publicada — 19/11/2026

Pedido do usuario: *"gerar nova build e publicar"*, "pelo novo jeito". Escolha dele
(AskUserQuestion): so' o Coplan; Coplan 1.7.0, instalador 1.3.12, `min_version`
do Coplan = 1.7.0. Sessao `2026-11-18-160340-claude-ferramentas-planejamento-build-d38691`.

`pendentes --fetch`: so' o Coplan tinha commits fora da base (9, de `d905f31` a
`8ca74b5`); launcher, Elexplan, Cadastro e Unificador iguais a 1.3.11. Verificador
de imports internos (AST, `git archive`-equivalente sobre `origin/main` do Coplan,
321 `.py`): 0 sem resolver. Versoes: Coplan `0143da7` (`APP_VERSION` 1.7.0;
`config.json` pessoal fora do commit), instalador `8e9298b`.

**Primeiro run (`44522243290`) falhou no PyInstaller.** O modo, a base e o
`fixar` funcionaram (`deps_hash` do CI = o da semente, `7b4343d0…`). Causa:
`multi_apps.spec` chamava `_collect_all_required("playwright")` sempre, mas o
resultado so' serve ao Elexplan; no incremental o pip so' instala os requirements
do Coplan. Correcao `9009313`: coleta so' com `_want('elexplan')` (build completo
identico). Como o spec entra no `deps_hash`, o hash passou a `c30a38cd…`; **o
manifesto da `base-1.3.11` foi reenviado com esse hash e uma `deps_hash_nota`**
(bundle da base inalterado, `bundle.zip` `3204a046…`).

Run `44522864375`, incremental, 4 min 36 s (PyInstaller 1m42s, Inno 1m20s):
`[modo] incremental`, `APP_VERSION=1.3.12`, overlay 8.004 arquivos (+5.351 da
base), 5 exes; self-tests Coplan e Elexplan OK; pywebview OK; `check_bundle_lock`
21/21; manifesto: launcher `b05c83d`, Elexplan `a8d7388`, Unificador `3da7d91` e
Cadastro `4cf739a` reaproveitados identicos da `base-1.3.11`; Coplan `0143da7`
recompilado.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.12 | 1.7.0 | 1.4.0 | 1.6.0 | 227.878.845 | `14ff4d67f36a96e0f85f52933e7b950848d0e7549fc7c3df98620768a45ae8c5` | `latest.json.bak-20261119-093449` |

VersionInfo `1.3.12.0`. Publicacao: copia para a rede 09:31-09:34 com SHA-256 igual
ao do GitHub; backup; JSON montado do backup (url so troca o nome; diff campo a
campo: Coplan version/url/sha256/notes/min_version, Cadastro e Elexplan so' url e
sha256); `check_latest_json.py` exit 0 antes e contra o arquivo relido da rede
(09:36:53). **Atualizacao obrigatoria so' no Coplan**; Elexplan e Cadastro nao
mudaram de versao nem de `min_version` (nao recebem aviso). `registrar-base.yml`
(run `44525686327`): `base-1.3.12` criada com o SHA-256 conferido; releases
`base-1.3.11` e `base-1.3.12` presentes.

Limites: nenhum app aberto em janela real; so' Coplan e Elexplan tem self-test.
O `.exe` do Elexplan, Cadastro, launcher e Unificador dentro do 1.3.12 mantem
`FileVersion` 1.3.11 (vindos da base).

## 1.3.12 com defeito, rollback e 1.3.13 em teste — 19/11/2026

**Defeito:** o Coplan 1.7.0 (instalador 1.3.12) saiu com o pandas quebrado no app
("partially initialized module 'pandas' has no attribute '_pandas_datetime_CAPI'"):
Diagnostico do banco, Apoio ("falta ainda nao importado") e Status do plano
(carregando sem parar). Relato do usuario com print; ficou ~37 min no ar
(09:36:53-10:14:22).

**Achado (comprovado):** fora o `Coplan Web.exe` e o front-end, o pacote 1.3.12 e'
identico byte a byte ao da 1.3.11 (8.004 arquivos; pandas, numpy e `*.libs`
iguais). O `.exe` novo (19.428.280 B contra 21.255.201 B) tem 2.160 modulos no
PYZ contra 2.451: **perdeu 293** de terceiros/stdlib (cryptography 53, fsspec 49,
urllib3 36, requests 18, yaml 17, backports 17, bs4, chardet, pytz, html,
_markupbase…) e ganhou 2 do app. Causa: o build incremental so' instala os
requirements do app escolhido; o Coplan usa bibliotecas que so' outros apps
declaram, e a Analysis do PyInstaller as perdeu. **Nao comprovado:** qual
modulo ausente quebra o pandas (bloquear cada grupo em Python normal nao
reproduz) nem se a corrida aquecimento x thread do `main_web._aquecer_pandas`
participa (36 execucoes locais sem erro). O self-test do 1.3.12 passou porque
nunca importou o pandas (`WS-validacao-so-dois-apps`, ja registrada).

**Rollback (autorizado pelo usuario):** `latest.json` da rede restaurado do
`latest.json.bak-20261119-093449` as 10:14:22 (instalador 1.3.11, Coplan 1.6.0);
JSON da 1.3.12 guardado em `latest.json.bak-20261119-101421-v1312`;
`check_latest_json.py` exit 0. Quem instalou a 1.3.12 segue com o Coplan 1.7.0 ate
sair a correcao (versao maior que a publicada: nao recebe aviso do 1.6.0).
`FerramentasCompartilhadas-Setup-1.3.12.exe` ficou na pasta, sem referencia.
**A `base-1.3.12` esta errada** (Coplan `.exe` quebrado): apagar quando a 1.3.13
for registrada como base; ate la, um build sem o Coplan reaproveitaria o `.exe`
ruim.

**Correcao (escolha do usuario: build completo + teste do pandas no CI):**
- Coplan `cc1d97c`: self-test importa o pandas de verdade (aquecimento + thread
  com `to_datetime`/`read_sql_query` em uso concorrente, grava o erro original);
  `APP_VERSION` 1.7.1.
- Build `c8c2a3f`: `bundle_manifest.py conferir-modulos` (compara o PYZ de cada
  `.exe` recompilado com o da base; reprova modulo de terceiros/stdlib perdido;
  22 testes; reprova o `.exe` da 1.3.12 com 293 e aprova base x base) ligado ao
  workflow; a base e' extraida tambem com `completo=true`; instalador 1.3.13.
- Run `44532415408` (`rebuild_only=coplan_web completo=true`, 8 min 50 s): modo
  full, os 4 apps nao escolhidos fixados nos commits da base; `conferir-modulos`
  OK (Coplan 2.453 modulos = 2.451 da 1.3.11 + 2; launcher 142, Elexplan 1.856,
  Unificador 1.667, Cadastro 3.175, iguais aos da 1.3.11); self-test do Coplan
  "pandas em uso concorrente OK"; Elexplan OK; pywebview OK; lock 21/21; manifesto
  com Coplan `cc1d97c` e os demais nos commits da base.
  Limite: a trava comparou com a `base-1.3.12`, cujo Coplan e' o quebrado; a
  conferencia direta contra a 1.3.11 nao foi feita (rede do GitHub caiu duas
  vezes no zip de 322 MB). O self-test novo **nunca falhou** num `.exe` quebrado
  (nao ha como rodar o `.exe` da 1.3.12 com o codigo novo).

| Instalador | Coplan | Bytes | SHA-256 |
|---|---|---|---|
| 1.3.13 | 1.7.1 | 229.718.050 | `136aa74e035a3d0e7980d1b2fc3035181d785f60c6501e0d830f9b6838905047` |

**Estado: copiado para a rede (SHA-256 da copia igual) e NAO publicado.** Pedido do
usuario: *"nao publique ainda; vou primeiro instalar eu mesmo"*. `latest.json`
segue na 1.3.11. Falta, depois do teste dele: backup do `latest.json`, JSON
(Coplan 1.7.1 com `min_version` a decidir; Cadastro/Elexplan so' url e sha256),
validador antes e depois, `registrar-base.yml` para a `base-1.3.13` e apagar a
`base-1.3.12`.

**Pendencia aberta:** o usuario relatou que, no Coplan Web, ao abrir uma obra pelo
Editar a lista de anos para alterar sumiu. Nao investigado; pode ser o mesmo
defeito do pandas ou regressao de front-end dos 9 commits novos
(`15-visualizar-toolbar.js`, `45-diagnostico.js`, `index.html`). Reavaliar na 1.3.13.

## Build e publicacao da 1.3.14 — Coplan 1.8.0 — 19/11/2026 (tarde)

**Pedido do usuario (17:26): "gerar nova build e publicar".** Depois da 1.3.13
(commit `cc1d97c`, que ficou so' na rede, **nunca publicada**) o Coplan ganhou 16
commits do Diagnostico (UI em abas, "Processar anos", "Conferir universos",
carimbo "sem obra", ambiente do Access, percentual das simulacoes 50/50, GBR fora
da tensao min/max). A 1.3.13 foi **substituida**, nao publicada: nao havia relato
do teste dela. `APP_VERSION` do Coplan subiu para **1.8.0** (escolha minha, por
ser pacote de funcoes; a numeracao e' do app, `ec68761`) e o instalador para
**1.3.14** (`bac3fdd`; 1.3.13 ja tinha sido gerada).

**Build:** run `44608994774`, `rebuild_only=coplan_web completo=true
base=base-1.3.11`, 10 min 33 s. **Base explicita `base-1.3.11`** de proposito: a
`base-1.3.12` tinha o Coplan quebrado, e a trava `conferir-modulos` comparada com
ela aprovaria qualquer coisa. Os 4 apps nao escolhidos ficaram nos commits da
1.3.11 (launcher `b05c83d`, Elexplan `a8d7388`, Unificador `3da7d91`, Cadastro
`4cf739a`). Conferido no log: `[versao] APP_VERSION=1.3.14`; `conferir-modulos`
**OK contra o Coplan bom da 1.3.11** (Coplan 2.451 -> 2.456 modulos, 0 perdidos;
os outros 4 iguais); self-test do Coplan "pandas em uso concorrente OK"; lock
21/21 igual. Isto fecha a lacuna da 1.3.13 (comparacao direta com a 1.3.11).
Instalador baixado da `latest`: `VersionInfo` 1.3.14.0.

| Instalador | Coplan | Bytes | SHA-256 (da copia na rede) |
|---|---|---|---|
| 1.3.14 | 1.8.0 | 229.820.799 | `1585c3a5c202696d9b41ae3cf6554980e30485f0b64eab54357ba2f0084344c2` |

**Publicacao (Parte 3 do PUBLICAR.md):** copia e SHA igual ao do GitHub; backup
`latest.json.bak-20261119-174458` (era o JSON da 1.3.11); JSON montado desse
backup trocando so' o nome do instalador; validador **antes** e **depois** da
releitura da rede, exit 0. Coplan 1.8.0 com `min_version` 1.8.0 (padrao: igual a
`version`, atualizacao obrigatoria); Cadastro 1.4.0 e Elexplan 1.6.0 so' trocam
url e sha256. `base-1.3.14` registrada (run `44611931400`, SHA conferido pelo
workflow); **`base-1.3.12` apagada** (release e tag). Restam as bases 1.3.14 e
1.3.11; `pendentes` mostra todos os apps iguais a base.

**Nao comprovado / em aberto:**
- O mecanismo exato da quebra do pandas na 1.3.12 segue desconhecido; a defesa e'
  a trava de modulos + o self-test com pandas, que passaram, mas o self-test
  **nunca foi visto falhando** num `.exe` quebrado.
- A 1.3.14 **nao foi instalada nem aberta por mim**: so' o CI. O teste no app
  instalado e' do usuario: Diagnostico do banco 2026, Status do plano, Apoio.
- **"Editar obra" sem a lista de anos (Coplan Web): ainda nao investigado.** Se
  continuar na 1.8.0, investigar como regressao de front-end.
- A mudanca 3f363e9 cria tabela nova no banco compartilhado ("sem obra"):
  colegas em versoes diferentes dividem o mesmo banco ate todos atualizarem
  (como a atualizacao e' obrigatoria, a janela e' curta).
- Na pasta da rede continuam `Setup-1.3.12.exe` (o quebrado) e `Setup-1.3.13.exe`,
  sem referencia no `latest.json`. Nao apaguei: a pasta e' do usuario.

## Build e publicacao da 1.3.15 — Coplan 1.9.0, Elexplan 1.7.0 — 27/11/2026

Pedido do usuario: *"gerar nova build e publicar"*. Sessao
`2026-11-27-142948-claude-ferramentas-planejamento-build-2aa94c`. `pendentes --fetch`
mostrou launcher/unificador/cadastro iguais a base-1.3.14; Coplan com 37 commits e
Elexplan com 6 fora da base. Escolha do usuario (AskUserQuestion): so' Coplan e
Elexplan entram; bump MINOR confirmado nos dois.

Versoes: Coplan `d6973f6` 1.8.0->1.9.0; Elexplan `d5fcda7` 1.6.0->1.7.0; instalador
`46e75d5` 1.3.14->1.3.15. Push dos tres sem bloqueio.

**Primeiro run (`46043861030`) reprovado em `conferir-modulos`**, mesmo padrao da
1.3.12: incremental (`rebuild_only=coplan_web,elexplan`) instalou so' os requirements
desses dois apps e os `.exe` perderam ~292-298 modulos de terceiros/stdlib
(OpenSSL, cryptography, botocore, bs4 etc., que so' outros apps declaram).
Corrigido com `completo=true` (mesmo `rebuild_only`, base-1.3.14 nao suspeita):
run `46044486981`, `[modo] full`, 8min; `conferir-modulos` OK (0 perdidos nos 5
apps); self-tests Coplan ("pandas em uso concorrente OK") e Elexplan ("Playwright
e driver disponiveis") OK; `check_bundle_lock` 21/21. Instalador baixado da
`latest`: VersionInfo `1.3.15.0`.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.15 | 1.9.0 | 1.4.0 | 1.7.0 | 230.320.313 | `a03c3f9dd5f6adeafd87d5e3ed0dd9a92e56d0a12c7ef53b3beb6a4e49236d7e` | `latest.json.bak-20261127-150205` |

Publicacao: copia para a rede com SHA-256 da copia igual ao do GitHub; backup;
JSON montado do backup (Cadastro so' troca url/sha256, sem mudar de versao; Coplan
e Elexplan tambem version/notes/min_version); diff campo a campo conferido;
`check_latest_json.py` exit 0 antes de publicar e de novo contra o relido da rede.
**Atualizacao obrigatoria no Coplan e no Elexplan** (`min_version` = `version`);
Cadastro sem mudanca de versao. `registrar-base.yml` (run `46046699056`):
`base-1.3.15` criada e conferida; bases `1.3.11`, `1.3.14` e `1.3.15` presentes.

**Nao verificado nesta sessao:** nenhum app aberto em janela real (so' os
self-tests do CI); pendencia "Editar obra sem lista de anos" (Coplan Web,
relatada em 19/11) continua sem investigar, agora na 1.9.0.

## Build e publicacao da 1.3.16 — Coplan 1.10.0, Cadastro 1.5.0 — 01/12/2026

Pedido do usuario: *"gerar nova build e publicar"*. Sessao
`2026-11-27-142948-claude-ferramentas-planejamento-build-2aa94c` (continuada).
`pendentes --fetch` mostrou launcher/unificador/elexplan iguais a base-1.3.15;
Coplan com 9 commits locais (nao enviados) e Cadastro com 2. Escolha do usuario
(AskUserQuestion): Coplan + Cadastro entram; Elexplan fica de fora (confirmado
explicitamente, mesmo tendo sido marcado numa resposta anterior por engano).

**Achado antes do push:** o Coplan local estava 9 commits na frente de
`origin/main` (nao enviados), o que explicava o usuario achar que "tinha commit
novo" sem o `pendentes --fetch` ver. Enviados com autorizacao do usuario
(AskUserQuestion). `config.json` e a compactacao em andamento de `ESTADO.md`/
`historico/ESTADO_HISTORICO.md` do Coplan ficaram de fora do commit, por pedido
do usuario (fora do escopo deste build).

**Risco identificado e aceito pelo usuario:** os 2 commits do Cadastro sao a
reescrita da persistencia web (`CAD-persistencia-web`: gravacao atomica de
nota+alternativas, rascunhos locais em SQLite, backups por snapshot, reenvio
idempotente, fila duravel com Obras, metricas p50/p95). A documentacao do
proprio Cadastro pede validar WebView2 real, SMB e integracao com o Coplan
real **antes de distribuir** — isso nao foi feito; so' validacao em bases
descartaveis e Chromium headless. Avisado ao usuario (AskUserQuestion, duas
vezes pela resposta ambigua "vamos seguir com gerar build e publicar"); ele
confirmou explicitamente incluir o Cadastro aceitando o risco. Mitigacao
parcial: `min_version` do Cadastro ficou em **1.4.0** (nao em 1.5.0), por
decisao do usuario — a atualizacao fica opcional em vez de obrigatoria,
enquanto a persistencia nova nao for validada no uso real.

Versoes: Coplan `672bbe2` 1.9.0->1.10.0 (exportacao do Interplan, Atualizar
Projeto, Diagnostico); Cadastro `2056f5a` 1.4.0->1.5.0 (persistencia), usando a
skill `bump-versao-app` (7 pontos: `main_web.py` + 3 literais em `shell.js` +
3 em `shell.compiled.js`, recompilado com Babel 8.0.0 e revertido depois do
`node_modules` vendorizado, que o `npm install` tinha upgradado de 7.29.7 para
8.0.0 sem necessidade — so' o `shell.js`/`shell.compiled.js` e o
`frontend_compilado.json` foram commitados, pelo metodo manual de hash do
fallback da skill, para nao arrastar o drift conhecido do Babel nos outros
compilados). Instalador `982eb71` 1.3.15->1.3.16.

**Concorrencia durante a sessao:** enquanto a publicacao estava em andamento,
uma sessao paralela (Claude Opus 5.5, mesmo usuario) comitou e enviou direto
no worktree principal do Coplan um commit novo
(`84266d2`, carimbo "sem obra" cobrindo varios equipamentos, caso OTE-01C9) e
um commit de ferramentas (`5701ec2`, ordenacao do ESTADO.md) — sem registro
de sessao proprio percebido nesta sessao. Verificados: 21 testes Python + 6
JS do carimbo passaram, sintaxe do bridge OK (`check-bridge-js`). Usuario
confirmou manter o instalador em **1.10.0** (sem bump adicional) mesmo com o
commit novo. Rebuild necessario porque o primeiro build (run `46643996872`)
nao incluia esse commit.

Build pelo GitHub, `completo=true` direto (padrao ja' conhecido desde a
1.3.12/1.3.15: incremental com dois apps perde modulos de terceiros que so'
outros apps declaram). Dois runs:

1. Run `46643996872` (antes do commit `84266d2`): full, 9min; `conferir-modulos`
   OK; self-tests Coplan/Elexplan OK; lock 21/21. Descartado sem publicar (o
   Coplan mudou antes da Parte 3).
2. Run `46652643436` (com `84266d2` incluido): full, 8min; mesmas validacoes
   verdes; `[versao] APP_VERSION=1.3.16`.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.16 | 1.10.0 | 1.5.0 | 1.7.0 | 230.417.512 | `08f6de3bafeb40daf5965b2efbb730a2ebb8006110ad10b41b6c906bd9e70789` | `latest.json.bak-20261201-092724` |

VersionInfo da release: `1.3.16.0`. Publicacao: copia para a rede feita duas
vezes (a primeira, do run 1, foi descartada e sobrescrita pela do run 2, sem
nunca ter sido referenciada no `latest.json`); SHA-256 da copia final igual ao
do GitHub; JSON montado do backup (Elexplan so' troca url/sha256; Coplan troca
tambem version/notes/min_version; Cadastro troca version/notes, **mas nao**
min_version, que ficou em 1.4.0 por decisao do usuario); diff campo a campo
conferido antes de publicar; `check_latest_json.py` exit 0 antes e depois da
releitura da rede. `registrar-base.yml` (run `46655207757`): `base-1.3.16`
criada e conferida; bases `1.3.11`, `1.3.14`, `1.3.15` e `1.3.16` presentes.

**Nao verificado nesta sessao:** nenhum app aberto em janela real; o Cadastro
nao tem self-test no pipeline (so' Coplan e Elexplan tem); a pendencia
"Editar obra sem lista de anos" continua sem investigar.
**Pendente:** validar WebView2 real / SMB / Coplan real do Cadastro 1.5.0 em
uso de produção, para então decidir se `min_version` sobe para 1.5.0.

## Build e publicacao da 1.3.17 — Coplan 1.10.1, sem obrigatoriedade — 01/12/2026

Pedido do usuario: *"coplan mexi depois dessa versao, tem que gerar de novo
mas com 1.10.1 e sem obrigatoriedade de instalar"*. Sessao
`2026-11-27-142948-claude-ferramentas-planejamento-build-2aa94c` (continuada).

`pendentes --fetch`: so' o Coplan tinha 1 commit novo desde a base-1.3.16
(`0b86e52`, ja' no `origin/main`, sem precisar de push). Correcao de bug: no
app instalado o Windows recusa as juncoes criadas pelo usuario no Interplan
(RedirectionGuard, WinError 448); Exportar CSVs e Aplicar na rede passam a
espelhar com hardlinks em vez de juncoes; corrigido tambem o filtro do dialogo
de "Instalacao do Interplan". 43 testes relevantes passaram.

Versao escolhida pelo usuario (PATCH, nao MINOR): Coplan `334bba7` 1.10.0->
1.10.1. Instalador `63e858c` 1.3.16->1.3.17. Build pelo GitHub,
`rebuild_only=coplan_web completo=true`: run `46726435327`, full, 9min;
`conferir-modulos` OK (0 perdidos); self-tests Coplan/Elexplan OK; lock 21/21;
`[versao] APP_VERSION=1.3.17`.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.17 | 1.10.1 | 1.5.0 | 1.7.0 | 230.398.032 | `b9f1f1249170a81ba62dd0d9ab1675d04c8da31636c0f6588142fc7549ba7f7f` | `latest.json.bak-20261201-164146` |

**Espaco na rede (`WS-share-cheio`, recorrente):** a primeira copia falhou com
"No space left on device" (quota da pasta, nao do volume — `Get-PSDrive`
mostrava 140 GB livres no P:, mas a pasta em si estava sem espaco). Sobrou
uma copia parcial de 66.977.792 bytes do 1.3.17, removida antes de reter-
tentar. Autorizado pelo usuario (AskUserQuestion): apagados
`Setup-1.3.5.exe` a `Setup-1.3.9.exe` e `Setup-1.3.9.7z` (sem origem
explicada, ja' flagado antes), ~1,4 GB liberados. Copia refeita, SHA-256
igual ao do GitHub.

Publicacao: JSON montado do backup (Cadastro e Elexplan so' trocam url/sha256;
Coplan troca tambem version e notes, **mas nao min_version** — ficou em
**1.10.0** por pedido explicito do usuario, atualizacao opcional); diff campo
a campo conferido; `check_latest_json.py` exit 0 antes e depois da releitura
da rede. `registrar-base.yml` (run `46730368343`): `base-1.3.17` criada e
conferida; bases `1.3.11`, `1.3.14`, `1.3.15`, `1.3.16` e `1.3.17` presentes.

**Nao verificado nesta sessao:** nenhum app aberto em janela real; Cadastro
sem self-test no pipeline; pendencia "Editar obra sem lista de anos"
continua aberta; validacao real do Cadastro 1.5.0 (WebView2/SMB/Coplan)
continua pendente, min_version dele continua 1.4.0.

## Republicacao da 1.3.17 com a mesma versao — 01/12/2026 (tarde)

Pedido do usuario: *"atualizei o coplan web de novo com um erro, tem que
disparar de novo a versao com essa correcao, mesma versao de ainda pouco"*.
Excecao a regra de subir a versao a cada build (como na republicacao da 1.3.8
em 30/09): continua Coplan **1.10.1**, instalador **1.3.17**.

`pendentes --fetch`: so' 1 commit novo no Coplan desde a base-1.3.17 (ja' no
`origin/main`, sem push necessario): `b988028` "Pasta da execucao encurtada
ate caber no limite do Windows (WinError 3)" — balanceamento numa base do
OneDrive falhava porque o caminho da pasta de execucao passava de 262
caracteres; `pasta_da_execucao` agora encurta o rotulo e, por ultimo, cai so
na data/hora, com erro claro se nem assim couber. 8 testes
(`tests/diagnostico/test_pasta_base.py`) passaram.

Build: `rebuild_only=coplan_web completo=true`, run `46736121502`, full,
7min; `[versao] APP_VERSION=1.3.17` (sem mudanca, o `.iss` nao foi tocado);
`conferir-modulos` OK; self-tests Coplan/Elexplan OK; lock 21/21.

| Instalador | Coplan | Bytes | SHA-256 |
|---|---|---|---|
| 1.3.17 (rebuild) | 1.10.1 | 230.409.156 | `e7ca17902531399cbe976e69696f7cd8d06b865f4c17534fa7518cbf1875e69b` |

O 1.3.17 anterior (`b9f1f124…`) foi substituido na rede; copia local em
`Output/...-1.3.17-anterior-b9f1f124.exe` (pasta de trabalho local, nao
versionada). Publicacao: backup `latest.json.bak-20261201-173219`; JSON
trocando so' o `sha256` nos tres apps e as notas do Coplan (acrescentada a
linha do fix de pasta longa); `check_latest_json.py` exit 0 antes e depois.
`registrar-base.yml` (run `46741091162`): a `base-1.3.17` ja existia (mesma
versao) e foi **substituida** pelo workflow (comportamento previsto no script,
"ja aconteceu na 1.3.8 e na 1.3.9") — a base passa a refletir o conteudo
republicado, nao o primeiro build desta versao.

**min_version do Coplan permanece 1.10.0** (nao mudou nesta republicacao,
mesma decisao de nao obrigar instalacao).

Durante a sessao o usuario relatou (print) um erro em producao, fora do
escopo deste build: `Insert-PlanoEts.ps1:233`, "Circuito nao encontrado:
PPE-PE-02", no COMMIT do plano de ETs de gambiarra (alimentador ABA01F6,
674 ETs). Nao investigado nesta sessao de build/publicacao.

## Segunda republicacao da 1.3.17 com a mesma versao — 01/12/2026 (noite)

Pedido do usuario: *"atualizei novamente, mande a mesma versao de novo"*.
Continua Coplan **1.10.1**, instalador **1.3.17** (terceiro conteudo sob a
mesma etiqueta de versao nesta sessao).

`pendentes --fetch`: 1 commit novo no Coplan desde a base-1.3.17 anterior
(ja' no `origin/main`): `4724b58` "Gambiarra presa a extracao da rede; leitura
do MDB pelo PowerShell de 32 bits" — **corrige exatamente o erro do print**
("Circuito nao encontrado: PPE-PE-02"): o plano de gambiarra usava a ultima
extracao de barras/trechos, de qualquer base, em vez da extracao da rede
configurada; agora o Executar recusa plano de outra rede. Tambem corrige
leitura do MDB em maquina so' com Access de 32 bits (Gerar CSVs, Balanceamento
BT e Aplicar na rede falhavam sem o PowerShell da arquitetura certa).

26 testes rodados: 3 novos do gambiarra passaram; 1 falha pre-existente e nao
relacionada (`test_todo_endpoint_do_modulo_tem_chamador_no_bridge`, endpoint
`diagnostico_ano_para_propor` do commit `7f30efb`, ja' publicado antes —
parece falso-positivo do checker estatico, o endpoint e' chamado em
`60-cadastro-leva1.js:697`; nao bloqueou o build.

Build: `rebuild_only=coplan_web completo=true`, run `46746316899`, full, 6min;
`[versao] APP_VERSION=1.3.17` (sem mudanca); `conferir-modulos` OK; self-tests
Coplan/Elexplan OK; lock 21/21.

| Instalador | Coplan | Bytes | SHA-256 |
|---|---|---|---|
| 1.3.17 (2º rebuild) | 1.10.1 | 230.409.225 | `4e33e838a6a65e7b0a312cc355b7fcfedf01d2616c285eac8e9877ed4193df0c` |

O 1.3.17 anterior (`e7ca1790…`) foi substituido na rede; copia local em
`Output/...-1.3.17-anterior-e7ca1790.exe`. Publicacao: backup
`latest.json.bak-20261201-182354`; JSON trocando so' o `sha256` nos tres apps
e as notas do Coplan (duas linhas novas: gambiarra e MDB 32 bits);
`check_latest_json.py` exit 0 antes e depois. `registrar-base.yml` (run
`46748680319`): `base-1.3.17` substituida de novo. `min_version` do Coplan
permanece 1.10.0.

**Pendencia do print resolvida nesta publicacao** (pendente confirmar no app
instalado, nao validado em janela real nesta sessao).

## Build e publicacao da 1.3.18 — Coplan 1.10.2, sem obrigatoriedade — 02/12/2026

Pedido do usuario: *"atualizei de nov, agora lancar 1.10.2, sem
obrigatoriedade"*. `pendentes --fetch` nao viu nada novo no `origin/main`
(mesmo padrao de sessoes anteriores): o Coplan tinha 9 arquivos modificados
sem commit no worktree principal (`backend/domains/diagnostico.py`,
`core/diagnostico/balanceamento_aplicar.py`, `balanceamento_lote.py`,
`exportacao_interplan.py`, `painel.py`, `frontend/index.html`, dois bridges,
`docs/agentes/DECISOES.md` + `DECISOES_INDICE.md` + `PENDENCIAS.md`) e 2
arquivos novos (`tests/diagnostico/test_interplan_outro_build_e_amostra.py`,
`docs/COPLAN_WEB_PERFIS_E_AUDITORIA.md` — este ultimo ja' estava sem commit em
sessoes anteriores, fora do escopo, deixado de fora de novo).

Duas mudancas no commit: (1) `COPLAN-20261202-interplan-outro-build` — a
validacao por hash do Interplan.exe/EditorBT.dll contra o build 1859 deixava
de funcionar como bloqueio: agora so' avisa (toast/linha na exportacao, no
Balanceamento BT e no Aplicar na rede), decisao do usuario ("nao e' necessario
confirmar esse hash"); (2) `COPLAN-20261202-previa-amostra` — a previa de cada
ano do Processar anos ganha amostra de 3 alimentadores (pior/mediano/melhor
por `severity_score`), espelhando a aba Resumo, antes de gravar. 42 testes
relevantes passaram; sintaxe de todo o bridge conferida (`node --check`).

Commit `coplanweb` `1bd88cc` (config.json e os dois arquivos fora de escopo
ficaram de fora); versao `01d1f89` 1.10.1->1.10.2; instalador `76f2f57`
1.3.17->1.3.18. Build `rebuild_only=coplan_web completo=true`, run
`46874153066`, full, 8min; `[versao] APP_VERSION=1.3.18`; `conferir-modulos`
OK; self-tests Coplan/Elexplan OK; lock 21/21.

| Instalador | Coplan | Cadastro | Elexplan | Bytes | SHA-256 | Backup do `latest.json` |
|---|---|---|---|---|---|---|
| 1.3.18 | 1.10.2 | 1.5.0 | 1.7.0 | 230.420.165 | `e523729419b6ea235397770b2a328163de80a23ff8012e2cde465e94b44c5290` | `latest.json.bak-20261202-085942` |

VersionInfo `1.3.18.0`. Publicacao: JSON montado do backup (Cadastro e
Elexplan so' trocam url/sha256; Coplan troca tambem version/notes, **mas nao
min_version** — permanece **1.10.0**, "sem obrigatoriedade" pedido pelo
usuario); diff campo a campo conferido; `check_latest_json.py` exit 0 antes e
depois da releitura da rede. `registrar-base.yml` (run `46877172491`):
`base-1.3.18` criada e conferida; bases `1.3.11`, `1.3.14`, `1.3.15`,
`1.3.16`, `1.3.17` e `1.3.18` presentes.

Usuario avisou, ja' no fim desta publicacao, que esta mexendo no Coplan de
novo e vai pedir para relancar a **mesma versao** (1.3.18) quando terminar —
mesmo padrao das duas republicacoes da 1.3.17 na sessao anterior.

## Republicacao da 1.3.18 com a mesma versao — 02/12/2026

Pedido do usuario (so' "ja'", apos o aviso anterior). Continua Coplan
**1.10.2**, instalador **1.3.18**.

`pendentes --fetch` nao viu nada novo (mesmo padrao): commits locais sem
push. Tres mudancas no commit `4142df0`: (1)
`COPLAN-20261202-processos-sem-janela` — `shared/processo_oculto.sem_janela()`
(CREATE_NO_WINDOW+SW_HIDE) em toda chamada de processo de console (ambiente
do Access, gambiarra, tasklist), que abria janela de PowerShell visivel no
app instalado; teste varre o repo e reprova chamada nova sem a flag; (2)
`COPLAN-20261202-atualizar-agora` — porte do `apply_update` do Cadastro:
botao "Atualizar agora" baixa e instala direto (obrigatoria e opcional, antes
so' copiava caminho), `os.startfile` para o instalador elevado (evita
WinError 740 do `Popen`); (3)
`COPLAN-20261202-atualizacao-com-app-aberto` — `05-update.js` consulta
tambem a cada 10 min com o app aberto, nao so' no boot.

17 testes relevantes passaram (`test_processos_sem_janela.py`,
`test_apply_update.py`, `test_update_bloqueio_ui.js`); 1 falha pre-existente
e nao relacionada (mesma de sessoes anteriores, endpoint `ano_para_propor`);
bridge e requirements conferidos.

Build `rebuild_only=coplan_web completo=true`, run `46878340255`, full, 7min;
`[versao] APP_VERSION=1.3.18` (sem mudanca); `conferir-modulos` OK;
self-tests Coplan/Elexplan OK; lock 21/21.

| Instalador | Coplan | Bytes | SHA-256 |
|---|---|---|---|
| 1.3.18 (rebuild) | 1.10.2 | 230.405.896 | `84e25ce839d49420118a16165c676bd74b5750b235dbbfcb7a63ce189a190ecc` |

O 1.3.18 anterior (`e5237294…`) foi substituido na rede; copia local em
`Output/...-1.3.18-anterior-e5237294.exe`. Publicacao: backup
`latest.json.bak-20261202-092606`; JSON trocando so' o `sha256` nos tres apps
e as notas do Coplan (acrescentadas as secoes Atualizacoes e Janelas
indesejadas); `check_latest_json.py` exit 0 antes e depois. `registrar-base.yml`
(run `46881316304`): `base-1.3.18` substituida de novo. `min_version` do
Coplan permanece 1.10.0.

**Atencao para a proxima publicacao:** esta versao muda o mecanismo de
auto-update (`Atualizar agora` com download+instalacao direta, consulta
periodica com app aberto) — nenhuma das duas mudancas foi validada com o
instalador real ainda; quando alguem atualizar por este caminho, confirmar
que o fluxo completo (obrigatoria e opcional) funciona antes de confiar nele
numa proxima trava de versao minima.

## Instalador de atualizacao parcial por app (ownership.json + APP_UPDATE_ONLY) — 03/12/2026

Pedido do usuario: builds de um app so (ex.: Coplan muda o dia inteiro)
exigiam gerar/publicar o instalador inteiro (~230 MB) toda vez, mesmo para
quem so usa outro app. Desenhado em plan mode (2 agentes de exploracao +
1 de design, cobrindo `multi_apps.spec`, `Setup_turbinado.iss`,
`build-installer.yml`, `bundle_manifest.py`, `overlay_bundle.ps1` e o
mecanismo de update dos tres apps clientes) e implementado nesta sessao.
Decisoes do usuario: implementar tudo de uma vez (nao faseado); piloto real
direto no Coplan (o app que mais muda), nao num app de menor risco primeiro.

**Achado central:** os tres apps clientes (coplanweb/sistemadecadastro/
elexplan) ja tratam cada secao do `latest.json` de forma independente
(proprio version/url/sha256) e ja tem `apply_update` completo (baixa+roda um
.exe anunciado) — **zero mudanca necessaria nos tres repos de produto**. O
trabalho inteiro ficou neste repo (build+publicacao).

- `multi_apps.spec`: calcula `ownership.json` numa build completa
  (`SELECTED_APPS is None`) — por `dest_name` normalizado de
  `binaries`+`datas` de cada `Analysis`, classifica exclusivo de 1 app vs.
  compartilhado (2+ apps, mesmo conteudo) vs. conflito (2+ apps, mesmo
  nome, conteudo diferente — fica de fora de todo mundo). So calculavel com
  os 5 apps juntos; build incremental reaproveita o ownership.json da
  ultima base.
- `scripts/gerar_update_only.py` (novo): traduz ownership.json em `.iss`
  que o Inno consegue incluir (sem parsear JSON no pre-processador). Sempre
  grava `.owned/<chave>.txt` por app (baseline para a proxima atualizacao
  parcial); com `--update-only <chave>` (so quando o build foi incremental
  com exatamente 1 app escolhido e o `deps_hash` bate com a base), gera
  tambem o `[Files]` e uma `procedure PreencherListaNova(Lista: TStringList)`
  (NAO array Pascal tipado — o Pascal Script do Inno recusa "is ('=')
  expected" nesse formato, descoberto testando de verdade).
- `Setup_turbinado.iss`: novo modo `APP_UPDATE_ONLY=<chave>`. Nao apaga
  `_internal` (so os arquivos exclusivos do app); anti-orfao por arquivo
  (`RemoveOrphanedAppFiles`, diff contra `.owned/<chave>.txt`); guarda de
  instalacao completa previa roda em `CurStepChanged(ssInstall)` com
  `Abort` — **nao** em `InitializeSetup`, porque `{app}` nao esta
  inicializada ali ainda (erro real descoberto testando: "attempt to expand
  'app' constant before it was initialized"). Nome de saida
  (`FerramentasCompartilhadas-Update-<chave>-X.Y.Z.exe`) deliberadamente
  fora do padrao `-Setup-X.Y.Z.exe`, para a poda e o `registrar-base.yml`
  nunca confundirem os dois.
- `.github/workflows/build-installer.yml`: gera o artefato parcial quando
  possivel (preserva o ownership.json da base antes da limpeza, passa
  `DEPS_HASH` ao spec, segunda chamada ao ISCC condicionada); "Package
  release assets" agora distingue os dois `.exe` possiveis em `Output\`.
- `docs/PUBLICAR.md`: nova secao explicando o mecanismo; Parte 3 deixa de
  afirmar que as tres secoes do `latest.json` sempre apontam pro mesmo
  arquivo (app que nao mudou mantem a secao intocada; app que mudou usa o
  parcial quando disponivel).
- `scripts/podar_instaladores_antigos.py`: reconhece tambem o padrao
  `Update-<chave>-X.Y.Z.exe`, retencao POR CHAVE independente do pool do
  instalador completo.

**Validado nesta sessao** com bundle fake + compilacao ISCC real + instalacao
real (`/VERYSILENT`): guarda recusa instalacao sem suite completa previa
(exit 1, `_internal` nao criado); sobre instalacao completa existente, o
update-only instala o arquivo novo, remove o orfao, preserva arquivo
compartilhado e nao toca em outros apps — confirmado inspecionando o disco
apos cada instalacao, nao so o codigo de saida. Dois bugs reais achados e
corrigidos so por causa desse teste: aspas Pascal erradas (string usa `'`,
nao `"`) e a ordem de `InitializeSetup` vs `{app}`.

**Nao validado / proximo passo:** bundle real (~230 MB, 5 apps, nao o fake
de teste); nenhum run do workflow real ainda (so' YAML/PowerShell
sintaticamente conferidos); nenhuma publicacao real usou o caminho parcial.
Primeiro uso real deve ser conferido com atencao (tamanho do artefato,
instalacao numa maquina de teste) antes de confiar nele para decidir
`min_version`. Riscos conhecidos, nao testados: colisao de `dest_name` com
conteudo divergente num bundle real com os 5 apps; estabilidade do
`ownership.json` entre duas builds completas do mesmo commit sob
`completo=true` (build nao-deterministico).

### Primeiro run real do workflow (build completo, sem publicar) — 03/12/2026

Pedido do usuario: "gerar nova build mas sem publicar" ("gerar novo
instalador", Partes 1+2 do PUBLICAR.md). `pendentes --fetch` so' achou 1
commit do Cadastro (`55e3713`, concilia demanda/reservas tecnicas) **e**
avisou que `multi_apps.spec` mudou desde a base (as proprias mudancas desta
sessao) -> proximo build vira completo. Usuario optou por so' testar o
pipeline, sem bumpar o Cadastro nem o instalador. Disparado
`rebuild_only=""` (recompila tudo do `main` atual).

Run `47129512680`, 10min25s, sucesso. Primeira prova real do `ownership.json`
num bundle de verdade (nao mais o fake de teste manual):
**`[multi_apps.spec] ownership.json: 4073 arquivo(s) exclusivo(s) entre 5
app(s); 2 conflito(s) de dest_name com conteudo divergente.`** -- os 2
conflitos ficaram de fora de todo mundo, como desenhado (nao investigados
quais arquivos sao, so' confirmado que o mecanismo os separa). Step "Gerar
instalador de atualizacao parcial" rodou e corretamente **nao** gerou
`--update-only` (mode=full), so' os `.owned/<chave>.txt` dos 5 apps
(`[gerar_update_only] files_owned_lists.iss: 5 app(s).`); "Build instalador
de atualizacao parcial" foi pulado, sem erro. Self-tests Coplan/Elexplan OK;
`check_bundle_lock` 21/21. Instalador baixado e conferido localmente:
230.453.456 bytes (tamanho normal, nada inflado/quebrado pela mudanca no
spec), SHA-256 `90aaf9933d54a684b8e4176da6adce118736820d672b7f468f8cc704827153f8`,
`VersionInfo` 1.3.18 (sem bump, como pedido).

**Nao publicado** (nem na rede, nem novo `base-*`) -- so' a release rolling
`latest` do GitHub foi substituida, como qualquer build. Fecha a lacuna
"nenhum run do workflow real ainda" para a parte do calculo do
`ownership.json`; a parte do artefato `--update-only` continua sem
validacao real (precisa de um build INCREMENTAL com exatamente 1 app depois
desta base).

## Publicacao 1.3.19 — Cadastro 1.5.1 — 03/12/2026

Pedido do usuario: "gerar nova build e publicar". `pendentes --fetch` so
achou 2 commits do Cadastro (`55e3713` concilia demanda/reservas tecnicas
por instalacao; `895f8df` exibe a data da baixa mais recente no painel de
Reserva Tecnica) e confirmou que `multi_apps.spec` mudou desde a base ->
proximo build vira `full`. `PENDENCIAS.md` do Cadastro registra as duas
mudancas como validadas so em banco descartavel + Chromium, com "falta
distribuir... e validar a interface instalada" como proximo passo -- ou
seja, esta publicacao e' o proprio passo que faltava.

Decisoes do usuario (via pergunta explicita, por serem decisao do usuario
conforme PUBLICAR.md): incluir o Cadastro nesta publicacao, bump 1.5.0 ->
1.5.1; subir `min_version` para 1.5.1 (forca todo mundo a atualizar, apesar
de a mudanca ainda nao ter sido validada na instalacao real).

Bump dos 7 pontos do Cadastro feito a mao (sem npm, pelo fallback da skill
`bump-versao-app` -- evita repetir o incidente anterior de `npm install`
upgradando o `node_modules` vendorizado); hashes de `shell.js`/
`shell.compiled.js` recalculados a partir do blob que o git vai gravar
(`git show :path`, nao o arquivo em disco, por causa do `core.autocrlf`).
Commit `4b02f54` no Cadastro, push para `origin/main`. Instalador bump
1.3.18 -> 1.3.19 (`Setup_turbinado.iss`), commit `d59f5dc`, push.

Build `rebuild_only=cadastro`, run `47186804705`, 7min, sucesso. `[modo]
full | escolhidos=cadastro | base=base-1.3.18`; `[versao] APP_VERSION=1.3.19`;
`[multi_apps.spec] ownership.json: 4073 exclusivo(s), 2 conflito(s)` (igual
ao run anterior, estavel); self-tests Coplan/Elexplan OK; `check_bundle_lock`
21/21; sem `--update-only` (build full nunca gera parcial, como desenhado).

| Instalador | Cadastro | Bytes | SHA-256 |
|---|---|---|---|
| 1.3.19 | 1.5.1 | 230.446.543 | `5c48f174ba75f699112aa4bd62791600c85570f709d5a9a827656147495b4298` |

Publicacao: backup `latest.json.bak-20261203-164734`; JSON trocando so a
secao `sistemadecadastro` (version/url/sha256/notes/min_version); Coplan e
Elexplan mantidos intocados, ainda apontando para o `-Setup-1.3.18.exe`
(regra nova do "Instalador de atualizacao parcial": app que nao mudou nao
mexe na secao, mesmo build saindo `full`). `check_latest_json.py` exit 0
antes e depois de publicar. `registrar-base.yml` (run `47189624069`):
`base-1.3.19` criada. `podar_instaladores_antigos.py`: apagou so a 1.3.16
(220 MB), manteve 1.3.17/1.3.18/1.3.19.

**Nao validado**: a correcao de reserva tecnica/demanda e a data da baixa
na interface instalada de verdade (so' testado em banco descartavel +
Chromium at'e aqui); confirmar no Snowflake e nas duas notas do caso
original quando alguem atualizar por este caminho.

## Build 1.3.20 — Coplan 1.10.4 — sem publicar (03/12/2026)

Pedido do usuario: "eu fiz uma atualizacao no coplan web vai precisar
gerar novo" ("eu atualizei so' o coplan") -> interpretado como "gerar novo
instalador" (Partes 1+2 do PUBLICAR.md; sem pedido de publicar).

As mudancas do Coplan estavam em 2 commits numa branch de sessao local
nao mergeada (`sessao/claude-ddda2d-sem-obra`, derivada de
`sessao/claude-3cd621-interplan`), nunca enviada a `origin/main` -- o
proprio `ESTADO.md` do coplanweb ja registrava isso como pendencia
("merge + build novo"). Push direto (`git push origin
sessao/...:main`) e a cadeia `checkout main && merge --ff-only && push`
foram bloqueados pelo classificador do modo automatico ("Undermining
Oversight"); pedi autorizacao explicita ao usuario, que confirmou, e
repeti o merge/push passo a passo (fast-forward, sem conflito). Commits
agora em `main`: `b81d213` (Interplan: escala padrao, log da exportacao,
aceitar balanceamento no estudo, conexao da rede) e `641d4e8` (Carimbo
"sem obra": ano escolhido no Resumo e Registrado fora da necessidade).
`config.json` local do Coplan (pessoal, nao versionado por regra do
workspace) ficou protegido via `git stash` durante a troca de branch, sem
perda.

`APP_VERSION` do Coplan: `b81d213` ja tinha subido para 1.10.3; o segundo
commit (`641d4e8`) mudou comportamento visivel sem bumpar -> subido para
**1.10.4** (commit `94d0891`, push). Instalador 1.3.19 -> **1.3.20**
(`Setup_turbinado.iss`, commit `6b7b6b9`, push).

Build `rebuild_only=coplan_web` sem flag, run `47197386543`: **reprovado**
em `conferir-modulos` (293 modulos de terceiros perdidos -- mesmo padrao
do incidente Coplan 1.7.0, bibliotecas que so o Coplan declara nos
requirements). Redisparado com `completo=true`, run `47198097993`,
sucesso. `[versao] APP_VERSION=1.3.20`; `ownership.json`: 4073 exclusivo(s),
2 conflito(s) -- desta vez logados por nome: `vcruntime140.dll` e
`vcruntime140_1.dll`, presentes (com conteudo levemente diferente) nos 5
apps; ficam de fora de todo mundo, como desenhado -- terceira build real
seguida com a mesma contagem (4073/2), reforca que o calculo e' estavel.
Self-tests Coplan/Elexplan OK; `check_bundle_lock` 21/21; sem
`--update-only` (completo=true forca modo full, nunca gera parcial).

| Instalador | Coplan | Bytes | SHA-256 |
|---|---|---|---|
| 1.3.20 | 1.10.4 | 230.467.274 | `52590e3c14afeb0967b8787e99e88105c6629f78fa84e78a808a1657bef6c3ab` |

**Nao publicado** (nem rede, nem `base-*`) -- so' pedido de build. Fica
pendente pedido explicito de publicacao. **Nota para o instalador
parcial**: o Coplan parece ser candidato ruim a build incremental (precisa
de `completo=true` toda vez por dependencias so' dele) -- ou seja,
`--update-only` para `coplan_web` especificamente pode nunca ser gerado
ate essa causa raiz (requirements/libs de terceiros) ser corrigida.

## Publicacao 1.3.20 — Coplan 1.10.4 — 03/12/2026

Pedido do usuario: "publicar", confirmando o instalador 1.3.20 ja gerado
(ver entrada acima). Decisao do usuario (via pergunta explicita, por ser
decisao do usuario conforme PUBLICAR.md): subir `min_version` do Coplan
para 1.10.4 -- forca todo mundo a atualizar, mesmo as mudancas desta build
(sem obra por ano do Resumo, balanceamento/Interplan) ainda nao tendo sido
validadas na instalacao real. Antes desta publicacao, a rede tinha Coplan
1.10.2 com min_version 1.10.0 (ja' nao forcava).

Copia para a rede e SHA-256 confirmados iguais ao local
(`52590e3c14afeb0967b8787e99e88105c6629f78fa84e78a808a1657bef6c3ab`).
Backup `latest.json.bak-20261203-180046`; JSON trocando so a secao
`coplanweb`; Cadastro e Elexplan mantidos intocados (regra do instalador
de atualizacao parcial: quem nao mudou nesta publicacao nao mexe na
secao). `check_latest_json.py` exit 0 antes e depois de publicar.
`registrar-base.yml` (run `47202577176`): `base-1.3.20` criada.
`podar_instaladores_antigos.py`: apagou so a 1.3.17 (220 MB), manteve
1.3.18/1.3.19/1.3.20.

**Nao validado**: nenhuma das mudancas do Coplan 1.10.4 (sem obra por ano
do Resumo, Registrado nao tira carimbo, balanceamento aceitar no estudo,
clique por rotulo com escala, conexao do Interplan, exportacao.log) foi
testada na instalacao real ainda -- e agora esta travando quem nao
atualizar (min_version=1.10.4). Prioridade alta para o proximo uso real.

## Build 1.3.21 (Coplan 2.0.0) — 23/12/2026, publicado no mesmo dia (secao seguinte)

Pedido do usuario: "vamos subir a versão primeiro", "agora tem que ser 2.0". Escolhas dele: so' o Coplan entra; rodar
a suite inteira antes; gerar e testar antes de publicar.

- Coplan `edd304f` (`APP_VERSION` 2.0.0; a 1.11.0 nunca teve build). Suite antes do build: 2548 Python e 93 arquivos JS.
- Run `51365159160` (incremental) reprovado em `conferir-modulos`: o `.exe` do Coplan perderia 293 modulos. Mesmo
  padrao das anteriores. Run `51365900239` com `completo=true`: verde, 0 modulos perdidos nos 5 apps, bundle igual ao
  lock, os outros 4 apps nos commits da `base-1.3.20`.
- `Output/FerramentasCompartilhadas-Setup-1.3.21.exe`, 231.165.261 bytes, SHA-256
  `3d3683d6f0793e57b552360e779b60a6d244c81f8c2f2b90f3e1e3542eff0adb` (igual ao da release e ao do manifesto).
- **Nesta maquina**, o teste do instalador parcial de 03/12 deixou o registro de desinstalacao e os atalhos do menu
  Iniciar apontando para `%TEMP%\claude\...\teste_update_only\alvo_completo`. Como o `.iss` usa `UsePreviousAppDir=yes`,
  o instalador iria para la'. Instalar com `/DIR="%LOCALAPPDATA%\Programs\Ferramentas de Planejamento"`, que tambem
  corrige o registro.
- **Instalado nesta maquina em 23/12, 13h17** (autorizado), por cima da 1.3.18, com `/DIR` na pasta certa: codigo 0, os 5
  executaveis com o hash do manifesto, 67 arquivos de tela iguais ao fonte, registro e atalhos corrigidos. A copia em
  `%TEMP%` nao foi apagada: o usuario estava com a tela inicial aberta a partir dela.

## Publicacao 1.3.21 — Coplan 2.0.0 — 23/12/2026

Pedido do usuario, depois de testar no app instalado: "publica logo esta versão / depois corrigimos isso numa versão
2.0.1" (o defeito conhecido esta' no fim desta secao).

- Instalador na pasta de rede, SHA-256 da copia igual ao do build. Backup `latest.json.bak-20261223-150003`; so' a secao
  `coplanweb` mudou (2.0.0, `min_version` 2.0.0). Cadastro 1.5.1 e Elexplan 1.7.0 ficaram como estavam.
- `check_latest_json.py` verde antes de publicar; publicado as 15:00:08 e relido da rede, byte a byte igual ao validado.
- `registrar-base.yml`, run `51401173494`: `base-1.3.21` criada. Poda: nada a apagar (1.3.18 a 1.3.21 em uso).
- A rede esta' lenta (~0,9 MB/s): copiar levou 257 s, e o validador, que rele os tres instaladores, uns 10 min.
- **Icone fixado na barra de tarefas** desta maquina ainda abria a copia de `%TEMP%` de 03/12, sem a pasta `frontend`:
  "Codigo de saida: 1". Os atalhos estavam certos; o fixado nao tinha sido conferido.
- **Defeito conhecido, para a 2.0.1**: a exportacao seguinte abre outro Interplan, porque o `rede.mdb` do usuario muda de
  data segundos depois de o Interplan oculto abrir. Dentro da mesma exportacao o reaproveitamento funciona.
