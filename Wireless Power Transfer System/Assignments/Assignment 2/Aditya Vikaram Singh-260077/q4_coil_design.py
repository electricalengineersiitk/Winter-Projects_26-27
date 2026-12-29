import math
N=[5,10,20]
L=[]
R=[]
Q=[]
for i in N:
    a=0.6*(10**(-6))*(i**2)
    L.append(a)

f=100000
for i in N:
    b=0.03*i*math.sqrt(f/100000)
    R.append(b)

for i in range(0,len(L)):
    c=2*(math.pi)*f*L[i]/R[i]
    Q.append(c)
print(f"N        L                  R               Q")
for i in range (0,len(R)):
    print(f"{N[i]}  {L[i]}  {R[i]}  {Q[i]}")


F=[50000,100000,200000]
C=[]
for i in F:
    d=1/(4*((math.pi)**2)*(i**2)*L[1])
    C.append(d)

print(f"For N=10, Q={Q[1]}")
print(f" Table Of f vs C:")
for i in range (0,len(F)):
    print(f"{F[i]}      {C[i]}")
