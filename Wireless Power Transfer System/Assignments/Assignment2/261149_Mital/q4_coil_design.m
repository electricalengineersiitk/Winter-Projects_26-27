
N = [5; 10; 20];
f = 100e3;

L = 0.6e-6 .* N.^2;
R = 0.03 .* N .* sqrt(f/100e3);
Q = 2*pi*f.*L./R;
C = 1 ./ ((2*pi*f).^2 .* L);

Q41 = table(N, L*1e6, R, Q, C*1e9, ...
    'VariableNames', {'N','L_uH','R_ohm','Q','C_nF'});

disp('Q4.1: Different number of turns at 100 kHz');
disp(Q41);

% Q4.2: Different frequencies for N = 10
N2 = 10;
f2 = [50e3; 100e3; 200e3];

L2 = 0.6e-6 * N2^2 .* ones(size(f2));
R2 = 0.03 * N2 .* sqrt(f2/100e3);
Q2 = 2*pi.*f2.*L2./R2;
C2 = 1 ./ ((2*pi.*f2).^2 .* L2);

Q42 = table(f2/1e3, L2*1e6, R2, Q2, C2*1e9, ...
    'VariableNames', {'f_kHz','L_uH','R_ohm','Q','C_nF'});

disp('Q4.2: Different frequencies for N = 10');
disp(Q42);