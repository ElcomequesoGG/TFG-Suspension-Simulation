% MODEL 1
root = fileparts(mfilename('SuspensionModel'));
addpath(fullfile(root,'geometry'));
addpath(fullfile(root,'dynamics'));   % where rattle_step_free etc live

csvPath = fullfile(root, 'data', 'hardpoints.csv');
hp = loadHardpointsCSV(csvPath);
model = buildWishboneModel(hp);
[q_free, v_free] = initFreeState(model); % Get initial q_free and v_free

mB = 5; mE = 5;                    % placeholder masses
M_free = kron(diag([mB mE]), eye(3)); 

G = -9.81;
Fgrav = [mB*[0;0;-9.81]; mE*[0;0;G]];  % 6x1 force vector

[phitest, dtest] = constraintFcnWishbones(q_free, model);
constraintFcn = @(q) constraintFcnWishbones(q, model);

h = 0.001;
time = 1500;

% Determine sizes from q_free and v_free and preallocate results struct array
nq = numel(q_free);
nv = numel(v_free);
% Use time as number of steps; ensure integer
nSteps = round(time);
results = struct('q', cell(1, nSteps), 'v', cell(1, nSteps), 'p', cell(1, nSteps));

% Optionally initialize first entry with initial state
if nSteps >= 1
    results(1).q = q_free;
    results(1).v = v_free;
    results(1).p = phitest;
end

for it = 1:time
    [q_free, v_free, diagnostics] = rattle_step_free(q_free, v_free, M_free, Fgrav, h, constraintFcn, 10); % [3]
    % Store the results for analysis
    results(it).q = q_free;
    results(it).v = v_free;
    results(it).p = diagnostics.phi_after;
end


%% ---- Post-processing / plotting ----
nSteps = numel(results);
tvec   = (0:(nSteps-1)) * h;
g = 9.81;
q1 = NaN(3, nSteps);     % [x;y;z] for point 1
v1 = NaN(3, nSteps);     % [vx;vy;vz] for point 1
err = NaN(1, nSteps);    % constraint error metric
E  = NaN(1,nSteps);
KE = NaN(1,nSteps);
PE = NaN(1,nSteps);

for k = 1:nSteps
    qk = results(k).q;
    vk = results(k).v;
    pk = results(k).p;   % phi_after (can be vector)

    if ~isempty(qk) && numel(qk) >= 3
        q1(:,k) = qk(1:3);
    end
    if ~isempty(vk) && numel(vk) >= 3
        v1(:,k) = vk(1:3);
    end
    if ~isempty(pk)
        err(k) = norm(pk, inf);   % max abs constraint violation
        % alternative: err(k) = norm(pk); % 2-norm
    end
    [E(k), KE(k), PE(k)] = energyPointMasses(qk, vk, M_free, g);
end

% 1) Constraint error vs time
figure;
semilogy(tvec, err, 'k', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('||\phi(q)||_\infty');
title('Constraint error vs time');
grid on;

% 2) Position of point 1 vs time (x,y,z)
figure;
plot(tvec, q1(1,:), 'LineWidth', 1.5); hold on;
plot(tvec, q1(2,:), 'LineWidth', 1.5);
plot(tvec, q1(3,:), 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Position (m)');
title('Point 1 position components vs time');
legend('x_1','y_1','z_1', 'Location','best');
grid on;

% 3) Velocity of point 1 vs time (vx,vy,vz)
figure;
plot(tvec, v1(1,:), 'LineWidth', 1.5); hold on;
plot(tvec, v1(2,:), 'LineWidth', 1.5);
plot(tvec, v1(3,:), 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Velocity (m/s)');
title('Point 1 velocity components vs time');
legend('v_{x1}','v_{y1}','v_{z1}', 'Location','best');
grid on;

% 4) Energy 
figure;
plot((0:nSteps-1)*h, E, 'LineWidth', 1.5);
xlabel('Time (s)'); ylabel('Energy (J)');
title('Total energy (KE + PE)'); grid on;


% 5) 3D Plot
tvec = (0:nSteps-1) * h;   % your timestep h [2]
good = all(isfinite(q1),1);

figure;
scatter3(q1(1,good), q1(2,good), q1(3,good), 12, tvec(good), 'filled');
grid on; axis equal;
xlabel('x (m)'); ylabel('y (m)'); zlabel('z (m)');
title('Point 1 trajectory (colour = time)');
cb = colorbar; ylabel(cb, 'Time (s)');
view(3);
















%% Backbone Code

%load config.m
%params = load('params.mat');  % Load parameters for the ODE
% Define initial conditions for the system
%theta0 = [0; 0];     % initial joint variables
%dtheta0 = [0; 0];    % initial joint velocities
%y0 = [theta0; dtheta0];

%tspan = [0 2];      % simulation time

%[t, Y] = ode15s(@(t,y) suspensionODE(t,y,params), tspan, y0);
