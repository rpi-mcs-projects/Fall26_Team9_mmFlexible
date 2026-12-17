clear; close all;

%Reproduction and verification of Fig 13-15 of mmFlexible 

% Shared variables
N = 32; %Number of antennas 
B = 400e6; %Bandwidth in Hz
f = linspace(-B/2,B/2,401); %Baseband frequencies -200 MHz to 200 Mhz
S = 720; % number of angle sample 
sin_theta = -1 + 2*(0:(S-1))/S; % angle axis sampled at 720 points from sin(theta) = [-1,1] (20 samples per
% beamwidth) 

%Values for alpha and user_sin were approximated using WebPlotDigitizer 
%Fig. 13:Generalized 3-beam case: Comparing the Frequency-Space (F-S) beamforming response of FSDA algorithm and Maths.
mapping('Fig. 13: 3-beam',sind([-35 35 0]),[0.2 0.4 0.4],N,B,f,sin_theta);
%Fig. 14:Generalized 5-beam case: Comparing the Frequency-Space (F-S) beamforming response of FSDA algorithm and Maths.
mapping('Fig. 14: 5-beam',sind([-40 -5 10 -25 40]),[0.2 0.15 0.3 0.15 0.2],N,B,f,sin_theta);
%Fig. 15:Uniform 7-beam case: Comparing the Frequency-Space (F-S) beamforming response of FSDA algorithm and Maths.
mapping('Fig. 15: 7-beam',sind(-40:12:32),(ones(1,7)/7),N,B,f,sin_theta);

