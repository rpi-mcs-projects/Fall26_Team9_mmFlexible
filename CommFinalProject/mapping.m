%Creates a heat map for any of the Fig 13-15 cases
function mapping(name,user_sin,alpha, N, B, f, s)
%Find desired map
des_map = desired_fs_response_map(user_sin, alpha, f, s, B);

%Find FSDA delays and phases 
[phi_FSDA, tau_FSDA] = fsda_delay_phase(des_map,f,s,N);

%Find math (closed form) delays and phases 
[phi_math, tau_math] = closed_form_delay_phase(user_sin, alpha, N, B);

%Find antenna gains for math and FSDA in dB
gains_FSDA = 20*log10(abs(dpa_gain(phi_FSDA, tau_FSDA, f,s)));
gains_math = 20*log10(abs(dpa_gain(phi_math, tau_math, f,s)));

%Phases from -pi to pi
phi_FSDA_plot = angle(exp(1j*phi_FSDA)); 
phi_math_plot = angle(exp(1j*phi_math)); 

%Make the four plots
%Setting up header and layout 

figure('Name', name, 'Position', [50 50 1600 420]);
clf;
tiledlayout(2,4);

%Plot part a
nexttile(1, [2 1]);
%imagesc(s,f*1e-6, abs(des_map));
des_show = conv2(des_map, ones(1,9), 'same') > 0;   % widen lines to 9 columns for display only
imagesc(s,f*1e-6, des_show);
axis xy;
colorbar; 
grid on; 
grid minor; 
xlim([-1 1]);
xlabel('Angle sin(\theta)');
ylabel('Frequency (MHz)');
title('(a) Desired F-S response');
set(gca, 'FontSize', 14);

%Plot part b
nexttile(2, [2 1]);
imagesc(s,f*1e-6, gains_FSDA);
axis xy;
caxis([-5 25]);
cb = colorbar;
cb.Label.String = 'Antenna Gain (dB)';
grid on; 
grid minor; 
xlim([-1 1]);
xlabel('Angle sin(\theta)');
ylabel('Frequency (MHz)');
title('(b) FSDA F-S response');
set(gca, 'FontSize', 14);

%Plot part c
nexttile(3, [2 1]);
imagesc(s,f*1e-6, gains_math);
axis xy;
caxis([-5 25]);
cb = colorbar;
cb.Label.String = 'Antenna Gain (dB)';
grid on; 
grid minor; 
xlim([-1 1]);
xlabel('Angle sin(\theta)');
ylabel('Frequency (MHz)');
title('(c) Math F-S response');
set(gca, 'FontSize', 14);

%Plot part d 
%Phases 
nexttile(4);
plot(1:N, phi_FSDA_plot, '.--',1:N, phi_math_plot, 'o--');
grid on;
grid minor;
hold on;
yline(-pi, 'r--','LineWidth',2);
yline(pi, 'r--','LineWidth',2);
ylim([-pi pi]);
xlim([1 N]);
xlabel('Antenna Index');
ylabel('Phase (rad)');
title('Phase')
legend('FSDA Algorithm', 'Math Formula');
set(gca, 'FontSize', 14);


%Delays  
nexttile(8); 
plot(1:N, tau_FSDA*1e9, '.--',1:N, tau_math*1e9, 'o--');
grid on;
grid minor;
xlabel('Antenna Index');
ylabel('Delay (ns)');
title('Delay');
legend('FSDA Algorithm', 'Math Formula');
xlim([1 N]);
set(gca, 'FontSize', 14);

colormap("hot");
end 