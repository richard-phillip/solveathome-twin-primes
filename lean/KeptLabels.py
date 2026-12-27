"""Exact finite launch checks at a registered deletion seam.
Python 3.11+ stdlib. A single physical source and the internal turn.
The final inactive sample is a replay comparator and is never an input
to the computation of the physical rotor bit.
"""
from fractions import Fraction as Q
from math import gcd, prod, factorial, comb, isqrt
from hashlib import sha256

def digest(number):
    assert number >= 0
    raw = number.to_bytes(max(1,(number.bit_length()+7)//8), "big")
    return sha256(raw).hexdigest()

def pulse(n):
    # independent unary calibration at the physical label
    return n >= 2 and all(n % i for i in range(2, isqrt(n)+1))

def rational_tag(x):
    if x.numerator.bit_length() + x.denominator.bit_length() < 155:
        return str(x)
    return [digest(x.numerator),digest(x.denominator)]


def turn(word):
    return word[2:]

def pair_at(f,n):
    return f[n]*f[n+2]

def retained(f,h):
    return tuple(b if n<=h else b*(1-f[n+2]) for n,b in enumerate(f[:-2]))

def carried(f,r,j,k):
    M=1<<k
    hop,residue=divmod(r+2,M)
    n=r+M*j
    y=residue+M*(j+hop)
    assert y==n+2
    return (r,j,hop,residue,j+hop,n,y,f[n]*f[y])

def primitive(f,k):
    M=1<<k
    W=2*M
    A,den,origin=0,1,1
    label=[]
    for n in range(W):
        q=n+2
        origin *= n+1
        j,r=divmod(n,M)
        hop,x=divmod(r+2,M)
        assert x+M*(j+hop)==q
        item=origin*f[n]*(j+hop)
        A=A*q+den*item
        den*=q
        if item % q:
            assert q >= M and item % q == (-(j+hop)) % q
            label.append(q)
    phase=Q(A%den,den)
    expected0 = -sum((Q(q//M,q) for q in label),Q(0))
    assert phase==expected0%1
    D=prod(label)
    assert den==factorial(W+1)
    assert phase.denominator==D
    assert (D==1)==(phase==0)
    assert (W+1)*comb(W,M)%D==0
    return phase,label

def run():
    step=4
    widths=range(7,14)
    P=tuple(map(int,map(pulse,range(2**14+7))))
    Hs=(2048,2080,2110,2111,2112,2113,4095,8193)
    controls={h:retained(P,h) for h in Hs}
    q=2111
    assert P[q]*P[q+2] and not P[q+4]
    assert q%2**5==31 and (q+2)%2**5==1
    print("physical cut with seam",q-1,q,q+2)
    for h in Hs:
        g=controls[h]
        assert g[:h+1]==P[:h+1]
        assert all(g[n]*g[n+2]==g[n]*P[n+2]==int(n<=h)*pair_at(P,n)
                   for n in range(len(g)-2))
        assert any(g[n] for n in range(h+1,len(g)))
        if h in (q-1,q):
            for k in [3,4,5,6,11]:
                j,r=divmod(q,1<<k)
                reading=carried(g,r,j,k)
                assert reading[-1]==int(q<=h)
                assert reading[6]==q+2
                print('carry',h,k,*reading)
    assert carried(P,31,65,5)[-1] and P[31+32*65]*P[1+32*65]
    # A dropped carry at 2111 aliases a live 2081 on the 32-clock.
    # At the next test origin it fails the bit as well as the address.
    assert carried(P,31,80,5)[-1] and not P[31+32*80]*P[1+32*80]
    assert carried(P,63,32,6)[-1] and not P[63+64*32]*P[1+64*32]
    # The turned endpoint of the control must be its own physical row.
    baselines={k:(primitive(P,k),primitive(turn(P),k)) for k in widths}
    for k,(low,high) in baselines.items():
        assert high[1]==[t for t in range(1<<k,(2<<k)+2) if P[t]]
        assert low[1]==[t for t in high[1] if P[t-2]]
        assert (257 in high[1])==(k in (7,8))
        assert 257 not in low[1]
    S=1
    budgets=[]
    for i,k in enumerate(widths):
        M=1<<k
        S*=comb(2*M,M)
        prefix=(2*M+1)*S
        assert 2**(i+1)*prefix <= step**(2*M)
        budgets.append(step**(2*M)*prefix)
        for old in range(7,k+1):
            for price in baselines[old]:
                assert prefix%price[0].denominator==0
    print('launches',list(widths),'control_count',len(Hs))
    for h,g in controls.items():
        x,y,xx,yy=Q(0),Q(0),Q(0),Q(0)
        first=None
        affordable=[]
        for i,k in enumerate(widths):
            W=2<<k
            native_m,native_u=baselines[k]
            m,ml=primitive(g,k)
            u,ul=primitive(turn(g),k)
            assert ul==[l for l in native_u[1] if g[l]]
            assert ml==[l for l in native_m[1] if l-2<=h]
            assert set(native_u[1])-set(ul)=={n for n in range(1<<k,W+2) if n>h and pair_at(P,n)}
            if h==q-1 and k==11:assert q not in ul and q in native_u[1]
            if h==q and k==11:assert q in ul and q in native_u[1]
            if u!=native_u[0] and first is None:first=i
            x+=native_u[0]/step**W
            xx+=u/step**W
            y+=native_m[0]/step**W
            yy+=m/step**W
            Snext=budgets[i]
            for v in (x,xx,y,yy):assert Snext%v.denominator==0
            if W+1<=h:assert x==xx and y==yy
            if W//2>h+2:assert m==0
            missing=abs(x-xx)
            error=Q(2,step**(2*W))
            # Bound signed displacement after allowing any continuation.
            if u!=native_u[0] and i>=4:
                assert missing-error >= Q(1,2*Snext)
                assert missing-error > error
                affordable.append(W+2)
        assert 0<yy and 0<xx
        if h==q-1:
            assert first==4 and min(affordable)==4098
            assert abs(x-xx)+Q(2,step**(2**15))<=Q(2,step**4096)
        print('history',h,'first_changed',first,'price_bits',yy.denominator.bit_length(),
              'unary_prefix_sha',*rational_tag(xx),'certified_boundaries',affordable)
    print("registered finite fixtures passed, mixed recurrence open")

if __name__=="__main__":
    run()
