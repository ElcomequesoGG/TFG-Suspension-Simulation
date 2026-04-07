function [phi, D_free] = constraintFcnWishbones(q_free, model)
[phi, D_free] = computeFreeConstraints2( ...
    q_free, model.linkPairsNames, model.linkLengths, model.freeMap, model.posMap, model.tol);
end