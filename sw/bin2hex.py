import sys


def main():
    if len(sys.argv) != 3:
        sys.exit("usage: bin2hex.py <input.bin> <output.hex>")
    src, dst = sys.argv[1], sys.argv[2]
    with open(src, "rb") as f:
        data = f.read()
    if len(data) % 4:
        data += b"\x00" * (4 - len(data) % 4)
    with open(dst, "w") as f:
        for i in range(0, len(data), 4):
            word = (data[i]
                    | (data[i + 1] << 8)
                    | (data[i + 2] << 16)
                    | (data[i + 3] << 24))
            f.write("%08x\n" % word)


if __name__ == "__main__":
    main()
