# -*- coding: utf-8 -*-
"""Apaga instaladores antigos da pasta de rede, automaticamente, apos publicar.

Motivo (03/12/2026): builds de um app so (ex.: Coplan) ainda publicam um
instalador inteiro novo a cada vez, e a pasta de rede ja estourou espaco
varias vezes (WS-share-cheio) -- ate agora a limpeza era manual, pedida ao
usuario a cada incidente. Isto roda sozinho a cada publicacao (Parte 3 do
docs/PUBLICAR.md), sem perguntar.

Por que isso nunca afeta quem esta em versao antiga: nenhum cliente baixa um
instalador pelo nome do arquivo -- sempre pelo `latest.json`, que so aponta
para o instalador publicado agora. Um arquivo orfao (de uma versao que ja
saiu do ar) nunca e referenciado por ninguem; apagar ele nao muda o que um
usuario atrasado recebe quando finalmente atualizar (sempre o atual).

So apaga arquivos que baterem exatamente com um dos dois padroes
reconhecidos: o instalador completo
(`FerramentasCompartilhadas-Setup-X.Y.Z.exe`, um pool global, os N mais
recentes) e o instalador de atualizacao parcial de 1 app
(`FerramentasCompartilhadas-Update-<chave>-X.Y.Z.exe`, um pool POR CHAVE --
os N mais recentes de cada app, independente dos outros apps e do
instalador completo). Qualquer outro arquivo na pasta (.zip, .7z, nomes com
sufixo como "-anterior-...", etc.) fica de fora, de proposito -- nao e
reconhecido como instalador de versao e exige decisao humana (ja aconteceu
de aparecer arquivo sem origem identificada na pasta).

Uso:
    python scripts/podar_instaladores_antigos.py [--manter N] [--dry-run] [pasta]
    N padrao: 3 (o publicado agora + 2 anteriores, para rollback rapido;
    aplicado tanto ao pool do completo quanto ao de cada chave de update).
    O arquivo que o latest.json aponta e sempre mantido, mesmo fora do N.
"""

from __future__ import annotations

import argparse
import json
import pathlib
import re
from collections import defaultdict

REDE = pathlib.Path(
    "//fs-celpa-02/GEPLP/COPLD/10 - SOFTWARES/Ferramentas de Planejamento"
)

PADRAO_SETUP = re.compile(r"^FerramentasCompartilhadas-Setup-(\d+)\.(\d+)\.(\d+)\.exe$")
PADRAO_UPDATE = re.compile(
    r"^FerramentasCompartilhadas-Update-([A-Za-z0-9_]+)-(\d+)\.(\d+)\.(\d+)\.exe$"
)


def _versao_setup(nome: str) -> tuple[int, int, int] | None:
    m = PADRAO_SETUP.match(nome)
    if not m:
        return None
    a, b, c = m.groups()
    return (int(a), int(b), int(c))


def _chave_e_versao_update(nome: str) -> tuple[str, tuple[int, int, int]] | None:
    m = PADRAO_UPDATE.match(nome)
    if not m:
        return None
    chave, a, b, c = m.groups()
    return (chave, (int(a), int(b), int(c)))


def _arquivos_vivos(pasta: pathlib.Path) -> set[str]:
    """Nomes de arquivo que o latest.json publicado aponta agora -- nunca apagar."""
    caminho = pasta / "latest.json"
    if not caminho.exists():
        return set()
    dados = json.loads(caminho.read_text(encoding="utf-8"))
    vivos: set[str] = set()
    for bloco in dados.values():
        url = str(bloco.get("url", ""))
        if url:
            vivos.add(pathlib.PureWindowsPath(url).name)
    return vivos


def podar(pasta: pathlib.Path, manter: int, dry_run: bool) -> int:
    setups: list[tuple[tuple[int, int, int], pathlib.Path]] = []
    updates_por_chave: dict[str, list[tuple[tuple[int, int, int], pathlib.Path]]] = defaultdict(list)
    for f in pasta.iterdir():
        if not f.is_file():
            continue
        v = _versao_setup(f.name)
        if v is not None:
            setups.append((v, f))
            continue
        cv = _chave_e_versao_update(f.name)
        if cv is not None:
            chave, v = cv
            updates_por_chave[chave].append((v, f))

    if not setups and not updates_por_chave:
        print("Nenhum instalador reconhecido (padroes Setup-X.Y.Z.exe / Update-<chave>-X.Y.Z.exe) na pasta.")
        return 0

    vivos = _arquivos_vivos(pasta)
    manter_nomes: set[str] = set(vivos)

    setups.sort(key=lambda t: t[0], reverse=True)
    manter_nomes |= {f.name for _, f in setups[:manter]}

    for chave, candidatos in updates_por_chave.items():
        candidatos.sort(key=lambda t: t[0], reverse=True)
        manter_nomes |= {f.name for _, f in candidatos[:manter]}

    todos = setups + [item for lista in updates_por_chave.values() for item in lista]
    apagados: list[str] = []
    for _v, f in todos:
        if f.name in manter_nomes:
            continue
        tamanho_mb = f.stat().st_size / 1_048_576
        if dry_run:
            print(f"[dry-run] apagaria {f.name} ({tamanho_mb:.0f} MB)")
        else:
            f.unlink()
            print(f"apagado {f.name} ({tamanho_mb:.0f} MB)")
        apagados.append(f.name)

    print()
    print(f"Mantidos ({len(manter_nomes)}): {sorted(manter_nomes)}")
    print(f"{'Seriam apagados' if dry_run else 'Apagados'} ({len(apagados)}): {apagados}")
    return 0


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument("pasta", nargs="?", default=str(REDE))
    ap.add_argument("--manter", type=int, default=3)
    ap.add_argument("--dry-run", action="store_true")
    ns = ap.parse_args()
    return podar(pathlib.Path(ns.pasta), ns.manter, ns.dry_run)


if __name__ == "__main__":
    raise SystemExit(main())
