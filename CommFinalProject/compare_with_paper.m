%Compare reproduction of Fig. 13-15 delays against released code from paper
clear; 
close all;


% Shared variables
N = 32; %Number of antennas 
B = 400e6; %Bandwidth in Hz

%Fig. 13
compare_with('Fig. 13',[-35 35 0], [0.2 0.4 0.4], N, B);

%Fig. 14
compare_with('Fig. 14', [-40 -5 10 -25 40], [0.2 0.15 0.3 0.15 0.2], N, B);

%Fig. 15
compare_with('Fig. 15', -40:12:32, ones(1,7)/7, N, B);
