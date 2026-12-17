%Compares reproduction with paper based on the same inputs and compares
%delays

function compare_with(name, angles, bw_fraction, N, B)


%Paper code (angles in deg)
addpath('paper_lib_fsda');
param = get_fsda_param(N,B);
G_des = get_desired_freq_space_image(param, angles, bw_fraction);
[w_FSDA_paper, tau_FSDA_paper] = fs2da(param,G_des);
[~, tau_Math_paper] = fs2da_maths(param,angles,bw_fraction);

%Reproduction (angles in sin(theta))
f = linspace(-B/2,B/2,401); %Baseband frequencies -200 MHz to 200 Mhz
S = 720; % number of angle sample 
sin_theta = -1 + 2*(0:(S-1))/S; % angle axis sampled at 720 points from sin(theta) = [-1,1] (20 samples per
% beamwidth) 

%Convert angles to function of sin
user_sin = sind(angles);

%Find desired map
des_map = desired_fs_response_map(user_sin, bw_fraction, f, sin_theta, B);

%Find FSDA delays and phases 
[phi_FSDA_rep, tau_FSDA_rep] = fsda_delay_phase(des_map,f,sin_theta,N);

%Find math (closed form) delays and phases 
[~, tau_Math_rep] = closed_form_delay_phase(user_sin, bw_fraction, N, B);

%Finding largest delay diff over all antennas in ns
max_delay_diff_FSDA = max(abs(tau_FSDA_paper(:) - tau_FSDA_rep))*1e9;
max_delay_diff_Math = max(abs(tau_Math_paper(:) - tau_Math_rep))*1e9;

%Output
fprintf('%s:\n Math max diff = %.3f ns\n FSDA max diff = %.3f ns\n',name,max_delay_diff_Math,max_delay_diff_FSDA);

%Find diff in ns for every delay
delay_diff = abs(tau_FSDA_paper(:) - tau_FSDA_rep)*1e9;
%Find antennas with FSDA diff > 0.2 ns
ant_with_diff = find(delay_diff > 0.2).'-1;
%Output
fprintf('antennas with FSDA diff > 0.2 ns: %s\n',mat2str(ant_with_diff));

%Compare each user avg in-band gain of rep vs paper for FSDA
gain_rep = abs(dpa_gain(phi_FSDA_rep,tau_FSDA_rep,f, user_sin)).^2;
gain_paper = abs(dpa_gain(angle(w_FSDA_paper(:)), tau_FSDA_paper(:), f, user_sin)).^2;

%Average
for i = 1:length(user_sin)
    %Finding possible antenna direction closest to user direction
    [~ ,user_col] = min(abs(sin_theta -user_sin(i)));
    %Only want the user allocated band 
    in_band = des_map(:,user_col) == 1;
     % average user gain over their allocated band
    g_paper = 10*log10(mean(gain_paper(in_band,i)));
    g_rep = 10*log10(mean(gain_rep(in_band,i)));

    %Output 
    fprintf('User %d gain:\n rep %.2fdB\n paper %.2fdB\n',i,g_rep, g_paper);
end 
    
    


end 