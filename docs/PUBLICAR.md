# Gerar instalador e publicar — procedimento

Definido pelo usuário em 22/09/2026. **Os dois gatilhos são diferentes e a
diferença é proposital:** um mexe só na máquina, o outro mexe no servidor.

| O que o usuário diz | O que fazer | Toca o servidor? |
|---|---|---|
| **"gerar novo instalador"** | Partes 1 e 2 (versão + build + validação) | **Não** |
| **"gerar instalador e publicar"** | Partes 1, 2 e 3 | **Sim** |

Sem um desses pedidos, não gerar build. Não publicar por iniciativa própria,
nem "aproveitar" um instalador já gerado: publicar é sempre pedido explícito.

---

## Parte 1 — Versão, antes de qualquer build

0. **Escolher quais apps entram** (decisão `WS-20261118-base-publicada`: o
   usuário escolhe, o agente mostra). Rodar
   `python scripts/bundle_manifest.py pendentes --fetch`, que lista, por app,
   os commits do `main` que **não** estão na última base publicada
   (`base-<versão>`) e avisa se requirements ou dependências do build mudaram.
   Mostrar a lista ao usuário e perguntar quais entram. Os que não entram ficam
   **exatamente como na última publicação**, mesmo com commits novos no `main`.
   Pedido de "todos" ou mudança de dependência → build completo.
1. Ler a versão publicada de verdade, na rede, não a do repositório:
   `cat "//fs-celpa-02/GEPLP/COPLD/10 - SOFTWARES/Ferramentas de Planejamento/latest.json"`
   Um instalador pode existir no repo e nunca ter sido publicado — foi o caso
   do 1.3.4, que ficou local enquanto a rede seguia no 1.3.2.
2. A versão do **instalador** fica em `Setup_turbinado.iss`, em duas linhas que
   andam juntas: `AppVersion` e `AppVersion4` (esta com o `.0` no fim). Ela tem
   de superar a maior já gerada, publicada ou não.
3. A versão de **cada app** é a constante do próprio app, e não se inventa aqui:
   - Coplan: `coplanweb/backend/_state.py`, `APP_VERSION`
   - Cadastro: `sistemadecadastro/main_web/main_web.py`, `APP_VERSION`
   - Elexplan: `elexplan/elexplan/webui/updates.py`, `APP_VERSION`
   App cuja constante não mudou **mantém** a versão publicada. Não subir versão
   de app só porque o instalador subiu: são numerações independentes. Só se
   mexe na versão dos apps escolhidos no passo 0.
4. Commitar a mudança de versão **antes** do build, para o instalador
   corresponder a um commit.

## Parte 2 — Build

**Caminho padrão: o workflow do GitHub** (decisão do usuário
`WS-20261015-build-local-ou-ci`: publicar pelo caminho mais rápido, desde que
os dois gerem o mesmo pacote). Medido em 19/10/2026: GitHub 10 min 48 s + ~35 s
de download; local 20 min 32 s com o venv pronto e 44 min recriando o venv.

1. Commits de versão já no `main` dos apps escolhidos (o workflow clona o
   `main`; os não escolhidos voltam sozinhos ao commit da base).
2. Disparar o build (dispara a release rolling `latest`, que é substituída —
   efeito externo):
   - só alguns apps: `gh workflow run build-installer.yml --ref main -f apps=all -f rebuild_only=coplan_web`
     (lista separada por vírgula; `-f base=base-X.Y.Z` para fixar outra base);
   - **so' o Coplan: ja' disparar com `-f completo=true`**. O incremental reprovou em `conferir-modulos` em todas as
     tentativas registradas ate' 23/12/2026 (ele usa bibliotecas que so' os outros apps declaram);
   - todos: `gh workflow run build-installer.yml --ref main -f apps=all -f rebuild_only=""`.
   - **`completo=true`** recompila todos os apps (cada um no commit da base) e
     é o caminho a usar quando o app escolhido depende de bibliotecas que só
     outro app declara: o incremental instala só os requirements do escolhido
     e o `.exe` sai sem elas (Coplan 1.7.0, 19/11/2026). A trava
     `conferir-modulos` do workflow reprova esse caso; se reprovar, repetir
     com `completo=true`. Também serve de plano B se o incremental falhar.
     Recompila todos, mas os não escolhidos continuam no commit publicado.
     Se a última base for suspeita (publicada e depois revertida, como a
     `base-1.3.12`), passar `-f base=<última base boa>`: a trava compara o PYZ
     contra ela, e contra uma base com `.exe` quebrado aprovaria tudo. Apagar a
     base ruim (`gh release delete base-X --cleanup-tag --yes`).
     Não trocar por `rebuild_only=""`: isso pegaria o `main` de todos os apps.
3. No log, conferir `[versao] APP_VERSION=<versão>`, os self-tests e
   `[check_bundle_lock] bundle igual ao lock.`. O passo
   "Conferir bibliotecas do bundle contra o lock" derruba o build se algum
   pacote sair fora do `requirements.lock.txt` — até 15/10/2026 o workflow
   não aplicava o lock e o bundle saía com versões não validadas.
   Com `rebuild_only`, conferir também a linha `[modo]` (`incremental`, ou
   `full` com o aviso de dependências mudadas), as linhas `[fixar]` e o resumo
   `[manifesto]`: cada app com commit, build que o compilou e origem.
4. `gh release download latest --pattern "*Setup-<versão>.exe"` e conferir a
   versão do arquivo (`VersionInfo`) antes da Parte 3. Os `.exe` recompilados
   saem com a versão do instalador; os reaproveitados da base mantêm a do
   build que os gerou (está no `manifest.json` da release).
   Quando o build foi incremental com **exatamente 1 app** escolhido, a
   release também pode ter um `*-Update-<chave>-<versão>.exe` (instalador de
   **atualização parcial**, só os arquivos exclusivos daquele app — ver
   "Instalador de atualização parcial" abaixo). Conferir se ele existe antes
   de decidir qual publicar: `gh release view latest --json assets --jq
   '.assets[].name'`.

O pacote do GitHub tem, a mais que o local, só DLLs de runtime do Windows do
Python do runner (UCRT, `mfc140u`, `libcrypto`/`libssl`); texto difere só no
fim de linha. Conferido arquivo a arquivo em 19/10/2026.

**Build local** (quando o GitHub não estiver disponível):

```
powershell -ExecutionPolicy Bypass -File scripts\build_all_local.ps1 -Apps all
```

Definir antes `$env:APP_VERSION = "<versão>"` (senão os EXEs saem com
`FileVersion` 0.0.0, `WS-build-local-sem-versao-exe`). O venv fica em
`%TEMP%\fplan_build_venv` e a limpeza de Temp o corrompe em uma ou duas
semanas: se falhar em "Falha ao atualizar pip no venv", rodar com
`-RecreateVenv`. Build com venv novo passa de 30 min.

Roda na raiz de `ferramentas-planejamento-build`. Espelha o CI e faz tudo
offline: monta `apps/` a partir dos repos irmãos, valida o layout, instala as
dependências num venv isolado, roda o PyInstaller, copia os configs .NET,
valida o runtime e compila o Inno Setup. Demora bastante.

Pré-requisitos: Python 3.12 pelo `py` launcher (o `python` do PATH pode ser
outro) e o ISCC do Inno Setup — nesta máquina em
`%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe`, que o script já procura.

Saída:
- bundle em `dist\FerramentasCompartilhadas`
- instalador em `Output\FerramentasCompartilhadas-Setup-<versão>.exe`

Antes de seguir: conferir que o script terminou em "BUILD ALL CONCLUIDO", que
o `.exe` existe e que o tamanho é compatível com os anteriores (~600 MB). Build
verde no GitHub **não** prova que o arquivo foi publicado na rede.

`scripts/validate_layout.py` rodado na mão costuma acusar falta em
`apps/cadastro_viabilidades` — é o clone descartável velho, não o contrato.
O build reclona antes de validar; conferir a origem antes de tratar como erro.

### Quando o build falha no `COLLECT` com WinError 3

Sintoma: os executáveis são todos gerados, e o build morre no último passo,
ao limpar `dist/`, com `FileNotFoundError: [WinError 3]` num caminho que
existe. Aconteceu em 22/09/2026.

Causa: **limite de 260 caracteres do Windows**. O repositório mora sob
`OneDrive - GRUPO EQUATORIAL ENERGIA\Documentos\Arquivos\Codigos\`, um
prefixo longo, e o `dist/` anterior guardava `torch-2.13.0.dist-info` — resto
de antes da migração para ONNX. O Torch traz licenças em pastas muito
aninhadas (`.../kineto/libkineto/third_party/dynolog/third_party/DCGM/...`),
e somado ao prefixo o `shutil.rmtree` do PyInstaller não consegue nem caminhar
na árvore. `WinError 3` num caminho que existe é a assinatura disso.

Correção: apagar `dist/FerramentasCompartilhadas` com método que aguenta
caminho longo, porque `Remove-Item` comum falha igual:

```
robocopy <pasta vazia> <dist\FerramentasCompartilhadas> /MIR
Remove-Item -LiteralPath <dist\FerramentasCompartilhadas> -Recurse -Force
```

`dist/` é saída de build e está no `.gitignore`: apagar é seguro e é o que o
próprio PyInstaller tentava fazer. **Não confundir com interrupção:** a
primeira tentativa desse dia foi atribuída a processo morto e era o mesmo
WinError 3 — só faltava o log inteiro para ver.

## Parte 3 — Publicação na rede (só no gatilho com "publicar")

Nesta ordem, sem pular etapa:

1. **Copiar** o instalador para
   `//fs-celpa-02/GEPLP/COPLD/10 - SOFTWARES/Ferramentas de Planejamento/`.
   Se existir `*-Update-<chave>-<versão>.exe` para o app que mudou, copiar
   **os dois** (o completo continua necessário para quem ainda não tem a
   suite instalada, ou está em versão anterior ao início desta feature —
   `scripts/podar_instaladores_antigos.py` já sabe reter os dois padrões
   separadamente).
2. **Conferir o SHA-256 da CÓPIA**, não o do arquivo local. O hash que vai no
   JSON é o da cópia que o usuário vai baixar.
3. **Backup do `latest.json`** que está lá, no padrão já usado na pasta:
   `latest.json.bak-AAAAMMDD-HHMMSS`.
4. **Publicar o JSON novo.** Uma seção por app — `coplanweb`,
   `sistemadecadastro`, `elexplan` — cada uma com `version`, `url`, `sha256`,
   `notes` e `min_version`. **Nada no formato ou no código cliente exige que
   as três apontem para o mesmo arquivo** — isso só era prática porque o
   pacote sempre foi um só. Com o instalador de atualização parcial:
   - App que **não mudou** nesta publicação: **não mexer na seção dele** —
     mantém exatamente `version`/`url`/`sha256`/`notes`/`min_version` da
     publicação anterior, mesmo que o `main` dele tenha commits novos
     (idêntico à regra do passo 0 da Parte 1).
   - App que **mudou** e tem `*-Update-<chave>-*.exe` disponível: aponta
     `url`/`sha256` para esse arquivo pequeno, não para o completo.
   - App que **mudou** mas só tem o instalador completo (build `full`, ou
     builds antigas sem `ownership.json` na base): aponta para o completo,
     como sempre foi.
   Nunca é obrigatório usar o parcial — ele só existe quando o workflow
   conseguiu gerar (ver "Instalador de atualização parcial" abaixo); na
   dúvida, publicar com o completo é sempre válido.
5. **Validar o JSON com as regras do próprio app, ANTES de copiar para a rede:**

   ```
   python scripts/check_latest_json.py <o json novo>
   ```

   Ele importa `looks_like_fs_path` e `fs_path_from` do Cadastro — as funções
   que decidem, em produção, se o download acontece — e confere url por url,
   o SHA-256 do arquivo que a url **resolve**, e se `min_version` não ficou
   maior que `version`. Sai 1 se algo estiver errado.

6. **Reler o JSON da rede** e rodar o validador **de novo**, agora contra o
   arquivo publicado. Escrever não é publicar; publicado é o que se lê de volta.
7. **Registrar a base publicada**, antes de qualquer outro build (o próximo
   substitui a `latest` e leva o bundle junto):

   ```
   gh workflow run registrar-base.yml --ref main -f versao=<versão> -f sha256=<sha256 da cópia na rede>
   ```

   Ele baixa a `latest`, confere que o instalador dela tem **esse** SHA-256 e
   cria a release `base-<versão>` com `bundle.zip` + `manifest.json`. Conferir
   o run verde e `gh release view base-<versão>`. Sem este passo, a próxima
   versão de um app só não tem de onde tirar os outros apps. Instalador
   parcial (`apps=<um app>`) não vira base: o workflow recusa.
8. **Podar instaladores antigos da pasta de rede** (decisão do usuário,
   03/12/2026: fazer sempre, sem perguntar — builds de um app só já estavam
   lotando a pasta, `WS-share-cheio`):

   ```
   python scripts/podar_instaladores_antigos.py
   ```

   Mantém o instalador que o `latest.json` aponta agora + os 2 anteriores
   (total 3), apaga o resto. Só reconhece o padrão
   `FerramentasCompartilhadas-Setup-X.Y.Z.exe`; qualquer outro arquivo na
   pasta (`.zip`, `.7z`, cópias `-anterior-...`) fica de fora, sem decisão
   automática. Nunca afeta quem está em versão antiga: ninguém baixa pelo
   nome do arquivo, só pelo `latest.json`, que sempre aponta para o atual.
   Use `--dry-run` para conferir antes, e `--manter N` para mudar quantos
   ficam.

### Instalador de atualização parcial (um app só, sem o `_internal` inteiro)

Desenho combinado com o usuário em 03/12/2026 para não ter que gerar/publicar
o instalador inteiro (~230 MB) toda vez que só um app muda. Resumo técnico
completo: commits "Instalador de atualizacao parcial por app" e "CI: gerar e
publicar o instalador de atualizacao parcial quando possivel" neste repo.

- `multi_apps.spec` calcula `ownership.json` numa build **completa**:
  quais arquivos de `_internal` são exclusivos de cada app vs.
  compartilhados por 2+ apps. Builds incrementais reaproveitam o
  `ownership.json` da última `base-<versão>`.
- `scripts/gerar_update_only.py` traduz isso em `.iss` que
  `Setup_turbinado.iss` inclui (`APP_UPDATE_ONLY=<chave>`): o instalador
  resultante só traz o `.exe` do app + os arquivos exclusivos dele, **sem
  apagar `_internal`** (ao contrário do instalador completo). Remove, por
  arquivo, o que a versão anterior tinha e a nova não tem mais
  (`{app}\_internal\.owned\<chave>.txt`).
- O workflow só gera esse artefato quando o build foi **incremental** (prova
  de que os outros apps saíram byte a byte iguais à base) **e** exatamente
  **1 app** foi escolhido no `rebuild_only`. Build `full`/`completo=true`
  nunca gera o parcial (recompila todo mundo, perde a garantia de
  "só este app mudou").
- Exige que quem for atualizar **já tenha a suite completa instalada**
  (confere `_internal\base_library.zip`); numa máquina zerada, o instalador
  recusa com uma mensagem clara em vez de instalar pela metade.
- Validado nesta sessão com bundle fake + compilação/instalação reais
  (guarda bloqueia sem instalação prévia; sobre uma instalação completa,
  instala o novo, remove o órfão, preserva o compartilhado, não toca em
  outros apps). **Ainda não testado com o bundle real (~230 MB, 5 apps) nem
  em produção** — primeira publicação real com isso deve ser conferida com
  atenção (tamanho do arquivo, instalação numa máquina de teste) antes de
  confiar nele para uma trava de `min_version`.

### Por que o validador existe

Em 23/09/2026 a publicação saiu com a url escrita com **uma** barra invertida
inicial em vez de duas. Sem o prefixo UNC completo, `looks_like_fs_path`
devolve `False` e o app recusa com `url_invalida`. Como `min_version` obriga a
atualizar, o usuário ficou **bloqueado e sem conseguir atualizar**.

A validação daquele dia passou porque conferia só o **nome** do arquivo
(`PurePath(url).name`), descartando o caminho — ou seja, **não falharia com o
defeito presente**. Nunca validar `latest.json` com verificação própria:
usar as funções do app, que são a regra de verdade.

**Nunca escrever a url à mão.** Partir da url que já funcionava (o backup) e
trocar apenas o nome do instalador: escapar contrabarra em Python e em JSON ao
mesmo tempo é onde o erro nasce.

### `min_version` trava o aplicativo

Não é rótulo. Quando a versão instalada é menor que `min_version`, o app mostra
uma tela de bloqueio **sem como fechar** — `force_required` em
`backend/domains/config.py` do Coplan e o equivalente nos outros. Subir
`min_version` tranca todo mundo que ainda não instalou.

A prática registrada nas publicações anteriores é `min_version` **igual** à
`version` daquele app. Mantê-la assim é o padrão; qualquer coisa diferente é
decisão do usuário, não do agente.

### `notes`

Vão para a tela de atualização do usuário final. Uma por app, começando com o
nome e a versão do app, em linguagem de quem usa o programa — não mensagem de
commit, não nome de arquivo. Descrever o que mudou para quem abre a tela.
