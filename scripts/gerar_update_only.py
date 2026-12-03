# -*- coding: utf-8 -*-
r"""Gera os `.iss`/`.txt` que `Setup_turbinado.iss` usa para instalar ou
atualizar so os arquivos exclusivos de 1 app, a partir do `ownership.json`
que `multi_apps.spec` escreve numa build COMPLETA (`APPS_TO_BUILD=all`).

Por que isto existe: hoje o instalador "de 1 app so" (`APP_ONLY=<chave>`)
ainda carrega o `_internal` inteiro (~230 MB), porque `[InstallDelete]`
sempre apaga `_internal` por completo antes de instalar -- nao da pra saber
o que preservar sem saber o que e exclusivo de cada app. `ownership.json`
resolve a parte de "o que e exclusivo"; este script traduz isso em texto que
o `.iss` consegue `#include`, sem precisar ensinar o pre-processador do Inno
a interpretar JSON.

Gera sempre (se `ownership.json` existir), independente de `--update-only`:
  build_gen/owned/<chave>.txt       -- lista de paths exclusivos da chave,
                                       um por linha (vira a "lista antiga"
                                       da proxima atualizacao parcial).
  build_gen/files_owned_lists.iss   -- `[Files]` copiando os .txt acima para
                                       `{app}\_internal\.owned\<chave>.txt`.
  Isto roda em QUALQUER build completa (instalador cheio ou `APP_ONLY=all`),
  para toda futura atualizacao parcial ja' nascer com uma base confiavel.

So' gera se `--update-only <chave>` for passado, e o `deps_hash` do
`ownership.json` bater com `--deps-hash`:
  build_gen/files_update_only.iss   -- uma linha `Source:` [Files] por
                                       arquivo exclusivo da chave.
  build_gen/code_update_only.iss    -- `const` Pascal com a mesma lista,
                                       para o diff anti-orfao dentro do
                                       proprio instalador remover o que a
                                       versao anterior tinha e a nova nao
                                       tem mais.

Se `--update-only` for pedido mas o `deps_hash` NAO bater (dependencias
compartilhadas podem ter mudado de dono desde a ultima base), ou
`ownership.json` nao existir, o script sai com codigo 2 SEM gerar os dois
arquivos de update-only -- o chamador (workflow) deve entender isso como
"segue so' com o instalador completo desta vez", nao como falha do build.

Uso:
  python scripts/gerar_update_only.py --ownership <ownership.json> \
      --out build_gen [--update-only <chave>] [--deps-hash <hash>]
"""

from __future__ import annotations

import argparse
import json
import pathlib
import sys


def _escape_pascal(texto: str) -> str:
    """Escapa para literal de string Pascal: aspas SIMPLES, nao duplas."""
    return texto.replace("'", "''")


def _gerar_owned_lists(dados: dict, out_dir: pathlib.Path) -> None:
    owned_dir = out_dir / "owned"
    owned_dir.mkdir(parents=True, exist_ok=True)
    linhas_iss = [
        "; gerado por scripts/gerar_update_only.py -- nao editar a mao.",
    ]
    for chave, arquivos in sorted(dados.get("apps", {}).items()):
        txt_path = owned_dir / f"{chave}.txt"
        txt_path.write_text("\n".join(arquivos) + ("\n" if arquivos else ""), encoding="utf-8")
        linhas_iss.append(
            f'Source: "build_gen\\owned\\{chave}.txt"; '
            f'DestDir: "{{app}}\\_internal\\.owned"; DestName: "{chave}.txt"; '
            f"Flags: ignoreversion"
        )
    (out_dir / "files_owned_lists.iss").write_text(
        "\n".join(linhas_iss) + "\n", encoding="utf-8"
    )
    print(f"[gerar_update_only] files_owned_lists.iss: {len(dados.get('apps', {}))} app(s).")


def _gerar_update_only(
    dados: dict, chave: str, deps_hash_esperado: str, out_dir: pathlib.Path,
    src_bundle_internal: pathlib.Path,
) -> int:
    deps_hash_base = str(dados.get("deps_hash", "")).strip()
    if not deps_hash_base or not deps_hash_esperado:
        print(
            "[gerar_update_only] deps_hash ausente (no ownership.json ou no "
            "--deps-hash); recusando gerar update-only. Use so' o instalador completo."
        )
        return 2
    if deps_hash_base != deps_hash_esperado:
        print(
            f"[gerar_update_only] deps_hash divergente: ownership.json tem "
            f"{deps_hash_base!r}, build atual tem {deps_hash_esperado!r}. "
            "Dependencias compartilhadas podem ter mudado de dono desde a "
            "ultima base publicada; recusando gerar update-only desta vez."
        )
        return 2

    apps = dados.get("apps", {})
    if chave not in apps:
        print(f"[gerar_update_only] chave {chave!r} nao existe em ownership.json['apps'].")
        return 2

    arquivos = apps[chave]
    ausentes = []
    linhas_files = [
        "; gerado por scripts/gerar_update_only.py -- nao editar a mao.",
    ]
    for rel in arquivos:
        rel_win = rel.replace("/", "\\")
        origem = src_bundle_internal / rel
        if not origem.is_file():
            ausentes.append(rel)
            continue
        dest_dir = "\\".join(rel_win.split("\\")[:-1])
        dest_dir_iss = f"{{app}}\\_internal\\{dest_dir}" if dest_dir else "{app}\\_internal"
        linhas_files.append(
            f'Source: "{{#SrcBundle}}\\_internal\\{rel_win}"; '
            f'DestDir: "{dest_dir_iss}"; Flags: ignoreversion; Components: main'
        )

    if ausentes:
        print(
            f"[gerar_update_only] {len(ausentes)} arquivo(s) exclusivo(s) de "
            f"{chave!r} nao encontrados no bundle desta build (listados no "
            "ownership.json mas ausentes agora) -- recusando gerar update-only:"
        )
        for a in ausentes[:20]:
            print(f"    - {a}")
        return 2

    (out_dir / "files_update_only.iss").write_text(
        "\n".join(linhas_files) + "\n", encoding="utf-8"
    )

    # Pascal Script (Inno Setup) nao aceita array de constante tipado com
    # inicializador ("is ('=') expected" ao compilar) -- em vez disso, uma
    # procedure que popula um TStringList via .Add(), que o resto do .iss
    # ja usa sem problema.
    linhas_add = "\n".join(
        f"  Lista.Add('{_escape_pascal(a)}');" for a in arquivos
    )
    codigo_iss = (
        "// gerado por scripts/gerar_update_only.py -- nao editar a mao.\n"
        "procedure PreencherListaNova(Lista: TStringList);\n"
        "begin\n"
        + (linhas_add + "\n" if arquivos else "  // sem arquivos exclusivos nesta versao\n")
        + "end;\n"
    )
    (out_dir / "code_update_only.iss").write_text(codigo_iss, encoding="utf-8")

    print(
        f"[gerar_update_only] update-only {chave!r}: {len(arquivos)} arquivo(s) "
        "exclusivo(s), deps_hash confere."
    )
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("--ownership", required=True)
    ap.add_argument("--out", default="build_gen")
    ap.add_argument("--src-bundle", default="dist/FerramentasCompartilhadas")
    ap.add_argument("--update-only", default="")
    ap.add_argument("--deps-hash", default="")
    ns = ap.parse_args()

    ownership_path = pathlib.Path(ns.ownership)
    out_dir = pathlib.Path(ns.out)
    out_dir.mkdir(parents=True, exist_ok=True)

    if not ownership_path.is_file():
        print(f"[gerar_update_only] ownership.json nao encontrado: {ownership_path}")
        if ns.update_only:
            return 2
        return 0  # build sem ownership.json (incremental sem base): nada a gerar

    dados = json.loads(ownership_path.read_text(encoding="utf-8"))
    _gerar_owned_lists(dados, out_dir)

    if not ns.update_only:
        return 0

    src_bundle_internal = pathlib.Path(ns.src_bundle) / "_internal"
    return _gerar_update_only(
        dados, ns.update_only, ns.deps_hash, out_dir, src_bundle_internal
    )


if __name__ == "__main__":
    raise SystemExit(main())
