import math
import matplotlib.pyplot as plt

N = 10
r = 0.05
mu0 = 4 * math.pi * 1e-7  #the values have been calculated with the help of AI
L = 25e-6

d_cm_list = [] #d_cm is a list of distances in cm
k_list = [] #k_list is the list of values of k calculated with different values of M


#converting distances to standard scale
for d_cm in range(5, 31):
  d = d_cm / 100.0

  # Calculate M
  numerator = mu0 * math.pi * (N**2) * (r**4)
  denominator = 2 * ((r**2 + d**2) ** 1.5)
  M = numerator / denominator

  # Calculate k
  k = M / L


  d_cm_list.append(d_cm)
  k_list.append(k)


k_20 = k_list[15]
k_30 = k_list[25]

slope = (math.log10(k_30) - math.log10(k_20)) / (
    math.log10(30) - math.log10(20)
)
print("Slope between 20 cm and 30 cm:", round(slope, 2))


plt.loglog(d_cm_list, k_list, marker="o")
plt.xlabel("Distance d (cm)")
plt.ylabel("Coupling coefficient k")
plt.title("Coupling Coefficient k vs Distance d (Log-Log)")
plt.grid(True)
plt.show()
