import os, sys

SOH = b"\x01"
TS = b"20261020-14:00:00"

def frame(msg, seq, sender, target, extra):
    body = b"35=" + msg + SOH + b"34=" + str(seq).encode() + SOH
    body += b"49=" + sender + SOH + b"56=" + target + SOH + b"52=" + TS + SOH
    for tag, value in extra:
        if not isinstance(value, bytes):
            value = value.encode()
        body += str(tag).encode() + b"=" + value + SOH
    prefix = b"8=FIX.4.2" + SOH + b"9=" + str(len(body)).encode() + SOH + body
    return prefix + b"10=" + b"%03d" % (sum(prefix) % 256) + SOH

def order(k, seq_c, seq_v, cl_ord):
    out = frame(b"D", seq_c, b"T001", b"INET",
        [(11, cl_ord), (21, "1"), (55, b"S%06d" % k), (54, "1"), (38, "100"), (40, "2"), (44, "10")])
    out += frame(b"8", seq_v, b"INET", b"T001", [
        (37, b"O" + cl_ord[1:]), (17, b"ACK" + cl_ord[1:]), (20, "0"), (76, "INET"), (150, "0"), (39, "0"),
        (55, b"S%06d" % k), (54, "1"), (38, "100"), (32, "0"), (31, "0"), (151, "100"), (14, "0"),
        (6, "0"), (11, cl_ord)])
    out += frame(b"8", seq_v + 1, b"INET", b"T001", [
        (37, b"O" + cl_ord[1:]), (17, b"E" + cl_ord[1:] + b"a"), (20, "0"), (76, "INET"), (150, "1"), (39, "1"),
        (55, b"S%06d" % k), (54, "1"), (38, "100"), (32, "30"), (31, "10"), (151, "70"), (14, "30"),
        (6, "10"), (11, cl_ord)])
    out += frame(b"8", seq_v + 2, b"INET", b"T001", [
        (37, b"O" + cl_ord[1:]), (17, b"E" + cl_ord[1:] + b"b"), (20, "0"), (76, "INET"), (150, "2"), (39, "2"),
        (55, b"S%06d" % k), (54, "1"), (38, "100"), (32, "70"), (31, "10"), (151, "0"), (14, "100"),
        (6, "10"), (11, cl_ord)])
    return out, seq_c + 1, seq_v + 3

def gen(path, n_orders):
    head = (frame(b"A", 1, b"T001", b"INET", [(98, "0"), (108, "30")])
          + frame(b"A", 1, b"INET", b"T001", [(98, "0"), (108, "30")]))
    seq_c, seq_v = 2, 2
    buf = bytearray(head)
    per_order = []
    # calibrate on the first 1000 orders, then write in chunks
    with open(path, "wb") as f:
        f.write(head)
        written = len(head)
        k = 0
        chunk = []
        chunk_len = 0
        for k in range(1, n_orders + 1):
            cl_ord = b"A%09d" % k
            o, seq_c, seq_v = order(k, seq_c, seq_v, cl_ord)
            chunk.append(o)
            chunk_len += len(o)
            if len(chunk) >= 20000:
                blob = b"".join(chunk)
                f.write(blob)
                written += chunk_len
                chunk, chunk_len = [], 0
        if chunk:
            blob = b"".join(chunk)
            f.write(blob)
            written += chunk_len
        tail = (frame(b"5", seq_c, b"T001", b"INET", [])
              + frame(b"5", seq_v, b"INET", b"T001", []))
        f.write(tail)
        written += len(tail)
    return written

if __name__ == "__main__":
    path, n = sys.argv[1], int(sys.argv[2])
    size = gen(path, n)
    print(f"{path}: {n} orders, {size} bytes")


