function Gain = dpa_gain(phi, tau, f, sin_theta)
phi = phi(:); % phase of each antenna
tau = tau(:); %delay of each antenna
n = (0:(numel(phi)-1)).'; %Antennas 
%delayed phase array gain is calculated using Equation 13
phase_delay = exp(phi*1j + 2*1j*pi*tau*f(:).'); % phase delay for each possible frequency
Geo_shift = exp(-1j*pi*n*sin_theta(:).'); %Shift caused by geometry for each direction it could take
Gain = (phase_delay.') * Geo_shift; %Gain for every frequency and and direction by adding up all antennas for each
end 