function [phi, D_free] = computeFreeConstraints2(q_free, linkPairsNames, linkLengths, freeMap, posMap, tol)
% q_free        - stacked positions of only free points (3*N_free x 1)
% linkPairsNames- Cx2 cell array of point names defining each constraint
% linkLengths   - Cx1 vector of rest lengths for each constraint
% freeMap       - containers.Map: point name -> free index in q_free
% posMap        - containers.Map: point name -> fixed coordinates (3x1)
% tol           - small tolerance for norm checks

    M  = size(linkPairsNames, 1);          % number of constraints
    Nf = length(q_free) / 3;               % number of free points

    phi    = zeros(M, 1);  % phi Mx1 vector
    D_free = zeros(M, 3*Nf); % Jacobian MxN where N is number of points (free)

    for k = 1:M
        % --- Get points' names
        nameA = linkPairsNames{k,1};
        nameB = linkPairsNames{k,2};
        L     = linkLengths(k);

        % --- Get coordinates for point A
        if isKey(freeMap, nameA)
            idxA = freeMap(nameA);
            rA   = q_free(3*idxA-2 : 3*idxA);
        else
            rA   = posMap(nameA);
            idxA = [];
        end

        % --- Get coordinates for point B
        if isKey(freeMap, nameB)
            idxB = freeMap(nameB);
            rB   = q_free(3*idxB-2 : 3*idxB);
        else
            rB   = posMap(nameB);
            idxB = [];
        end


        
        % --- Squared constraint: 0.5*(||d||^2 - L^2)
        d_squared = dot(d, d);  % ||d||^2
        phi(k) = 0.5 * (d_squared - L^2);
        
        % --- Jacobian for SQUARED constraint is just d' (not unit vector!)
        % Because d/dq[0.5*||d||^2] = d
        D_row = d';  % 1x3 row vector
        
        if ~isempty(idxA)
            D_free(k, 3*idxA-2 : 3*idxA) = D_row;
        end
        if ~isempty(idxB)
            D_free(k, 3*idxB-2 : 3*idxB) = -D_row;
        end

        % --- Vector between points
        d = rA - rB;  % NOT rA^2 - rB^2

        % --- Squared constraint: 0.5*(||d||^2 - L^2)
        d_squared = dot(d, d);  % ||d||^2
        phi(k) = 0.5 * (d_squared - L^2);
        
        % --- Jacobian for SQUARED constraint is just d' (not unit vector!)
        % Because d/dq[0.5*||d||^2] = d
        D_row = d';  % 1x3 row vector
        
        if ~isempty(idxA)
            D_free(k, 3*idxA-2 : 3*idxA) = D_row;
        end
        if ~isempty(idxB)
            D_free(k, 3*idxB-2 : 3*idxB) = -D_row;
        end
    end
end