#!/usr/bin/env python3
"""Synthetic track data mimicking Speed Demon II specs (real specs public 27 Jan 2027)."""
import random, os, sys
random.seed(42)
out = os.path.join(os.path.dirname(__file__), "data"); os.makedirs(out, exist_ok=True)
n = int(sys.argv[1]) if len(sys.argv) > 1 else 1  # scale divisor

# Ingest: 310k log lines
eps = [f"/api/v1/{x}" for x in ["users","orders","search","login","items","pay","feed","media"]]
with open(f"{out}/ingest.log","w") as f:
    for i in range(310000//n):
        h = random.randint(0,23); ep = random.choice(eps)
        st = random.choice([200]*85+[404]*8+[500]*4+[503]*3)
        lat = int(random.lognormvariate(4.5,0.8))
        f.write(f"2027-01-29T{h:02d}:{random.randint(0,59):02d}:{random.randint(0,59):02d}Z GET {ep} {st} {lat}\n")

# Index: 25k docs + 5k queries
vocab = [f"w{i}" for i in range(2000)]
with open(f"{out}/docs.txt","w") as f:
    for d in range(25000//n):
        f.write(" ".join(random.choices(vocab,k=40))+"\n")
with open(f"{out}/queries.txt","w") as f:
    for q in range(5000//n):
        k = random.randint(1,3)
        f.write(" ".join(random.choices(vocab,k=k))+"\n")

# Join: hostile CSV 332k records -> 200k regions
with open(f"{out}/regions.csv","w") as f:
    f.write("id,name\n")
    for i in range(200000//n): f.write(f"{i},region-{i}\n")
with open(f"{out}/records.csv","wb") as f:
    f.write(b"\xef\xbb\xbfid,region_id,note\r\n")
    for i in range(332000//n):
        note = random.choice(['plain','"with, comma"','"multi\nline"','x'])
        f.write(f"{i},{random.randint(0,200000//n-1)},{note}\r\n".encode())

# Traverse: 174k nodes 500k edges, 200 queries
N=174051//n; E=500000//n
with open(f"{out}/graph.txt","w") as f:
    for _ in range(E):
        f.write(f"{random.randint(0,N-1)} {random.randint(0,N-1)} {random.randint(1,100)}\n")
with open(f"{out}/paths.txt","w") as f:
    for _ in range(200): f.write(f"{random.randint(0,N-1)} {random.randint(0,N-1)}\n")
print("data written to", out)
