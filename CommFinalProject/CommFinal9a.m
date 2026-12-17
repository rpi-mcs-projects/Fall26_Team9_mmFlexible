clear; close all;
% Reproduction of Fig 9a while testing  the robustness when the user angle is slightly wrong

%Variables
N = 8; % antennas 
B = 400e6; % bandwidth in Hz
f = linspace(-B/2,B/2,401); %Baseband frequencies -200 MHz to 200 Mhz
S = 720; % number of angle sample 
sin_theta = -1 + 2*(0:(S-1))/S; % angle axis sampled at 720 points from sin(theta) = [-1,1] (20 samples per
% beamwidth) 
num_user_dir = 1:8; %Number of user directions that will be tested
n = (0:(N-1)).'; %antenna num from 0 to N-1
trials = 100; % sets of angles per each user
min_sep = 12; %Min angle between users in degrees
max_angle = 90; %user must be within -max_angle to +max_angle degrees 
rng(1); %Fixed seed for repeatability in with and without error runs. Seed can be changed
use_error =false; % Whether error will be used in sim. Set to false for just Fig. 9a and true to include robustness test
min_error = 1; % At least one degree of error
max_error = 5; % At most 5 degrees of error
% Stores gain values for each trial and user dir
gain_dpa = zeros(length(num_user_dir),trials); 
gain_split = zeros(length(num_user_dir),trials);
gain_oracle = zeros(length(num_user_dir),trials);

%Loop to go through each user direction
for x = num_user_dir
    %Loop to go through each trial
    for t = 1:trials
        %Remove  degrees needed for sep gaps
        left = 2*max_angle - min_sep*(x-1);
        %Place people randomly within the remaining space
        %Generate random number and stretch into available space
        %Add gaps back in to ensure sep
        %Subtract max_angle to shift range from 0 to 2*max_angle to
        %-max_angle to max_angle
        user_angles = sort(rand(1,x)*left) + min_sep*(0:x-1) - max_angle;
        %Convert directions to function of sin
        user_sin = sind(user_angles);
        %Random amount of error
        error_size = min_error + (max_error - min_error)*rand(1,x);
        %Add in error and convert directions to functions of sin
        est_sin = sind(user_angles + use_error*error_size);

        % Assume equal bandwidth shares
        alpha = ones(1,x)/x;

        %DPA
        des_map = desired_fs_response_map(est_sin, alpha, f, sin_theta, B);
        [phi, tau] = fsda_delay_phase(des_map, f, sin_theta, N);
        %/N for equal transmit power among all three methods 
        g_dpa = abs(dpa_gain(phi, tau,f, user_sin)).^2 / N; %Gain at each user angle for every f 
        
        
        user_dpa = zeros(1,x); % gain per user in their own band 
        for i = 1:x
            %Finding possible antenna direction closest to user direction
            [~ ,user_col] = min(abs(sin_theta -est_sin(i)));
            %Only want the user allocated band 
            in_band = des_map(:,user_col) == 1;
            user_dpa(i) = 10*log10(mean(g_dpa(in_band,i))); % average user gain over their allocated band
        end 
        gain_dpa(x,t) = mean(user_dpa); % Average gain for all users 

        %Split
        %Each antenna helps form every user's beam
        %Add up each antenna's weights for all user beams 
        weights = sum(exp(1j*n*pi*est_sin),2);
        %Must be equal power in each method
        weights = weights / norm(weights);
        %Gain at each user angle
        %Account for geo phase shift of each antenna 
        g_split = abs(exp(-1j*pi*n*user_sin).' * weights).^2;
        %Convert to dB and average over all users 
        gain_split(x,t) = mean(10*log10(g_split));

        %Oracle 
        % For every f in a user's band the signals from all antennas arrive
        % such that they are perfectly line up and all add together giving
        % power N
        %Convert to dB
        gain_oracle (x,t) = 10*log10(N);
    end
end 

%Array gain to average SNR (dB)
%Estimated from Fig 9a in the paper using WebPlotDigitizer 
snr_1user = 25.6; % in dB
%SNR = transmit power + array gain + antenna element gain - path loss -
%noise power 
%Same hardware, same distance only array gain is different for all three
% C = transmit power + element gain - path loss - noise power 
%SNR = array gain + C
%Find C using the one user case
% C = SNR - array gain = SNR - 10log10(N)
C = snr_1user - 10*log10(N);
%Find average SNR for each case and at each number of users  
snr_dpa = gain_dpa + C;
snr_split = gain_split+C;
snr_oracle = gain_oracle + C;

%Plot 
figure('Name','Fig. 9(a)');
errorbar(num_user_dir, mean(snr_dpa,2),std(snr_dpa,0,2),'k','LineStyle','none','LineWidth',1);
hold on;
p1 = plot(num_user_dir, mean(snr_dpa,2),'-','LineWidth',2);
errorbar(num_user_dir, mean(snr_split,2),std(snr_split,0,2),'k','LineStyle','none','LineWidth',1);
p2 = plot(num_user_dir, mean(snr_split,2),'--','LineWidth',2);
errorbar(num_user_dir, mean(snr_oracle,2),std(snr_oracle,0,2),'k','LineStyle','none','LineWidth',1);
p3 = plot(num_user_dir, mean(snr_oracle,2),'-.','LineWidth',2);
grid on;
xlabel('Number of user directions');
ylabel('Average SNR (dB)');
if use_error 
    title('mmFlexible robustness to user angle error');
else 
    title('Fig. 9(a): Performance of mmFlexible, split antennas, and oracle with a scaling number of users');
end
legend([p1 p2 p3],'mmFlexible','split antennas','oracle');
set(gca, 'FontSize', 14);

%Compare Fig. 9a values with paper (paper values were found using
%WebPlotDigitizer) 
if ~use_error 
    paper_dpa = [25.7 25.1 24.5 23.9 23.5 23.2 22.9 22.7];
    paper_split = [25.7 21.6 19.6 19.0 18.2 17.6 17.7 16.6];
    paper_oracle = [25.7 25.6 25.6 25.6 25.6 25.6 25.6 25.6];

    %Paper plots
    p4 = plot(num_user_dir, paper_dpa, 'o','LineWidth',1.5);
    p5 = plot(num_user_dir, paper_split, 's','LineWidth',1.5);
    p6 = plot(num_user_dir, paper_oracle, '^','LineWidth',1.5);
    legend([p1 p2 p3 p4 p5 p6],'mmFlexible','split antennas','oracle','paper: mmFlexible','paper: split antennas','paper: oracle');

    %Diff in SNR for each number of users
    snr_dpa_diff = mean(snr_dpa,2).' - paper_dpa;
    snr_split_diff = mean(snr_split,2).' - paper_split;
    snr_oracle_diff = mean(snr_oracle,2).' - paper_oracle;

    %Checking paper claims at 8 users
    %mmFlexible is less than 2.5 dB below the oracle
    %Calc avg rep diff
    oracle_diff_rep = mean(snr_oracle(8,:))- mean(snr_dpa(8,:));
    %Calc  paper diff 
    oracle_diff_paper = paper_oracle(8)- paper_dpa(8);

    %mmFlexible is more than 6 dB above split antennas
    %Calc avg rep diff
    split_diff_rep = mean(snr_dpa(8,:))- mean(snr_split(8,:));

    %Calc  paper diff
    split_diff_paper = paper_dpa(8)- paper_split(8);

    %Output
    fprintf('Rep - paper for mmFlexible (dB): %s\n',mat2str(round(snr_dpa_diff,2)));
    fprintf('Rep - paper for split (dB): %s\n',mat2str(round(snr_split_diff,2)));
    fprintf('Rep - paper for oracle (dB): %s\n',mat2str(round(snr_oracle_diff,2)));
    fprintf('Oracle - mmFlexible at 8 users = %.2f dB (paper diff %.2f)\n',oracle_diff_rep,oracle_diff_paper);
    fprintf('mmFlexible - split at 8 users = %.2f dB (paper diff %.2f)\n',split_diff_rep,split_diff_paper);
end 


%Output data
disp(mean(snr_dpa,2).'); % average snr for 1 to 8 users 

