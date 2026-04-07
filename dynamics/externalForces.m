function g = externalForces(q, dq, params)
N = params.N;
g = zeros(3*N,1);

% Gravity
for i = 1:N
    g(3*i-2:3*i) = [0; 0; -params.mass(i)*params.g];
end

% Springs
k = params.springConstant; % Spring constant
for i = 1:N
    displacement = q(3*i-2:3*i); % Assuming q contains positions
    g(3*i-2:3*i) = g(3*i-2:3*i) + k(i) * displacement; % Add spring force
end

% Damping
c = params.dampingCoefficient; % Damping coefficient
for i = 1:N
    velocity = dq(3*i-2:3*i); % Assuming dq contains velocities
    g(3*i-2:3*i) = g(3*i-2:3*i) + c(i) * velocity; % Add damping force
end


% TODO: Springs, dampers, tire model, etc. (you add)
end
