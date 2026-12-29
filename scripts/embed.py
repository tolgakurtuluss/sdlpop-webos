import sys
data = open(sys.argv[1], 'rb').read()
name = sys.argv[2]
out = ["// made by scripts/embed.py from " + sys.argv[1].split('/')[-1], "static const unsigned char %s[] = {" % name]
for i in range(0, len(data), 16):
    out.append("  " + ", ".join("0x%02x" % b for b in data[i:i+16]) + ",")
out.append("};")
out.append("static const unsigned int %s_len = %d;" % (name, len(data)))
open(sys.argv[3], 'w').write("\n".join(out) + "\n")
