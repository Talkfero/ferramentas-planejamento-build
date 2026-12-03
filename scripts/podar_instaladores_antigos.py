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

So apaga arquivos que baterem exatamente com o padrao
`FerramentasCompartilhadas-Setup-X.Y.Z.exe`. Qualquer outro arquivo na pasta
(.zip, .7z, nomes com sufixo como "-anterior-...", etc.) fica de fora, de
proposito -- nao e reconhecido como instalador de versao e exige decisao
humana (ja aconteceu de aparecer arquivo sem origem identificada na pasta).

Uso:
    python scripts/podar_instaladores_antigos.py [--manter N] [--dry-run] [pasta]
    N padrao: 3 (o publicado agora + 2 anteriores, para rollback rapido).
    O arquivo que o latest.json aponta e sempre mantido, mesmo fora do N.
"""

from __future__ import annotations

import argparse
import json
import pathlib
import re

REDE = pathlib.Path(
    "//fs-celpa-02/GEPLP/COPLD/10 - SOFTWARES/Ferramentas de Planejamento"
)

PADRAO = re.compile(r"^FerramentasCompartilhadas-Setup-(\d+)\.(\d+)\.(\d+)\.exe$")


def _versao(nome: str) -> tuple[int, int, int] | None:
    m = PADRAO.match(nome)
    if not m:
        return None
    a, b, c = m.groups()
    return (int(a), int(b), int(c))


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
    candidatos: list[tuple[tuple[int, int, int], pathlib.Path]] = []
    for f in pasta.iterdir():
        if f.is_file():
            v = _versao(f.name)
            if v is not None:
                candidatos.append((v, f))

    if not candidatos:
        print("Nenhum instalador reconhecido (padrao Setup-X.Y.Z.exe) na pasta.")
        return 0

    candidatos.sort(key=lambda t: t[0], reverse=True)
    vivos = _arquivos_vivos(pasta)
    manter_nomes = {f.name for _, f in candidatos[:manter]} | vivos

    apagados: list[str] = []
    for _v, f in candidatos:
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
