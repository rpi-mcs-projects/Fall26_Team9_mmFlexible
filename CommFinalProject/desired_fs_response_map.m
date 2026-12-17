%Creates the desired fs response map (Fig 13-15 a) 
function des_map = desired_fs_response_map(user_sin, alpha, f, sin_theta, B)
%Start with blank grid / empty map for every frequency (row) and direction
%(column)
des_map = zeros(length(f), length(sin_theta));
%First user starts at the bottom edge of the baseband
band_start = -B/2; 

%Loop for allocating frequency to each user 
for i = 1:length(user_sin)
    %Determine end of allocated band for user
    band_end = band_start + alpha(i)*B;

    %Approximating grid direction closest to user direction
    dists = abs(sin_theta - user_sin(i));
    [min_dist, min_dist_grid_dir] = min(dists);

    %Representing allocated band in map

    for x = 1:length(f)
        %If within band for desired map it should be perfectly allocated
        %for
        if f(x) >= band_start && (f(x) < band_end || i == length(user_sin)) % last user gets the rest of the band
            des_map(x,min_dist_grid_dir) = 1;
        end
    end 
    % Band allocated to next user must start after already allocated band
    band_start = band_end;
end 
end 

