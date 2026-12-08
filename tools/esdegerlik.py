"""Picture equivalence: shipped libmpv vs candidate libmpv.

Every clip is decoded through both DLLs, software decode (hwdec=no), every
frame written by vo=image as PNG. A frame's fingerprint is the SHA-256 of
its IHDR plus the decompressed IDAT stream, so it compares pixels and is
blind to PNG container details. Each DLL runs twice: plain, and with
vd-lavc-o=export_side_data=venc_params (the only switch the QP meter uses).
All four fingerprint lists must be identical, frame for frame.

The candidate must also report decoder-qp* with the switch on, and must
report it unavailable with the switch off. The shipped DLL must not know
the property at all.

Usage:
  python -I esdegerlik.py SHIPPED.dll CANDIDATE.dll CLIPDIR
  python -I esdegerlik.py run DLL CLIP OUTDIR VENC   (one decode, JSON out)
"""
import ctypes
import glob
import hashlib
import json
import os
import struct
import subprocess
import sys
import tempfile
import time
import zlib


class MpvEvent(ctypes.Structure):
    _fields_ = [("event_id", ctypes.c_int), ("error", ctypes.c_int),
                ("reply_userdata", ctypes.c_uint64), ("data", ctypes.c_void_p)]


def png_pixels_sha(path):
    with open(path, "rb") as f:
        data = f.read()
    assert data[:8] == b"\x89PNG\r\n\x1a\n", path
    pos, ihdr, idat = 8, b"", []
    while pos < len(data):
        n, typ = struct.unpack(">I4s", data[pos:pos + 8])
        body = data[pos + 8:pos + 8 + n]
        if typ == b"IHDR":
            ihdr = body
        elif typ == b"IDAT":
            idat.append(body)
        pos += 12 + n
    h = hashlib.sha256(ihdr)
    h.update(zlib.decompress(b"".join(idat)))
    return h.hexdigest()


def run_one(dll, clip, outdir, venc):
    os.add_dll_directory(os.path.dirname(os.path.abspath(dll)))
    lib = ctypes.CDLL(os.path.abspath(dll))
    lib.mpv_create.restype = ctypes.c_void_p
    lib.mpv_set_option_string.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_char_p]
    lib.mpv_initialize.argtypes = [ctypes.c_void_p]
    lib.mpv_command.argtypes = [ctypes.c_void_p, ctypes.POINTER(ctypes.c_char_p)]
    lib.mpv_wait_event.argtypes = [ctypes.c_void_p, ctypes.c_double]
    lib.mpv_wait_event.restype = ctypes.POINTER(MpvEvent)
    lib.mpv_get_property_string.argtypes = [ctypes.c_void_p, ctypes.c_char_p]
    lib.mpv_get_property_string.restype = ctypes.c_void_p
    lib.mpv_free.argtypes = [ctypes.c_void_p]
    lib.mpv_terminate_destroy.argtypes = [ctypes.c_void_p]

    h = lib.mpv_create()
    opts = {
        "config": "no", "terminal": "no", "audio": "no", "sub": "no",
        "hwdec": "no", "vo": "image", "vo-image-format": "png",
        "vo-image-png-compression": "1", "vo-image-outdir": outdir,
        "untimed": "yes", "framedrop": "no", "keep-open": "yes",
        "video-sync": "audio", "vd-lavc-threads": "1",
    }
    if venc:
        opts["vd-lavc-o"] = "export_side_data=venc_params"
    for k, v in opts.items():
        assert lib.mpv_set_option_string(h, k.encode(), v.encode()) >= 0, k
    assert lib.mpv_initialize(h) >= 0

    def prop(name):
        p = lib.mpv_get_property_string(h, name.encode())
        if not p:
            return None
        s = ctypes.cast(p, ctypes.c_char_p).value.decode()
        lib.mpv_free(p)
        return s

    def cmd(*args):
        arr = (ctypes.c_char_p * (len(args) + 1))(*[a.encode() for a in args], None)
        return lib.mpv_command(h, arr)

    cmd("loadfile", clip)
    names = prop("property-list") or ""
    known = "decoder-qp" in names.split(",")
    samples = []
    t0 = time.time()
    while time.time() - t0 < 600:
        lib.mpv_wait_event(h, 0.2)
        q = prop("decoder-qp") if known else None
        if q is not None:
            samples.append(float(q))
        if prop("eof-reached") == "yes":
            break
    res = {
        "known": known,
        "qp_last": prop("decoder-qp") if known else None,
        "qp_sum": prop("decoder-qp-sum") if known else None,
        "qp_frames": prop("decoder-qp-frames") if known else None,
        "qp_samples": samples[:5] + samples[-5:],
    }
    cmd("quit")
    lib.mpv_terminate_destroy(h)
    files = sorted(glob.glob(os.path.join(outdir, "*.png")))
    res["frames"] = [png_pixels_sha(f) for f in files]
    print(json.dumps(res))


def main(shipped, cand, clipdir):
    clips = sorted(glob.glob(os.path.join(clipdir, "*")))
    assert clips, "no clips"
    lines, ok = [], True
    for clip in clips:
        runs = {}
        for tag, dll in (("shipped", shipped), ("cand", cand)):
            for venc in (0, 1):
                out = tempfile.mkdtemp(prefix="frames_")
                r = subprocess.run([sys.executable, "-I", os.path.abspath(__file__),
                                    "run", dll, clip, out, str(venc)],
                                   capture_output=True, text=True, timeout=900)
                if r.returncode != 0:
                    print(r.stdout, r.stderr)
                    raise SystemExit("decode failed: %s %s venc=%d" % (tag, clip, venc))
                runs[(tag, venc)] = json.loads(r.stdout.strip().splitlines()[-1])
        ref = runs[("shipped", 0)]["frames"]
        name = os.path.basename(clip)
        same = all(v["frames"] == ref for v in runs.values()) and len(ref) > 0
        ok &= same
        lines.append("%s frames=%d identical_all_4=%s first=%s last=%s" % (
            name, len(ref), same, ref[0][:16] if ref else "-", ref[-1][:16] if ref else "-"))
        for key, v in runs.items():
            lines.append("  %s venc=%d frames=%d qp_known=%s qp_last=%s qp_sum=%s qp_frames=%s samples=%s" % (
                key[0], key[1], len(v["frames"]), v["known"], v["qp_last"],
                v["qp_sum"], v["qp_frames"], v["qp_samples"]))
        # the shipped DLL must not know the property, the candidate must
        ok &= not runs[("shipped", 0)]["known"] and not runs[("shipped", 1)]["known"]
        ok &= runs[("cand", 0)]["known"] and runs[("cand", 0)]["qp_frames"] is None
        if name.startswith("h264"):
            ok &= runs[("cand", 1)]["qp_frames"] not in (None, "0")
    for tag, dll in (("shipped", shipped), ("cand", cand)):
        with open(dll, "rb") as f:
            lines.append("%s %s sha256=%s" % (tag, dll, hashlib.sha256(f.read()).hexdigest()))
    lines.append("RESULT " + ("PASS" if ok else "FAIL"))
    text = "\n".join(lines)
    print(text)
    with open("esdegerlik_sonuc.txt", "w") as f:
        f.write(text + "\n")
    raise SystemExit(0 if ok else 1)


if __name__ == "__main__":
    if sys.argv[1] == "run":
        run_one(sys.argv[2], sys.argv[3], sys.argv[4], sys.argv[5] == "1")
    else:
        main(sys.argv[1], sys.argv[2], sys.argv[3])
