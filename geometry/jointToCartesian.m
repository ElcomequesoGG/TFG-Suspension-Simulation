function q = jointToCartesian(theta, params)
% Convert joint coordinates into (x,y,z) of all particles

N = params.N;   % number of particles
q = zeros(3*N,1);

% Example structure (you fill in based on your geometry)
for i = 1:N
    q(3*i-2:3*i) = computeParticlePosition(i, theta, params);
end

end
