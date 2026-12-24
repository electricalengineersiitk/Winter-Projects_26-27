import matplotlib.pyplot as plt
k=[0.05,0.1,0.25,0.5,0.9]
Pload=[0.00155836178883,0.00631458067968,0.0432875633363,0.247874928916,2.66178002963]
plt.plot(k,Pload,marker='o',linestyle='-',color='y')
plt.yscale('log')
plt.xlabel('k')
plt.ylabel('Pload')
plt.title('Load Power vs. k')
plt.show()

Pin=[0.159425414277,0.166236636745,0.218696265809,0.49899172472,3.49415088604]
Efficiency=[Pload[i]/Pin[i] for i in range(len(k))]
plt.plot(k,Efficiency,marker='o',linestyle='-',color='b')
plt.xlabel('k')
plt.ylabel('Efficiency')
plt.title('Efficiency vs. k')
plt.show()
