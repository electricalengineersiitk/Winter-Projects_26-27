N=10;
r=0.05;
mu0 = 4*3.14*1e-7;
l1=25*1e-6;
l2=25*1e-6;
d=linspace(0.05,0.30,100);
M=(mu0*3.14*N^2*r^4)./(2*(r^2 + d.^2).^(3/2));
k = M./(sqrt(l1*l2));
loglog(d,k,'o-');
xlabel("distance");
ylabel("coupling coffecient");
title("Coupling coefiicient vs distance");
ax = gca;
ax.XScale
ax.YScale