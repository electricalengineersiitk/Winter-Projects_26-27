f_values=[50000,100000,200000];
N=10;
fprintf('Q\t C(nf)\t f\n')
for f=f_values
    L=0.6*(1e-6)*(N^2);
    R=0.03*N*sqrt(f/(100000));
    Q=(2*3.14*f*L)/R;
    C=1/(L*(2*3.14*f)^2);
    fprintf('%.2f\t %.2f\t %d\n',[Q, (C*1e9), f]);
end