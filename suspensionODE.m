function dy = suspensionODE(t, y, params)
% y = [theta; dtheta]
% theta  = joint coordinates
% dtheta = joint velocities

% --- Unpack state ---
nq = params.nq;
theta  = y(1:nq);
dtheta = y(nq+1:end);

% ----------------------------------------------------------
% 1. Compute particle positions from joint coordinates
% ----------------------------------------------------------
q = jointToCartesian(theta, params);      % (3N x 1)
dq = jointVelocity(theta, dtheta, params); % qdot = B*theta_dot

% ----------------------------------------------------------
% 2. Build velocity transformation matrix B and Bdot
% ----------------------------------------------------------
B    = buildB(theta, params);              % 3N x nq
Bdot = buildBdot(theta, dtheta, params);   % 3N x nq

% ----------------------------------------------------------
% 3. Build mass matrix (Cartesian)
% ----------------------------------------------------------
M_cart = buildMassMatrix(params);   % (3N x 3N)

% ----------------------------------------------------------
% 4. External forces (gravity, springs, dampers)
% ----------------------------------------------------------
g_cart = externalForces(q, dq, params);  % (3N x 1)

% ----------------------------------------------------------
% 5. Project Cartesian dynamics into joint space
% ----------------------------------------------------------
M_joint = B' * M_cart * B;
f_joint = B' * (g_cart - M_cart * (Bdot * dtheta));

% ----------------------------------------------------------
% 6. Closed-loop constraints (if present)
% ----------------------------------------------------------
if params.hasConstraints
    [C, Cdot] = constraintJacobians(theta, dtheta, params);
    
    % Build augmented system:
    % [ M  -C';  C  0 ] [ddtheta; lambda] = [f; -Cdot*dtheta] 
    K = [M_joint, -C'; C, zeros(size(C,1))];
    rhs = [f_joint; -Cdot*dtheta];
    
    sol = K \ rhs;
    ddtheta = sol(1:nq);
else
    % Open-loop system
    ddtheta = M_joint \ f_joint;
end

% ----------------------------------------------------------
% 7. Assemble derivative vector for ODE solver
% ----------------------------------------------------------
dy = [dtheta; ddtheta];
end
