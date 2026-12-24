% Q5: Coupling versus distance
% Roll No: 261149

clc;
clear;
close all;


N = 10;
r = 0.05;
mu0 = 4*pi*1e-7;
L1 = 25e-6;
L2 = 25e-6;


d = linspace(0.05, 0.30, 100);


M = (mu0*pi*N^2*r^4) ./ (2*(r^2 + d.^2).^(3/2));


k = M ./ sqrt(L1*L2);


figure;
loglog(d, k, 'LineWidth', 2);
grid on;

xlabel('Distance, d (m)');
ylabel('Coupling coefficient, k');
title('Coupling vs Distance - Roll No. 261149');


d1 = 0.20;
d2 = 0.30;

k1 = (mu0*pi*N^2*r^4)/(2*(r^2+d1^2)^(3/2)*sqrt(L1*L2));
k2 = (mu0*pi*N^2*r^4)/(2*(r^2+d2^2)^(3/2)*sqrt(L1*L2));

slope = (log10(k2)-log10(k1))/(log10(d2)-log10(d1));

disp(slope);