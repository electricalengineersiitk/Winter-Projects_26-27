f=100000;
N_values=[5,10,20];
fprintf(' L(µH)\t R(ohm)\t Q\t C(nf)\t N\n')
for N=N_values
L=0.6*(1e-6)*(N^2);
R=0.03*N*sqrt(f/(100000));
Q=(2*3.14*f*L)/R;
C=1/(L*(2*3.14*f)^2);
fprintf('%.2f\t %.2f\t %.2f\t %.2f\t %d\n',[(L*1e6), R, Q, (C*1e9), N]);
end