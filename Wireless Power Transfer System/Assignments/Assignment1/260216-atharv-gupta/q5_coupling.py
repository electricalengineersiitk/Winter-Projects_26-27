import matplotlib.pyplot as plt
import numpy as np

d = np.linspace(5e-2, 30e-2, 250)
N = 10
r = 5e-2
L = 25e-6
mu0 = 4*np.pi*1e-7
M = (mu0*np.pi*(N**2)*(r**4))/(2*(((r**2)+(d**2))**(1.5)))
k = M/L
plt.plot(d, k)
plt.xlabel('distance d between coils (m)')
plt.ylabel('coupling coefficient k')
plt.title('k vs d (260216)')
plt.xscale('log')
plt.yscale('log')
plt.show()
