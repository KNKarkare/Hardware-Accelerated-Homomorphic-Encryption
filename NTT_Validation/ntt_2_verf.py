import random

# Modulus
q = 7681

# Twiddle factors (match your RTL)
phi1 = 1925
phi2 = 3383
phi3 = 6468

# Inverse twiddles
phim1 = 1213
phim2 = 4298
phim3 = 5756

# Inverse of N=4 modulo q
inv4 = 5761


# -------- Modular arithmetic --------
def modadd(a, b):
    return (a + b) % q

def modsub(a, b):
    return (a - b) % q

def modmul(a, b):
    return (a * b) % q


# -------- 4-point NTT (matches your ntt4point) --------
def ntt4(in0, in1, in2, in3):

    # Stage 1 (CT butterflies)
    t0 = modadd(in0, modmul(in2, phi2))
    t2 = modsub(in0, modmul(in2, phi2))

    t1 = modadd(in1, modmul(in3, phi2))
    t3 = modsub(in1, modmul(in3, phi2))

    # Stage 2
    y0 = modadd(t0, modmul(t1, phi1))
    y1 = modsub(t0, modmul(t1, phi1))

    y2 = modadd(t2, modmul(t3, phi3))
    y3 = modsub(t2, modmul(t3, phi3))

    # Reorder (same as your RTL)
    out0 = y0
    out1 = y2
    out2 = y1
    out3 = y3

    return (out0, out1, out2, out3)


# -------- 4-point INTT (matches your intt4point) --------
def intt4(in0, in1, in2, in3):

    # Stage 1 (GS butterflies)
    t0 = modadd(in0, in2)
    t1 = modmul(modsub(in0, in2), phim1)

    t2 = modadd(in1, in3)
    t3 = modmul(modsub(in1, in3), phim3)

    # Stage 2
    y0 = modadd(t0, t2)
    y2 = modmul(modsub(t0, t2), phim2)

    y1 = modadd(t1, t3)
    y3 = modmul(modsub(t1, t3), phim2)

    # Final scaling by inv4
    out0 = modmul(y0, inv4)
    out1 = modmul(y1, inv4)
    out2 = modmul(y2, inv4)
    out3 = modmul(y3, inv4)

    return (out0, out1, out2, out3)


# -------- Verification --------
def run_random_tests(num_tests=1000):
    for i in range(num_tests):
        x = tuple(random.randint(0, q - 1) for _ in range(4))

        n = ntt4(*x)
        r = intt4(*n)

        if r != x:
            print("FAIL at test", i)
            print("Input :", x)
            print("NTT   :", n)
            print("INTT  :", r)
            return

    print("ALL PASS ✔")


# -------- Manual test (compare with waveform) --------
def manual_test():
    x = (6633, 5474, 5332, 919)  # <-- replace with your waveform sample

    n = ntt4(*x)
    r = intt4(*n)

    print("Input :", x)
    print("NTT   :", n)
    print("INTT  :", r)


# -------- Run --------
if __name__ == "__main__":
    run_random_tests(1000)
    manual_test()
