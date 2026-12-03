#!/usr/bin/env python3
"""Transforma o APK do LÖVE 11.5 no APK do Horda RPG sem recompilar recursos.

- troca strings do AndroidManifest.xml binário (pacote, nome, permissões, filtros)
- liga o bool "embed" no resources.arsc (o LÖVE carrega assets/game.love)
- troca o ícone (drawable/love) e adiciona assets/game.love
Uso: patch_apk.py love.apk game.love icons_dir saida.apk
"""
import struct, sys, zipfile, os

PKG = "com.hordarpg.jogo"
REPL = {
    "org.love2d.android": PKG,
    "LÖVE for Android": "Horda RPG",
    "11.5a": "1.0.1",
    "org.love2d.android.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION": PKG + ".DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION",
    "org.love2d.android.androidx-startup": PKG + ".androidx-startup",
    # não abrir arquivos .love / downloads
    ".*\\.love": ".*\\.hordarpg-nada",
    "application/x-love-game": "application/x-hordarpg-nada",
    "application/octet-stream": "application/x-hordarpg-nada2",
    # permissões que o jogo não usa
    "android.permission.RECORD_AUDIO": PKG + ".permission.NAO_USADA1",
    "android.permission.READ_EXTERNAL_STORAGE": PKG + ".permission.NAO_USADA2",
    "android.permission.WRITE_EXTERNAL_STORAGE": PKG + ".permission.NAO_USADA3",
    "android.permission.BLUETOOTH": PKG + ".permission.NAO_USADA4",
}


def read_pool(data, off):
    typ, hsz, size, count, scount, flags, sstart, stystart = struct.unpack_from("<HHIIIIII", data, off)
    assert typ == 1
    utf8 = bool(flags & 0x100)
    offs = struct.unpack_from("<%dI" % count, data, off + hsz)
    strings = []
    base = off + sstart
    for o in offs:
        p = base + o
        if utf8:
            n = data[p]; p += 1
            if n & 0x80: p += 1
            n = data[p]; p += 1
            if n & 0x80: n = ((n & 0x7F) << 8) | data[p]; p += 1
            strings.append(data[p:p + n].decode("utf-8"))
        else:
            n = struct.unpack_from("<H", data, p)[0]; p += 2
            if n & 0x8000:
                n = ((n & 0x7FFF) << 16) | struct.unpack_from("<H", data, p)[0]; p += 2
            strings.append(data[p:p + n * 2].decode("utf-16-le"))
    return dict(size=size, count=count, scount=scount, flags=flags, utf8=utf8, strings=strings,
                hsz=hsz, sstart=sstart, stystart=stystart)


def build_pool(pool, data, off):
    """Reconstrói o string pool (mantém estilos)."""
    utf8 = pool["utf8"]
    blob = bytearray()
    offs = []
    for s in pool["strings"]:
        offs.append(len(blob))
        if utf8:
            b = s.encode("utf-8")
            for n in (len(s), len(b)):
                if n > 0x7F: blob += bytes([(n >> 8) | 0x80, n & 0xFF])
                else: blob += bytes([n])
            blob += b + b"\x00"
        else:
            b = s.encode("utf-16-le")
            n = len(b) // 2
            if n > 0x7FFF: blob += struct.pack("<HH", (n >> 16) | 0x8000, n & 0xFFFF)
            else: blob += struct.pack("<H", n)
            blob += b + b"\x00\x00"
    while len(blob) % 4: blob += b"\x00"
    style_offs = b""
    style_data = b""
    if pool["scount"]:
        so = off + pool["hsz"] + pool["count"] * 4
        style_offs = data[so:so + pool["scount"] * 4]
        style_data = data[off + pool["stystart"]:off + pool["size"]]
    hsz = pool["hsz"]
    sstart = hsz + pool["count"] * 4 + pool["scount"] * 4
    stystart = (sstart + len(blob)) if pool["scount"] else 0
    size = sstart + len(blob) + len(style_data)
    out = struct.pack("<HHIIIIII", 1, hsz, size, pool["count"], pool["scount"], pool["flags"], sstart, stystart)
    out += b"\x00" * (hsz - 28)
    out += struct.pack("<%dI" % len(offs), *offs) + style_offs + bytes(blob) + style_data
    return out


def patch_manifest(data):
    pool = read_pool(data, 8)
    n = 0
    for i, s in enumerate(pool["strings"]):
        if s in REPL:
            pool["strings"][i] = REPL[s]; n += 1
    newpool = build_pool(pool, data, 8)
    rest = remove_selector_launcher(data[8 + pool["size"]:], pool["strings"])
    out = bytearray(struct.pack("<HHI", 3, 8, 0)) + newpool + rest
    struct.pack_into("<I", out, 4, len(out))
    print("manifesto: %d strings trocadas" % n)
    return bytes(out)


def remove_selector_launcher(body, strings):
    """Remove os <intent-filter> do SelectorActivity ("LÖVE Loader"), para não criar um 2º ícone."""
    out = bytearray()
    p = 0
    in_selector = False
    skip_depth = 0
    removed = 0
    while p < len(body):
        typ, hsz, size = struct.unpack_from("<HHI", body, p)
        chunk = body[p:p + size]
        if typ == 0x0102:  # início de elemento
            name = strings[struct.unpack_from("<I", chunk, 20)[0]]
            astart, asize, acount = struct.unpack_from("<HHH", chunk, 24)
            if skip_depth:
                skip_depth += 1
            elif name == "activity":
                in_selector = False
                for i in range(acount):
                    a = 16 + astart + i * asize
                    _, aname, raw, _, _, vtype, vdata = struct.unpack_from("<IIIHBBI", chunk, a)
                    if strings[aname] == "name" and vtype == 0x03 and strings[vdata].endswith(".SelectorActivity"):
                        in_selector = True
            elif in_selector and name == "intent-filter":
                skip_depth = 1; removed += 1
        elif typ == 0x0103:  # fim de elemento
            name = strings[struct.unpack_from("<I", chunk, 20)[0]]
            if skip_depth:
                skip_depth -= 1
                p += size
                continue
            if name == "activity":
                in_selector = False
        if not skip_depth and not (typ == 0x0102 and skip_depth):
            out += chunk
        p += size
    assert removed, "intent-filter do SelectorActivity não encontrado"
    print("manifesto: %d intent-filter(s) do LÖVE Loader removido(s)" % removed)
    return bytes(out)


def patch_arsc(data):
    """Liga bool/embed e devolve caminhos do drawable/love."""
    data = bytearray(data)
    typ, hsz, size, npkg = struct.unpack_from("<HHII", data, 0)
    gpool = read_pool(data, hsz)
    off = hsz + gpool["size"]
    love_paths = []
    patched = False
    sel_off = 0
    while off < len(data):
        ctyp, chsz, csize = struct.unpack_from("<HHI", data, off)
        if ctyp == 0x0200:  # package
            pid = struct.unpack_from("<I", data, off + 8)[0]
            type_off, _, key_off, _ = struct.unpack_from("<IIII", data, off + 8 + 4 + 256)
            types = read_pool(data, off + type_off)["strings"]
            keys = read_pool(data, off + key_off)["strings"]
            bool_id = types.index("bool") + 1
            draw_id = types.index("drawable") + 1
            k_embed = keys.index("embed")
            k_sel = keys.index("selector_active")
            k_love = keys.index("love")
            p = off + chsz
            while p < off + csize:
                t2, h2, s2 = struct.unpack_from("<HHI", data, p)
                if t2 == 0x0201:
                    tid, tflags = data[p + 8], data[p + 9]
                    count, estart = struct.unpack_from("<II", data, p + 12)
                    for i in range(count):
                        if tflags & 0x01:  # sparse
                            idx, eo = struct.unpack_from("<HH", data, p + h2 + i * 4); eo *= 4
                        elif tflags & 0x02:  # offset16
                            eo = struct.unpack_from("<H", data, p + h2 + i * 2)[0]
                            if eo == 0xFFFF: continue
                            eo *= 4
                        else:
                            eo = struct.unpack_from("<I", data, p + h2 + i * 4)[0]
                            if eo == 0xFFFFFFFF: continue
                        e = p + estart + eo
                        esz, eflags = struct.unpack_from("<HH", data, e)
                        if eflags & 0x08:  # compact entry
                            key = esz; vtype = eflags >> 8; vdata_off = e + 4
                        else:
                            key = struct.unpack_from("<I", data, e + 4)[0]
                            if eflags & 0x01: continue  # complex
                            vtype = data[e + esz + 3]; vdata_off = e + esz + 4
                        if tid == bool_id and key == k_embed:
                            struct.pack_into("<I", data, vdata_off, 0xFFFFFFFF); patched = True
                        if tid == bool_id and key == k_sel:  # desliga o "LÖVE Loader" em todas as versões
                            struct.pack_into("<I", data, vdata_off, 0); sel_off += 1
                        if tid == draw_id and key == k_love and vtype == 0x03:
                            love_paths.append(gpool["strings"][struct.unpack_from("<I", data, vdata_off)[0]])
                p += s2
        off += csize
    assert patched, "bool embed não encontrado"
    print("resources.arsc: embed=true, selector_active=false (%d); ícones:" % sel_off, love_paths)
    return bytes(data), love_paths


def png_size(b):
    return struct.unpack(">II", b[16:24])


def main(src, game, icons_dir, dst):
    zin = zipfile.ZipFile(src)
    arsc, love_paths = patch_arsc(zin.read("resources.arsc"))
    icons = {}
    for f in os.listdir(icons_dir):
        b = open(os.path.join(icons_dir, f), "rb").read()
        icons[png_size(b)[0]] = b
    zout = zipfile.ZipFile(dst, "w")
    for info in zin.infolist():
        n = info.filename
        if n.startswith("META-INF/") and n.split("/")[-1].split(".")[-1] in ("SF", "RSA", "MF", "EC", "DSA"):
            continue
        b = zin.read(n)
        if n == "AndroidManifest.xml": b = patch_manifest(b)
        elif n == "resources.arsc": b = arsc
        elif n in love_paths:
            w = png_size(b)[0]
            best = min(icons, key=lambda k: abs(k - w))
            b = icons[best]
        ni = zipfile.ZipInfo(n, date_time=info.date_time)
        ni.compress_type = info.compress_type
        ni.external_attr = info.external_attr
        zout.writestr(ni, b)
    gi = zipfile.ZipInfo("assets/game.love", date_time=(2026, 12, 3, 0, 0, 0))
    gi.compress_type = zipfile.ZIP_STORED
    zout.writestr(gi, open(game, "rb").read())
    zout.close()
    print("ok:", dst)


if __name__ == "__main__":
    main(*sys.argv[1:5])
