import matplotlib.pyplot as plt
import math
import numpy as np
N=10
r=0.05
mu_0=4*(math.pi)*10**-7
L=25*(10**-6)
d=np.linspace(0.05,0.30,10000)
M=(mu_0)*(math.pi)*(N**2)*(r**4)/(2*((r**2+d**2)**(3/2)))
k=M/L
plt.plot(d,k,color='Blue')
plt.xscale('log')
plt.yscale('log')
plt.xlabel('Distance d (m)')
plt.ylabel('Coupling Coefficient k')
plt.title('Coupling Coefficient vs Distance_260077')
plt.show()
slope1=(math.log((mu_0)*(math.pi)*(N**2)*(r**4)/(2*((r**2+0.2**2)**(3/2))*L))-math.log((mu_0)*(math.pi)*(N**2)*(r**4)/(2*((r**2+0.3**2)**(3/2))*L)))/(math.log(0.2)-math.log(0.3))
print('Slope of the curve between d=0.2 m and d=0.3 m is:',slope1)
slope2=(math.log((mu_0)*(math.pi)*(N**2)*(r**4)/(2*((r**2+0.05**2)**(3/2))*L))-math.log((mu_0)*(math.pi)*(N**2)*(r**4)/(2*((r**2+0.1**2)**(3/2))*L)))/(math.log(0.05)-math.log(0.1))
print('Slope of the curve between d=0.05 m and d=0.1 m is:',slope2)



