; ================================================================
; Setup_turbinado.iss  -  Ferramentas de Planejamento
; Inno Setup 6.x
;
; Modos de compilacao:
;   ISCC Setup_turbinado.iss                         -> instalador completo
;   ISCC /DAPP_ONLY=launcher    Setup_turbinado.iss  -> apenas launcher
;   ISCC /DAPP_ONLY=elexplan    Setup_turbinado.iss  -> apenas elexplan
;   ISCC /DAPP_ONLY=unif        Setup_turbinado.iss
;   ISCC /DAPP_ONLY=coplan_web  Setup_turbinado.iss   (pywebview; ja inclui Capex)
;   ISCC /DAPP_ONLY=status      Setup_turbinado.iss
;   ISCC /DAPP_ONLY=cadastro    Setup_turbinado.iss   (pywebview)
;
;   ISCC /DAPP_UPDATE_ONLY=coplan_web Setup_turbinado.iss
;     -> instalador de ATUALIZACAO PARCIAL: so os arquivos exclusivos do
;        Coplan Web (sem o _internal inteiro). Exige rodar antes
;        scripts\gerar_update_only.py (gera build_gen\files_update_only.iss
;        + build_gen\code_update_only.iss a partir do ownership.json da
;        ultima base publicada) e so funciona sobre uma instalacao completa
;        ja existente (confere {app}\_internal\base_library.zip no boot do
;        wizard). Nao passar APP_ONLY junto -- e' derivado automaticamente.
;
; OBS:
;   * O Coplan PySide6 legado (Coplan.exe) foi descontinuado; agora so
;     existe Coplan Web.exe (pywebview).
;   * O Ambiente Capex foi FUNDIDO dentro do Coplan (capex_engine): nao
;     existe mais "Ambiente Capex.exe" separado — virou feature do
;     Coplan Web.exe (regra user 2026-06-18).
;   * As chaves antigas "coplan" e "capex" sao aceitas como alias de
;     "coplan_web" pra retrocompat (viram coplan_web automaticamente).
;   * O ImageDx foi APOSENTADO (2026-07-30): o detalhamento (PPTX + KML) e
;     feito no Coplan Web. Nao existe mais "ImageDx- Detalhamento.exe"; a
;     chave "imagedx" vira alias de "coplan_web" e o instalador remove o exe
;     e o atalho de quem ja tinha a suite instalada.
;   * O Diagnostico de alimentadores foi APOSENTADO (16/10/2026): virou o
;     modulo "Diagnostico da Rede" do Coplan Web (core/diagnostico). Nao
;     existe mais "Diagnostico de alimentadores.exe"; a chave "diag" vira
;     alias de "coplan_web" e o instalador remove o exe e o atalho. A
;     automacao do Interplan, que so o avulso tinha, ficou de fora por
;     decisao do usuario.
;
; Entrada esperada:
;   dist\FerramentasCompartilhadas\_internal\...  (compartilhado)
;   dist\FerramentasCompartilhadas\<App>.exe      (um ou mais)
; ================================================================

#ifndef APP_UPDATE_ONLY
  #define APP_UPDATE_ONLY ""
#endif

#ifndef APP_ONLY
  #if APP_UPDATE_ONLY != ""
    #define APP_ONLY APP_UPDATE_ONLY
  #else
    #define APP_ONLY "all"
  #endif
#endif

; Alias retrocompat: "coplan" antigo (legado PySide6) ja nao existe;
; aceita como atalho pro coplan_web atual.
#if APP_ONLY == "coplan"
  #undef APP_ONLY
  #define APP_ONLY "coplan_web"
#endif

; Alias retrocompat: "capex" foi fundido no Coplan (capex_engine); o
; Ambiente Capex.exe nao existe mais. Redireciona pro coplan_web.
#if APP_ONLY == "capex"
  #undef APP_ONLY
  #define APP_ONLY "coplan_web"
#endif

; Alias retrocompat: "status" (Status de Medicao) foi fundido no Elexplan; o
; Status de medicao.exe nao existe mais. Redireciona pro elexplan.
#if APP_ONLY == "status"
  #undef APP_ONLY
  #define APP_ONLY "elexplan"
#endif

; Alias retrocompat: "imagedx" foi aposentado (30/07/2026). O detalhamento
; (PPTX + KML) e feito no Coplan Web (core/services/detalhamento_pptx.py e
; kml_geo.py); nao ha mais ImageDx- Detalhamento.exe. Redireciona pro coplan_web.
#if APP_ONLY == "imagedx"
  #undef APP_ONLY
  #define APP_ONLY "coplan_web"
#endif

; Alias retrocompat: "diag" foi aposentado (16/10/2026). O diagnostico por
; alimentador e o acompanhamento do plano sao o modulo "Diagnostico da Rede"
; do Coplan Web (core/diagnostico). Redireciona pro coplan_web.
#if APP_ONLY == "diag"
  #undef APP_ONLY
  #define APP_ONLY "coplan_web"
#endif

; IsUpdateOnly usa APP_ONLY (ja' resolvido de alias acima), nao
; APP_UPDATE_ONLY cru -- assim "coplan"/"capex" etc. caem no nome canonico
; (coplan_web) que bate com a chave do ownership.json/bundle_manifest.py.
#define IsUpdateOnly  (APP_UPDATE_ONLY != "")
#if IsUpdateOnly && (APP_ONLY == "all")
  #error "APP_UPDATE_ONLY precisa de uma chave unica -- nao funciona com APP_ONLY=all."
#endif

#define IncludeAll    (APP_ONLY == "all")
#define WantLauncher  (IncludeAll || APP_ONLY == "launcher")
#define WantElexplan  (IncludeAll || APP_ONLY == "elexplan")
; Diagnostico aposentado (16/10/2026): vive no Coplan Web. Mantido como 0 para
; compilar fora todos os blocos `#if WantDiag` antigos.
#define WantDiag      (0)
; ImageDx aposentado (30/07/2026): o detalhamento vive no Coplan Web. Mantido
; como 0 para compilar fora todos os blocos `#if WantImageDx` antigos.
#define WantImageDx   (0)
#define WantUnif      (IncludeAll || APP_ONLY == "unif")
#define WantCoplanWeb (IncludeAll || APP_ONLY == "coplan_web")
; Capex fundido no Coplan (capex_engine): nunca ha exe/componente capex proprio.
; Mantido como 0 para compilar fora todos os blocos `#if WantCapex` antigos.
#define WantCapex     (0)
; Status de Medicao fundido no Elexplan: nunca ha exe/componente status proprio.
; Mantido como 0 para compilar fora todos os blocos `#if WantStatus` antigos.
#define WantStatus    (0)
#define WantCadastro  (IncludeAll || APP_ONLY == "cadastro")

#define AppId        "{7A3B2C8E-6C4E-4C1C-9D91-3F1A1C0AA123}"
#define AppName      "Ferramentas de Planejamento"
#define AppVersion   "1.3.19"
#define AppVersion4  "1.3.19.0"
#define AppPublisher "Arthur Cardoso"
#define SrcBundle    "dist\FerramentasCompartilhadas"

; ---------------------------------------------------------------
; Em cada instalacao, _internal e o launcher sempre entram no
; componente "main". Em modo completo, cada app extra tem seu
; proprio componente. Em modo APP_ONLY, o unico app selecionado
; tambem entra no "main" (simplifica a wizard).
; ---------------------------------------------------------------
#if IncludeAll
  #define CompLauncher  "main"
  #define CompElexplan  "app_elexplan"
  #define CompDiag      "app_diag"
  #define CompImageDx   "app_imagedx"
  #define CompUnif      "app_unificador"
  #define CompCoplanWeb "app_coplan_web"
  #define CompCapex     "app_capex"
  #define CompStatus    "app_status"
  #define CompCadastro  "app_cadastro"
  #define OutSuffix     ""
  #define InstallerDesc AppName + " - instalador completo"
#else
  #define CompLauncher  "main"
  #define CompElexplan  "main"
  #define CompDiag      "main"
  #define CompImageDx   "main"
  #define CompUnif      "main"
  #define CompCoplanWeb "main"
  #define CompCapex     "main"
  #define CompStatus    "main"
  #define CompCadastro  "main"
  #if IsUpdateOnly
    ; Nome deliberadamente diferente do padrao "-Setup-X.Y.Z": nao deve ser
    ; confundido com o instalador completo nem reconhecido pela poda
    ; automatica (scripts/podar_instaladores_antigos.py), que tem politica
    ; de retencao propria.
    #define OutSuffix     "-Update-" + APP_ONLY
    #define InstallerDesc AppName + " - atualizacao de " + APP_ONLY
  #else
    #define OutSuffix     "-" + APP_ONLY
    #define InstallerDesc AppName + " - " + APP_ONLY
  #endif
#endif

; ---------------------------------------------------------------
; Valida o bundle antes de iniciar a compilacao.
; Assim o instalador nao comeca a compactar para falhar depois.
; ---------------------------------------------------------------
#if !FileExists(AddBackslash(SourcePath) + SrcBundle + "\_internal\base_library.zip")
  #error "Bundle ausente. Rode 'build_all_shared.bat' antes de compilar este .iss. Esperado: " + SrcBundle + "\_internal\"
#endif

; Valida que o .exe do app escolhido existe no bundle
#if WantLauncher && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Ferramentas de Planejamento.exe")
  #error "Launcher ausente no bundle. Rebuild: build_all_shared.bat launcher"
#endif
#if WantElexplan && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Elexplan.exe")
  #error "Elexplan.exe ausente. Rebuild: build_all_shared.bat elexplan"
#endif
#if WantDiag && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Diagnostico de alimentadores.exe")
  #error "Diagnostico de alimentadores.exe ausente. Rebuild: build_all_shared.bat diag"
#endif
#if WantImageDx && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\ImageDx- Detalhamento.exe")
  #error "ImageDx- Detalhamento.exe ausente. Rebuild: build_all_shared.bat imagedx"
#endif
#if WantUnif && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Unificador de arquivos.exe")
  #error "Unificador de arquivos.exe ausente. Rebuild: build_all_shared.bat unif"
#endif
#if WantCoplanWeb && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Coplan Web.exe")
  #error "Coplan Web.exe ausente. Rebuild: build_all_shared.bat coplan_web"
#endif
#if WantCapex && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Ambiente Capex.exe")
  #error "Ambiente Capex.exe ausente. Rebuild: build_all_shared.bat capex"
#endif
#if WantStatus && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Status de medicao.exe")
  #error "Status de medicao.exe ausente. Rebuild: build_all_shared.bat status"
#endif
#if WantCadastro && !FileExists(AddBackslash(SourcePath) + SrcBundle + "\Sistema de Cadastro.exe")
  #error "Sistema de Cadastro.exe ausente. Rebuild: build_all_shared.bat cadastro"
#endif

; Modo APP_UPDATE_ONLY exige os .iss gerados por scripts/gerar_update_only.py
; a partir do ownership.json da ultima base -- sem eles nao ha como saber
; com seguranca quais arquivos de _internal sao exclusivos deste app.
#if IsUpdateOnly
  #if !FileExists(AddBackslash(SourcePath) + "build_gen\files_update_only.iss")
    #error "build_gen\files_update_only.iss ausente. Rode scripts\gerar_update_only.py --update-only " + APP_ONLY + " antes de compilar este .iss nesse modo."
  #endif
  #if !FileExists(AddBackslash(SourcePath) + "build_gen\code_update_only.iss")
    #error "build_gen\code_update_only.iss ausente. Rode scripts\gerar_update_only.py --update-only " + APP_ONLY + " antes de compilar este .iss nesse modo."
  #endif
#endif

[Setup]
AppId={{#AppId}}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher={#AppPublisher}
AppContact={#AppPublisher}

; Metadados que aparecem em Propriedades do .exe do instalador
VersionInfoVersion={#AppVersion4}
VersionInfoProductVersion={#AppVersion4}
VersionInfoProductName={#AppName}
VersionInfoCompany={#AppPublisher}
VersionInfoDescription={#InstallerDesc}
VersionInfoCopyright=Copyright (C) 2026 {#AppPublisher}

PrivilegesRequired=lowest
DefaultDirName={localappdata}\Programs\{#AppName}
DefaultGroupName={#AppName}
OutputDir=Output
#if IsUpdateOnly
OutputBaseFilename=FerramentasCompartilhadas-Update-{#APP_ONLY}-{#AppVersion}
#else
OutputBaseFilename=FerramentasCompartilhadas-Setup{#OutSuffix}-{#AppVersion}
#endif

Compression=lzma2/max
SolidCompression=yes
LZMAUseSeparateProcess=yes

WizardStyle=modern
WizardResizable=yes
AllowNoIcons=yes
AlwaysShowDirOnReadyPage=yes
AlwaysShowGroupOnReadyPage=yes
ShowComponentSizes=yes
SetupLogging=yes

UsePreviousAppDir=yes
UsePreviousTasks=yes
UsePreviousGroup=yes
UsePreviousLanguage=yes

; Fecha apps rodando do bundle antes de substituir arquivos.
CloseApplications=force
CloseApplicationsFilter=*.exe,*.dll,*.pyd
RestartApplications=no

DisableWelcomePage=no
DisableDirPage=auto
DisableProgramGroupPage=auto

MinVersion=6.1sp1
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

SetupIconFile=apps\launcher\eng.ico
UninstallDisplayName={#InstallerDesc} {#AppVersion}
UninstallDisplayIcon={app}\Ferramentas de Planejamento.exe,0

; Evita que dois instaladores rodem simultaneamente (corromperia _internal)
SetupMutex=FerramentasDePlanejamentoSetupMutex

[Languages]
Name: "ptbr"; MessagesFile: "compiler:Languages\BrazilianPortuguese.isl"

[Types]
Name: "full";    Description: "Tipica (todos os apps disponiveis)"
Name: "compact"; Description: "Somente o launcher"
Name: "custom";  Description: "Personalizada"; Flags: iscustom

[Components]
Name: "main"; Description: "{#InstallerDesc} (obrigatorio)"; Types: full compact custom; Flags: fixed
#if IncludeAll
  #if WantElexplan
Name: "app_elexplan";   Description: "Elexplan";                         Types: full custom
  #endif
  #if WantDiag
Name: "app_diag";       Description: "Diagnostico de alimentadores";     Types: full custom
  #endif
  #if WantImageDx
Name: "app_imagedx";    Description: "ImageDx - Detalhamento";           Types: full custom
  #endif
  #if WantUnif
Name: "app_unificador"; Description: "Unificador de arquivos";           Types: full custom
  #endif
  #if WantCoplanWeb
Name: "app_coplan_web"; Description: "Coplan Web (pywebview)";           Types: full custom
  #endif
  #if WantCapex
Name: "app_capex";      Description: "Ambiente Capex (pywebview)";       Types: full custom
  #endif
  #if WantStatus
Name: "app_status";     Description: "Status de medicao";                Types: full custom
  #endif
  #if WantCadastro
Name: "app_cadastro";   Description: "Sistema de Cadastro (pywebview)";  Types: full custom
  #endif
#endif

[Tasks]
#if IncludeAll
Name: "desktopicon"; Description: "Criar atalho na Area de Trabalho (launcher)"; GroupDescription: "Atalhos:"; Flags: unchecked
#else
  #if WantCadastro
Name: "desktopicon_cadastro"; Description: "Criar atalho na Area de Trabalho (Sistema de Cadastro)"; GroupDescription: "Atalhos:"; Flags: unchecked
  #endif
#endif
Name: "runafter";    Description: "Abrir apos concluir"; Flags: unchecked

#if IncludeAll
Name: "clean_previous";  Description: "Remover instalacao anterior antes de instalar"; GroupDescription: "Limpeza:"; Check: HasPreviousInstall
#elif IsUpdateOnly
Name: "clean_previous";  Description: "Remover arquivos antigos deste app que a nova versao nao usa mais (sem tocar no restante da suite)"; GroupDescription: "Limpeza:"; Check: HasPreviousInstall
#else
Name: "clean_previous";  Description: "Atualizar runtime e remover somente arquivos antigos do app selecionado"; GroupDescription: "Limpeza:"; Check: HasPreviousInstall
#endif
Name: "clean_user_json"; Description: "Tambem remover arquivos .json de configuracao do usuario ({app}/AppData)"; GroupDescription: "Limpeza:"; Flags: unchecked; Check: HasUserJsonToClean

[Dirs]
Name: "{app}"; Flags: uninsalwaysuninstall

[InstallDelete]
#if !IsUpdateOnly
; Remove _internal antigo SEMPRE antes do novo (evita orfaos de versoes anteriores).
; Modo update-only NAO apaga _internal (so' traz os arquivos exclusivos de 1
; app): o anti-orfao dele e' outro, feito por arquivo, no [Code] (ver
; RemoveOrphanedAppFiles), comparando a lista antiga ({app}\_internal\.owned\
; <chave>.txt) com a nova (embutida em build_gen\code_update_only.iss).
Type: filesandordirs; Name: "{app}\_internal"
#endif
; Remove tambem o log do launcher para nao ficar gigante
Type: files;          Name: "{app}\logs\*.log"
Type: files;          Name: "{app}\launcher.log"
; Remove o Coplan.exe (legado PySide6) deixado por versoes anteriores —
; foi substituido pelo Coplan Web.exe (pywebview).
Type: files;          Name: "{app}\Coplan.exe"
; Remove o Ambiente Capex.exe (+ config) de bundles antigos: o Capex foi
; fundido dentro do Coplan Web.exe (capex_engine), nao ha mais exe separado.
Type: files;          Name: "{app}\Ambiente Capex.exe"
Type: files;          Name: "{app}\Ambiente Capex.exe.config"
; Remove o Status de medicao.exe de bundles antigos: foi fundido dentro do
; Elexplan.exe (abas Chaves/Status/Estatistica), nao ha mais exe separado.
Type: files;          Name: "{app}\Status de medicao.exe"
; Remove o ImageDx de instalacoes anteriores: aposentado em 30/07/2026, o
; detalhamento (PPTX + KML) e feito no Coplan Web. Tira tambem o atalho, senao
; sobra um item quebrado no menu Iniciar de quem ja tinha a suite instalada.
Type: files;          Name: "{app}\ImageDx- Detalhamento.exe"
Type: files;          Name: "{group}\ImageDx - Detalhamento.lnk"
; Remove o Diagnostico de alimentadores de instalacoes anteriores: aposentado
; em 16/10/2026, virou o modulo "Diagnostico da Rede" do Coplan Web. Tira o
; atalho junto (mesmo motivo do ImageDx). As preferencias do avulso em
; %APPDATA%\DiagnosticoAlimentador ficam: o Coplan as copia na 1a abertura.
Type: files;          Name: "{app}\Diagnostico de alimentadores.exe"
Type: files;          Name: "{group}\Diagnostico de alimentadores.lnk"

[Files]
; ------------------- NUCLEO -------------------
; Excludes (nenhum necessario em runtime, so' reduzem risco de MAX_PATH e
; peso do instalador): o ISCC (Delphi, sem suporte a long path) quebra com
; "the system cannot find the path specified" em caminhos de origem que
; passam de ~260 chars, e o fallback semantico do Cadastro (sentence-
; transformers -> torch) trouxe varias arvores assim (regra user 2026-07-17):
;   - *.dist-info\licenses\*: metadados de licenca (PEP 639) do torch
;     replicam toda a arvore de vendors C++ pra atribuicao (ex.:
;     third_party\kineto\libkineto\...\colorama\LICENSE.txt, 256+ chars).
;   - torch\include\*: headers C++/CUDA (63 MB, 9375 arquivos) so' usados
;     por quem compila extensoes contra o torch — nao pelo uso em runtime
;     puro Python do sentence-transformers.
;   - objects-Debug\*, objects-RelWithDebInfo\*, *.obj: intermediarios de
;     build C++ do QML do PySide6 (ex.: QmlAssetDownloader) que ja
;     chegavam perto do limite (259 chars) mesmo antes do torch.
#if !IsUpdateOnly
Source: "{#SrcBundle}\_internal\*"; DestDir: "{app}\_internal"; Flags: recursesubdirs createallsubdirs ignoreversion; Excludes: "\*.dist-info\licenses\*,\torch\include\*,objects-Debug\*,objects-RelWithDebInfo\*,*.obj"; Components: main
#else
; Modo update-only: so os arquivos exclusivos de {#APP_ONLY}, gerados por
; scripts/gerar_update_only.py a partir do ownership.json (ver validacao
; mais acima que exige este arquivo existir antes de compilar).
#include "build_gen\files_update_only.iss"
#endif

; Listas "o que e meu" por app, para a proxima atualizacao parcial saber o
; que remover se um arquivo exclusivo sumir de uma versao pra outra. So
; existe quando a build de origem calculou ownership.json (build completa);
; ausencia aqui so significa que o anti-orfao comeca a valer a partir da
; proxima build completa, sem quebrar o instalador atual.
#if FileExists(AddBackslash(SourcePath) + "build_gen\files_owned_lists.iss")
#include "build_gen\files_owned_lists.iss"
#endif

#if WantLauncher
Source: "{#SrcBundle}\Ferramentas de Planejamento.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompLauncher}
#endif

; ------------------- APPS OPCIONAIS -------------------
#if WantElexplan
Source: "{#SrcBundle}\Elexplan.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompElexplan}
#endif
#if WantDiag
Source: "{#SrcBundle}\Diagnostico de alimentadores.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompDiag}
#endif
#if WantImageDx
Source: "{#SrcBundle}\ImageDx- Detalhamento.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompImageDx}
#endif
#if WantUnif
Source: "{#SrcBundle}\Unificador de arquivos.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompUnif}
#endif
#if WantCoplanWeb
Source: "{#SrcBundle}\Coplan Web.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompCoplanWeb}
#endif
#if WantCapex
Source: "{#SrcBundle}\Ambiente Capex.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompCapex}
#endif
#if WantStatus
Source: "{#SrcBundle}\Status de medicao.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompStatus}
#endif

; Configs do .NET host para pywebview/pythonnet. Precisam ficar ao lado
; do .exe, nao dentro de _internal, para o .NET Framework ler no startup.
; Elexplan entrou aqui em 31/07/2026, quando a suite passou a empacotar a UI
; WEB dele (pywebview) no lugar do Qt legado.
#if WantElexplan
Source: "{#SrcBundle}\Elexplan.exe.config"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist; Components: {#CompElexplan}
#endif
#if WantCoplanWeb
Source: "{#SrcBundle}\Coplan Web.exe.config"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist; Components: {#CompCoplanWeb}
#endif
#if WantCapex
Source: "{#SrcBundle}\Ambiente Capex.exe.config"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist; Components: {#CompCapex}
#endif
#if WantCadastro
Source: "{#SrcBundle}\Sistema de Cadastro.exe.config"; DestDir: "{app}"; Flags: ignoreversion skipifsourcedoesntexist; Components: {#CompCadastro}
#endif
#if WantCadastro
Source: "{#SrcBundle}\Sistema de Cadastro.exe"; DestDir: "{app}"; Flags: ignoreversion; Components: {#CompCadastro}
#endif

[Icons]
#if WantLauncher
Name: "{group}\{#AppName}";       Filename: "{app}\Ferramentas de Planejamento.exe"; WorkingDir: "{app}"; Components: {#CompLauncher}
Name: "{userdesktop}\{#AppName}"; Filename: "{app}\Ferramentas de Planejamento.exe"; WorkingDir: "{app}"; Tasks: desktopicon; Components: {#CompLauncher}
#endif

#if WantElexplan
Name: "{group}\Elexplan"; Filename: "{app}\Elexplan.exe"; WorkingDir: "{app}"; Components: {#CompElexplan}
#endif
#if WantDiag
Name: "{group}\Diagnostico de alimentadores"; Filename: "{app}\Diagnostico de alimentadores.exe"; WorkingDir: "{app}"; Components: {#CompDiag}
#endif
#if WantImageDx
Name: "{group}\ImageDx - Detalhamento"; Filename: "{app}\ImageDx- Detalhamento.exe"; WorkingDir: "{app}"; Components: {#CompImageDx}
#endif
#if WantUnif
Name: "{group}\Unificador de arquivos"; Filename: "{app}\Unificador de arquivos.exe"; WorkingDir: "{app}"; Components: {#CompUnif}
#endif
#if WantCoplanWeb
Name: "{group}\Coplan Web"; Filename: "{app}\Coplan Web.exe"; WorkingDir: "{app}"; Components: {#CompCoplanWeb}
#endif
#if WantCapex
Name: "{group}\Ambiente Capex"; Filename: "{app}\Ambiente Capex.exe"; WorkingDir: "{app}"; Components: {#CompCapex}
#endif
#if WantStatus
Name: "{group}\Status de medicao"; Filename: "{app}\Status de medicao.exe"; WorkingDir: "{app}"; Components: {#CompStatus}
#endif
#if WantCadastro
Name: "{group}\Sistema de Cadastro"; Filename: "{app}\Sistema de Cadastro.exe"; WorkingDir: "{app}"; Components: {#CompCadastro}
  #if !IncludeAll
Name: "{userdesktop}\Sistema de Cadastro"; Filename: "{app}\Sistema de Cadastro.exe"; WorkingDir: "{app}"; Tasks: desktopicon_cadastro; Components: {#CompCadastro}
  #endif
#endif

Name: "{group}\{cm:UninstallProgram,{#AppName}}"; Filename: "{uninstallexe}"

[Run]
#if WantLauncher
Filename: "{app}\Ferramentas de Planejamento.exe"; Description: "Abrir {#AppName}"; Flags: nowait postinstall skipifsilent; Tasks: runafter
#endif
#if WantCadastro
  #if !IncludeAll
Filename: "{app}\Sistema de Cadastro.exe"; Description: "Abrir Sistema de Cadastro"; Flags: nowait postinstall skipifsilent; Tasks: runafter
  #endif
#endif

[UninstallDelete]
Type: filesandordirs; Name: "{app}\logs"
Type: files;          Name: "{app}\launcher.log"
Type: files;          Name: "{app}\*.log"
Type: dirifempty;     Name: "{app}"

; ================================================================
; Pascal Script
; Constante FILE_ATTRIBUTE_DIRECTORY = 16 (nao dependemos do simbolo).
; ================================================================
[Code]
const
  LogPrefix = 'Setup: ';
  ATTR_DIRECTORY = 16;

#if IsUpdateOnly
// PreencherListaNova: gerada por scripts/gerar_update_only.py a partir do
// ownership.json -- popula a lista de arquivos exclusivos de {#APP_ONLY}
// NESTA versao. Usada por RemoveOrphanedAppFiles para apagar so' o que a
// versao ANTERIOR tinha e esta NAO tem mais.
#include "build_gen\code_update_only.iss"
#endif

// ----------------------------------------------------------------
// Helpers
// ----------------------------------------------------------------
function HasPreviousInstall(): Boolean;
begin
  Result := DirExists(ExpandConstant('{app}\_internal')) or
            DirExists(ExpandConstant('{app}\Ferramentas')) or
            FileExists(ExpandConstant('{app}\Ferramentas de Planejamento.exe'));
end;

function HasJsonIn(const Dir: string): Boolean;
var
  FindRec: TFindRec;
begin
  Result := False;
  if not DirExists(Dir) then Exit;
  if FindFirst(Dir + '\*.json', FindRec) then
  begin
    try
      repeat
        if (FindRec.Attributes and ATTR_DIRECTORY) = 0 then
        begin
          Result := True;
          Exit;
        end;
      until not FindNext(FindRec);
    finally
      FindClose(FindRec);
    end;
  end;
end;

function HasUserJsonInApp(): Boolean;
begin
  Result := HasJsonIn(ExpandConstant('{app}'));
end;

function HasUserJsonToClean(): Boolean;
begin
  Result := HasUserJsonInApp();

#if WantCadastro
  if not Result then
    Result := HasJsonIn(ExpandConstant('{userappdata}\Cadastro_Viabilidades'));
  if not Result then
    Result := HasJsonIn(ExpandConstant('{userappdata}\Cadastro_Viabilidades\_backups'));
#endif

#if WantCoplanWeb
  if not Result then
    Result := HasJsonIn(ExpandConstant('{localappdata}\COPLAN\config'));
#endif

#if WantCapex
  if not Result then
    Result := HasJsonIn(ExpandConstant('{localappdata}\AmbienteCAPEX'));
#endif

#if WantElexplan
  if not Result then
    Result := HasJsonIn(ExpandConstant('{userappdata}\..\..\.elexplan'));
#endif

#if WantStatus
  if not Result then
    Result := HasJsonIn(ExpandConstant('{userappdata}\..\..\.statuspim'));
#endif
end;

procedure RemoveAllJsonIn(const Dir: string);
var
  FindRec: TFindRec;
  Full: string;
begin
  if not DirExists(Dir) then Exit;
  if FindFirst(Dir + '\*.json', FindRec) then
  begin
    try
      repeat
        if (FindRec.Attributes and ATTR_DIRECTORY) = 0 then
        begin
          Full := Dir + '\' + FindRec.Name;
          try
            if not DeleteFile(Full) then
              Log(LogPrefix + 'Falha ao remover JSON: ' + Full);
          except
            Log(LogPrefix + 'Excecao ao remover JSON: ' + Full);
          end;
        end;
      until not FindNext(FindRec);
    finally
      FindClose(FindRec);
    end;
  end;
end;

procedure DeleteFileIfExists(const Full: string);
begin
  if not FileExists(Full) then Exit;
  try
    if not DeleteFile(Full) then
      Log(LogPrefix + 'Falha ao remover: ' + Full);
  except
    Log(LogPrefix + 'Excecao ao remover: ' + Full);
  end;
end;

procedure RemoveSelectedAppJsonInApp(const AppDir: string);
begin
#if WantLauncher
  DeleteFileIfExists(AppDir + '\config_launcher.json');
#endif

#if WantDiag
  // Diagnostico ainda grava config.json ao lado do executavel.
  DeleteFileIfExists(AppDir + '\config.json');
#endif
end;

procedure RemoveKnownUserJson();
begin
  // Apps desktop antigos/launcher ainda gravam JSON ao lado do executavel.
#if IncludeAll
  RemoveAllJsonIn(ExpandConstant('{app}'));
#else
  RemoveSelectedAppJsonInApp(ExpandConstant('{app}'));
#endif

#if WantCadastro
  // Sistema de Cadastro em modo PyInstaller grava config/logs por usuario.
  RemoveAllJsonIn(ExpandConstant('{userappdata}\Cadastro_Viabilidades'));
  // Remove tambem backups rotacionados do config.json do Cadastro.
  RemoveAllJsonIn(ExpandConstant('{userappdata}\Cadastro_Viabilidades\_backups'));
#endif

#if WantCoplanWeb
  // Coplan Web grava config.json em %LOCALAPPDATA%\COPLAN\config.
  RemoveAllJsonIn(ExpandConstant('{localappdata}\COPLAN\config'));
#endif

#if WantCapex
  // Ambiente CAPEX grava config.json/scenarios.json em %LOCALAPPDATA%\AmbienteCAPEX.
  RemoveAllJsonIn(ExpandConstant('{localappdata}\AmbienteCAPEX'));
#endif

#if WantElexplan
  // Elexplan usa Path.home()\.elexplan\prefs.json.
  RemoveAllJsonIn(ExpandConstant('{userappdata}\..\..\.elexplan'));
#endif

#if WantStatus
  // Status de medicao usa Path.home()\.statuspim\prefs.json.
  RemoveAllJsonIn(ExpandConstant('{userappdata}\..\..\.statuspim'));
#endif
end;

// Remove layout antigo (pasta Ferramentas\<AppName>\) que o instalador
// anterior criava. Ignora falhas individuais.
procedure CleanLegacyLayout();
var
  i: Integer;
  Base, Sub: string;
  Legacy: TArrayOfString;
begin
  Base := ExpandConstant('{app}') + '\Ferramentas';
  if not DirExists(Base) then Exit;

  SetArrayLength(Legacy, 10);
  Legacy[0] := 'Elexplan';
  Legacy[1] := 'Diagnostico de alimentadores';
  Legacy[2] := 'ImageDx- Detalhamento';
  Legacy[3] := 'Unificador de arquivos';
  Legacy[4] := 'Coplan';
  Legacy[5] := 'Ambiente Capex';
  Legacy[6] := 'Status de medição';
  Legacy[7] := 'Sistema de Cadastro';
  Legacy[8] := 'Status de medicao';
  Legacy[9] := 'Coplan Web';

  for i := 0 to GetArrayLength(Legacy) - 1 do
  begin
    Sub := Base + '\' + Legacy[i];
    if DirExists(Sub) then
    begin
      try
        DelTree(Sub, True, True, True);
        Log(LogPrefix + 'Layout antigo removido: ' + Sub);
      except
        Log(LogPrefix + 'Falha ao remover layout antigo: ' + Sub);
      end;
    end;
  end;

  // Se Ferramentas\ ficou vazia, remove.
  try
    RemoveDir(Base);
  except
    // ok se estiver em uso
  end;
end;

procedure CleanSelectedAppFiles(const AppDir: string; const RemoveJson: Boolean);
begin
#if WantLauncher
  DeleteFileIfExists(AppDir + '\Ferramentas de Planejamento.exe');
#endif

#if WantElexplan
  DeleteFileIfExists(AppDir + '\Elexplan.exe');
  DeleteFileIfExists(AppDir + '\Elexplan.exe.config');
#endif

#if WantDiag
  DeleteFileIfExists(AppDir + '\Diagnostico de alimentadores.exe');
#endif

#if WantImageDx
  DeleteFileIfExists(AppDir + '\ImageDx- Detalhamento.exe');
#endif

#if WantUnif
  DeleteFileIfExists(AppDir + '\Unificador de arquivos.exe');
#endif

#if WantCoplanWeb
  DeleteFileIfExists(AppDir + '\Coplan Web.exe');
  DeleteFileIfExists(AppDir + '\Coplan Web.exe.config');
  DeleteFileIfExists(AppDir + '\Coplan.exe');
#endif

#if WantCapex
  DeleteFileIfExists(AppDir + '\Ambiente Capex.exe');
  DeleteFileIfExists(AppDir + '\Ambiente Capex.exe.config');
#endif

#if WantStatus
  DeleteFileIfExists(AppDir + '\Status de medicao.exe');
#endif

#if WantCadastro
  DeleteFileIfExists(AppDir + '\Sistema de Cadastro.exe');
  DeleteFileIfExists(AppDir + '\Sistema de Cadastro.exe.config');
#endif

  if RemoveJson then
    RemoveSelectedAppJsonInApp(AppDir);
end;

// Modo completo: remove _internal + arquivos soltos para uma instalacao
// limpa. Modo APP_ONLY: remove _internal + somente o app selecionado,
// preservando executaveis/configs dos outros apps ja instalados. Modo
// update-only: NAO mexe em _internal (so' traz os arquivos exclusivos do
// app); o anti-orfao dele e' RemoveOrphanedAppFiles, por arquivo, nao por
// pasta inteira.
procedure CleanCurrentInstall(const RemoveJson: Boolean);
var
  AppDir, InternalDir, Full, Ext: string;
  FindRec: TFindRec;
begin
  AppDir := ExpandConstant('{app}');
  if not DirExists(AppDir) then Exit;

#if !IsUpdateOnly
  InternalDir := AppDir + '\_internal';
  if DirExists(InternalDir) then
  begin
    try
      DelTree(InternalDir, True, True, True);
      Log(LogPrefix + 'Removido: ' + InternalDir);
    except
      Log(LogPrefix + 'Falha ao remover _internal');
    end;
  end;
#endif

#if IsUpdateOnly
  // Nada aqui: o update-only so' sobrescreve o proprio .exe (via [Files],
  // ignoreversion) e limpa orfaos por arquivo em RemoveOrphanedAppFiles.
#elif !IncludeAll
  CleanSelectedAppFiles(AppDir, RemoveJson);
#else
  if FindFirst(AppDir + '\*', FindRec) then
  begin
    try
      repeat
        if (FindRec.Attributes and ATTR_DIRECTORY) = 0 then
        begin
          Full := AppDir + '\' + FindRec.Name;
          Ext := Lowercase(ExtractFileExt(FindRec.Name));
          if (Ext = '.json') and (not RemoveJson) then
          begin
            // preserva config do usuario
          end
          else
          begin
            try
              if not DeleteFile(Full) then
                Log(LogPrefix + 'Falha ao remover: ' + Full);
            except
              Log(LogPrefix + 'Excecao ao remover: ' + Full);
            end;
          end;
        end;
      until not FindNext(FindRec);
    finally
      FindClose(FindRec);
    end;
  end;
#endif
end;

#if IsUpdateOnly
// Anti-orfao do modo update-only: le a lista de arquivos exclusivos de
// {#APP_ONLY} que a versao ANTERIOR deixou gravada (em
// {app}\_internal\.owned\<chave>.txt, escrita por uma instalacao completa
// ou por uma atualizacao parcial anterior) e apaga so' o que ela tinha e a
// lista NOVA (preenchida por PreencherListaNova, gerada por
// scripts/gerar_update_only.py e embutida neste instalador) nao tem mais.
// Nunca toca em nada fora dessa lista antiga -- e' o oposto deliberado do
// wipe total de _internal que o modo completo faz.
procedure RemoveOrphanedAppFiles();
var
  OwnedFile, InternalDir, Linha, LinhaWin, CaminhoCompleto: string;
  Antigos, Novos: TStringList;
  i: Integer;
begin
  InternalDir := ExpandConstant('{app}\_internal');
  OwnedFile := InternalDir + '\.owned\{#APP_ONLY}.txt';
  if not FileExists(OwnedFile) then
  begin
    Log(LogPrefix + 'Sem lista anterior de arquivos de {#APP_ONLY} (' + OwnedFile + '); nada a limpar por orfandade desta vez.');
    Exit;
  end;

  Novos := TStringList.Create;
  Antigos := TStringList.Create;
  try
    PreencherListaNova(Novos);
    Antigos.LoadFromFile(OwnedFile);
    for i := 0 to Antigos.Count - 1 do
    begin
      Linha := Trim(Antigos.Strings[i]);
      if Linha = '' then Continue;
      if Novos.IndexOf(Linha) < 0 then
      begin
        // StringChange(var S: String; ...): Integer -- muda S por
        // referencia e devolve a contagem (nao uma string nova).
        LinhaWin := Linha;
        StringChange(LinhaWin, '/', '\');
        CaminhoCompleto := InternalDir + '\' + LinhaWin;
        DeleteFileIfExists(CaminhoCompleto);
        Log(LogPrefix + 'Orfao removido ({#APP_ONLY} nao usa mais): ' + CaminhoCompleto);
      end;
    end;
  finally
    Novos.Free;
    Antigos.Free;
  end;
end;
#endif

// ----------------------------------------------------------------
// Verificacao de dependencias de runtime
// ----------------------------------------------------------------
function IsVCRedistInstalled(): Boolean;
begin
  Result := False;
  if RegValueExists(HKLM,   'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Visual C++ 2015-2022 Redistributable (x64)', 'DisplayName') then
    Result := True;
  if not Result then
    Result := RegValueExists(HKLM64, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Visual C++ 2015-2022 Redistributable (x64)', 'DisplayName');
  if not Result then
    Result := RegValueExists(HKLM,   'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Visual C++ 2015-2019 Redistributable (x64)', 'DisplayName');
  if not Result then
    Result := RegValueExists(HKLM64, 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Microsoft Visual C++ 2015-2019 Redistributable (x64)', 'DisplayName');
  if not Result then
    Result := RegValueExists(HKLM,   'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed');
  if not Result then
    Result := RegValueExists(HKLM64, 'SOFTWARE\Microsoft\VisualStudio\14.0\VC\Runtimes\x64', 'Installed');
end;

// Detecta Microsoft WebView2 Runtime (requerido por todos os apps
// pywebview: Cadastro, Coplan Web e Capex).
// Chave oficial (Evergreen): {F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}.
function IsWebView2Installed(): Boolean;
var
  Version: string;
begin
  Result := False;
  if RegQueryStringValue(HKLM64, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
    Result := (Version <> '') and (Version <> '0.0.0.0');
  if not Result then
    if RegQueryStringValue(HKLM, 'SOFTWARE\WOW6432Node\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
      Result := (Version <> '') and (Version <> '0.0.0.0');
  if not Result then
    if RegQueryStringValue(HKLM, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
      Result := (Version <> '') and (Version <> '0.0.0.0');
  if not Result then
    if RegQueryStringValue(HKCU, 'SOFTWARE\Microsoft\EdgeUpdate\Clients\{F3017226-FE2A-4295-8BDF-00C3A9A7E4C5}', 'pv', Version) then
      Result := (Version <> '') and (Version <> '0.0.0.0');
end;

// True se ALGUM app pywebview sera instalado (Cadastro, Coplan Web ou
// Capex). Eles compartilham o requisito do WebView2 Runtime.
function WillNeedWebView2(): Boolean;
begin
  Result := False;
#if WantElexplan
  // Elexplan virou pywebview em 31/07/2026 (UI web); depende do WebView2
  // igual ao Cadastro e ao Coplan.
  #if IncludeAll
  if IsComponentSelected('app_elexplan') then Result := True;
  #else
  Result := True;
  #endif
#endif
#if WantCadastro
  #if IncludeAll
  if IsComponentSelected('app_cadastro') then Result := True;
  #else
  Result := True;
  #endif
#endif
#if WantCoplanWeb
  if not Result then
  begin
    #if IncludeAll
    if IsComponentSelected('app_coplan_web') then Result := True;
    #else
    Result := True;
    #endif
  end;
#endif
#if WantCapex
  if not Result then
  begin
    #if IncludeAll
    if IsComponentSelected('app_capex') then Result := True;
    #else
    Result := True;
    #endif
  end;
#endif
end;

function OpenUrl(const Url: string): Boolean;
var
  ErrCode: Integer;
begin
  Result := ShellExec('open', Url, '', '', SW_SHOWNORMAL, ewNoWait, ErrCode);
  if not Result then
    MsgBox('Nao foi possivel abrir o navegador. Acesse manualmente:' + #13#10 + Url,
           mbInformation, MB_OK);
end;

// ----------------------------------------------------------------
// Eventos do wizard
// ----------------------------------------------------------------
#if IsUpdateOnly
// Modo update-only so' instala os arquivos exclusivos de {#APP_ONLY}: exige
// uma instalacao completa ja existente (prova: base_library.zip, que so'
// entra num bundle completo -- nunca num update-only). Sem essa guarda, o
// instalador "funcionaria" silenciosamente numa maquina zerada e deixaria o
// app sem a runtime compartilhada (pandas/numpy/pywebview/etc.), abrindo e
// fechando sem explicar por que.
//
// NAO da' pra checar isso em InitializeSetup: {app} ainda nao foi
// inicializada nesse ponto ("An attempt was made to expand the 'app'
// constant before it was initialized" -- Inno Setup 6.7.3, confirmado por
// teste real). A checagem roda em CurStepChanged(ssInstall), antes de
// qualquer outra coisa, com Abort se faltar a instalacao completa.
procedure VerificarInstalacaoCompletaOuAbortar();
begin
  if not FileExists(ExpandConstant('{app}\_internal\base_library.zip')) then
  begin
    MsgBox(
      'Este instalador atualiza so o {#APP_ONLY}, mas nao encontrei uma ' +
      'instalacao completa da suite em:' + #13#10 + ExpandConstant('{app}') + #13#10 + #13#10 +
      'Baixe e rode o instalador COMPLETO primeiro (FerramentasCompartilhadas-Setup-*.exe); ' +
      'depois esta atualizacao parcial funciona normalmente.',
      mbCriticalError, MB_OK);
    Abort;
  end;
end;
#endif

procedure InitializeWizard();
begin
  if not IsVCRedistInstalled() then
  begin
    if MsgBox('Microsoft Visual C++ Redistributable (2015-2022) nao foi detectado.' + #13#10 +
              'Ele e necessario para os apps baseados em Python/PySide6 funcionarem.' + #13#10 + #13#10 +
              'Deseja abrir a pagina de download agora?',
              mbConfirmation, MB_YESNO) = IDYES then
      OpenUrl('https://aka.ms/vs/17/release/vc_redist.x64.exe');
  end;
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  // Quando o usuario sai da pagina de componentes, ja sabemos quais apps
  // pywebview serao instalados. Se algum deles ficou marcado e o
  // WebView2 nao esta presente, avisamos uma unica vez.
  if CurPageID = wpSelectComponents then
  begin
    if WillNeedWebView2() and not IsWebView2Installed() then
    begin
      if MsgBox('Os apps Cadastro e Coplan Web (que ja inclui o Capex) precisam do' + #13#10 +
                'Microsoft WebView2 Runtime, que nao foi detectado.' + #13#10 +
                'Sem ele, a interface desses apps nao abre.' + #13#10 + #13#10 +
                'Deseja baixar o WebView2 Runtime agora? (abrira o navegador)',
                mbConfirmation, MB_YESNO) = IDYES then
        OpenUrl('https://go.microsoft.com/fwlink/p/?LinkId=2124703');
    end;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
begin
  if CurStep = ssInstall then
  begin
#if IsUpdateOnly
    // Primeiro de tudo: aborta cedo se nao houver instalacao completa.
    VerificarInstalacaoCompletaOuAbortar();
#endif

    // Sempre migra do layout antigo (pasta Ferramentas\<App>\) para o novo
    CleanLegacyLayout();

    if WizardIsTaskSelected('clean_previous') then
      CleanCurrentInstall(WizardIsTaskSelected('clean_user_json'));

    if WizardIsTaskSelected('clean_user_json') then
      RemoveKnownUserJson();

#if IsUpdateOnly
    // Sempre roda, independente da task clean_previous: e' seguranca contra
    // orfao, nao preferencia de limpeza do usuario. Antes do [Files] copiar
    // a lista nova por cima (ssInstall e' antes da copia dos arquivos).
    RemoveOrphanedAppFiles();
#endif
  end;
end;

procedure CurUninstallStepChanged(CurUninstallStep: TUninstallStep);
var
  AppDir: string;
begin
  if CurUninstallStep = usPostUninstall then
  begin
    AppDir := ExpandConstant('{app}');
    if HasJsonIn(AppDir) then
    begin
      if MsgBox('Foram encontrados arquivos de configuracao (.json) em:' + #13#10 +
                AppDir + #13#10 + #13#10 +
                'Deseja remove-los tambem? (Nao pode ser desfeito.)',
                mbConfirmation, MB_YESNO) = IDYES then
        RemoveAllJsonIn(AppDir);
    end;
  end;
end;
