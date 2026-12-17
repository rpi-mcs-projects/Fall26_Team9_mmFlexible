%Finds tau and phi for each antenna based on the desired FS map
function [phi,tau] = fsda_delay_phase(des_map,f,sin_theta, N)

tau_grid = (-15:0.01:15) *1e-9; %Possible delays from -15 ns to 15 ns
phi = zeros(N,1); %Phase for each antenna
tau = zeros(N,1); %Delay for each antenna

%Loop for determine phi and tau of each antenna
for n = 0:(N-1)

    %Finding needed phases for antenna n at each f
    desired = zeros(length(f),1); % weight of each f
    for x = 1:length(f)
        freq = des_map(x,:); % Take the entire row (columns are directions)
        user_dir = find(freq == 1); %If 1 then it has been allocated a for a user in that direction
        desired_dir = sin_theta(user_dir); % Get direction (sin(theta)) of that allocated to column
        desired_phase = n*pi*desired_dir; %Phase shift desired by antenna n
        desired(x) = exp(1j*desired_phase); %Convert from angle to weight 
    end 
    
    %COmpare to grid values / possible values  for tau 
    %(how well the the phase line will follow the staircase)
    score = zeros(1,length(tau_grid)); %Array for tracking how well the grid values represent the desired values of the antennas
    %Loop to try every possible delay
    for t = 1:length(tau_grid)
        delay_phase = 2*pi*f(:)*tau_grid(t); %Phase shift caused by delay for every f
        extra_phase = desired.*exp(-1j*delay_phase); %Finding the difference between desired and and possible values
        score(t) = sum(extra_phase); %Should be high for more accurate grid values representing desired
        % (Phases should point in the same direction and add) 
    end 

    %Find most accurate representation for desired values
    %(phase line that best follows the staircase for antenna n)
    %Longest length means closer representation as phasors were more in
    %phase
    [~, best_delay_col] = max(abs(score)); %Don't need max lnegth value but need the col index to find best delay
    %Direction of best arrow is the best phase for antenna n (what isn't
    %covered by delay phase)
    phi(n+1) = mod(angle(score(best_delay_col)), 2*pi); % mod used to get value within normal 0 to 2*pi range
    tau(n+1) = tau_grid(best_delay_col); %Find delay for that column 
end 
end 

