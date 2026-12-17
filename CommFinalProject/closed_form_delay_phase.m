%Finds phi (needed phase shift based on geo) and tau (delay that makes phase change with freq)
%  for each antenna based on Equations 35-38
function [phi,tau] = closed_form_delay_phase(user_sin, alpha, N, B)
u  = length(user_sin); % num users 
phi = zeros(N,1); % each antenna has a phase
tau = zeros(N,1); %Each antenna has a delay 

%Loop to solve for phi and tau of each antenna
for n = 0:(N-1)
    %Calculating step heights of desired antenna phase for each user based
    %on Equation 37
    step = zeros(1,u); % Phase needed for each user
    for i = 1:u
        step(i) = n*pi*user_sin(i); %Eq 37
    end

    %Adjusting angles to minimize jumps between steps in user phase
    %Adds or subtracts whole turns to minmize difference 
    k = zeros(1,u); % Number of whole turns
    %k = 0 for u = 1
    
    for d =2:u
        %For u >= 2
        k(d) = k(d-1) + round((n*user_sin(d-1) - n*user_sin(d))/2); %Eq 38
        %Adusting step heights with whole turns
        step(d) = step(d) + 2*pi*k(d); % Part of Eq 35 and 36
    end

    %Finding the best straight line to model staircase with minimal error 
    phi_n = 0; % phase for each antenna 
    tau_n = 0; % delay for each antenna 
    for d = 1:u
        phi_n = phi_n + alpha(d)*step(d); %Eq 35
        tau_n = tau_n + (3/(pi*B)) * alpha(d)*step(d) * (2*sum(alpha(1:d)) -alpha(d) -1); %Eq 36

    end 
    phi(n+1) = mod(phi_n, 2*pi); %Remove extra turns and store phi values  
    tau(n+1) = tau_n; %Store tau values 
end 
end 