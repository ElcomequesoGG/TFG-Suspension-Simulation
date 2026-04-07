function [E, KE, PE] = energyPointMasses(q, v, M_free, g)
% q, v: (3N x 1)
% M_free: (3N x 3N) block-diagonal with mi*I3 blocks [2]
% g: positive scalar, e.g. 9.81

KE = 0.5 * (v.' * M_free * v);

diagM  = diag(M_free);
masses = diagM(1:3:end);      % mi repeated 3 times in diag; take x entries
z_idx  = 3:3:numel(q);        % z coordinates are 3,6,9,...
PE = sum(masses .* (g * q(z_idx)));

E = KE + PE;
end